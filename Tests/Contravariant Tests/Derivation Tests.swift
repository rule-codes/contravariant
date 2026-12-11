import Contravariant
import Contravariant_Macro
import SwiftParser
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

@Contravariant
private struct Handlers<Input> {
    var name: String
    var single: (Input) -> Int
    var optional: ((Input) -> Int)?
    var many: [(Input) -> Int]
    var pair: (first: (Input) -> Int, second: (Input) -> String)
    var continuation: ((() -> Input) -> Int)
}

enum `Derivation Tests` {}

extension `Derivation Tests` {
    static func declaration(_ source: String) -> (any DeclGroupSyntax)? {
        Parser.parse(source: source).statements.first?.item.asProtocol((any DeclGroupSyntax).self)
    }

    static func expansion(_ source: String) -> String {
        guard let declaration = declaration(source) else { return "" }
        return Derivation.expansion(of: declaration).map(\.description).joined(separator: "\n")
    }

    @Suite
    struct `Contravariant derivation` {
        @Test
        func `every stored property is rebuilt and mapped structurally`() {
            let handlers = Handlers<Int>(
                name: "counts",
                single: { $0 * 2 },
                optional: { $0 + 1 },
                many: [{ $0 - 1 }, { $0 * $0 }],
                pair: (first: { $0 * 10 }, second: { "\($0)" }),
                continuation: { $0() + 100 }
            )
            let mapped = handlers.contramap { (text: String) in text.count }

            #expect(mapped.name == "counts")
            #expect(mapped.single("abc") == 6)
            #expect(mapped.optional?("abc") == 4)
            #expect(mapped.many.map { $0("abc") } == [2, 9])
            #expect(mapped.pair.first("abc") == 30)
            #expect(mapped.pair.second("abc") == "3")
            #expect(mapped.continuation { "abcd" } == 104)
        }

        @Test
        func `an optional property that holds nothing stays empty`() {
            let handlers = Handlers<Int>(
                name: "",
                single: { $0 },
                optional: nil,
                many: [],
                pair: (first: { $0 }, second: { "\($0)" }),
                continuation: { $0() }
            )
            #expect(handlers.contramap { (text: String) in text.count }.optional == nil)
        }

        @Test(
            arguments: [
                "struct S<A> { var value: A }",
                "struct S<A> { var make: () -> A }",
                "struct S<A> { var values: [A] }",
                "struct S<A> { var nested: ((A) -> Int) -> Int }",
            ]
        )
        func `the parameter in positive position fails with a variance error`(source: String) {
            let expansion = `Derivation Tests`.expansion(source)
            #expect(expansion.contains("#error"), "\(expansion)")
            #expect(expansion.contains("variance"), "\(expansion)")
        }

        @Test(
            arguments: [
                "struct S<A, B> { var take: (A) -> B }",
                "struct S { var take: (Int) -> Int }",
                "struct S<A: Equatable> { var take: (A) -> Int }",
                "struct S<A> where A: Equatable { var take: (A) -> Int }",
                "struct S<A: Hashable> { var take: Set<A> }",
                "struct S<A> { var take: [String: (A) -> Int] }",
                "struct S<A> { var take: (A) throws -> Int }",
                "struct S<A> { var take: (A) async -> Int }",
                "struct S<A> { var take: (A...) -> Int }",
                "struct S<A> { var take: (inout A) -> Int }",
            ]
        )
        func `an unsupported struct fails expansion`(source: String) {
            let expansion = `Derivation Tests`.expansion(source)
            #expect(expansion.contains("#error"), "\(expansion)")
        }

        @Test(arguments: ["enum S<A> { case take((A) -> Int) }", "class S<A> { var take: (A) -> Int = { _ in 0 } }"])
        func `a declaration that is not a struct fails expansion`(source: String) throws {
            let declaration = try #require(`Derivation Tests`.declaration(source))
            #expect(throws: SwiftSyntaxMacros.MacroExpansionErrorMessage.self) {
                try Macro.expansion(
                    of: AttributeSyntax(attributeName: IdentifierTypeSyntax(name: .identifier("Contravariant"))),
                    providingMembersOf: declaration,
                    conformingTo: [],
                    in: BasicMacroExpansionContext()
                )
            }
        }

        @Test(arguments: [("public ", "public func contramap"), ("package ", "package func contramap"), ("", "func contramap")])
        func `contramap has the access level of the struct and escapes its transformation`(access: String, expected: String) {
            let expansion = `Derivation Tests`.expansion("\(access)struct S<A> { var take: (A) -> Int }")
            #expect(expansion.contains(expected), "\(expansion)")
            #expect(expansion.contains("@escaping"), "\(expansion)")
            #expect(!expansion.contains("#error"), "\(expansion)")
        }
    }
}

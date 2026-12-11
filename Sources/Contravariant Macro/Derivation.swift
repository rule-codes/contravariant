import Algebra_Shape_Macro_Support
public import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@frozen public enum Derivation {}

extension Derivation {
    public static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(MacroExpansionErrorMessage) {
            return try members(of: declaration)
        } catch {
            return [
                DeclSyntax(
                    stringLiteral: "#error(\(String(reflecting: error.message)))"
                )
            ]
        }
    }

    private static func members(
        of declaration: some DeclGroupSyntax
    ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
        do {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: declaration,
                method: "contramap",
                parameters: [.init("Mapped", backward: "transform")]
            )
        } catch {
            throw MacroExpansionErrorMessage("@Contravariant " + String(describing: error))
        }
    }
}

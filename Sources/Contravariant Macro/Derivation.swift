public import SwiftSyntax
import SwiftSyntaxBuilder
import Algebra_Shape_Macro_Support

public enum Derivation {}

extension Derivation {
    public static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: declaration,
                method: "contramap",
                parameters: [.init("Mapped", backward: "transform")]
            )
        } catch {
            return [
                DeclSyntax(
                    stringLiteral:
                        "#error(\(String(reflecting: "@Contravariant " + String(describing: error))))"
                )
            ]
        }
    }
}

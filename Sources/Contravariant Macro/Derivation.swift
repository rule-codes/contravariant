import Algebra_Shape_Syntax
public import SwiftSyntax
import SwiftSyntaxBuilder

public enum Derivation {}

extension Derivation {
    public static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(Algebra.Shape.Failure) {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: declaration,
                method: "contramap",
                parameters: [.init("Mapped", backward: "transform")]
            )
        } catch {
            return [parsed("#error(\(String(reflecting: "@Contravariant " + String(describing: error))))")]
        }
    }

    private static func parsed(_ source: String) -> DeclSyntax { DeclSyntax(stringLiteral: source) }
}

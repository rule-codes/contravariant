@attached(member, names: arbitrary)
public macro Contravariant() =
    #externalMacro(
        module: "Contravariant_Macro",
        type: "Macro"
    )

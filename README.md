# contravariant

Use this package when you have a generic struct that consumes its type parameter, such as a predicate, an observer or a formatter written as stored closures, and you want a derived contramap that adapts it to a new input type by pre-composing a transformation.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/contravariant", branch: "main")`
- `.product(name: "Contravariant", package: "contravariant")`

## Products

- `Contravariant` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Contravariant

- `Contravariant()` (macro)

### Contravariant_Macro

- `Derivation` (enum)
- `Macro` (struct)

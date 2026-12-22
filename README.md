# color

Use this package when you need one colour that converts between sRGB, linear sRGB, CIE XYZ, CIE LAB, CIE LCH, Oklab and its polar form.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/color", branch: "main")`
- `.product(name: "Color", package: "color")`
- `.product(name: "Color ECMA 48", package: "color")`
- `.product(name: "Color W3C CSS", package: "color")`

## Products

- `Color` (library)
- `Color ECMA 48` (library)
- `Color W3C CSS` (library)

## Traits

- `Ecma48`
- `W3cCss`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Color

- `Color` (struct)
- `Color.Error` (enum)
- `Color.Protocol` (typealias)
- `Color.Spectrum` (struct)
- `Color.Spectrum.Weight` (struct)

### Color_ECMA_48

- `Color.SGR` (enum)
- `Color.SGR.Capability` (enum)

### Color_W3C_CSS

- `W3C.CSS.Color.sRGB` (typealias)

public import Bottosson_Oklab

extension Bottosson.Oklab: _ColorProtocol {

    /// The colour at this place: its linear sRGB by `Bottosson.Oklab.linear(l:a:b:)`, taken to XYZ under D65.
    public func canonical() -> Color {
        let linear = Self.linear(l: l, a: a, b: b)
        return Color(linearRed: linear.red, green: linear.green, blue: linear.blue)
    }

    /// The place of a colour: its linear sRGB, unclamped, by `Bottosson.Oklab.coordinates(red:green:blue:)`.
    public init(_ color: Color) {
        let linear = color._linear
        let place = Self.coordinates(red: linear.red, green: linear.green, blue: linear.blue)
        self.init(l: place.l, a: place.a, b: place.b)
    }
}

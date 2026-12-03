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

extension Bottosson.Oklab.LCH: _ColorProtocol {

    public func canonical() -> Color {
        Bottosson.Oklab(self).canonical()
    }

    public init(_ color: Color) {
        self.init(Bottosson.Oklab(color))
    }
}

extension Color {

    /// A colour from unclamped linear sRGB components, taken to XYZ under D65.
    init(linearRed red: Double, green: Double, blue: Double) {
        let m = _XYZ.sRGBToXYZ
        self.init(
            _xyz: _XYZ(
                x: m.0.0 * red + m.0.1 * green + m.0.2 * blue,
                y: m.1.0 * red + m.1.1 * green + m.1.2 * blue,
                z: m.2.0 * red + m.2.1 * green + m.2.2 * blue,
                illuminant: .d65
            ),
            _alpha: 1.0
        )
    }

    /// This colour's linear sRGB components, unclamped.
    var _linear: (red: Double, green: Double, blue: Double) {
        let xyz = _xyz.adapted(to: .d65)
        let m = _XYZ.xyzToSRGB
        return (
            red: m.0.0 * xyz.x + m.0.1 * xyz.y + m.0.2 * xyz.z,
            green: m.1.0 * xyz.x + m.1.1 * xyz.y + m.1.2 * xyz.z,
            blue: m.2.0 * xyz.x + m.2.1 * xyz.y + m.2.2 * xyz.z
        )
    }
}

public import ISO_11664

extension ISO.`11664`.LAB: _ColorProtocol {

    /// The colour at this place, read relative to the D50 white and adapted to D65 by Bradford.
    public func canonical() -> Color {
        let xyz = ISO.`11664`.Tristimulus(self, white: Color._XYZ.d50White.tristimulus)
        return Color(_xyz: Color._XYZ(x: xyz.x, y: xyz.y, z: xyz.z, illuminant: .d50), _alpha: 1.0)
    }

    /// The place of a colour relative to the D50 white, adapted from D65 by Bradford.
    public init(_ color: Color) {
        let xyz = color._xyz.adapted(to: .d50)
        self.init(
            ISO.`11664`.Tristimulus(x: xyz.x, y: xyz.y, z: xyz.z),
            white: Color._XYZ.d50White.tristimulus
        )
    }
}

extension Color._XYZ {

    static let d50White = Color._XYZ(x: 0.96422, y: 1.0, z: 0.82521, illuminant: .d50)

    var tristimulus: ISO.`11664`.Tristimulus {
        ISO.`11664`.Tristimulus(x: x, y: y, z: z)
    }
}

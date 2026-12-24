import ISO_11664_3
public import ISO_11664_4

extension ISO.`11664`.`4`.LAB: _ColorProtocol {

    public func canonical() -> Color {
        let xyz = ISO.`11664`.`3`.Tristimulus(self, white: Color._XYZ.d50White.tristimulus)
        return Color(_xyz: Color._XYZ(x: xyz.x, y: xyz.y, z: xyz.z, illuminant: .d50), _alpha: 1.0)
    }

    public init(_ color: Color) {
        let xyz = color._xyz.adapted(to: .d50)
        self.init(
            ISO.`11664`.`3`.Tristimulus(x: xyz.x, y: xyz.y, z: xyz.z),
            white: Color._XYZ.d50White.tristimulus
        )
    }
}

public import ISO_11664

extension ISO.`11664`.Tristimulus: _ColorProtocol {

    public func canonical() -> Color {
        Color(_xyz: Color._XYZ(x: x, y: y, z: z, illuminant: .d65), _alpha: 1.0)
    }

    public init(_ color: Color) {
        let xyz =
            color._xyz.illuminant == .d65
            ? color._xyz
            : color._xyz.adapted(to: .d65)
        self.init(x: xyz.x, y: xyz.y, z: xyz.z)
    }
}

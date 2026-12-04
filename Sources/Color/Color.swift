public import IEC_61966
import ISO_9899

/// A color, stored as CIE XYZ under the D65 white point with an alpha.
///
/// A color reached from a D50 space such as LAB is adapted to D65 when it is made, so equality
/// compares colors under one white point.
public struct Color: Sendable, Hashable {

    internal var _xyz: _XYZ

    internal var _alpha: Double

    internal init(_xyz: _XYZ, _alpha: Double = 1.0) {
        self._xyz = _xyz.adapted(to: .d65)
        self._alpha = _alpha.clamped(to: 0...1)
    }
}

extension Color {

    public var alpha: Double { _alpha }

    /// This colour with its alpha replaced; the alpha is clamped to 0...1.
    public func with(alpha: Double) -> Color {
        Color(_xyz: _xyz, _alpha: alpha)
    }

    @available(*, deprecated, renamed: "with(alpha:)")
    public func withAlpha(_ alpha: Double) -> Color {
        with(alpha: alpha)
    }
}

extension Color {

    public static let black = Color(_xyz: _XYZ.d65Black, _alpha: 1.0)

    public static let white = Color(_xyz: _XYZ.d65White, _alpha: 1.0)

    public static let clear = Color(_xyz: _XYZ.d65Black, _alpha: 0.0)
}

extension Color: CustomDebugStringConvertible {

    public var debugDescription: String {
        let rgb = _debugRGBA
        return "Color(r: \(rgb.r), g: \(rgb.g), b: \(rgb.b), a: \(rgb.a))"
    }

    public var _debugRGBA: (r: Double, g: Double, b: Double, a: Double) {
        let m = _XYZ.xyzToSRGB
        let xyz = _xyz

        let lr = m.0.0 * xyz.x + m.0.1 * xyz.y + m.0.2 * xyz.z
        let lg = m.1.0 * xyz.x + m.1.1 * xyz.y + m.1.2 * xyz.z
        let lb = m.2.0 * xyz.x + m.2.1 * xyz.y + m.2.2 * xyz.z

        func encode(_ linear: Double) -> Double {
            let clamped = linear.clamped(to: 0...1)
            guard clamped <= 0.0031308 else {
                return 1.055 * ISO.`9899`.Math.pow(clamped, 1.0 / 2.4) - 0.055
            }
            return 12.92 * clamped
        }

        return (
            r: encode(lr),
            g: encode(lg),
            b: encode(lb),
            a: _alpha
        )
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        isNaN ? range.lowerBound : min(max(self, range.lowerBound), range.upperBound)
    }
}

extension Color {

    /// The relative luminance of a linear sRGB colour, in any binary floating-point precision: its CIE Y, the
    /// middle row of IEC 61966-2-1's matrix from linear sRGB to XYZ, 0.2126 red + 0.7152 green + 0.0722 blue,
    /// each weight rounded to `Value`. Components are taken as they are, unclamped.
    @inlinable
    public static func luminance<Value: BinaryFloatingPoint>(red: Value, green: Value, blue: Value) -> Value {
        let weights = IEC.`61966`.`2`.`1`.SRGB.Matrix.reverse[1]
        return Value(weights[0]) * red + Value(weights[1]) * green + Value(weights[2]) * blue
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

extension Color {

    internal static func _fromSRGB(_ srgb: IEC.`61966`.`2`.`1`.SRGB) -> Color {

        let linear = srgb.linear

        let m = _XYZ.sRGBToXYZ
        let lr = linear.r.value
        let lg = linear.g.value
        let lb = linear.b.value

        let x = m.0.0 * lr + m.0.1 * lg + m.0.2 * lb
        let y = m.1.0 * lr + m.1.1 * lg + m.1.2 * lb
        let z = m.2.0 * lr + m.2.1 * lg + m.2.2 * lb

        return Color(_xyz: _XYZ(x: x, y: y, z: z, illuminant: .d65), _alpha: 1.0)
    }

    internal static func _toSRGB(_ color: Color) -> IEC.`61966`.`2`.`1`.SRGB {

        let xyz =
            color._xyz.illuminant == .d65
            ? color._xyz
            : color._xyz.adapted(to: .d65)

        let m = _XYZ.xyzToSRGB
        let lr = m.0.0 * xyz.x + m.0.1 * xyz.y + m.0.2 * xyz.z
        let lg = m.1.0 * xyz.x + m.1.1 * xyz.y + m.1.2 * xyz.z
        let lb = m.2.0 * xyz.x + m.2.1 * xyz.y + m.2.2 * xyz.z

        let linear = IEC.`61966`.`2`.`1`.LinearSRGB(r: lr, g: lg, b: lb)

        return linear.encoded
    }
}

import Bottosson_Oklab
import IEC
import IEC_61966
import IEC_61966_2_1
import ISO_11664_4
import Standard_Library_Extensions

extension Color.Space {
    struct Coordinates {
        var first: Double
        var second: Double
        var third: Double = 0
        var hue: Double?
    }
}

extension Color.Space.Coordinates {

    func interpolated(to other: Self, at share: Double) -> Self {
        Self(
            first: first.interpolated(to: other.first, at: share),
            second: second.interpolated(to: other.second, at: share),
            third: third.interpolated(to: other.third, at: share),
            hue: hue
        )
    }
}

extension Color.Space {

    var arc: Arc {
        switch self {
        case .lch(let arc), .oklch(let arc), .hsl(let arc), .hwb(let arc): arc
        case .sRGB, .linear, .lab, .oklab: .shorter
        }
    }

    func hue(from start: Double?, to end: Double?, at share: Double) -> Double? {
        guard let start, let end else { return start ?? end }
        return arc.hue(from: start, to: end, at: share)
    }

    func coordinates(of color: Color) -> Coordinates {
        switch self {
        case .sRGB:
            let linear = color._linear
            return Coordinates(
                first: Self.encoded(linear.red),
                second: Self.encoded(linear.green),
                third: Self.encoded(linear.blue)
            )

        case .linear:
            let linear = color._linear
            return Coordinates(first: linear.red, second: linear.green, third: linear.blue)

        case .lab:
            let lab = ISO.`11664`.`4`.LAB(color)
            return Coordinates(first: lab.l, second: lab.a, third: lab.b)

        case .oklab:
            let oklab = Bottosson.Oklab(color)
            return Coordinates(first: oklab.l, second: oklab.a, third: oklab.b)

        case .lch:
            let lch = ISO.`11664`.`4`.LCH(color)
            return Coordinates(first: lch.l, second: lch.c, hue: lch.c > 0.0015 ? lch.h : nil)

        case .oklch:
            let lch = Bottosson.Oklab.LCH(color)
            return Coordinates(first: lch.l, second: lch.c, hue: lch.c > 0.000004 ? lch.h : nil)

        case .hsl:
            let srgb = IEC.`61966`.`2`.`1`.SRGB(color)
            let hsl = srgb.hslValues
            guard Self.isColourful(srgb) else { return Coordinates(first: 0, second: hsl.l) }
            return Coordinates(first: hsl.s, second: hsl.l, hue: hsl.h)

        case .hwb:
            let srgb = IEC.`61966`.`2`.`1`.SRGB(color)
            return Coordinates(
                first: min(srgb.r, srgb.g, srgb.b),
                second: 1 - max(srgb.r, srgb.g, srgb.b),
                hue: Self.isColourful(srgb) ? srgb.hslValues.h : nil
            )
        }
    }

    func color(at place: Coordinates) -> Color {
        let hue = place.hue ?? 0
        switch self {
        case .sRGB:
            return Color(
                linearRed: Self.linear(place.first),
                green: Self.linear(place.second),
                blue: Self.linear(place.third)
            )

        case .linear:
            return Color(linearRed: place.first, green: place.second, blue: place.third)

        case .lab:
            return ISO.`11664`.`4`.LAB(l: place.first, a: place.second, b: place.third).canonical()

        case .oklab:
            return Bottosson.Oklab(l: place.first, a: place.second, b: place.third).canonical()

        case .lch:
            return ISO.`11664`.`4`.LCH(l: place.first, c: place.second, h: hue).canonical()

        case .oklch:
            return Bottosson.Oklab.LCH(l: place.first, c: place.second, h: hue).canonical()

        case .hsl:
            return IEC.`61966`.`2`.`1`.SRGB(h: hue, s: place.first, l: place.second).canonical()

        case .hwb:
            return IEC.`61966`.`2`.`1`.SRGB(
                hue: IEC.`61966`.`2`.`1`.Hue(normalizing: hue),
                whiteness: IEC.`61966`.`2`.`1`.Whiteness(clamping: place.first),
                blackness: IEC.`61966`.`2`.`1`.Blackness(clamping: place.second)
            ).canonical()
        }
    }

    private static func isColourful(_ srgb: IEC.`61966`.`2`.`1`.SRGB) -> Bool {
        max(srgb.r, srgb.g, srgb.b) - min(srgb.r, srgb.g, srgb.b) > 0.00001
    }

    private static func encoded(_ linear: Double) -> Double {
        let magnitude: Double = IEC.`61966`.`2`.`1`.SRGB.TransferFunction.encoded(linear.magnitude)
        return linear < 0 ? -magnitude : magnitude
    }

    private static func linear(_ encoded: Double) -> Double {
        let magnitude: Double = IEC.`61966`.`2`.`1`.SRGB.TransferFunction.linear(encoded.magnitude)
        return encoded < 0 ? -magnitude : magnitude
    }
}

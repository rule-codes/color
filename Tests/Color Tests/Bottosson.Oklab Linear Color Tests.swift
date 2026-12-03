import Testing

@testable import Color

enum `Bottosson.Oklab Linear Color Tests` {}

extension `Bottosson.Oklab Linear Color Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `Bottosson.Oklab Linear Color Tests`.Test.Unit {

    static let samples: [(Double, Double, Double)] = [
        (0, 0, 0), (1, 1, 1), (1, 0, 0), (0, 1, 0), (0, 0, 1),
        (0.2, 0.5, 0.8), (0.9, 0.1, 0.4), (0.018, 0.018, 0.018),
    ]

    /// A colour's linear sRGB components as `Color` works them out, unclamped.
    static func linear(_ color: Color) -> (Double, Double, Double) {
        let m = Color._XYZ.xyzToSRGB
        let xyz = color._xyz
        return (
            m.0.0 * xyz.x + m.0.1 * xyz.y + m.0.2 * xyz.z,
            m.1.0 * xyz.x + m.1.1 * xyz.y + m.1.2 * xyz.z,
            m.2.0 * xyz.x + m.2.1 * xyz.y + m.2.2 * xyz.z
        )
    }

    @Test
    func `Oklab of a colour is the coordinates of its linear sRGB, bit for bit`() {
        for (r, g, b) in Self.samples {
            let color = IEC.`61966`.`2`.`1`.LinearSRGB(r: r, g: g, b: b).canonical()
            let (lr, lg, lb) = Self.linear(color)
            let place = Bottosson.Oklab.coordinates(red: lr, green: lg, blue: lb)
            #expect(Bottosson.Oklab(color) == Bottosson.Oklab(l: place.l, a: place.a, b: place.b))
        }
    }

    @Test
    func `encoded sRGB reaches the same Oklab as its linear components`() {
        let encoded = IEC.`61966`.`2`.`1`.SRGB(r: 0.25, g: 0.5, b: 0.75)
        let (lr, lg, lb) = Self.linear(encoded.canonical())
        let place = Bottosson.Oklab.coordinates(red: lr, green: lg, blue: lb)
        #expect(encoded.converted(to: Bottosson.Oklab.self) == Bottosson.Oklab(l: place.l, a: place.a, b: place.b))
    }

    @Test
    func `the canonical colour of a place is its linear sRGB taken to XYZ`() {
        let oklab = Bottosson.Oklab(l: 0.6, a: 0.1, b: -0.1)
        let linear = Bottosson.Oklab.linear(l: oklab.l, a: oklab.a, b: oklab.b)
        let expected = IEC.`61966`.`2`.`1`.LinearSRGB(r: linear.red, g: linear.green, b: linear.blue).canonical()
        #expect(oklab.canonical() == expected)
    }
}

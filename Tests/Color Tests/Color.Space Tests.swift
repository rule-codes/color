import Color
import Testing

@Suite
struct `Color.Space Tests` {
    typealias SRGB = IEC.`61966`.`2`.`1`.SRGB
    typealias LCH = Bottosson.Oklab.LCH

    static let spaces: [Color.Space] = [
        .sRGB, .linear, .lab, .oklab,
        .lch(), .lch(.longer), .lch(.increasing), .lch(.decreasing),
        .oklch(), .oklch(.longer), .oklch(.increasing), .oklch(.decreasing),
        .hsl(), .hsl(.longer), .hwb(), .hwb(.longer),
    ]

    static let symmetric: [Color.Space] = [
        .sRGB, .linear, .lab, .oklab, .lch(), .lch(.longer), .oklch(), .oklch(.longer), .hsl(), .hsl(.longer), .hwb(), .hwb(.longer),
    ]

    static let pairs: [(Color, Color)] = [
        (color(1, 0, 0), color(0, 0, 1)),
        (color(0.2, 0.7, 0.4, alpha: 0.3), color(0.9, 0.5, 0.1, alpha: 0.8)),
        (color(0.5, 0.5, 0.5), color(0.1, 0.3, 0.9)),
        (color(0.8, 0.2, 0.6), .clear),
    ]

    static func color(_ red: Double, _ green: Double, _ blue: Double, alpha: Double = 1) -> Color {
        SRGB(r: red, g: green, b: blue).canonical().with(alpha: alpha)
    }

    static func isClose(_ a: Color, _ b: Color, within tolerance: Double = 0.0001) -> Bool {
        let (first, second) = (a.split(into: SRGB.self), b.split(into: SRGB.self))
        return abs(first.value.r - second.value.r) < tolerance
            && abs(first.value.g - second.value.g) < tolerance
            && abs(first.value.b - second.value.b) < tolerance
            && abs(first.alpha - second.alpha) < tolerance
    }

    @Test(arguments: spaces)
    func `Shares of zero and one, and shares beyond them, give the ends`(space: Color.Space) {
        for (first, second) in Self.pairs {
            #expect(first.interpolated(to: second, at: 0, in: space) == first)
            #expect(first.interpolated(to: second, at: 1, in: space) == second)
            #expect(first.interpolated(to: second, at: -2, in: space) == first)
            #expect(first.interpolated(to: second, at: 7, in: space) == second)
            #expect(first.interpolated(to: second, at: .nan, in: space) == first)
        }
    }

    @Test(arguments: spaces)
    func `A share next to an end gives a colour next to that end`(space: Color.Space) {
        for (first, second) in Self.pairs where first.alpha > 0 && second.alpha > 0 {
            #expect(Self.isClose(first.interpolated(to: second, at: 0.0000001, in: space), first, within: 0.001))
            #expect(Self.isClose(first.interpolated(to: second, at: 0.9999999, in: space), second, within: 0.001))
        }
    }

    @Test(arguments: symmetric)
    func `A mix is the same from both sides`(space: Color.Space) {
        for (first, second) in Self.pairs {
            for share in [0.1, 0.25, 0.5, 0.8] {
                let forth = first.interpolated(to: second, at: share, in: space)
                let back = second.interpolated(to: first, at: 1 - share, in: space)
                #expect(Self.isClose(forth, back))
            }
        }
    }

    @Test
    func `An increasing hue one way is a decreasing hue the other way`() {
        let (first, second) = (Self.color(1, 0, 0), Self.color(0, 0, 1))
        let forth = first.interpolated(to: second, at: 0.3, in: .oklch(.increasing))
        let back = second.interpolated(to: first, at: 0.7, in: .oklch(.decreasing))
        #expect(Self.isClose(forth, back))
    }

    @Test
    func `Transparency weighs the components in sRGB`() {
        let first = Self.color(0.24, 0.12, 0.98, alpha: 0.4)
        let second = Self.color(0.62, 0.26, 0.64, alpha: 0.6)
        let mix = first.interpolated(to: second, at: 0.5, in: .sRGB)
        #expect(Self.isClose(mix, Self.color(0.468, 0.204, 0.776, alpha: 0.5)))
    }

    @Test(arguments: spaces)
    func `A transparent colour gives its transparency and no colour`(space: Color.Space) {
        let orange = Self.color(0.9, 0.5, 0.1)
        let mix = orange.interpolated(to: .clear, at: 0.75, in: space)
        #expect(Self.isClose(mix, orange.with(alpha: 0.25)))
    }

    @Test
    func `Two transparent colours give the clear colour`() {
        let red = Self.color(1, 0, 0, alpha: 0)
        #expect(red.interpolated(to: .clear, at: 0.5, in: .oklch()) == .clear)
    }

    @Test(arguments: [0.0, 0.01, 0.2, 0.5, 0.8, 0.99, 1.0])
    func `A grey takes the hue of the other colour`(level: Double) {
        let (blue, grey) = (Self.color(0, 0, 1), Self.color(level, level, level))
        for (space, hue) in [
            (Color.Space.oklch(), { LCH($0).h }),
            (.oklch(.longer), { LCH($0).h }),
            (.lch(), { ISO.`11664`.`4`.LCH($0).h }),
            (.hsl(.increasing), { SRGB($0).hslValues.h }),
            (.hwb(), { SRGB($0).hslValues.h }),
        ] as [(Color.Space, (Color) -> Double)] {
            let end = space == .hsl(.increasing) || space == .hwb() ? blue : blue.darker(by: 0.3)
            #expect(abs(hue(grey.interpolated(to: end, at: 0.5, in: space)) - hue(end)) < 0.2)
        }
    }

    @Test(arguments: spaces)
    func `Two greys give a grey`(space: Color.Space) {
        let mix = SRGB(Color.black.interpolated(to: .white, at: 0.5, in: space))
        #expect(abs(mix.r - mix.g) < 0.0001)
        #expect(abs(mix.g - mix.b) < 0.0001)
        #expect(mix.r > 0.3 && mix.r < 0.8)
    }

    @Test(arguments: [
        (Color.Space.Arc.shorter, 40.0, 60.0, 50.0), (.shorter, 330, 30, 0), (.shorter, 30, 330, 0),
        (.longer, 40, 60, 230), (.longer, 60, 40, 230), (.longer, 330, 30, 180),
        (.increasing, 60, 40, 230), (.increasing, 40, 60, 50),
        (.decreasing, 40, 60, 230), (.decreasing, 60, 40, 50),
    ])
    func `Each arc goes its own way round`(arc: Color.Space.Arc, start: Double, end: Double, middle: Double) {
        let (first, second) = (SRGB(h: start, s: 1, l: 0.5).canonical(), SRGB(h: end, s: 1, l: 0.5).canonical())
        let mix = first.interpolated(to: second, at: 0.5, in: .hsl(arc))
        #expect(Self.isClose(mix, SRGB(h: middle, s: 1, l: 0.5).canonical()))
    }

    @Test
    func `A colour outside sRGB is mixed unclipped in sRGB`() {
        let vivid = LCH(l: 0.7, c: 0.3, h: 150).canonical()
        let mix = vivid.interpolated(to: .white, at: 0.0000001, in: .sRGB)
        #expect(abs(LCH(mix).c - 0.3) < 0.0001)
    }
}

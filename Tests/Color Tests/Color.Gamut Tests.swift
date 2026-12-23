import Color
import Testing

@Suite
struct `Color.Gamut Tests` {
    typealias SRGB = IEC.`61966`.`2`.`1`.SRGB
    typealias LCH = Bottosson.Oklab.LCH

    static let colours: [Color] = [SRGB.red, .green, .blue, .cyan, .magenta, .yellow, SRGB(r: 0.3, g: 0.5, b: 0.4)].map { $0.canonical() }

    static func isInside(_ color: Color) -> Bool {
        let (place, clipped) = (LCH(color), LCH(SRGB(color).canonical()))
        return abs(place.l - clipped.l) < 0.0001 && abs(place.c - clipped.c) < 0.0001
    }

    @Test(arguments: colours, [0.1, 0.5, 0.9])
    func `Lighter and darker move the lightness by the share, keep the hue and stay in the gamut`(color: Color, share: Double) {
        let start = LCH(color)
        for (moved, lightness) in [
            (color.lighter(by: share), start.l + (1 - start.l) * share),
            (color.darker(by: share), start.l * (1 - share)),
        ] {
            let place = LCH(moved)
            #expect(Self.isInside(moved))
            #expect(abs(place.l - lightness) < 0.0001)
            #expect(place.c <= start.c + 0.0001)
            #expect(place.c < 0.001 || abs(place.h - start.h) < 0.1)
        }
    }

    @Test
    func `The whole share gives white and black`() {
        for color in Self.colours {
            #expect(SRGB(color.lighter(by: 1)).hex == "#FFFFFF")
            #expect(SRGB(color.darker(by: 1)).hex == "#000000")
        }
    }

    @Test
    func `A share of zero gives the colour, and transparency is kept`() {
        let color = SRGB(r: 0.3, g: 0.5, b: 0.4).canonical().with(alpha: 0.4)
        #expect(color.lighter(by: 0) == color)
        #expect(color.darker(by: .nan) == color)
        #expect(color.lighter(by: 0.3).alpha == 0.4)
        #expect(color.darker(by: 0.3).alpha == 0.4)
    }

    @Test
    func `Mapping into a gamut gives up chroma only`() {
        let vivid = LCH(l: 0.7, c: 0.4, h: 150)
        let mapped = vivid.canonical().with(alpha: 0.5).mapped(into: .sRGB)
        let place = LCH(mapped)
        #expect(Self.isInside(mapped))
        #expect(mapped.alpha == 0.5)
        #expect(abs(place.l - 0.7) < 0.0001)
        #expect(abs(place.h - 150) < 0.1)
        #expect(place.c > 0.15 && place.c < 0.4)
    }

    @Test
    func `Mapping leaves a colour inside the gamut as it is`() {
        for color in Self.colours + [.black, .white, .clear] {
            #expect(color.mapped(into: .sRGB) == color)
        }
    }
}

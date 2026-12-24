import Testing

@testable import Color

enum `Color Tests` {}

extension `Color Tests` {
    @Suite
    struct Test {

        @Test
        func `Black constant`() {
            let black = Color.black
            #expect(black.alpha == 1.0)

            let rgb = black._debugRGBA
            #expect(rgb.r == 0, "Red should be 0")
            #expect(rgb.g == 0, "Green should be 0")
            #expect(rgb.b == 0, "Blue should be 0")
        }

        @Test
        func `White constant`() {
            let white = Color.white
            #expect(white.alpha == 1.0)

            let rgb = white._debugRGBA
            #expect(abs(rgb.r - 1.0) < 0.001, "Red should be ~1.0")
            #expect(abs(rgb.g - 1.0) < 0.001, "Green should be ~1.0")
            #expect(abs(rgb.b - 1.0) < 0.001, "Blue should be ~1.0")
        }

        @Test
        func `Clear constant`() {
            let clear = Color.clear
            #expect(clear.alpha == 0.0)
        }

        @Test
        func `with(alpha:) creates new instance`() {
            let original = Color.black
            let modified = original.with(alpha: 0.5)

            #expect(original.alpha == 1.0, "Original unchanged")
            #expect(modified.alpha == 0.5, "Modified has new alpha")
        }

        @Test
        func `with(alpha:) clamps values`() {
            let color = Color.black
            #expect(color.with(alpha: -0.5).alpha == 0.0)
            #expect(color.with(alpha: 1.5).alpha == 1.0)
        }

        @Test
        func `Color equality`() {
            let a = Color.black
            let b = Color.black
            let c = Color.white

            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Color conforms to Color.Protocol`() {
            let original = Color.white
            let roundTrip = original.canonical()

            #expect(original == roundTrip)
        }

        @Test
        func `A color from LAB is stored under the D65 white point`() {
            let color = ISO.`11664`.`4`.LAB(l: 50, a: 20, b: -30).canonical()
            #expect(color._xyz.illuminant == .d65)
        }

        @Test
        func `The same color under D50 and D65 compares equal`() {
            let d50 = Color._XYZ(x: 0.3, y: 0.4, z: 0.2, illuminant: .d50)
            let fromD50 = Color(_xyz: d50)
            let fromD65 = Color(_xyz: d50.adapted(to: .d65))
            #expect(fromD50 == fromD65)
            #expect(fromD50.hashValue == fromD65.hashValue)
        }

        @Test
        func `Converting to another space drops alpha, and with(alpha:) gives it back`() {
            let color = Color.white.with(alpha: 0.5)
            let lab = color.converted(to: ISO.`11664`.`4`.LAB.self)
            #expect(lab.canonical().alpha == 1.0)
            #expect(lab.canonical().with(alpha: color.alpha).alpha == 0.5)
        }

        @Test
        func `split keeps the alpha beside the converted value`() {
            let color = Color.white.with(alpha: 0.5)
            let split = color.split(into: ISO.`11664`.`4`.LAB.self)
            #expect(split.alpha == 0.5)
            #expect(split.value.canonical().with(alpha: split.alpha) == color.converted(to: ISO.`11664`.`4`.LAB.self).canonical().with(alpha: 0.5))
        }

        @Test
        func `Converting a color to Color keeps alpha`() {
            let color = Color.black.with(alpha: 0.25)
            #expect(color.converted(to: Color.self) == color)
        }
    }
}

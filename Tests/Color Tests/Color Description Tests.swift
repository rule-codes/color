import Color
import Testing

@Suite
struct `Color Description Tests` {
    @Test
    func `an error says which component is wrong and with what value`() {
        #expect("\(Color.Error.invalidComponent(component: "red", value: 1.5))" == "Invalid red component value: 1.5")
        #expect("\(Color.Error.outOfGamut)" == "Color is outside the target color space's representable gamut")
        #expect("\(Color.Error.unsupportedColorSpace)" == "Color space is not supported for this conversion")
    }

    @Test
    func `a colour shows its red, green, blue and alpha when debugged`() {
        #expect(String(reflecting: Color.clear) == "Color(r: 0.0, g: 0.0, b: 0.0, a: 0.0)")
        #expect(String(reflecting: Color.black.with(alpha: 0.5)) == "Color(r: 0.0, g: 0.0, b: 0.0, a: 0.5)")
    }

    @Test
    func `linear light survives the way through a colour`() {
        let light = IEC.`61966`.`2`.`1`.LinearSRGB(r: 0.25, g: 0.5, b: 0.75)
        let back = IEC.`61966`.`2`.`1`.LinearSRGB(light.canonical())
        #expect(abs(back.r.value - 0.25) < 1e-6)
        #expect(abs(back.g.value - 0.5) < 1e-6)
        #expect(abs(back.b.value - 0.75) < 1e-6)
    }
}

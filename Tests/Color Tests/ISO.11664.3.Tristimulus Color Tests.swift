import ISO_11664_3
import ISO_11664_4
import Testing

@testable import Color

enum `ISO.11664.3.Tristimulus Color Tests` {}

extension `ISO.11664.3.Tristimulus Color Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.11664.3.Tristimulus Color Tests`.Test.Unit {

    @Test
    func `tristimulus values are the colour's own XYZ relative to D65`() {
        let values = ISO.`11664`.`3`.Tristimulus(x: 0.3, y: 0.4, z: 0.5)
        #expect(ISO.`11664`.`3`.Tristimulus(values.canonical()) == values)
        #expect(ISO.`11664`.`3`.Tristimulus(Color.white) == ISO.`11664`.`3`.Tristimulus(x: 0.95047, y: 1, z: 1.08883))
    }

    @Test
    func `a D50 colour is adapted to D65 first, and back to the digits of the Bradford matrices`() {
        let lab = ISO.`11664`.`4`.LAB(l: 50, a: 20, b: -30)
        let values = ISO.`11664`.`3`.Tristimulus(lab.canonical())
        let back = ISO.`11664`.`4`.LAB(values.canonical())
        #expect(abs(back.l - lab.l) < 1e-3 && abs(back.a - lab.a) < 1e-3 && abs(back.b - lab.b) < 1e-3)
        #expect(values == ISO.`11664`.`3`.Tristimulus(x: lab.canonical()._xyz.x, y: lab.canonical()._xyz.y, z: lab.canonical()._xyz.z))
    }

    @Test
    func `sRGB through tristimulus values is unchanged`() {
        let srgb = IEC.`61966`.`2`.`1`.SRGB(r: 0.2, g: 0.6, b: 0.9)
        let values = srgb.converted(to: ISO.`11664`.`3`.Tristimulus.self)
        #expect(values.converted(to: IEC.`61966`.`2`.`1`.SRGB.self) == srgb.converted(to: IEC.`61966`.`2`.`1`.SRGB.self))
    }
}

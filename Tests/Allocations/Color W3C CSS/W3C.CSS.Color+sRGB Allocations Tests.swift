#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Color
    import Color_W3C_CSS
    import Testing
    import W3C_CSS
    import W3C_CSS_Values

    extension Allocations {
        static let srgbOrange = IEC.`61966`.`2`.`1`.SRGB(r: 1.0, g: 0.5, b: 0.0)
        static let cssOrange = W3C.CSS.Color.rgb(255, 128, 0)
        static let hexOrange = W3C.CSS.HexColor("#ff8000")
        static let hue = IEC.`61966`.`2`.`1`.Hue(normalizing: 30)

        @Test
        func `W3C.CSS.Color.init(_:) makes one allocation, the indirect enum`() {
            Self.record("W3C.CSS.Color.init(_:)", expected: 1) {
                Benchmark.consume(W3C.CSS.Color(Self.srgbOrange))
            }
        }

        @Test
        func `W3C.CSS.Color.hsl(hue:saturation:lightness:) makes one allocation, the indirect enum`() {
            Self.record("W3C.CSS.Color.hsl(hue:saturation:lightness:)", expected: 1) {
                Benchmark.consume(
                    W3C.CSS.Color.hsl(
                        hue: Self.hue,
                        saturation: IEC.`61966`.`2`.`1`.Saturation(clamping: 1),
                        lightness: IEC.`61966`.`2`.`1`.Lightness(clamping: 0.5)
                    )
                )
            }
        }

        @Test
        func `W3C.CSS.Color.hwb(hue:whiteness:blackness:) makes one allocation, the indirect enum`() {
            Self.record("W3C.CSS.Color.hwb(hue:whiteness:blackness:)", expected: 1) {
                Benchmark.consume(
                    W3C.CSS.Color.hwb(
                        hue: Self.hue,
                        whiteness: IEC.`61966`.`2`.`1`.Whiteness(clamping: 0),
                        blackness: IEC.`61966`.`2`.`1`.Blackness(clamping: 0)
                    )
                )
            }
        }

        @Test
        func `SRGB.init(_:) from a CSS colour makes no allocation`() {
            Self.record("IEC.`61966`.`2`.`1`.SRGB.init(_:)", expected: 0) {
                Benchmark.consume(IEC.`61966`.`2`.`1`.SRGB(Self.cssOrange))
            }
        }

        @Test
        func `SRGB.init(_:) from a hex colour makes no allocation`() {
            Self.record("IEC.`61966`.`2`.`1`.SRGB.init(_:)", expected: 0) {
                Benchmark.consume(IEC.`61966`.`2`.`1`.SRGB(Self.hexOrange))
            }
        }

        @Test
        func `SRGB.init(_:) from a named colour makes no allocation`() {
            Self.record("IEC.`61966`.`2`.`1`.SRGB.init(_:)", expected: 0) {
                Benchmark.consume(IEC.`61966`.`2`.`1`.SRGB(W3C.CSS.NamedColor.orange))
            }
        }
    }
#endif

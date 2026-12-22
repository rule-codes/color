#if W3cCss
    import Testing

    import Color
    import Color_W3C_CSS
    import W3C_CSS
    import W3C_CSS_Values

    enum `CSS Color Boundary Tests` {}

    extension `CSS Color Boundary Tests` {
        @Suite
        struct `CSS color conversion boundaries` {
            private typealias SRGB = W3C.CSS.Color.sRGB

            private func channels(_ hex: String) -> [Int] {
                guard let color = SRGB(W3C.CSS.HexColor(hex)) else { return [] }
                return [color.r255, color.g255, color.b255]
            }

            @Test
            func `three six and eight digit hex agree`() {
                #expect(channels("#f80") == [255, 136, 0])
                #expect(channels("#ff8800") == [255, 136, 0])
                #expect(channels("#ff8800cc") == [255, 136, 0])
                #expect(channels("#f80c") == [255, 136, 0])
            }

            @Test
            func `hex without a hash sign is accepted`() {
                #expect(channels("00ff7f") == [0, 255, 127])
            }

            @Test
            func `a CSS color with hex that is not valid has no sRGB value`() {
                #expect(SRGB(W3C.CSS.Color.hex(W3C.CSS.HexColor("#zzz"))) == nil)
                #expect(SRGB(W3C.CSS.Color.hex(W3C.CSS.HexColor("#12345"))) == nil)
                #expect(SRGB(W3C.CSS.Color.hex(W3C.CSS.HexColor(""))) == nil)
                #expect(SRGB(W3C.CSS.Color.hex(W3C.CSS.HexColor("#1234567890"))) == nil)
                #expect(SRGB(W3C.CSS.Color.hex(W3C.CSS.HexColor("#f80c"))) != nil)
            }

            @Test
            func `hex that is not valid read directly has no sRGB value`() {
                #expect(SRGB(W3C.CSS.HexColor("#zzz")) == nil)
                #expect(SRGB(W3C.CSS.HexColor("#12345")) == nil)
                #expect(SRGB(W3C.CSS.HexColor("")) == nil)
                #expect(SRGB(W3C.CSS.HexColor("#1234567890")) == nil)
            }

            @Test
            func `the hex extremes map to black and white`() {
                #expect(channels("#000") == [0, 0, 0])
                #expect(channels("#FFFFFF") == [255, 255, 255])
            }

            @Test
            func `an sRGB color written back as rgb keeps its channels`() {
                #expect(W3C.CSS.Color(SRGB(r255: 255, g255: 128, b255: 0)) == .rgb(255, 128, 0))
                #expect(W3C.CSS.Color(SRGB(r255: 0, g255: 0, b255: 0)) == .rgb(0, 0, 0))
            }

            @Test
            func `a named color has the value CSS gives it`() {
                let purple = SRGB(W3C.CSS.Color.named(.rebeccapurple))
                #expect(purple == SRGB(r255: 102, g255: 51, b255: 153))
            }

            @Test
            func `typed parts make the hsl and hwb of the same degrees and percentages`() throws {
                let hsl = W3C.CSS.Color.hsl(
                    hue: try IEC.`61966`.`2`.`1`.Hue(120),
                    saturation: try IEC.`61966`.`2`.`1`.Saturation(1),
                    lightness: try IEC.`61966`.`2`.`1`.Lightness(0.25)
                )
                #expect(hsl == .hsl(.number(120), 100, 25))
                #expect(try #require(SRGB(hsl)).g255 == 128)
                let hwb = W3C.CSS.Color.hwb(
                    hue: try IEC.`61966`.`2`.`1`.Hue(240),
                    whiteness: try IEC.`61966`.`2`.`1`.Whiteness(0.5),
                    blackness: try IEC.`61966`.`2`.`1`.Blackness(0.25)
                )
                #expect(hwb == .hwb(.number(240), 50, 25))
                #expect(try #require(SRGB(hwb)).b255 == 191)
            }

            @Test
            func `rgba drops only the alpha channel`() {
                let opaque = SRGB(W3C.CSS.Color.rgb(10, 20, 30))
                let translucent = SRGB(W3C.CSS.Color.rgba(10, 20, 30, 0.5))
                #expect(opaque?.r255 == translucent?.r255)
                #expect(opaque?.b255 == translucent?.b255)
            }

            @Test
            func `colors without a fixed value have no sRGB form`() {
                #expect(SRGB(W3C.CSS.Color.currentColor) == nil)
                #expect(SRGB(W3C.CSS.Color.transparent) == nil)
            }
        }
    }
#endif

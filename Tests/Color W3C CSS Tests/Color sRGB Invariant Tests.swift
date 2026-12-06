#if W3cCss
    import Testing

    import Color
    import Color_W3C_CSS
    import W3C_CSS
    import W3C_CSS_Values

    enum `Color sRGB Invariant Tests` {}

    extension `Color sRGB Invariant Tests` {
        @Suite
        struct `Color from a mutated sRGB value` {
            @Test
            func `a NaN assigned to an sRGB component converts to a CSS color instead of trapping`() {
                var srgb = IEC.`61966`.`2`.`1`.SRGB(r: 0.5, g: 0.5, b: 0.5)
                srgb.r = .nan
                srgb.g = 2
                #expect(W3C.CSS.Color(srgb) == .rgb(0, 255, 128))
            }
        }
    }

    extension `Color sRGB Invariant Tests` {
        @Suite
        struct `sRGB from a CSS color` {
            @Test
            func `light-dark has no one sRGB value, because the scheme picks it`() {
                #expect(IEC.`61966`.`2`.`1`.SRGB(W3C.CSS.Color.lightDark(.rgb(0, 0, 0), .rgb(255, 255, 255))) == nil)
            }
        }
    }
#endif

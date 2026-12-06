#if W3cCss
    import Testing

    import Color
    import Color_W3C_CSS
    import W3C_CSS
    import W3C_CSS_Values

    enum `Calculated Hue Tests` {}

    extension `Calculated Hue Tests` {
        @Suite struct `A calculated hue` {
            private typealias SRGB = W3C.CSS.Color.sRGB

            @Test func `a colour whose hue is a calculation has no sRGB value`() {
                let hue = W3C.CSS.Hue.number(.substitution(.init("hue")))
                #expect(SRGB(W3C.CSS.Color.hsl(hue, 50, 50)) == nil)
                #expect(SRGB(W3C.CSS.Color.hsl(.number(120), 100, 50)) != nil)
            }
        }
    }
#endif

#if W3cCss
    import Testing

    import Color
    import Color_W3C_CSS
    import W3C_CSS

    @Suite struct `Calculated Hue Tests` {
        private typealias SRGB = W3C_CSS_Values.Color.sRGB

        @Test func `a colour whose hue is a calculation has no sRGB value`() {
            let hue = Hue.number(.substitution(.init("hue")))
            #expect(SRGB(W3C_CSS_Values.Color.hsl(hue, 50, 50)) == nil)
            #expect(SRGB(W3C_CSS_Values.Color.hsl(.number(120), 100, 50)) != nil)
        }
    }
#endif

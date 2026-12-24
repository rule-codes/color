#if W3cCss
    import Testing

    import Color
    import Color_W3C_CSS
    import W3C_CSS
    import W3C_CSS_Values

    @Suite
    struct `Color Tests` {
        private typealias CSS = W3C.CSS.Color
        private typealias SRGB = W3C.CSS.Color.sRGB
        private typealias Method = W3C.CSS.ColorInterpolationMethod

        private func expect(
            _ css: CSS,
            _ red: Double,
            _ green: Double,
            _ blue: Double,
            alpha: Double = 1,
            location: SourceLocation = #_sourceLocation
        ) throws {
            let color = try #require(Color(css), sourceLocation: location).split(into: SRGB.self)
            #expect(abs(color.value.r - red) < 0.0001, sourceLocation: location)
            #expect(abs(color.value.g - green) < 0.0001, sourceLocation: location)
            #expect(abs(color.value.b - blue) < 0.0001, sourceLocation: location)
            #expect(abs(color.alpha - alpha) < 0.0001, sourceLocation: location)
        }

        @Test
        func `peru and palegoldenrod mix in lch as CSS Color 5 shows`() throws {
            let mix = try #require(Color(.mix(in: .polar(.lch), .named(.peru), 40, with: .named(.palegoldenrod))))
            let lch = ISO.`11664`.`4`.LCH(mix)
            #expect(abs(lch.l - 79.7256) < 0.05)
            #expect(abs(lch.c - 40.448) < 0.05)
            #expect(abs(lch.h - 84.771) < 0.05)
        }

        @Test
        func `percentages are scaled to a hundred, and what they lack is transparency`() throws {
            let (red, lime) = (CSS.rgba(255, 0, 0, 0.7), CSS.rgba(0, 255, 0, 0.2))
            let srgb = Method.rectangular(.srgb)
            try expect(.mix(in: srgb, red, 25, with: lime), 0.53846, 0.46154, 0, alpha: 0.325)
            try expect(.mix(in: srgb, red, with: lime, 75), 0.53846, 0.46154, 0, alpha: 0.325)
            try expect(.mix(in: srgb, red, 20, with: lime, 60), 0.53846, 0.46154, 0, alpha: 0.26)
            try expect(.mix(in: srgb, red, 30, with: lime, 90), 0.53846, 0.46154, 0, alpha: 0.325)
        }

        @Test
        func `without percentages each colour is half`() throws {
            try expect(.mix(in: .rectangular(.srgb), .named(.white), with: .named(.black)), 0.5, 0.5, 0.5)
            try expect(.mix(in: .rectangular(.srgb), .named(.white), 30, with: .named(.black)), 0.3, 0.3, 0.3)
        }

        @Test
        func `transparent takes away opacity and no colour`() throws {
            for method in [Method.rectangular(.srgb), .rectangular(.oklab), .polar(.oklch), .polar(.hsl)] {
                try expect(.mix(in: method, .rgb(255, 0, 51), 72, with: .transparent), 1, 0, 0.2, alpha: 0.72)
            }
        }

        @Test
        func `percentages that sum to zero or leave their range give no colour`() {
            let (red, blue) = (CSS.named(.red), CSS.named(.blue))
            #expect(Color(.mix(in: .rectangular(.srgb), red, 0, with: blue, 0)) == nil)
            #expect(Color(.mix(in: .rectangular(.srgb), red, -1, with: blue)) == nil)
            #expect(Color(.mix(in: .rectangular(.srgb), red, with: blue, 101)) == nil)
            #expect(Color(.mix(in: .rectangular(.srgb), red, .nan, with: blue)) == nil)
        }

        @Test
        func `srgb-linear and the xyz spaces mix light`() throws {
            for space in [Method.RectangularColorSpace.srgbLinear, .xyz, .xyzD50, .xyzD65] {
                try expect(.mix(in: .rectangular(space), .named(.red), with: .named(.lime)), 0.73536, 0.73536, 0)
            }
        }

        @Test
        func `the hue goes the way the method names`() throws {
            let (red, blue) = (CSS.named(.red), CSS.named(.blue))
            try expect(.mix(in: .polar(.hsl), red, with: blue), 1, 0, 1)
            try expect(.mix(in: .polar(.hsl, .shorter), red, with: blue), 1, 0, 1)
            try expect(.mix(in: .polar(.hsl, .longer), red, with: blue), 0, 1, 0)
            try expect(.mix(in: .polar(.hwb, .increasing), red, with: blue), 0, 1, 0)
            try expect(.mix(in: .polar(.hwb, .decreasing), red, with: blue), 1, 0, 1)
        }

        @Test
        func `every hue method names its arc in each polar space`() {
            #expect(Color.Space(.polar(.lch, .longer)) == .lch(.longer))
            #expect(Color.Space(.polar(.oklch, .increasing)) == .oklch(.increasing))
            #expect(Color.Space(.polar(.hsl, .decreasing)) == .hsl(.decreasing))
            #expect(Color.Space(.polar(.hwb, .shorter)) == .hwb(.shorter))
            #expect(Color.Space(.polar(.hwb)) == .hwb(.shorter))
            #expect(Color.Space(.rectangular(.lab)) == .lab)
        }

        @Test
        func `a space without a conversion, and a colour without a value, give no mix`() {
            let (red, blue) = (CSS.named(.red), CSS.named(.blue))
            for space in [Method.RectangularColorSpace.displayP3, .a98rgb, .prophotoRgb, .rec2020] {
                #expect(Color(.mix(in: .rectangular(space), red, with: blue)) == nil)
            }
            #expect(Color(.mix(in: .custom("srgb"), red, with: blue)) == nil)
            #expect(Color(.mix(in: .rectangular(.srgb), red, with: .currentColor)) == nil)
        }

        @Test
        func `a mix of a mix has a value, also as sRGB`() throws {
            let inner = CSS.mix(in: .rectangular(.srgb), .named(.white), with: .named(.black))
            let outer = CSS.mix(in: .rectangular(.srgb), inner, with: .named(.black))
            try expect(outer, 0.25, 0.25, 0.25)
            #expect(try #require(SRGB(outer)).r255 == 64)
        }

        @Test
        func `a colour keeps the alpha CSS gives it`() throws {
            try expect(.rgba(255, 0, 0, 0.4), 1, 0, 0, alpha: 0.4)
            try expect(.hsla(.number(120), 100, 50, 0.3), 0, 1, 0, alpha: 0.3)
            try expect(.hex("#ff000033"), 1, 0, 0, alpha: 0.2)
            try expect(.hex("#f003"), 1, 0, 0, alpha: 0.2)
            try expect(.hex("#f00"), 1, 0, 0)
            #expect(Color(W3C.CSS.Color.transparent) == .clear)
            #expect(Color(W3C.CSS.Color.named(.transparent)) == .clear)
            #expect(Color(W3C.CSS.Color.hex("#zzz")) == nil)
        }

        @Test(arguments: W3C.CSS.NamedColor.allCases.filter { $0 != .transparent && $0 != .currentColor })
        func `lighter raises the lightness of every named colour that is not white`(name: W3C.CSS.NamedColor) throws {
            let color = try #require(Color(.named(name)))
            let lightness = Bottosson.Oklab(color).l
            for share in [0.01, 0.1, 0.5] {
                let raised = Bottosson.Oklab(color.lighter(by: share)).l
                if name == .white {
                    #expect(abs(raised - lightness) < 0.00001)
                } else {
                    #expect(raised > lightness)
                }
            }
        }
    }
#endif

import Testing

@testable import Color

#if Ecma48
    import Color_ECMA_48
#endif

enum `Nonfinite Component Tests` {}

extension `Nonfinite Component Tests` {
    @Suite
    struct `Nonfinite components` {
        @Test(arguments: [Double.nan, .infinity, -.infinity])
        func `a LAB color with a nonfinite axis converts to terminal colors without trapping`(_ value: Double) {
            let color = ISO.`11664`.`4`.LAB(l: 50, a: value, b: 0).canonical()

            #if Ecma48
                _ = color.sgr
                _ = color.sgr256
                _ = color.sgr(for: .palette4)
            #endif
            #expect(color._debugRGBA.r.isFinite)
        }

        @Test(arguments: [Double.nan, .infinity, -.infinity])
        func `an Oklab color with a nonfinite axis converts to terminal colors without trapping`(_ value: Double) {
            let color = Bottosson.Oklab(l: 0.5, a: 0, b: value).canonical()

            #if Ecma48
                _ = color.sgr
                _ = color.sgr256
                _ = color.sgr(for: .palette4)
            #endif
            #expect(color._debugRGBA.b.isFinite)
        }
    }
}

#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Color
    import Color_ECMA_48
    import ECMA_48
    import Testing

    extension Allocations {
        static let colorOrange = IEC.`61966`.`2`.`1`.SRGB(r: 1.0, g: 0.5, b: 0.0).canonical()

        @Test
        func `Color.sgr makes no allocation`() {
            Self.record("Color.sgr", expected: 0) {
                Benchmark.consume(Self.colorOrange.sgr)
            }
        }

        @Test
        func `Color.sgr(for:) makes no allocation`() {
            Self.record("Color.sgr(for:)", expected: 0) {
                Benchmark.consume(Self.colorOrange.sgr(for: .palette8))
            }
        }

        @Test
        func `Color.sgr256 makes no allocation`() {
            Self.record("Color.sgr256", expected: 0) {
                Benchmark.consume(Self.colorOrange.sgr256)
            }
        }

        @Test
        func `Color.sgrPalette makes no allocation`() {
            Self.record("Color.sgrPalette", expected: 0) {
                Benchmark.consume(Self.colorOrange.sgrPalette)
            }
        }

        @Test
        func `Color.init(_:) from an SGR colour makes no allocation`() {
            Self.record("Color.init(_:)", expected: 0) {
                Benchmark.consume(Color(ECMA.`48`.SGR.Color.extended(208)))
            }
        }
    }
#endif

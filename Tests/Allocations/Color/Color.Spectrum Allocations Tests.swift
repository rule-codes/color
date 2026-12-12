#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Color
    import Testing

    extension Allocations {
        @Test
        func `Color.Spectrum.init(sampling:count:observer:) makes two allocations`() {
            Self.record("Color.Spectrum.init(sampling:count:observer:)", expected: 2) {
                Benchmark.consume(Color.Spectrum(sampling: 400...700, count: 5, observer: .analytic))
            }
        }

        @Test
        func `Color.Spectrum.response(at:observer:) makes no allocation`() {
            Self.record("Color.Spectrum.response(at:observer:)", expected: 0) {
                Benchmark.consume(Color.Spectrum.response(at: 550, observer: .analytic).green)
            }
        }
    }
#endif

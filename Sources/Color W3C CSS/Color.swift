#if W3cCss
    public import Color
    public import W3C
    public import W3C_CSS
    public import W3C_CSS_Values

    extension Color {

        public init?(_ color: W3C.CSS.Color) {
            switch color {
            case .lab(let l, let a, let b):
                self = ISO.`11664`.`4`.LAB(l: l, a: a, b: b).canonical()

            case .lch(let l, let c, let h):
                self = ISO.`11664`.`4`.LCH(l: l, c: c, h: h).canonical()

            case .oklab(let l, let a, let b):
                self = Bottosson.Oklab(l: l, a: a, b: b).canonical()

            case .oklch(let l, let c, let h):
                self = Bottosson.Oklab.LCH(l: l, c: c, h: h).canonical()

            case .transparent, .named(.transparent):
                self = .clear

            case .mix(let method, let first, let firstPercentage, let second, let secondPercentage):
                guard
                    let space = Space(method),
                    let share = Self.share(firstPercentage, secondPercentage),
                    let start = Color(first),
                    let end = Color(second)
                else { return nil }
                let mix = start.interpolated(to: end, at: share.second, in: space)
                self = mix.with(alpha: mix.alpha * share.alpha)

            case .rgba(_, _, _, let alpha), .hsla(_, _, _, let alpha):
                guard let srgb = IEC.`61966`.`2`.`1`.SRGB(color) else { return nil }
                self = srgb.canonical().with(alpha: alpha)

            case .hex(let hex):
                guard let channels = hex.channels else { return nil }
                self = IEC.`61966`.`2`.`1`.SRGB(r: channels.red, g: channels.green, b: channels.blue)
                    .canonical()
                    .with(alpha: channels.alpha)

            case .rgb, .hsl, .hwb, .named:
                guard let srgb = IEC.`61966`.`2`.`1`.SRGB(color) else { return nil }
                self = srgb.canonical()

            case .lightDark, .system, .currentColor, .substitution:
                return nil
            }
        }

        private static func share(_ first: Double?, _ second: Double?) -> (second: Double, alpha: Double)? {
            let start = first ?? second.map { 100 - $0 } ?? 50
            let end = second ?? 100 - start
            let sum = start + end
            guard (0...100).contains(start), (0...100).contains(end), sum > 0 else { return nil }
            return (second: end / sum, alpha: min(sum / 100, 1))
        }
    }
#endif

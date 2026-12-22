#if W3cCss
    public import Color
    public import W3C
    public import W3C_CSS
    import W3C_CSS_IEC_61966
    public import W3C_CSS_Values

    extension IEC.`61966`.`2`.`1`.SRGB {

        public init?(_ color: W3C.CSS.Color) {
            switch color {
            case .rgb(let r, let g, let b):
                self.init(
                    r: Double(r) / 255.0,
                    g: Double(g) / 255.0,
                    b: Double(b) / 255.0
                )

            case .rgba(let r, let g, let b, _):
                self.init(
                    r: Double(r) / 255.0,
                    g: Double(g) / 255.0,
                    b: Double(b) / 255.0
                )

            case .hsl(let h, let s, let l):
                guard let degrees = h.normalizedDegrees() else { return nil }
                self.init(h: degrees, s: s / 100.0, l: l / 100.0)

            case .hsla(let h, let s, let l, _):
                guard let degrees = h.normalizedDegrees() else { return nil }
                self.init(h: degrees, s: s / 100.0, l: l / 100.0)

            case .hwb(let h, let w, let b):
                guard let degrees = h.normalizedDegrees() else { return nil }
                self.init(
                    hue: IEC.`61966`.`2`.`1`.Hue(normalizing: degrees),
                    whiteness: IEC.`61966`.`2`.`1`.Whiteness(clamping: w / 100.0),
                    blackness: IEC.`61966`.`2`.`1`.Blackness(clamping: b / 100.0)
                )

            case .hex(let hex):
                self.init(hex)

            case .named(let named):
                guard let srgb = Self(named) else {
                    return nil
                }
                self = srgb

            case .lab(let l, let a, let b):

                let lab = ISO.`11664`.LAB(l: l, a: a, b: b)
                self = lab.converted(to: Self.self)

            case .lch(let l, let c, let h):

                let lch = ISO.`11664`.LCH(l: l, c: c, h: h)
                self = lch.converted(to: Self.self)

            case .oklab(let l, let a, let b):

                let oklab = Bottosson.Oklab(l: l, a: a, b: b)
                self = oklab.converted(to: Self.self)

            case .oklch(let l, let c, let h):

                let oklch = Bottosson.Oklab.LCH(l: l, c: c, h: h)
                self = oklch.converted(to: Self.self)

            case .mix, .lightDark, .system, .currentColor, .transparent, .substitution:

                return nil
            }
        }

        public init?(_ hex: W3C.CSS.HexColor) {
            var digits = Substring(hex.value).utf8
            if digits.first == UInt8(ascii: "#") {
                digits = digits.dropFirst()
            }
            let width: Int
            switch digits.count {
            case 3, 4: width = 1
            case 6, 8: width = 2
            default: return nil
            }
            var channels: (Double, Double, Double) = (0, 0, 0)
            var channel = 0
            var index = digits.startIndex
            while index != digits.endIndex {
                guard let high = Self.nibble(digits[index]) else { return nil }
                var value = high * 16 + high
                if width == 2 {
                    index = digits.index(after: index)
                    guard let low = Self.nibble(digits[index]) else { return nil }
                    value = high * 16 + low
                }
                switch channel {
                case 0: channels.0 = Double(value) / 255.0
                case 1: channels.1 = Double(value) / 255.0
                case 2: channels.2 = Double(value) / 255.0
                default: break
                }
                channel += 1
                index = digits.index(after: index)
            }
            self.init(r: channels.0, g: channels.1, b: channels.2)
        }

        private static func nibble(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): byte - UInt8(ascii: "A") + 10
            default: nil
            }
        }

        public init?(_ named: W3C.CSS.NamedColor) {
            guard let srgb = named.sRGB else { return nil }
            self = srgb
        }
    }
#endif

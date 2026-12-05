public import W3C
public import W3C_CSS_Shared
#if W3cCss
    import Byte
    public import Color
    import IETF_RFC_4648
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
                self.init(hue: degrees, whiteness: w / 100.0, blackness: b / 100.0)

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

        /// The sRGB value of the hex digits, with or without a leading `#`.
        ///
        /// Nil unless the digits decode to three or four bytes: 3, 4, 6 or 8 hex digits.
        public init?(_ hex: W3C.CSS.HexColor) {
            guard let bytes = Self.bytes(hex), (3...4).contains(bytes.count) else {
                return nil
            }
            self.init(bytes)
        }

        /// The bytes of the hex digits, with three and four digit hex expanded; nil if they don't decode.
        private static func bytes(_ hex: W3C.CSS.HexColor) -> [Byte]? {
            let value =
                hex.value.hasPrefix("#")
                ? String(hex.value.dropFirst())
                : hex.value

            let expanded: String
            switch value.count {
            case 3:
                let chars = Array(value)
                expanded = "\(chars[0])\(chars[0])\(chars[1])\(chars[1])\(chars[2])\(chars[2])"

            case 4:
                let chars = Array(value)
                expanded =
                    "\(chars[0])\(chars[0])\(chars[1])\(chars[1])\(chars[2])\(chars[2])\(chars[3])\(chars[3])"

            default:
                expanded = value
            }

            return [Byte](hexEncoded: expanded)
        }

        private init(_ bytes: [Byte]) {
            self.init(
                r: Double(bytes[0].underlying) / 255.0,
                g: Double(bytes[1].underlying) / 255.0,
                b: Double(bytes[2].underlying) / 255.0
            )
        }

        public init?(_ named: W3C.CSS.NamedColor) {
            guard let srgb = named.sRGB else { return nil }
            self = srgb
        }
    }

    extension W3C.CSS.Color {

        public init(_ srgb: IEC.`61966`.`2`.`1`.SRGB) {
            self = .rgb(
                Int((srgb.r * 255).rounded()),
                Int((srgb.g * 255).rounded()),
                Int((srgb.b * 255).rounded())
            )
        }

        public static func hsl(
            hue: IEC.`61966`.`2`.`1`.Hue,
            saturation: IEC.`61966`.`2`.`1`.Saturation,
            lightness: IEC.`61966`.`2`.`1`.Lightness
        ) -> Self {

            .hsl(
                .number(.init(hue.degrees)),
                saturation.value * 100,
                lightness.value * 100
            )
        }

        public static func hwb(
            hue: IEC.`61966`.`2`.`1`.Hue,
            whiteness: IEC.`61966`.`2`.`1`.Whiteness,
            blackness: IEC.`61966`.`2`.`1`.Blackness
        ) -> Self {

            .hwb(
                .number(.init(hue.degrees)),
                whiteness.value * 100,
                blackness.value * 100
            )
        }
    }

    extension W3C.CSS.Color {

        public typealias sRGB = IEC.`61966`.`2`.`1`.SRGB
    }
#endif

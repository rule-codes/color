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

            case .lab, .lch, .oklab, .oklch, .mix:
                guard let color = Color(color) else { return nil }
                self.init(color)

            case .lightDark, .system, .currentColor, .transparent, .substitution:

                return nil
            }
        }

        public init?(_ hex: W3C.CSS.HexColor) {
            guard let channels = hex.channels else { return nil }
            self.init(r: channels.red, g: channels.green, b: channels.blue)
        }

        public init?(_ named: W3C.CSS.NamedColor) {
            guard let srgb = named.sRGB else { return nil }
            self = srgb
        }
    }
#endif

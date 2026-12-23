#if W3cCss
    public import Color
    public import W3C
    public import W3C_CSS
    public import W3C_CSS_Values

    extension Color.Space {

        public init?(_ method: W3C.CSS.ColorInterpolationMethod) {
            switch method {
            case .rectangular(.srgb): self = .sRGB

            case .rectangular(.srgbLinear), .rectangular(.xyz), .rectangular(.xyzD50), .rectangular(.xyzD65): self = .linear

            case .rectangular(.lab): self = .lab

            case .rectangular(.oklab): self = .oklab

            case .polar(.lch): self = .lch()

            case .polar(.oklch): self = .oklch()

            case .polar(.hsl): self = .hsl()

            case .polar(.hwb): self = .hwb()

            default:
                for arc in Arc.allCases {
                    switch method {
                    case .polar(.lch, arc.css): self = .lch(arc)

                    case .polar(.oklch, arc.css): self = .oklch(arc)

                    case .polar(.hsl, arc.css): self = .hsl(arc)

                    case .polar(.hwb, arc.css): self = .hwb(arc)

                    default: continue
                    }
                    return
                }
                return nil
            }
        }
    }
#endif

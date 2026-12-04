#if W3cCss
    public import Color
    public import W3C
    public import W3C_CSS_Shared
    public import W3C_CSS_Values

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

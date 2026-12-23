#if W3cCss
    import Color
    import W3C
    import W3C_CSS
    import W3C_CSS_Values

    extension Color.Space.Arc {

        var css: W3C.CSS.ColorInterpolationMethod.HueInterpolationMethod {
            switch self {
            case .shorter: .shorter
            case .longer: .longer
            case .increasing: .increasing
            case .decreasing: .decreasing
            }
        }
    }
#endif

extension Color {
    // UNFROZEN: a list of gamuts; a later colour space adds to it
    public enum Gamut: Sendable, Hashable {

        case sRGB
    }
}

extension Color.Gamut {

    func contains(_ color: Color) -> Bool {
        switch self {
        case .sRGB:
            let linear = color._linear
            let brightest = max(linear.red, linear.green, linear.blue)
            let darkest = min(linear.red, linear.green, linear.blue)
            return brightest <= 1.000001 && darkest >= -0.000001 * brightest
        }
    }

    func clipped(_ color: Color) -> Color {
        switch self {
        case .sRGB:
            let linear = color._linear
            return Color(
                linearRed: linear.red.clamped(to: 0...1),
                green: linear.green.clamped(to: 0...1),
                blue: linear.blue.clamped(to: 0...1)
            )
        }
    }
}

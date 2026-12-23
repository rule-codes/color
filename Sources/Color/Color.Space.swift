extension Color {
    // UNFROZEN: a list of colour spaces; a later colour space adds to it
    public enum Space: Sendable, Hashable {

        case sRGB

        case linear

        case lab

        case oklab

        case lch(Arc = .shorter)

        case oklch(Arc = .shorter)

        case hsl(Arc = .shorter)

        case hwb(Arc = .shorter)
    }
}

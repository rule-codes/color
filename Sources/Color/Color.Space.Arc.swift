import Standard_Library_Extensions

extension Color.Space {
    @frozen public enum Arc: Sendable, Hashable, CaseIterable {

        case shorter

        case longer

        case increasing

        case decreasing
    }
}

extension Color.Space.Arc {

    func hue(from start: Double, to end: Double, at share: Double) -> Double {
        start.interpolated(to: start + turn(from: start, to: end), at: share)
    }

    private func turn(from start: Double, to end: Double) -> Double {
        let turn = end - start
        switch self {
        case .shorter:
            return turn > 180 ? turn - 360 : turn < -180 ? turn + 360 : turn

        case .longer:
            return turn > 0 && turn < 180 ? turn - 360 : turn > -180 && turn <= 0 ? turn + 360 : turn

        case .increasing:
            return turn < 0 ? turn + 360 : turn

        case .decreasing:
            return turn > 0 ? turn - 360 : turn
        }
    }
}

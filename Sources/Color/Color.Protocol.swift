public protocol _ColorProtocol: Sendable {

    func canonical() -> Color

    init(_ color: Color)
}

extension Color {

    public typealias `Protocol` = _ColorProtocol
}

extension _ColorProtocol {

    /// This value in `targetType`'s space.
    ///
    /// Only `Color` holds an alpha. Converting a `Color` to any other space drops its alpha, and a
    /// value from another space becomes an opaque `Color`. Use `Color.split(into:)` to keep the alpha
    /// beside the converted value.
    public func converted<Target: Color.`Protocol`>(to targetType: Target.Type) -> Target {
        Target(self.canonical())
    }
}

extension Color: _ColorProtocol {

    public func canonical() -> Color {
        self
    }

    public init(_ color: Color) {
        self = color
    }
}

extension Color {

    /// This color in `targetType`'s space, with the alpha that space cannot hold returned beside it.
    ///
    /// `value.canonical().with(alpha: alpha)` gives the color back.
    public func split<Target: Color.`Protocol`>(
        into targetType: Target.Type
    ) -> (value: Target, alpha: Double) {
        (Target(self), alpha)
    }
}

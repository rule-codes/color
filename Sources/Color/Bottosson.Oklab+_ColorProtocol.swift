public import Bottosson_Oklab

extension Bottosson.Oklab: _ColorProtocol {

    public func canonical() -> Color {
        let linear = Self.linear(l: l, a: a, b: b)
        return Color(linearRed: linear.red, green: linear.green, blue: linear.blue)
    }

    public init(_ color: Color) {
        let linear = color._linear
        let place = Self.coordinates(red: linear.red, green: linear.green, blue: linear.blue)
        self.init(l: place.l, a: place.a, b: place.b)
    }
}

public import Bottosson_Oklab

extension Bottosson.Oklab.LCH: _ColorProtocol {

    public func canonical() -> Color {
        Bottosson.Oklab(self).canonical()
    }

    public init(_ color: Color) {
        self.init(Bottosson.Oklab(color))
    }
}

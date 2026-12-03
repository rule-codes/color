public import ISO_11664

extension ISO.`11664`.LCH: _ColorProtocol {

    public func canonical() -> Color {
        ISO.`11664`.LAB(self).canonical()
    }

    public init(_ color: Color) {
        self.init(ISO.`11664`.LAB(color))
    }
}

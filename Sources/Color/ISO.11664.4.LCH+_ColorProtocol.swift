public import ISO_11664_4

extension ISO.`11664`.`4`.LCH: _ColorProtocol {

    public func canonical() -> Color {
        ISO.`11664`.`4`.LAB(self).canonical()
    }

    public init(_ color: Color) {
        self.init(ISO.`11664`.`4`.LAB(color))
    }
}

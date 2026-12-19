public import IEC
public import IEC_61966
public import IEC_61966_2_1

extension IEC.`61966`.`2`.`1`.SRGB: _ColorProtocol {

    public func canonical() -> Color {
        Color._fromSRGB(self)
    }

    public init(_ color: Color) {
        self = Color._toSRGB(color)
    }
}

public import Cardinal
public import ISO_11664

extension Color {
    @frozen public struct Spectrum: Sendable, Hashable {
        public let wavelengths: [Double]

        public let weights: [Weight]
    }
}

extension Color.Spectrum {
    public init(sampling range: ClosedRange<Double>, count: Cardinal, observer: ISO.`11664`.Observer) {
        guard let count = Int(exactly: count), count > 0 else {
            self.init(wavelengths: [], weights: [])
            return
        }
        let low = range.lowerBound
        let width = range.upperBound - low
        let wavelengths = (0..<count).map { low + width * (Double($0) + 0.5) / Double(count) }
        let raw = wavelengths.map { Self.response(at: $0, observer: observer) }
        let total = raw.reduce((0.0, 0.0, 0.0)) { ($0.0 + $1.red, $0.1 + $1.green, $0.2 + $1.blue) }
        let weights = raw.map {
            Weight(
                red: total.0 > 0 ? $0.red / total.0 : 0,
                green: total.1 > 0 ? $0.green / total.1 : 0,
                blue: total.2 > 0 ? $0.blue / total.2 : 0
            )
        }
        self.init(wavelengths: wavelengths, weights: weights)
    }

    public static func response(
        at nanometres: Double,
        observer: ISO.`11664`.Observer
    ) -> (red: Double, green: Double, blue: Double) {
        let xyz = observer.matching(at: nanometres)
        let m = IEC.`61966`.`2`.`1`.SRGB.Matrix.forward
        return (
            red: Swift.max(m[0][0] * xyz.x + m[0][1] * xyz.y + m[0][2] * xyz.z, 0),
            green: Swift.max(m[1][0] * xyz.x + m[1][1] * xyz.y + m[1][2] * xyz.z, 0),
            blue: Swift.max(m[2][0] * xyz.x + m[2][1] * xyz.y + m[2][2] * xyz.z, 0)
        )
    }
}

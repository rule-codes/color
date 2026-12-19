public import IEC
public import Cardinal
public import IEC_61966
public import IEC_61966_2_1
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
        var weights = wavelengths.map { wavelength in
            let response = Self.response(at: wavelength, observer: observer)
            return Weight(red: response.red, green: response.green, blue: response.blue)
        }
        var total = Weight(red: 0, green: 0, blue: 0)
        for weight in weights {
            total.red += weight.red
            total.green += weight.green
            total.blue += weight.blue
        }
        for index in weights.indices {
            weights[index].red = total.red > 0 ? weights[index].red / total.red : 0
            weights[index].green = total.green > 0 ? weights[index].green / total.green : 0
            weights[index].blue = total.blue > 0 ? weights[index].blue / total.blue : 0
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

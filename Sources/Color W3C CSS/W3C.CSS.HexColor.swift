#if W3cCss
    import W3C
    import W3C_CSS
    import W3C_CSS_Values

    extension W3C.CSS.HexColor {

        var channels: (red: Double, green: Double, blue: Double, alpha: Double)? {
            var digits = Substring(value).utf8
            if digits.first == UInt8(ascii: "#") {
                digits = digits.dropFirst()
            }
            let width: Int
            switch digits.count {
            case 3, 4: width = 1
            case 6, 8: width = 2
            default: return nil
            }
            var channels = (red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            var channel = 0
            var index = digits.startIndex
            while index != digits.endIndex {
                guard let high = Self.nibble(digits[index]) else { return nil }
                var value = high * 16 + high
                if width == 2 {
                    index = digits.index(after: index)
                    guard let low = Self.nibble(digits[index]) else { return nil }
                    value = high * 16 + low
                }
                switch channel {
                case 0: channels.red = Double(value) / 255.0
                case 1: channels.green = Double(value) / 255.0
                case 2: channels.blue = Double(value) / 255.0
                default: channels.alpha = Double(value) / 255.0
                }
                channel += 1
                index = digits.index(after: index)
            }
            return channels
        }

        private static func nibble(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): byte - UInt8(ascii: "A") + 10
            default: nil
            }
        }
    }
#endif

#if Ecma48
    public import Color
    public import ECMA_48
    import ISO_9899

    extension Color {

        public var sgr: ECMA.`48`.SGR.Color {
            let rgba = _debugRGBA
            return .rgb(
                r: UInt8(clamping: Int(rgba.r * 255)),
                g: UInt8(clamping: Int(rgba.g * 255)),
                b: UInt8(clamping: Int(rgba.b * 255))
            )
        }

        /// This colour as an SGR colour that a terminal with the given capability can show.
        public func sgr(for capability: SGR.Capability) -> ECMA.`48`.SGR.Color {
            switch capability {
            case .trueColor:
                return sgr

            case .palette8:
                return sgr256

            case .palette4:
                return _sgr16
            }
        }

        public var sgr256: ECMA.`48`.SGR.Color {
            let rgba = _debugRGBA
            let r = rgba.r
            let g = rgba.g
            let b = rgba.b

            let maxDiff = max(abs(r - g), abs(g - b), abs(r - b))
            if maxDiff < 0.05 {

                let gray = (r + g + b) / 3.0
                let index = UInt8(232 + min(23, Int(gray * 24)))
                return .extended(index)
            }

            let ri = min(5, Int(r * 6))
            let gi = min(5, Int(g * 6))
            let bi = min(5, Int(b * 6))
            let index = UInt8(16 + 36 * ri + 6 * gi + bi)
            return .extended(index)
        }

        @available(*, deprecated, message: "rewrite: sgr(for: .palette4)")
        public var sgrPalette: ECMA.`48`.SGR.Color {
            _sgr16
        }

        private var _sgr16: ECMA.`48`.SGR.Color {
            let rgba = _debugRGBA
            let r = rgba.r
            let g = rgba.g
            let b = rgba.b

            let luminance = 0.299 * r + 0.587 * g + 0.114 * b
            let bright = luminance > 0.5

            let palette = closestPaletteColor(r: r, g: g, b: b, bright: bright)
            return .palette(palette)
        }

        @available(*, deprecated, renamed: "Color.SGR.Capability")
        public typealias SGRCapability = SGR.Capability
    }

    extension Color {

        public init(_ sgr: ECMA.`48`.SGR.Color) {
            switch sgr {
            case .palette(let p):
                self = Self._fromPalette(p)

            case .extended(let index):
                self = Self._from256(index)

            case .rgb(let r, let g, let b):
                self = Self._fromRGB(r: r, g: g, b: b)
            }
        }
    }

    extension Color {

        private static func _fromRGB(r: UInt8, g: UInt8, b: UInt8) -> Color {
            let rd = Double(r) / 255.0
            let gd = Double(g) / 255.0
            let bd = Double(b) / 255.0

            func linearize(_ v: Double) -> Double {
                guard v <= 0.04045 else {
                    return ISO.`9899`.Math.pow((v + 0.055) / 1.055, 2.4)
                }
                return v / 12.92
            }

            let lr = linearize(rd)
            let lg = linearize(gd)
            let lb = linearize(bd)

            return IEC.`61966`.`2`.`1`.LinearSRGB(r: lr, g: lg, b: lb).canonical()
        }

        private static func _from256(_ index: UInt8) -> Color {
            if index < 16 {

                guard let palette = ECMA.`48`.SGR.Color.Palette(rawValue: Int(index)) else {
                    preconditionFailure("Indices below 16 always map to a palette color")
                }
                return _fromPalette(palette)
            } else if index < 232 {

                let i = Int(index) - 16
                let b = i % 6
                let g = (i / 6) % 6
                let r = i / 36

                func cube(_ v: Int) -> UInt8 {
                    if v == 0 { return 0 }
                    return UInt8(55 + v * 40)
                }

                return _fromRGB(r: cube(r), g: cube(g), b: cube(b))
            } else {

                let gray = UInt8(8 + (Int(index) - 232) * 10)
                return _fromRGB(r: gray, g: gray, b: gray)
            }
        }

        private static func _fromPalette(_ palette: ECMA.`48`.SGR.Color.Palette) -> Color {
            let rgb: (UInt8, UInt8, UInt8) =
                switch palette {
                case .black: (0, 0, 0)
                case .red: (128, 0, 0)
                case .green: (0, 128, 0)
                case .yellow: (128, 128, 0)
                case .blue: (0, 0, 128)
                case .magenta: (128, 0, 128)
                case .cyan: (0, 128, 128)
                case .white: (192, 192, 192)
                case .brightBlack: (128, 128, 128)
                case .brightRed: (255, 0, 0)
                case .brightGreen: (0, 255, 0)
                case .brightYellow: (255, 255, 0)
                case .brightBlue: (0, 0, 255)
                case .brightMagenta: (255, 0, 255)
                case .brightCyan: (0, 255, 255)
                case .brightWhite: (255, 255, 255)
                }
            return _fromRGB(r: rgb.0, g: rgb.1, b: rgb.2)
        }

        private func closestPaletteColor(
            r: Double,
            g: Double,
            b: Double,
            bright: Bool
        ) -> ECMA.`48`.SGR.Color.Palette {

            let threshold = 0.3

            let hasR = r > threshold
            let hasG = g > threshold
            let hasB = b > threshold

            let maxDiff = max(abs(r - g), abs(g - b), abs(r - b))
            if maxDiff < 0.15 {
                let avg = (r + g + b) / 3.0
                return if avg < 0.15 {
                    .black
                } else if avg < 0.5 {
                    bright ? .brightBlack : .black
                } else if avg < 0.85 {
                    bright ? .white : .brightBlack
                } else {
                    .brightWhite
                }
            }

            let palette: ECMA.`48`.SGR.Color.Palette
            switch (hasR, hasG, hasB) {
            case (true, false, false): palette = .red
            case (false, true, false): palette = .green
            case (false, false, true): palette = .blue
            case (true, true, false): palette = .yellow
            case (true, false, true): palette = .magenta
            case (false, true, true): palette = .cyan
            case (true, true, true): palette = .white
            case (false, false, false): palette = .black
            }

            guard bright else { return palette }
            return switch palette {
            case .black: .brightBlack
            case .red: .brightRed
            case .green: .brightGreen
            case .yellow: .brightYellow
            case .blue: .brightBlue
            case .magenta: .brightMagenta
            case .cyan: .brightCyan
            case .white: .brightWhite
            default: palette
            }
        }
    }
#endif

#if Ecma48
    import Color
    import Color_ECMA_48
    import ECMA_48
    import Testing

    @Suite
    struct `Color ECMA 48 Tests` {
        @Test(arguments: [(0, 0, 0), (255, 255, 255), (255, 0, 0), (128, 64, 32), (1, 2, 3), (254, 127, 200)] as [(UInt8, UInt8, UInt8)])
        func `a colour read from red, green and blue is written back as the same three`(red: UInt8, green: UInt8, blue: UInt8) {
            let terminal = ECMA.`48`.SGR.Color.rgb(r: red, g: green, b: blue)
            #expect(Color(terminal).sgr == terminal)
        }

        @Test
        func `every palette colour has its xterm value`() {
            let values: [ECMA.`48`.SGR.Color.Palette: (UInt8, UInt8, UInt8)] = [
                .black: (0, 0, 0), .red: (128, 0, 0), .green: (0, 128, 0), .yellow: (128, 128, 0),
                .blue: (0, 0, 128), .magenta: (128, 0, 128), .cyan: (0, 128, 128), .white: (192, 192, 192),
                .brightBlack: (128, 128, 128), .brightRed: (255, 0, 0), .brightGreen: (0, 255, 0), .brightYellow: (255, 255, 0),
                .brightBlue: (0, 0, 255), .brightMagenta: (255, 0, 255), .brightCyan: (0, 255, 255), .brightWhite: (255, 255, 255),
            ]
            for palette in ECMA.`48`.SGR.Color.Palette.allCases {
                let value = values[palette] ?? (1, 1, 1)
                #expect(Color(.palette(palette)).sgr == .rgb(r: value.0, g: value.1, b: value.2))
            }
        }

        @Test(
            arguments: [
                (9, 255, 0, 0), (16, 0, 0, 0), (17, 0, 0, 95), (52, 95, 0, 0), (110, 135, 175, 215), (231, 255, 255, 255), (232, 8, 8, 8), (255, 238, 238, 238),
            ] as [(UInt8, UInt8, UInt8, UInt8)]
        )
        func `an index of 256 is a palette colour, a place in the cube or a grey`(index: UInt8, red: UInt8, green: UInt8, blue: UInt8) {
            #expect(Color(.extended(index)).sgr == .rgb(r: red, g: green, b: blue))
        }
    }
#endif

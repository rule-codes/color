#if Ecma48
    public import Color

    extension Color.SGR {

        /// The colours a terminal can show: 24-bit colour, the 256-colour palette or the 16-colour palette.
        public enum Capability: Sendable {

            case trueColor

            case palette8

            case palette4
        }
    }
#endif

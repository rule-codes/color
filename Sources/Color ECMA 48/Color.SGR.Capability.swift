#if Ecma48
    public import Color

    extension Color.SGR {

        @frozen public enum Capability: Sendable {

            case trueColor

            case palette8

            case palette4
        }
    }
#endif

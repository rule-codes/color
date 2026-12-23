#if Ecma48
    public import Color

    extension Color.SGR {

        @frozen public enum Capability {

            case trueColor

            case palette8

            case palette4
        }
    }
#endif

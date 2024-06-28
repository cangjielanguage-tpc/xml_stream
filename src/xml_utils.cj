package xmlstream

struct Status <: Equatable<Status> & ToString {
    private static const CONST_INIT             = 0x1u64
    private static const CONST_DECL             = 0x1u64 << 1
    private static const CONST_COMMENT          = 0x1u64 << 2
    private static const CONST_PROC_INST        = 0x1u64 << 3
    private static const CONST_DTD              = 0x1u64 << 4
    private static const CONST_ELEMENT_START    = 0x1u64 << 5
    private static const CONST_ELEMENT_END      = 0x1u64 << 6
    private static const CONST_ATTRIBUTE        = 0x1u64 << 7
    private static const CONST_NAMESPACE        = 0x1u64 << 8
    private static const CONST_TEXT             = 0x1u64 << 9
    private static const CONST_CDATA            = 0x1u64 << 10
    private static const CONST_ENTITY_REF       = 0x1u64 << 11
    private static const CONST_EOF              = 0x1u64 << 63

    public static let Init          = Status(CONST_INIT)
    public static let Decl          = Status(CONST_DECL)
    public static let Comment       = Status(CONST_COMMENT)
    public static let ProcInst      = Status(CONST_PROC_INST)
    public static let DTD           = Status(CONST_DTD)
    public static let ElementStart  = Status(CONST_ELEMENT_START)
    public static let ElementEnd    = Status(CONST_ELEMENT_END)
    public static let Attribute     = Status(CONST_ATTRIBUTE)
    public static let Namespace     = Status(CONST_NAMESPACE)
    public static let Text          = Status(CONST_TEXT)
    public static let CData         = Status(CONST_CDATA)
    public static let EntityRef     = Status(CONST_ENTITY_REF)
    public static let EOF           = Status(CONST_EOF)

    private Status(private let v: UInt64) {}

    public operator func |(other: Status): Status {
        return Status(this.v | other.v)
    }

    public operator func ==(other: Status): Bool {
        return this.v == other.v
    }

    public operator func !=(other: Status): Bool {
        return this.v != other.v
    }

    public func toString(): String {
        var addPrefix = false
        let sb = StringBuilder()
        addPrefix = checkAndAppend(Init, "Init", sb, addPrefix)
        addPrefix = checkAndAppend(Decl, "Decl", sb, addPrefix)
        addPrefix = checkAndAppend(Comment, "Comment", sb, addPrefix)
        addPrefix = checkAndAppend(ProcInst, "ProcInst", sb, addPrefix)
        addPrefix = checkAndAppend(DTD, "DTD", sb, addPrefix)
        addPrefix = checkAndAppend(ElementStart, "ElementStart", sb, addPrefix)
        addPrefix = checkAndAppend(ElementEnd, "ElementEnd", sb, addPrefix)
        addPrefix = checkAndAppend(Text, "Text", sb, addPrefix)
        addPrefix = checkAndAppend(CData, "CData", sb, addPrefix)
        addPrefix = checkAndAppend(EntityRef, "EntityRef", sb, addPrefix)
        addPrefix = checkAndAppend(EOF, "EOF", sb, addPrefix)
        return sb.toString()
    }

    private func checkAndAppend(expect: Status, name: String, sb: StringBuilder, addPrefix: Bool): Bool {
        if ((this.v & expect.v) != 0) {
            if (addPrefix) {
                sb.append(" | ")
            }
            sb.append(name)
            return true
        }
        return false
    }

    public func assert(expect: Status): Unit {
        if (!check(expect)) {
            throw XmlStatusException("Expect `${expect}`, but get `${this}`")
        }
    }

    public func check(expect: Status): Bool {
        return (this.v & expect.v) != 0
    }

    public func toEvent(): XmlEvent {
        return match(v) {
            case 0x002u64 => XmlEvent.Decl
            case 0x004u64 => XmlEvent.Comment
            case 0x008u64 => XmlEvent.ProcInst
            case 0x010u64 => XmlEvent.DTD
            case 0x020u64 => XmlEvent.ElementStart
            case 0x040u64 => XmlEvent.ElementEnd
            case 0x080u64 => XmlEvent.Attribute
            case 0x100u64 => XmlEvent.Namespace
            case 0x200u64 => XmlEvent.Text
            case 0x400u64 => XmlEvent.CData
            case 0x800u64 => XmlEvent.EntityRef
            case _ => throw XmlStatusException("Failed to convert status `${this}` to XmlEvent")
        }
    }
}

class BytesInputStream <: ToString {
    private static const TO_STRING_MAX_LEN = 7

    private let buffer = Array<Byte>(4096, item: 0)
    private var idx = 0
    private var len = 0

    public BytesInputStream(private let rawInput: InputStream) {}

    public prop size: Int64 { get() { len } }

    public operator func [](idx: Int64): Byte {
        // TODO
        return buffer[this.idx + idx]
    }

    public func strcmp(idx: Int64, dst: Array<Byte>): Bool {
        // TODO
        return buffer.slice(this.idx + idx, dst.size) == dst
    }

    // skip ' ' '\t' '\r' '\n'
    public func skipSpace(): Unit {
        // TODO
    }

    public func toString(): String {
        return match (len > TO_STRING_MAX_LEN) {
            case true  => String.fromUtf8(buffer.slice(idx, TO_STRING_MAX_LEN)) + "..."
            case false => String.fromUtf8(buffer.slice(idx, len))
        }
    }
}
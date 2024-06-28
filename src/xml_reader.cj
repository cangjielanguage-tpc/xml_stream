package xmlstream

from std import io.{InputStream, OutputStream}

public interface XmlDeserializable<T> {
    static func fromXml(r: XmlReader): T
}

public class XmlReader {
    private var status = Status.Init
    private var readAfterLastPeek = false

    private let buf: BytesInputStream

    public init(input: InputStream) { buf = BytesInputStream(input) }

    public func readObject<T>(): T where T <: XmlDeserializable<T> {
        // TODO
        return T.fromXml(this)
    }

    public func peek(): ?XmlEvent {
        if (status == Status.EOF) {
            return None
        }

        if (status != Status.Init && !readAfterLastPeek) {
            return status.toEvent()
        }

        readToEvent()
        status = match (buf[0]) {
            case b'<' => match (buf[1]) {
                case b'?' => match (buf.strcmp(2, b"xml ")) {
                    case true  => Status.Decl
                    case false => Status.ProcInst
                }
                case b'!' => match {
                    case buf.strcmp(2, b"DOCTYPE") => Status.DTD
                    case buf.strcmp(2, b"<CDATA[") => Status.CData
                    case buf.strcmp(2, b"--")     => Status.Comment
                    case _ => throw XmlException("Unkonw xml token: ${buf}")
                }
                case b'/' => Status.ElementEnd
                case _    => Status.ElementStart
            }
            case b'&' => Status.EntityRef // TODO predefined entity: lt/gt/amp/apos/quot
            case _    => match (status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
                case true  => match (buf.strcmp(0, b"xmlns")) {
                    case true  => Status.Namespace
                    case false => Status.Attribute
                }
                case false => Status.Text
            }
        }

        return status.toEvent()
    }

    public func skip(): Unit {
        // TODO
        return
    }

    public func readDecl(): (String, ?String, ?Bool) {
        status.assert(Status.Init)

        return ("TODO", None, None)
    }

    public func readElementData(name: String, namespace!: ?String=None): String {
        status.assert(Status.Init | Status.ElementStart)
        // TODO
        return "element data"
    }

    public func readElementStart(name: String, namespace!: ?String=None): ?Array<Attribute> {
        status.assert(Status.Init | Status.ElementStart)
        // TODO
        return None
    }

    public func readElementEnd(name: String, namspace!: ?String=None): Unit {
        status.assert(Status.ElementEnd)
        // TODO
    }

    public func readElementStart(): QName {
        // TODO
        throw UnsupportedException()
    }

    public func readElementEnd(): QName {
        // TODO
        throw UnsupportedException()
    }

    public func readText(): String {
        status.assert(Status.Text | Status.CData | Status.EntityRef)
        // TODO
        return "Text"
    }

    public func readCData(): String {
        status.assert(Status.CData)
        // TODO
        return "CDATA"
    }

    public func getCurrentPosition(): Position {
        throw UnsupportedException()
    }

    public func getCurrentNamespace(): ?Namespace {
        throw UnsupportedException()
    }

    public func readComment(): String {
        throw UnsupportedException()
    }

    public func readProcInst(): (String, ?String) {
        throw UnsupportedException()
    }

    public func readDTD(): DocTypeDecl {
        throw UnsupportedException()
    }

    public func readAttribute(): Attribute {
        throw UnsupportedException()
    }

    public func readAttribute(name: String, namespace!: ?String=None): String {
        throw UnsupportedException()
    }

    public func readNamespace(): (?String, String) {
        throw UnsupportedException()
    }

    public func readEntityRef(): EntityReference {
        throw UnsupportedException()
    }

    // TODO support xml:space="preserve"
    private func readToEvent(): Unit {
        buf.skipSpace()
        if (status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
            // buf.skip(b'>')
            buf.skipSpace()
        }
    }
}
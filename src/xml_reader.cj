package xmlstream

from std import io.*

public interface XmlDeserializable<T> {
    static func fromXml(r: XmlReader): T
}

public class XmlReader {
    public XmlReader(private let intput: InputStream) {}

    public func readObject<T>(): T where T <: XmlDeserializable<T> {
        // TODO
        return T.fromXml(this)
    }

    public func peek(): ?XmlEvent {
        // TODO
        return None
    }

    public func skip(): Unit {
        // TODO
        return
    }

    public func readDecl(): (String, ?String, ?Bool) {
        // TODO
        return ("TODO", None, None)
    }

    public func readElementData(name: String, namespace!: ?String=None): String {
        // TODO
        return "element data"
    }

    public func readElementStart(name: String, namespace!: ?String=None): ?Array<Attribute> {
        // TODO
        return None
    }

    public func readElementEnd(name: String, namspace!: ?String=None): Unit {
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
        // TODO
        return "Text"
    }

    public func readCData(): String {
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

    public func readEntityRef(): EntityRef {
        throw UnsupportedException()
    }
}
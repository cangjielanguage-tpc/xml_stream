package xmlstream

public interface XmlDeserializable<T> {
    static func fromXml(r: XmlReader): T
}

public class XmlReader {
    private var status = Status.Init
    private var readAfterLastPeek = false
    private let stack = Stack<String>()

    private let buf: BytesInputStream

    public init(input: InputStream) { buf = BytesInputStream(input) }

    public func readObject<T>(): T where T <: XmlDeserializable<T> {
        // stash status
        let stashStatus = status
        let stashReadAfterLastPeek = readAfterLastPeek

        // init status before read new Xml Object
        status = Status.Init
        readAfterLastPeek = false
        let v = T.fromXml(this)

        // pop status
        status = stashStatus
        readAfterLastPeek = stashReadAfterLastPeek
        return v
    }

    public func peek(): ?XmlEvent {
        if (status == Status.EOF) {
            return None
        }

        if (status != Status.Init && !readAfterLastPeek) {
            return status.toEvent()
        }

        readUntilEvent()
        status = match (buf[0]) {
            case b'<' => match (buf[1]) {
                case b'?' => match (buf.strcmp(2, b"xml ")) {
                    case true  => Status.Decl
                    case false => Status.ProcInst
                }
                case b'!' => match {
                    case buf.strcmp(2, b"DOCTYPE") => Status.DTD
                    case buf.strcmp(2, b"[CDATA[") => Status.CData
                    case buf.strcmp(2, b"--")      => Status.Comment
                    case _ => throw XmlException("Unkonw xml token: ${buf}")
                }
                case b'/' => Status.ElementEnd
                case _    => Status.ElementStart
            }
            case b'&' => Status.EntityRef // TODO predefined entity: lt/gt/amp/apos/quot
            case _    => match (status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
                case true  => match {
                    case buf.strcmp(0, b"/>")    => Status.ElementEmpty
                    case buf.strcmp(0, b"xmlns") => Status.Namespace
                    case _                       => Status.Attribute
                }
                case false => Status.Text
            }
        }

        readAfterLastPeek = false
        return status.toEvent()
    }

    public func skip(): Unit {
        match (status.toEvent()){
            case ElementStart           => readElementStart()
            case ElementEnd             => readElementEnd()
            case Text                   => buf.skipBytes { b => b != b'<' && b != b'&' }
            case Attribute | Namespace  => 
                                           buf.skipBytes { b => b != b'\'' && b != b'"' }
                                           let q = buf[0]
                                           buf.skip(1)
                                           buf.skipBytes { b => b != q }
                                           buf.skip(1)
            case Comment | Decl | ProcInst 
                                        => buf.skipBytes { b => b != b'>' } 
            case CData                  => buf.skipBytes { b => !buf.strcmp(0, b"]]>") } // skip '<![CDATA['
            case EntityRef              => buf.skipBytes { b => b != b';' }; buf.skip(1) // skip ';'
            case DTD                    => readDTD()
        }
        readAfterLastPeek = true
    }

    public func readDecl(): (String, ?String, ?Bool) {
        peek()
        status.assert(Status.Decl)
        buf.skipBytes { b => b != b'v' }

        let version = readValue("version")
        if (version != "1.0") {
            throw XmlException("Unsupported XML version: `${version}`.")
        }

        skipWhitespace()
        let encoding: ?String = match (buf[0]) {
            case b'e' => readValue("encoding")
            case b's' | b'?' => None
            case _ => throw XmlException("Unsuppored XMLDecl expected `encoding or standalone` but found `${buf}`.")
        }
        if (let Some(v) <- encoding) {
            if (!v.toAsciiLowerCompare("utf-8")) {
                throw XmlException("Unsupported XML encoding: `${v}`.")
            }
        }

        skipWhitespace()
        var standalone: ?Bool = None
        let standaloneStr: ?String = match (buf[0]) {
            case b's' => readValue("standalone")
            case b'?' => None
            case _ => throw XmlException("Unsuppored XMLDecl expected `standalone` but found `${buf}`.")
        }
        if (let Some(v) <- standaloneStr) {
            match {
                case v == "yes" => standalone = true
                case v == "no"  => standalone = false
                case _ => throw XmlException("Invalid value of `standalone`: `${v}`.")
            }
        }

        // skip '?>'
        skipWhitespace()
        readString("?>")

        readAfterLastPeek = true
        return (version, encoding, standalone)
    }

    public func readElementText(name: String, namespace!: ?String=None): String {
        readElementStart(name, namespace: namespace)
        buf.skipBytes { b => b != b'>' && b != b'/' } // skip attributes

        var data = readText()
        while (let Some(txt) <- tryReadText()) {
            data += txt
        }

        readElementEnd(name, namespace: namespace)
        return data
    }

    public func readElementStart(name: String, namespace!: ?String=None): Unit {
        peek()
        status.assert(Status.ElementStart)
        buf.skip(1) // skip '<'
        readString(name)
        readAfterLastPeek = true
        stack.push(name)
    }

    public func readElementEnd(name: String, namespace!: ?String=None): Unit {
        if (name != stack.peek()) {
            throw XmlException("Element name should be `${stack.peek()}`")
        }

        peek()

        // read empty element end tag
        if (status == Status.ElementEmpty) {
            buf.skip(2) // skip '/>'
            readAfterLastPeek = true
            stack.pop()
            return
        }

        // read EndTag
        status.assert(Status.ElementEnd)
        buf.skip(2) // skip '</'
        readString(name)
        skipWhitespace()
        readByte(b'>')
        readAfterLastPeek = true
        stack.pop()

        // EOF
        if (stack.isEmpty()) {
            status = Status.EOF
        }
    }

    public func readElementStart(): QName {
        peek()
        status.assert(Status.ElementStart)
        buf.skip(1) // skip '<'

        let name = buf.readName()

        readAfterLastPeek = true
        stack.push(name)
        return QName(name, None, None)
    }

    public func readElementEnd(): QName {
        peek()

        if (status == Status.ElementEmpty) {
            buf.skip(2) // skip '/>'
            readAfterLastPeek = true
            return QName(stack.pop(), None, None)
        }

        status.assert(Status.ElementEnd)
        buf.skip(2) // skip '</'
        
        let name = buf.readName()
        if (name != stack.peek()) {
            throw XmlException("Failed to read XML element end tag, expect name `${stack.peek()}` but found `${name}`.")
        }

        readAfterLastPeek = true
        stack.pop()

        // EOF
        if (stack.isEmpty()) {
            status = Status.EOF
        }
        
        return QName(name, None, None)
    }

    public func readText(): String {
        peek()
        if (status.check(Status.ElementEnd | Status.ElementEmpty)) {
            return ""
        }
        status.assert(Status.Text | Status.CData | Status.EntityRef)
        return match {
            case status == Status.Text 
                => 
                let txt = doReadText()
                readAfterLastPeek = true
                txt
            case status == Status.CData  => readCData()
            case _                       => readEntityRef().decl.value
        }
    }

    private func tryReadText(): ?String {
        peek()
        return match {
            case status == Status.Text      => doReadText()
            case status == Status.CData     => readCData()
            case status == Status.EntityRef => readEntityRef().decl.value
            case _ => None
        }
    }

    public func readCData(): String {
        peek()
        status.assert(Status.CData)
        buf.skip(9) // <![CDATA[

        let txt = buf.readUntil { b => b == b']' && buf.strcmp(0, b"]]>")}
        buf.skip(3) // ]]>

        readAfterLastPeek = true
        return txt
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
    private func readUntilEvent(): Unit {
        skipWhitespace()
        if (buf[0] == b'>') {
            status = Status.MarkupClose
            buf.skip(1) // skip '>'
            skipWhitespace()
        }
    }

    private func skipWhitespace(): Unit {
        buf.skipBytes(isWhitespace)
    }

    private func readString(str: String): Unit {
        let bytes = unsafe { str.rawData() }
        if (!buf.strcmp(0, bytes)) {
            throw XmlException("Failed to read from `${buf}`, `${str}` was required.")
        }
        buf.skip(bytes.size)
    }

    private func readByte(b: Byte): Unit {
        if (buf[0] != b) {
            throw XmlException("Failed to read from `${buf}`, `${Char(b)}` was required.")
        }
        buf.skip(1)
    }

    private func readValue(name: String): String {
        readString(name)
        readByte(b'=')

        let value = match (buf[0]) {
            case b'"'  => buf.skip(1); buf.readUntil(b'"')
            case b'\'' => buf.skip(1); buf.readUntil(b'\'')
            case _ => throw XmlException("Failed to read value of `${name}` from `${buf}`, `'` or `\"` was required.")
        }
        buf.skip(1)
        return value
    }

    private func doReadText(): String {
        // TODO replace \r\n to \n， \r to \n
        return buf.readUntil { b => b == b'<' || b == b'&' }
    }
}
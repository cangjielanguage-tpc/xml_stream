package xmlstream

public interface XmlSerializable {
    func toXml(w: XmlWriter): Unit
}

public class XmlWriter {
    private var _indent = ""
    private var lastName = ""

    public XmlWriter(private let output: OutputStream) {}

    public mut prop elementIndent: String {
        get() { _indent }
        set(v) { _indent = v }
    }

    public func writeObject<T>(v: T): XmlWriter where T <: XmlSerializable {
        // TODO
        v.toXml(this)
        return this
    }

    public func flush(): Unit {
        output.flush()
    }

    public func writeDecl(version!: String="1.0", encoding!: String="UTF-8", standalone!: ?Bool=None): XmlWriter {
        // TODO
        var standaloneTxt = ""
        if (let Some(yes) <- standalone) {
            standaloneTxt = if (yes) {" standalone=\"yes\""} else { " standalone=\"no\"" }
        }
        output.write("<?xml version=\"${version}\" encoding=\"${encoding}\"${standaloneTxt}?>".toArray())
        return this
    }


    public func writeElementStart(name: String, prefix!: ?String=None): XmlWriter {
        // TODO
        output.write("<${name}>".toArray())
        lastName = name
        return this
    }

    public func writeElementEnd(emptyElement!: Bool=false): XmlWriter {
        // TODO
        output.write("</${lastName}>".toArray())
        return this
    }

    public func writeText(text: String): XmlWriter {
        // TODO
        output.write(text.toArray())
        return this
    }

    public func writeCData(text: String): XmlWriter {
        // TODO
        output.write("<!CDATA[${text}]]>".toArray())
        return this
    }

    public func writeComment(text: String): XmlWriter {
        throw UnsupportedException()
    }

    public func writeProcInst(target: String, data: ?String): XmlWriter {
        throw UnsupportedException()
    }

    public func writeDTD(dtd: DocTypeDecl): XmlWriter {
        throw UnsupportedException()
    }

    public func writeAttribute(attr: Attribute, prefix!: ?String=None): XmlWriter {
        throw UnsupportedException()
    }

    public func writeNamespace(prefix: String, namespace: String): XmlWriter {
        throw UnsupportedException()
    }

    public func writeEntityRef(name: String): XmlWriter {
        throw UnsupportedException()
    }
}
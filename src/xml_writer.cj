/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

public interface XmlSerializable {
    func toXml(w: XmlWriter): Unit
}

public class XmlWriter {
    private var _indent = ""
    private var status = Status.Init

    private var stack = Stack<String>()

    public XmlWriter(private let output: OutputStream) {}

    public mut prop elementIndent: String {
        get() { _indent }
        set(v) { 
            for (b in v.runes() where b != r' ' && b != r'\t') {
                throw IllegalArgumentException("Invalid character `${b}` in the value `${v}` to be set as element indent.")
            }
            _indent = v
        }
    }

    public func writeObject<T>(v: T): XmlWriter where T <: XmlSerializable {
        v.toXml(this)
        return this
    }

    public func flush(): Unit {
        output.flush()
    }

    public func writeDecl(version!: String="1.0", encoding!: String="UTF-8", standalone!: ?Bool=None): XmlWriter {
        status.assert(Status.Init)

        write("<?xml version=\"")
        write(version)
        write("\" encoding=\"")
        write(encoding)
        write("\"")
        if (let Some(yes) <- standalone) {
            match (yes) {
                case true  => write(" standalone=\"yes\"")
                case false => write(" standalone=\"no\"")
            }
        }
        write("?>")

        status = Status.Decl
        return this
    }

    public func writeElementStart(name: String, prefix!: ?String=None): XmlWriter {
        writeMarkup(Status.ElementStart) {
            write("<")
            write(name)
            stack.push(name)
        }
    }

    public func writeElementEnd(emptyElement!: Bool=false): XmlWriter {
        // pop name from stack
        let name = stack.pop()

        // close the StartTag
        if (emptyElement && status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
            write("/>")
            status = Status.ElementEnd
            return this
        }

        // write EndTag
        writeMarkup(Status.ElementEnd) {
            write("</")
            write(name)
            write(">")
        }
    }

    public func writeText(text: String): XmlWriter {
        writeTextContent(text) { txt =>
            write(txt)
        }
    }

    public func writeCData(text: String): XmlWriter {
        writeTextContent(text) { _ =>
            write("<![CDATA[")
            write(text)
            write("]]>")
        }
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

    private func writeMarkup(newStatus: Status, writeContent: ()->Unit): XmlWriter {
        // close the parent ElementStartTag if need
        if (status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
            write(">")
        }

        // write indent
        if (indentCondition(newStatus)) {
            write("\n")
            for (_ in 0..stack.size) {
                write(_indent)
            }
        }

        writeContent()
        status = newStatus
        return this
    }

    private func writeTextContent(text: String, writeContent: (String)->Unit): XmlWriter {
        if (text.isEmpty()) {
            return this
        }

        // close the parent ElementStartTag if need
        if (status.check(Status.ElementStart | Status.Attribute | Status.Namespace)) {
            write(">")
        }
        // TODO repalse the escape chars
        writeContent(text) 
        status = Status.Text // represent Text|CData|EntityRef
        return this
    }

    private func indentCondition(newStatus: Status): Bool {
        return match {
            case _indent.isEmpty() => false
            case status == Status.Text => false
            case newStatus == Status.ElementEnd && 
                    status.check(Status.ElementStart | Status.Attribute | Status.Namespace) 
                    => false
            case _  => true
        }
    }

    private func write(data: String): Unit {
        unsafe { output.write(data.rawData()) }
    }

}
package xmlstream

from std import io.ByteArrayStream

@Test
class TestWriteElementDemo1 {
    @TestCase
    func testDemo1(): Unit {
        let out = ByteArrayStream()
        let writer = XmlWriter(out)
        writer.elementIndent = "    "
        writer.writeObject(Service()).flush()
        println(String.fromUtf8(out.bytes()))
    }
}

extend Service <: XmlSerializable {
    public func toXml(w: XmlWriter): Unit {
        w.writeDecl()
        .writeElementStart("service")
            .writeObject(SysHead())
            .writeObject(Body())
        .writeElementEnd()
    }
}

extend SysHead <: XmlSerializable {
    public func toXml(w: XmlWriter): Unit {
        w.writeElementStart("service_header")
            .writeElementStart("service_id").writeText("414000000002").writeElementEnd()
            .writeElementStart("request_id").writeElementEnd()
            .writeElementStart("service_time").writeText("20211203120000").writeElementEnd()
            .writeElementStart("service_sn").writeText("1800588955149180427").writeElementEnd()
        .writeElementEnd()
    }
}

extend Body <: XmlSerializable {
    public func toXml(w: XmlWriter): Unit {
        w.writeElementStart("service_body")
            .writeElementStart("request")
                .writeElementStart("g_biz_sequence_id").writeElementEnd()
                .writeElementStart("page_biz_id").writeElementEnd()
                .writeElementStart("page_path")
                    .writeText("path: ")
                    .writeCData("http://example.org&arg1=v1")
                    .writeElementEnd()
                .writeElementStart("empty").writeElementEnd(emptyElement: true)
            .writeElementEnd()
        .writeElementEnd()
    }
}
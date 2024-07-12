/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

from std import io.ByteArrayStream

@Test
class SerializeInterfaceTest {
    let expectStr = """
<?xml version="1.0" encoding="UTF-8"?>
<service>
    <service_header>
        <service_id>414000000002</service_id>
        <request_id></request_id>
        <service_time>20211203120000</service_time>
        <service_sn>1800588955149180427</service_sn>
    </service_header>
    <service_body>
        <request>
            <g_biz_sequence_id></g_biz_sequence_id>
            <page_biz_id></page_biz_id>
            <page_path>path: <![CDATA[http://example.org&arg1=v1]]></page_path>
            <empty/>
        </request>
    </service_body>
</service>"""

    @TestCase
    func testDemo1(): Unit {
        let out = ByteArrayStream()
        let writer = XmlWriter(out)
        writer.elementIndent = "    "
        writer.writeObject(Service()).flush()
        let xmlStr = String.fromUtf8(out.bytes())
        @Expect(xmlStr == expectStr)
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
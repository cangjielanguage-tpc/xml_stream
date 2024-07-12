/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

@Test
class XmlWriterTest {
    var xml: String = ""
    var buffer: ByteArrayStream = unsafe { zeroValue<ByteArrayStream>() }
    var writer: XmlWriter = unsafe { zeroValue<XmlWriter>() }

    func initWriter(): Unit {
        buffer = ByteArrayStream()
        writer = XmlWriter(buffer)
    }

    func flush(): Unit {
        writer.flush()
        xml = String.fromUtf8(buffer.bytes())
    }

    func testWriter(action: ()->Unit): Unit {
        initWriter()
        action()
        flush()
    }

    @TestCase
    func testWriteDeclDefault(): Unit {
        testWriter {
            writer.writeDecl()
        }
        @Expect(xml == "<?xml version=\"1.0\" encoding=\"UTF-8\"?>")
    }

    @TestCase
    func testWriteDecl(): Unit {
        let version = "x.x"
        let encoding = "xxx"
        testWriter {
            writer.writeDecl(version: version, encoding: encoding, standalone: true)
        }
        @Expect(xml == "<?xml version=\"${version}\" encoding=\"${encoding}\" standalone=\"yes\"?>")
    }

    @TestCase
    func testWriteElement(): Unit {
        testWriter {
            writer.writeElementStart("root")
                    .writeText("text")
                    .writeCData("CData")
                    .writeElementEnd(emptyElement: true)
        }
        @Expect(xml == "<root>text<![CDATA[CData]]></root>")
    }

    @TestCase
    func testWriteEmptyElement(): Unit {
        testWriter {
            writer.writeElementStart("root").writeElementEnd(emptyElement: true)
        }
        @Expect(xml == "<root/>")
    }
}
/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

@Test
class XmlReaderTest {
    let xml = """
<?xml version="1.0" encoding="UTF-8" ?>
<books>
    <book id="1001">

        <name>面纱</name>
        <info>请记住我，虽然再见必须说</info>
    </book>
    <中文元素></中文元素>
    <book id="1002">
        <name>人生第一次</name>
        <info>愿他们、我们的一生平淡而有意义</info>
    </book>
    <:名>文本<![CDATA[ 1 < 2 && 2 < 3 ]]></:名>
    <:空标签/>
</books>"""
    var reader: XmlReader = XmlReader(ByteArrayStream())

    private func initReader(n: Int64): Unit {
        reader = getReader()
        skipEvent(n, reader)
    }

    private func getReader(): XmlReader {
        let input = ByteArrayStream()
        input.write(xml.toArray())
        input.flush()
        return XmlReader(input)
    }

    private func skipEvent(n: Int64, reader: XmlReader): Unit {
        for (_ in 0..n) {
            reader.peek()
            reader.skip()
        }
    }

    @TestCase
    func testReadDecl(): Unit {
        initReader(0)

        let event = reader.peek().getOrThrow()
        @Expect(event == Decl)
        let (version, encoding, standalone) = reader.readDecl()
        @Expect(version == "1.0")
        @Expect(encoding == "UTF-8")
        @Expect(standalone == None)
    }

    @TestCase
    func testReadElement(): Unit {
        initReader(1)

        @Expect(reader.peek().getOrThrow() == ElementStart)
        @Expect(reader.readElementStart().name == "books")


    }

    @TestCase
    func testReadElementWithUnicodeName(): Unit {
        initReader(11)

        @Expect(reader.peek().getOrThrow() == ElementStart)
        @Expect(reader.readElementStart().name == "中文元素")

        @Expect(reader.peek().getOrThrow() == ElementEnd)
        @Expect(reader.readElementEnd().name == "中文元素")

        @Expect(reader.peek().getOrThrow() == ElementStart)
        @Expect(reader.readElementStart().name == "book")
    }

    @TestCase
    func testReadText(): Unit {
        initReader(5)

        @Expect(reader.peek().getOrThrow() == Text)
        @Expect(reader.readText() == "面纱")
    }

    @TestCase
    func testReadCData(): Unit {
        initReader(23)

        @Expect(reader.peek().getOrThrow() == Text)
        @Expect(reader.readText() == "文本")
        @Expect(reader.peek().getOrThrow() == CData)
        @Expect(reader.readText() == " 1 < 2 && 2 < 3 ")
        @Expect(reader.peek().getOrThrow() == ElementEnd)
        @Expect(reader.readElementEnd().name == ":名")
    }

    @TestCase
    func testEmptyElement(): Unit {
        initReader(27)

        @Expect(reader.peek().getOrThrow() == ElementStart)
        @Expect(reader.readElementStart().name == ":空标签")
        @Expect(reader.readElementEnd().name == ":空标签")
    }

    @TestCase
    func testEof(): Unit {
        initReader(29)

        @Expect(reader.peek().getOrThrow() == ElementEnd)
        @Expect(reader.readElementEnd().name == "books")
        @Expect(reader.peek() == None)
        @Expect(reader.peek() == None)
    }
}
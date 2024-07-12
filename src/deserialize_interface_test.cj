/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

from std import unittest.*
from std import unittest.testmacro.*

from std import fs.{File, OpenOption}

@Test
class TestDeserializeInterface {
    private static let expectStr = """
service: {
    syshead: {
        service_code: 302000006,
        service_scn: 03,
        file_flag: 0,
        file_path: http://example.org&arg1=v1,
        auth_flag: 
    },
    apphead: {
        pg_up_or_pg_dn: ,
        page_total_num: 
    },
    body: {
        whole_part_seq_no: 20240328193211204871,
        cur_page_no: 001,
        cur_page_name: 初始页
    }
}"""

    @TestCase
    func testDemo1(): Unit {
        let xmlFile = File("test/data/demo1.xml", Open(true, false))
        let s: Service = XmlReader(xmlFile).readObject()
        @Expect(s.toString() == expectStr)
        xmlFile.close()
    }
}

class Service <: XmlDeserializable<Service> & ToString {
    private Service(let syshead: SysHead, let apphead: AppHead, let body: Body) {}

    public init() {
        this(SysHead(), AppHead(), Body())
    }

    public static func fromXml(r: XmlReader): Service {
        r.readDecl()
        r.readElementStart("service")
        let sh: SysHead = r.readObject()
        let ah: AppHead = r.readObject()
        let b: Body     = r.readObject()
        r.readElementEnd("service")
        return Service(sh, ah, b)
    }

    public func toString(): String {
        return """
service: {
    syshead: {
        service_code: ${this.syshead.service_code},
        service_scn: ${this.syshead.service_scn},
        file_flag: ${this.syshead.file_flag},
        file_path: ${this.syshead.file_path},
        auth_flag: ${this.syshead.auth_flag}
    },
    apphead: {
        pg_up_or_pg_dn: ${this.apphead.pg_up_or_pg_dn},
        page_total_num: ${this.apphead.page_total_num}
    },
    body: {
        whole_part_seq_no: ${this.body.whole_part_seq_no},
        cur_page_no: ${this.body.cur_page_no},
        cur_page_name: ${this.body.cur_page_name}
    }
}"""
    }
}

struct SysHead <: XmlDeserializable<SysHead>{
    var service_code: String = ""
    var service_scn: String = ""
    var file_flag: String = ""
    var file_path: String = ""
    var auth_flag: String = ""

    public static func fromXml(r: XmlReader): SysHead {
        var sh = SysHead()
        r.readElementStart("syshead")
        sh.service_code = r.readElementText("service_code")
        sh.service_scn = r.readElementText("service_scn")
        sh.file_flag = r.readElementText("file_flag")
        sh.file_path = r.readElementText("file_path")
        sh.auth_flag = r.readElementText("auth_flag")
        r.readElementEnd("syshead")
        return sh;
    }
}


struct AppHead <: XmlDeserializable<AppHead>{
    var pg_up_or_pg_dn: String = ""
    var page_total_num: String = ""

    public static func fromXml(r: XmlReader): AppHead {
        var ah = AppHead()
        r.readElementStart("apphead")
        ah.pg_up_or_pg_dn = r.readElementText("pg_up_or_pg_dn")
        ah.page_total_num = r.readElementText("page_total_num")
        r.readElementEnd("apphead")
        return ah
    }
}

struct Body <: XmlDeserializable<Body> {
    var whole_part_seq_no: String = ""
    var cur_page_no: String = ""
    var cur_page_name: String = ""

    public static func fromXml(r: XmlReader): Body {
        var body = Body()
        r.readElementStart("body")
        body.whole_part_seq_no = r.readElementText("whole_part_seq_no")
        body.cur_page_no = r.readElementText("cur_page_no")
        body.cur_page_name = r.readElementText("cur_page_name")
        r.readElementEnd("body")
        return body
    }
}
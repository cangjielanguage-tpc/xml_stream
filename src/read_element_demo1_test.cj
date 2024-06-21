package xmlstream

from std import unittest.*
from std import unittest.testmacro.*

from std import fs.{File, OpenOption}

@Test
class TestReadElementDemo1 {
    @TestCase
    func testDemo1(): Unit {
        let xmlFile = File("test/data/demo1.xml", Open(true, false))
        let s: Service = XmlReader(xmlFile).readObject()
        println(s)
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
        service_scan: ${this.syshead.service_scan},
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
    var service_scan: String = ""
    var file_flag: String = ""
    var file_path: String = ""
    var auth_flag: String = ""

    public static func fromXml(r: XmlReader): SysHead {
        var sh = SysHead()
        r.readElementStart("syhead")
        sh.service_code = r.readElementData("service_code")
        sh.service_scan = r.readElementData("service_scan")
        sh.file_flag = r.readElementData("file_flag")
        sh.file_path = r.readElementData("file_path")
        sh.auth_flag = r.readElementData("auth_flag")
        r.readElementEnd("syhead")
        return sh;
    }
}


struct AppHead <: XmlDeserializable<AppHead>{
    var pg_up_or_pg_dn: String = ""
    var page_total_num: String = ""

    public static func fromXml(r: XmlReader): AppHead {
        var ah = AppHead()
        r.readElementStart("apphead")
        ah.pg_up_or_pg_dn = r.readElementData("pg_up_or_pg_dn")
        ah.page_total_num = r.readElementData("page_total_num")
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
        body.whole_part_seq_no = r.readElementData("whole_part_seq_no")
        body.cur_page_no = r.readElementData("cur_page_no")
        body.cur_page_name = r.readElementData("cur_page_name")
        r.readElementEnd("body")
        return body
    }
}
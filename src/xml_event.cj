package xmlstream

public enum XmlEvent {
    | Decl
    | Comment
    | ProcInst
    | DTD
    | ElementStart
    | ElementEnd
    | Attribute
    | Namespace
    | Text
    | CData
    | EntityRef
}

public class DocTypeDecl {
    public init(name: String) { this(name, None, None) }
    public init(name: String, data: String) { this(name, data, None) }
    public init(name: String, entitiDecls: Array<EntityDecl>) { this(name, None, entitiDecls) }
    private DocTypeDecl(private let _name: String, private var _data: ?String, private var _entityDecls: ?Array<EntityDecl>) {}

    public prop name: String { get() { _name } }
    public prop data: ?String { get() { _data } }
    public prop entityDecls: ?Array<EntityDecl> { get() { _entityDecls } }
}

public class EntityDecl {
    public EntityDecl(private let _name: String, private let _value: String) {}

    public prop name: String { get() { _name } }
    public prop value: String { get() { _value } }
}

public class EntityReference {
    public EntityReference(private let _name: String, private let _decl: ?EntityDecl) {}

    public prop name: String { get() { _name } }
    public prop decl: ?EntityDecl { get() { _decl } }
}

public class QName {
    public QName(private let _name: String, private let _prefix: ?String, private let _namespace: ?String) {}

    public prop name: String { get() { _name } }
    public prop prefix: ?String { get() { _prefix } }
    public prop namespace: ?String { get() { _namespace } }
}

public class Attribute {
    public Attribute(private let _name: QName, private let _value: String) {}

    public prop name: QName { get() { _name } }
    public prop value: String { get() { _value } }
}

public class Namespace {
    public func getNamespace(prefix: String): ?String { return None }
    public func getFirstPrefix(namespace: String): ?String { return None }
    public func getPrefix(namespace: String): ?Array<String> { return None }
    public func getAll(): ?Array<(String, String)> { return None }
}

public struct Position {
    public init() { this(0, 0, 0) }
    public Position(private var _row: Int64, private var _col: Int64, private var _pos: Int64) {}

    public mut prop row: Int64 {
        get() { _row }
        set(v) { _row = v }
    }

    public mut prop col: Int64 {
        get() { _col }
        set(v) { _col = v }
    }

    public mut prop pos: Int64 {
        get() { _pos }
        set(v) { _pos = v }
    }
}

open public class XmlException <: Exception {
    public init() { super() }
    public init(msg: String) { super(msg) }

    protected open override func getClassName(): String {
        return "XmlException"
    }
}

public class XmlStatusException <: XmlException {
    public init() { super() }
    public init(msg: String) { super(msg) }

    protected override func getClassName(): String {
        return "XmlStatusException"
    }
}
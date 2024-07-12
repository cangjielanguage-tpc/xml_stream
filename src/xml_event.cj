/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

public enum XmlEvent <: Equatable<XmlEvent> & Hashable & ToString {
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

    public operator func ==(other: XmlEvent): Bool {
        this.id == other.id
    }

    public operator func !=(other: XmlEvent): Bool {
        return !(this == other)
    }

    public func hashCode(): Int64 {
        return this.id
    }

    public func toString(): String {
        return match (this) {
            case Decl => "Decl"
            case Comment => "Comment"
            case ProcInst => "ProcInst"
            case DTD => "DTD"
            case ElementStart => "ElementStart"
            case ElementEnd => "ElementEnd"
            case Attribute => "Attribute"
            case Namespace => "Namespace"
            case Text => "Text"
            case CData => "CData"
            case EntityRef => "EntityRef"
        }
    }

    private prop id: Int64 {
        get () {
            return match (this) {
                case Decl => 0
                case Comment => 1
                case ProcInst => 2
                case DTD => 3
                case ElementStart => 4
                case ElementEnd => 5
                case Attribute => 6
                case Namespace => 7
                case Text => 8
                case CData => 9
                case EntityRef => 10
            }
        }
    }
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
    public EntityReference(private let _name: String, private let _decl: EntityDecl) {}

    public prop name: String { get() { _name } }
    public prop decl: EntityDecl { get() { _decl } }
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
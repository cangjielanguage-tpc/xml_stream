package xmlstream.utils

protected abstract class WithPoolField<T> where T <: Object {
    private static let POOL = Pool<T>()

    protected let poolField: T

    protected init(createFiled: ()->T) {
        poolField = POOL.getOrCreate(createFiled)
    }

    public func recyclePoolField(): Unit {
        POOL.recycle(poolField)
    }
}

private class Pool<T> <: Object {
    private let threadLocal = ThreadLocal<T>()

    public func getOrCreate(create: ()->T): T {
        return match(threadLocal.get()) {
            case Some(v) => v
            case None    => create()
        }
    }

    public func recycle(v: T): Unit {
        threadLocal.set(v)
    }
}

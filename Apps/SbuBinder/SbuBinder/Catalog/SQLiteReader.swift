import Foundation
import SQLite3

/// A read-only SQLite file through the system's SQLite: no dependency.
///
/// The connection is opened with `SQLITE_OPEN_FULLMUTEX`, so SQLite serializes every call itself.
// ponytail: @unchecked Sendable because SQLite's serialized mode does the locking.
nonisolated final class SQLiteReader: @unchecked Sendable {
    enum Failure: Error {
        case cannotOpen
        case cannotRead(String)
    }

    /// A value to bind to a `?` in a query.
    enum Value: Sendable {
        case text(String)
        case integer(Int)
    }

    private let db: OpaquePointer

    init(url: URL) throws(Failure) {
        var handle: OpaquePointer?
        let flags = SQLITE_OPEN_READONLY | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(url.path(percentEncoded: false), &handle, flags, nil) == SQLITE_OK, let handle else {
            sqlite3_close(handle)
            throw .cannotOpen
        }
        db = handle
    }

    deinit {
        sqlite3_close(db)
    }

    /// Every row of `sql`, made by `make` from the statement positioned on it.
    func rows<Row>(_ sql: String, _ values: [Value] = [], _ make: (Statement) -> Row) throws(Failure) -> [Row] {
        var handle: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &handle, nil) == SQLITE_OK, let handle else {
            sqlite3_finalize(handle)
            throw .cannotRead(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(handle) }
        // SQLITE_TRANSIENT: SQLite copies the text before the Swift string goes away.
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        for (index, value) in values.enumerated() {
            let position = Int32(index + 1)
            switch value {
            case .text(let text): sqlite3_bind_text(handle, position, text, -1, transient)
            case .integer(let integer): sqlite3_bind_int64(handle, position, Int64(integer))
            }
        }
        var rows: [Row] = []
        while true {
            let step = sqlite3_step(handle)
            if step == SQLITE_DONE { break }
            guard step == SQLITE_ROW else { throw .cannotRead(String(cString: sqlite3_errmsg(db))) }
            rows.append(make(Statement(handle: handle)))
        }
        return rows
    }

    /// The current row of a query, read column by column.
    struct Statement {
        fileprivate let handle: OpaquePointer

        func text(_ column: Int32) -> String? {
            sqlite3_column_text(handle, column).map { String(cString: $0) }
        }

        func integer(_ column: Int32) -> Int {
            Int(sqlite3_column_int64(handle, column))
        }

        func data(_ column: Int32) -> Data? {
            guard let bytes = sqlite3_column_blob(handle, column) else { return nil }
            return Data(bytes: bytes, count: Int(sqlite3_column_bytes(handle, column)))
        }
    }
}

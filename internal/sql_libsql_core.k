namespace sql_libsql_core;

import std;

inline fn frame_checksum(gen: i64, frame_no: i64, page_val: i64) -> i64 {
    return (gen * 131 + frame_no * 31 + page_val * 7) % 10007;
}

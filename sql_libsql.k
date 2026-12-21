namespace sql_libsql;

import std;
import .internal.sql_libsql_core;

struct ReplicaState {
    generation:    i64 = 1,
    applied_frame: i64 = 0,
    page_sum:      i64 = 0,
}

struct SyncResult {
    ok:        bool = false,
    rc:        i64  = 0,
    new_frame: i64  = 0,
    applied:   i64  = 0,
}

inline fn libsql_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "replica generation mismatch"; }
    if rc == 2 { return "non-contiguous frame number"; }
    if rc == 3 { return "corrupted frame checksum"; }
    return "empty frame batch";
}

inline fn compute_checksum(gen: i64, frame_no: i64, page_val: i64) -> i64 {
    return sql_libsql_core::frame_checksum(gen, frame_no, page_val);
}

inline fn sync_replica(rep: ReplicaState&, frame_gen: i64, start_frame: i64, page_vals: const i64[:], csums: const i64[:], count: i64) -> SyncResult {
    if count <= 0 || count > page_vals.len || count > csums.len {
        return SyncResult { ok: false, rc: 4, new_frame: rep.applied_frame, applied: 0 };
    }
    if frame_gen != rep.generation {
        return SyncResult { ok: false, rc: 1, new_frame: rep.applied_frame, applied: 0 };
    }
    if start_frame != rep.applied_frame + 1 {
        return SyncResult { ok: false, rc: 2, new_frame: rep.applied_frame, applied: 0 };
    }
    var delta_sum: i64 = 0;
    for i in 0..count {
        let fno = start_frame + i;
        if sql_libsql_core::frame_checksum(frame_gen, fno, page_vals[i]) != csums[i] {
            return SyncResult { ok: false, rc: 3, new_frame: rep.applied_frame, applied: 0 };
        }
        delta_sum += page_vals[i];
    }
    rep.applied_frame = start_frame + count - 1;
    rep.page_sum += delta_sum;
    return SyncResult { ok: true, rc: 0, new_frame: rep.applied_frame, applied: count };
}

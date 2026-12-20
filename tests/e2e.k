import std;
import sql_libsql from "..";

fn main() {
    var rep = sql_libsql::ReplicaState { generation: 2, applied_frame: 0, page_sum: 0 };
    let vals:  i64[2] = [11, 22];
    let csums: i64[2] = [sql_libsql::compute_checksum(2, 1, 11), sql_libsql::compute_checksum(2, 2, 22)];
    let r = sql_libsql::sync_replica(rep, 2, 1, vals[..], csums[..], 2);
    assert(r.ok && r.new_frame == 2 && rep.page_sum == 33);

    let bad = sql_libsql::sync_replica(rep, 9, 3, vals[..], csums[..], 2);
    assert(!bad.ok && bad.rc == 1 && rep.applied_frame == 2);
    assert(sql_libsql::libsql_diagnostic(bad.rc) == "replica generation mismatch");

    var rep2 = sql_libsql::ReplicaState { generation: 1, applied_frame: 0, page_sum: 0 };
    let c1: i64[1] = [sql_libsql::compute_checksum(1, 1, 5)];
    let v1: i64[1] = [5];
    let r2 = sql_libsql::sync_replica(rep2, 1, 1, v1[..], c1[..], 1);
    assert(r2.ok && rep2.applied_frame == 1 && rep.applied_frame == 2);
    // diagnostic coverage
    assert(sql_libsql::libsql_diagnostic(0) == "ok");
    assert(sql_libsql::libsql_diagnostic(1) == "replica generation mismatch");
    assert(sql_libsql::libsql_diagnostic(2) == "non-contiguous frame number");
    assert(sql_libsql::libsql_diagnostic(3) == "corrupted frame checksum");
    assert(sql_libsql::libsql_diagnostic(99) == "empty frame batch");
    assert(sql_libsql::libsql_diagnostic(-1) == "empty frame batch");
    // edge coverage
    let e_emp = sql_libsql::sync_replica(rep, 2, 3, vals[..], csums[..], 0);
    assert(!e_emp.ok && e_emp.rc == 4);
    let e_gap = sql_libsql::sync_replica(rep, 2, 5, vals[..], csums[..], 1);
    assert(!e_gap.ok && e_gap.rc == 2);
    let bad_c: i64[1] = [0];
    let e_crc = sql_libsql::sync_replica(rep, 2, 3, v1[..], bad_c[..], 1);
    assert(!e_crc.ok && e_crc.rc == 3);
    print("E2E OK");
}

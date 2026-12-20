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
    print("E2E OK");
}

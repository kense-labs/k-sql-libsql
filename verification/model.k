import std;
import sql_libsql from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for gen in 1..3 {
        for sf in 1..3 {
            for cnt in 0..3 {
                for corrupt in 0..2 {
                    var rep = sql_libsql::ReplicaState { generation: 1, applied_frame: 0, page_sum: 0 };
                    let vals: i64[2] = [10, 20];
                    var csums: i64[2] = [
                        sql_libsql::compute_checksum(gen, sf, 10),
                        sql_libsql::compute_checksum(gen, sf + 1, 20),
                    ];
                    if corrupt == 1 { csums[0] += 1; }
                    let exp = cnt > 0 && gen == 1 && sf == 1 && corrupt == 0;
                    let r = sql_libsql::sync_replica(rep, gen, sf, vals[..], csums[..], cnt);
                    let want_sum = if cnt == 1 { 10 } else { 30 };
                    let post = if exp {
                        r.rc == 0 && rep.applied_frame == cnt && rep.page_sum == want_sum
                    } else {
                        r.rc > 0 && rep.applied_frame == 0 && rep.page_sum == 0
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}

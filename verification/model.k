import std;
import ipc_rpc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let szs = [0, 512, 2000];
    for alive in 0..2 {
        for inf in 0..4 {
            for si in 0..3 {
                let sz = szs[si];
                var ch = ipc_rpc::RpcChannel { peer_alive: alive == 1, in_flight: inf, max_in_flight: 2, max_payload: 1024, next_id: 1 };
                let exp = alive == 1 && sz <= 1024 && inf < 2;
                let r = ipc_rpc::call_request(ch, 1, sz);
                let post = if exp { r.rc == 0 && r.req_id == 1 && ch.in_flight == inf + 1 } else { r.rc > 0 && ch.in_flight == inf };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

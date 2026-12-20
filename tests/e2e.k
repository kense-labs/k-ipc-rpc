import std;
import ipc_rpc from "..";

fn main() {
    var ch = ipc_rpc::RpcChannel { max_in_flight: 2, .. };
    let r1 = ipc_rpc::call_request(ch, 1, 0);
    let r2 = ipc_rpc::call_request(ch, 2, 1024);
    assert(r1.ok && r1.req_id == 1 && r2.ok && r2.req_id == 2);

    ch.peer_alive = false;
    let dc = ipc_rpc::call_request(ch, 1, 16);
    assert(!dc.ok && dc.rc == 1);
    assert(ipc_rpc::rpc_diagnostic(dc.rc) == "IPC RPC peer disconnected");
    assert(ipc_rpc::rpc_diagnostic(2) == "payload exceeds IPC RPC frame limit");
    assert(ipc_rpc::rpc_diagnostic(99) == "too many in-flight IPC RPC requests");
    ch.peer_alive = true;
    let e2 = ipc_rpc::call_request(ch, 0, 16);
    assert(!e2.ok && e2.rc == 2);
    let e3 = ipc_rpc::call_request(ch, 1, 16);
    assert(!e3.ok && e3.rc == 3);
    print("E2E OK");
}

namespace ipc_rpc;

import std;
import .internal.ipc_rpc_core;

struct RpcChannel {
    peer_alive:    bool = true,
    in_flight:     i64  = 0,
    max_in_flight: i64  = 4,
    max_payload:   i64  = 1024,
    next_id:       i64  = 1,
}

struct RpcCall {
    ok:     bool = false,
    rc:     i64  = 0,
    req_id: i64  = 0,
}

inline fn rpc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "IPC RPC peer disconnected"; }
    if rc == 2 { return "payload exceeds IPC RPC frame limit"; }
    return "too many in-flight IPC RPC requests";
}

inline fn call_request(ch: RpcChannel&, method_id: i64, payload_bytes: i64) -> RpcCall {
    if !ch.peer_alive {
        return RpcCall { ok: false, rc: 1, req_id: 0 };
    }
    if method_id <= 0 || !ipc_rpc_core::payload_ok(payload_bytes, ch.max_payload) {
        return RpcCall { ok: false, rc: 2, req_id: 0 };
    }
    if ch.in_flight >= ch.max_in_flight {
        return RpcCall { ok: false, rc: 3, req_id: 0 };
    }
    let id = ch.next_id;
    ch.next_id += 1;
    ch.in_flight += 1;
    return RpcCall { ok: true, rc: 0, req_id: id };
}

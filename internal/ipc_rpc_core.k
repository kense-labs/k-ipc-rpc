namespace ipc_rpc_core;

import std;

inline fn payload_ok(bytes: i64, cap: i64) -> bool {
    return bytes >= 0 && bytes <= cap;
}

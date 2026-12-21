namespace linalg_lapack_core;

import std;
import math;

inline fn pivot_row(mat: const f64[64]&, n: i64, col: i64) -> i64 {
    var best = col;
    var best_v = abs(mat[(col * n + col) & 63]);
    for r in (col + 1)..n {
        let v = abs(mat[(r * n + col) & 63]);
        if v > best_v {
            best_v = v;
            best = r;
        }
    }
    return best;
}

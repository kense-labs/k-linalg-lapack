namespace linalg_lapack;

import std;
import math;
import .internal.linalg_lapack_core;

struct LapackSolution {
    ok:       bool   = false,
    rc:       i64    = 0,
    n:        i64    = 0,
    x:        f64[8] = [0.0; 8],
    residual: f64    = 0.0,
}

inline fn lapack_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid dimension"; }
    if rc == 2 { return "shape mismatch"; }
    return "singular matrix";
}

inline fn solve_system(a: const f64[:], b: const f64[:], n: i64) -> LapackSolution {
    if n < 1 || n > 8 {
        return LapackSolution { ok: false, rc: 1, .. };
    }
    if a.len != n * n || b.len != n {
        return LapackSolution { ok: false, rc: 2, .. };
    }
    var am:  f64[64] = [0.0; 64];
    var m:   f64[64] = [0.0; 64];
    var rhs: f64[8]  = [0.0; 8];
    for i in 0..a.len { let v = a[i]; am[i & 63] = v; m[i & 63] = v; }
    for i in 0..n { rhs[i] = b[i]; }

    for k in 0..n {
        let kn = k * n;
        let p = linalg_lapack_core::pivot_row(m, n, k);
        let pn = p * n;
        if abs(m[(pn + k) & 63]) < 1.0e-12 {
            return LapackSolution { ok: false, rc: 3, .. };
        }
        if p != k {
            for j in k..n {
                let tmp = m[(kn + j) & 63];
                m[(kn + j) & 63] = m[(pn + j) & 63];
                m[(pn + j) & 63] = tmp;
            }
            let tb = rhs[k];
            rhs[k] = rhs[p & 7];
            rhs[p & 7] = tb;
        }
        let mkk = m[(kn + k) & 63];
        for i in (k + 1)..n {
            let in_off = i * n;
            let factor = m[(in_off + k) & 63] / mkk;
            m[(in_off + k) & 63] = 0.0;
            for j in (k + 1)..n {
                m[(in_off + j) & 63] -= factor * m[(kn + j) & 63];
            }
            rhs[i] -= factor * rhs[k];
        }
    }

    var sol = LapackSolution { ok: true, rc: 0, n: n, .. };
    var i = n - 1;
    while i >= 0 {
        let in_off = i * n;
        var s = rhs[i & 7];
        for j in (i + 1)..n {
            s -= m[(in_off + j) & 63] * sol.x[j & 7];
        }
        sol.x[i & 7] = s / m[(in_off + i) & 63];
        i -= 1;
    }

    var max_res = 0.0;
    for r in 0..n {
        let rn = r * n;
        var ax = 0.0;
        for c in 0..n { ax += am[(rn + c) & 63] * sol.x[c]; }
        let err = abs(ax - b[r]);
        if err > max_res { max_res = err; }
    }
    sol.residual = max_res;
    return sol;
}

import std;
import math;
import linalg_lapack from "..";

fn main() {
    let a = [2.0, 1.0, 5.0, 7.0];
    let b = [11.0, 13.0];
    let s = linalg_lapack::solve_system(a[..], b[..], 2);
    assert(s.ok && s.rc == 0 && s.residual < 1.0e-10);
    assert(abs(s.x[0] - (64.0 / 9.0)) < 1.0e-10 && abs(s.x[1] - (-29.0 / 9.0)) < 1.0e-10);

    let sing = [1.0, 2.0, 2.0, 4.0];
    let bad = linalg_lapack::solve_system(sing[..], b[..], 2);
    assert(!bad.ok && bad.rc == 3);
    assert(linalg_lapack::lapack_diagnostic(bad.rc) == "singular matrix");

    let id = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0];
    let b3 = [3.0, -2.0, 5.0];
    let s2 = linalg_lapack::solve_system(id[..], b3[..], 3);
    assert(s2.ok && abs(s2.x[2] - 5.0) < 1.0e-12);

    let bad_dim = linalg_lapack::solve_system(a[..], b[..], 0);
    assert(!bad_dim.ok && bad_dim.rc == 1);
    assert(linalg_lapack::lapack_diagnostic(0) == "ok");
    assert(linalg_lapack::lapack_diagnostic(1) == "invalid dimension");
    let bad_len = linalg_lapack::solve_system(a[..], b[..], 3);
    assert(!bad_len.ok && bad_len.rc == 2);
    assert(linalg_lapack::lapack_diagnostic(2) == "shape mismatch");
    print("E2E OK");
}

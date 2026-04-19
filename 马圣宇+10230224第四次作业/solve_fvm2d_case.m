function out = solve_fvm2d_case(h, use_sparse, beta2, need_cond)

if nargin < 2
    use_sparse = true;
end
if nargin < 3
    beta2 = 0;
end
if nargin < 4
    need_cond = false;
end

t0 = cputime;
[A, b, grid] = build_fvm2d_system(h, use_sparse, beta2);
U = A \ b;
cpu_time = cputime - t0;

N = grid.N;
x = grid.x;
y = grid.y;
idx = grid.idx;

uh = zeros(N + 1, N + 1);

% Dirichlet boundaries.
uh(1, :) = cos(pi * y);
uh(:, 1) = cos(pi * x).';

% Unknown block i=1..N, j=1..N.
for j = 1:N
    for i = 1:N
        uh(i + 1, j + 1) = U(idx(i, j));
    end
end

[X, Y] = ndgrid(x, y);
ue = exact_u(X, Y);
err = uh - ue;
err_norm0 = h * norm(err(:), 2);

condA = NaN;
if need_cond
    if issparse(A)
        condA = condest(A);
    else
        condA = cond(A);
    end
end

out.h = h;
out.N = N;
out.use_sparse = use_sparse;
out.cpu_time = cpu_time;
out.A = A;
out.b = b;
out.uh = uh;
out.ue = ue;
out.err = err;
out.err_norm0 = err_norm0;
out.condA = condA;
out.x = x;
out.y = y;

end

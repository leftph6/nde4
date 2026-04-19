function [A, b, grid] = build_fvm2d_system(h, use_sparse, beta2)
% Assemble the linear system for
%   Delta u + 2*pi^2*u = 2*pi^2*x*y
% on [0,1]x[0,1] with
%   u(0,y)=cos(pi*y), u(x,0)=cos(pi*x),
%   du/dx(1,y)=y, du/dy(x,1)+beta2*u(x,1)=g2(x), g2(x)=x.

if nargin < 2
    use_sparse = true;
end
if nargin < 3
    beta2 = 0;
end

N = round(1 / h);
if abs(N * h - 1) > 1e-12
    error('h must satisfy 1/h is an integer.');
end
if N < 2
    error('N must be at least 2.');
end

x = linspace(0, 1, N + 1);
y = linspace(0, 1, N + 1);
m = N * N;

idx = @(i, j) (j - 1) * N + i;

if use_sparse
    A = spalloc(m, m, 7 * m);
else
    A = zeros(m, m);
end
b = zeros(m, 1);

% Interior nodes: i=1..N-1, j=1..N-1.
for j = 1:(N - 1)
    yj = y(j + 1);
    for i = 1:(N - 1)
        xi = x(i + 1);
        row = idx(i, j);

        A(row, row) = -4 / h^2 + 2 * pi^2;

        % Left neighbor (Dirichlet when i=1).
        if i == 1
            u_left = cos(pi * yj);
            b(row) = b(row) - (1 / h^2) * u_left;
        else
            A(row, idx(i - 1, j)) = 1 / h^2;
        end

        % Right neighbor (always unknown in this loop).
        A(row, idx(i + 1, j)) = 1 / h^2;

        % Bottom neighbor (Dirichlet when j=1).
        if j == 1
            u_down = cos(pi * xi);
            b(row) = b(row) - (1 / h^2) * u_down;
        else
            A(row, idx(i, j - 1)) = 1 / h^2;
        end

        % Top neighbor (always unknown in this loop).
        A(row, idx(i, j + 1)) = 1 / h^2;

        b(row) = b(row) + rhs_f(xi, yj);
    end
end

% Right boundary (excluding corner): du/dx(1,y)=y.
for j = 1:(N - 1)
    yj = y(j + 1);
    row = idx(N, j);
    A(row, idx(N, j)) = 3 / (2 * h);
    A(row, idx(N - 1, j)) = -4 / (2 * h);
    A(row, idx(N - 2, j)) = 1 / (2 * h);
    b(row) = yj;
end

% Top boundary (excluding corner): du/dy(x,1)+beta2*u(x,1)=g2(x), g2(x)=x.
for i = 1:(N - 1)
    xi = x(i + 1);
    row = idx(i, N);
    A(row, idx(i, N)) = 3 / (2 * h) + beta2;
    A(row, idx(i, N - 1)) = -4 / (2 * h);
    A(row, idx(i, N - 2)) = 1 / (2 * h);
    b(row) = xi;
end

% Top-right corner (i=N,j=N), obtained by PDE with ghost-point elimination.
% Right ghost: u(N+1,N)=u(N-1,N)+2*h*y_N.
% Top ghost  : u(N,N+1)=u(N,N-1)+2*h*(g2(x_N)-beta2*u(N,N)).
xi = x(N + 1);
yj = y(N + 1);
row = idx(N, N);
A(row, idx(N - 1, N)) = 2 / h^2;
A(row, idx(N, N - 1)) = 2 / h^2;
A(row, idx(N, N)) = -4 / h^2 - 2 * beta2 / h + 2 * pi^2;
b(row) = rhs_f(xi, yj) - 2 * yj / h - 2 * xi / h;

grid.N = N;
grid.h = h;
grid.x = x;
grid.y = y;
grid.idx = idx;

end

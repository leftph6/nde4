clear; clc; close all;

if ~isdeployed
    script_dir = fileparts(mfilename('fullpath'));
    if ~isempty(script_dir)
        cd(script_dir);
    end
end

beta2 = 0;                 % For this problem: du/dy(x,1)=x.
N_list = 50:30:200;        % N = 50,80,110,140,170,200
h_list = 1 ./ N_list;
N_dense_max = 80;          % Dense storage becomes too large for big N.

t_dense = NaN(size(N_list));
t_sparse = zeros(size(N_list));
err_sparse = zeros(size(N_list));

for k = 1:numel(N_list)
    h = h_list(k);

    if N_list(k) <= N_dense_max
        r_dense = solve_fvm2d_case(h, false, beta2);
        t_dense(k) = r_dense.cpu_time;
    end

    r_sparse = solve_fvm2d_case(h, true, beta2);

    t_sparse(k) = r_sparse.cpu_time;
    err_sparse(k) = r_sparse.err_norm0;
end

speedup = t_dense ./ t_sparse;
rate_err = [NaN, diff(log(err_sparse)) ./ diff(log(h_list))];

fprintf('Task 3: cputime comparison (dense vs sparse)\n');
fprintf('%8s %10s %14s %14s %12s\n', 'N', 'h', 't_dense(s)', 't_sparse(s)', 'speedup');
for k = 1:numel(N_list)
    if isnan(t_dense(k))
        fprintf('%8d %10.5f %14s %14.6e %12s\n', ...
            N_list(k), h_list(k), 'N/A', t_sparse(k), 'N/A');
    else
        fprintf('%8d %10.5f %14.6e %14.6e %12.4f\n', ...
            N_list(k), h_list(k), t_dense(k), t_sparse(k), speedup(k));
    end
end
fprintf('\n');

fprintf('Task 4: error table\n');
fprintf('%8s %10s %16s %12s\n', 'N', 'h', '||e_h||_{0,h}', 'order');
for k = 1:numel(N_list)
    fprintf('%8d %10.5f %16.8e %12.4f\n', ...
        N_list(k), h_list(k), err_sparse(k), rate_err(k));
end

T_time = table(N_list(:), h_list(:), t_dense(:), t_sparse(:), speedup(:), ...
    'VariableNames', {'N', 'h', 'cpu_dense', 'cpu_sparse', 'speedup'});
writetable(T_time, 'task3_cputime_table.csv');

T_err = table(N_list(:), h_list(:), err_sparse(:), rate_err(:), ...
    'VariableNames', {'N', 'h', 'err_norm0', 'order'});
writetable(T_err, 'task4_error_table.csv');

figure('Color', 'w');
mask_dense = ~isnan(t_dense);
loglog(h_list(mask_dense), t_dense(mask_dense), '-o', 'LineWidth', 1.6, 'MarkerSize', 7); hold on;
loglog(h_list, t_sparse, '-s', 'LineWidth', 1.6, 'MarkerSize', 7);
grid on;
xlabel('h');
ylabel('CPU time (s)');
legend('Dense matrix', 'Sparse matrix', 'Location', 'best');
title('Task 3: CPU time vs h (cputime)');
print(gcf, 'task3_cputime_loglog.png', '-dpng', '-r150');

figure('Color', 'w');
loglog(h_list, err_sparse, '-o', 'LineWidth', 1.6, 'MarkerSize', 7); hold on;
loglog(h_list, 0.2 * h_list.^2, '--', 'LineWidth', 1.2);
grid on;
xlabel('h');
ylabel('||u_h-u_*||_{0,h}');
legend('FVM error', 'O(h^2) reference', 'Location', 'best');
title('Task 4: Error vs h (loglog)');
print(gcf, 'task4_error_loglog.png', '-dpng', '-r150');

% Task 5: error surface at h=0.02.
r_show = solve_fvm2d_case(0.02, true, beta2);
[X, Y] = ndgrid(r_show.x, r_show.y);
figure('Color', 'w');
surf(X, Y, r_show.err, 'EdgeColor', 'none');
xlabel('x');
ylabel('y');
zlabel('u_h - u_*');
title('Task 5: Error surface at h=0.02');
colorbar;
view(38, 30);
print(gcf, 'task5_error_surface_h002.png', '-dpng', '-r150');

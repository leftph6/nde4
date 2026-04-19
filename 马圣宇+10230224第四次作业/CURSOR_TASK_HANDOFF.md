# Cursor 任务交接文档（第四次作业）

## 1) 任务背景与目标

- 原始目标：参考 `nde/cursor` 下往次作业结构，完成图片中的第四次作业（二维椭圆方程有限体积法）。
- 用户特别要求：使用 `cputime` 统计程序运行时间。
- 图片文件（题目截图）：
  - `/Users/mashengyu/.cursor/projects/Users-mashengyu-Desktop-homework/assets/4f40dcd305429305280033550d13eb5b-03d58643-46d1-4b0c-a97c-8915fedc830f.png`

## 2) 当前工作目录

- 主目录：
  - `/Users/mashengyu/Desktop/homework/nde/cursor/马圣宇+10230224第四次作业`
- 参考的历史作业目录：
  - `/Users/mashengyu/Desktop/homework/nde/cursor/马圣宇+10230224第二次作业`
  - `/Users/mashengyu/Desktop/homework/nde/cursor/马圣宇+10230224第三次作业`

## 3) 已完成文件清单

### 代码文件

- `build_fvm2d_system.m`
- `solve_fvm2d_case.m`
- `run_hw4_fvm2d.m`
- `exact_u.m`
- `rhs_f.m`

### 数据与图像输出

- `task3_cputime_table.csv`
- `task4_error_table.csv`
- `task3_cputime_loglog.png`
- `task4_error_loglog.png`
- `task5_error_surface_h002.png`

### 报告文件

- `report.tex`
- `report.pdf`（已编译成功，12 页）
- 编译副产物：`report.aux`, `report.log`

## 4) 已实现的数学/离散内容（对应题图）

- PDE: `Δu + 2π^2 u = 2π^2 x y`，区域 `[0,1]^2`
- 边界条件：
  - 左边：`u(0,y)=cos(πy)`（Dirichlet）
  - 下边：`u(x,0)=cos(πx)`（Dirichlet）
  - 右边：`∂u/∂x(1,y)=y`（Neumann）
  - 上边：`∂u/∂y(x,1)+β2 u(x,1)=g2(x)` 的通用实现，当前任务取 `β2=0, g2(x)=x`
- 右上角点采用 PDE + 幽灵点消去推导离散方程，并已写入报告与代码。

## 5) cputime 计时结果（当前机器）

来源：`task3_cputime_table.csv`

- N=50: dense=2.23s, sparse=0.16s, speedup=13.94
- N=80: dense=13.57s, sparse=0.07s, speedup=193.86
- N=110/140/170/200: dense 记为 N/A，sparse 分别 0.21/0.49/0.93/1.69s

说明：

- 当前代码中为了避免本机内存瓶颈，`run_hw4_fvm2d.m` 设置了 `N_dense_max = 80`，即普通全矩阵只在可行网格上计时；稀疏矩阵跑全范围 `N=50:30:200`。

## 6) 当前机器遇到的问题与处理

- 在受限环境启动 MATLAB 曾出现 OMP 共享内存权限问题（已通过非沙箱执行解决）。
- 当 dense 在大 N 上运行时容易导致挂起/内存压力，已通过限制 dense 范围处理。

## 7) 台式机（大内存）建议继续任务

你可以在台式机 Cursor 中让 agent 执行以下步骤：

1. 打开目录：`.../马圣宇+10230224第四次作业`
2. 先执行当前脚本确认可复现：
   - `matlab -batch "run('.../run_hw4_fvm2d.m')"`
3. 如需“完整 dense vs sparse 全范围比较”：
   - 将 `run_hw4_fvm2d.m` 中 `N_dense_max = 80` 改为 `200`（或更大）
   - 重新运行并更新 `task3_cputime_table.csv`、`task3_cputime_loglog.png`、`report.tex` 中题3表格/结论
4. 如需扩展精度实验：
   - 可将 `N_list` 扩展到更细网格（如到 260/320），更新误差阶与图
5. 重新编译报告：
   - `xelatex report.tex`
   - `xelatex report.tex`

## 8) 关键脚本说明（给下一个 agent）

- `run_hw4_fvm2d.m`
  - 总控脚本，完成题3/题4/题5；
  - 计时使用 `cputime`；
  - 输出 CSV 与 PNG；
  - 生成 `h=0.02` 的误差曲面。
- `solve_fvm2d_case.m`
  - 单个网格求解封装；
  - 支持 `use_sparse` 开关（true/false）；
  - 返回误差范数、解矩阵、CPU 时间等。
- `build_fvm2d_system.m`
  - 核心矩阵组装；
  - 内点五点格式 + 右/上边界二阶单边差分；
  - 含右上角特殊方程。

## 9) 复核清单（迁移后建议逐项打勾）

- [ ] MATLAB 在新机器可无报错运行 `run_hw4_fvm2d.m`
- [ ] `task3_cputime_table.csv` 成功更新
- [ ] `task4_error_table.csv` 成功更新
- [ ] 三张图成功更新
- [ ] `report.pdf` 重新编译成功
- [ ] 报告中题3结论与新机器数据一致

## 10) 给台式机 Cursor 的建议提示词（可直接复制）

```text
请接手这个目录下的第四次作业：/Users/mashengyu/Desktop/homework/nde/cursor/马圣宇+10230224第四次作业

目标：
1) 保持当前有限体积离散框架不变；
2) 使用 cputime 完整比较 dense 与 sparse 在 N=50:30:200 的运行时间；
3) 在大内存机器上把 dense 全范围跑完（如可行）；
4) 同步更新 CSV、图和 report.tex，并重新编译 report.pdf。

请先阅读 CURSOR_TASK_HANDOFF.md，再执行。
```


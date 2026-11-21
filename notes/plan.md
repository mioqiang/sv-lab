# 本周任务（2026-11-16 修订）

> 上周 11-10 完成了 T1 主体 + 对照版，已提交（`26d9eef`）。
> 按周表 11.16–11.22 是 W8（SVA），但实际进度还在 W5 尾巴 / W6 开头，
> 所以**本周不做 SVA**，先补三件：T2、时序 DUT（计数器）、T3 资源记录。
> 工具链见 `notes/toolchain.md`。

## 本周目标（按顺序，做完一个再下一个）

| 优先级 | 任务 | 时间 | 验收 |
|---|---|---|---|
| **P0（今天）** | T2：`class Stim` 接入 TB | 60 min | ① 句柄实验两个现象 ② `mux2_tb_class` 用 8 个 `Stim` 对象跑出 `TEST PASSED` ③ 句柄共享断言 |
| **P1（本周内）** | 4 位计数器（时序 DUT） | 90 min | 同步复位 + 使能；TB 用 `interface + cb + $error`；复位后为 0、计数到 15 回绕、使能为 0 保持；`TEST PASSED` |
| **P2（周末）** | T3：Vivado 资源记录 | 90 min | `sv-lab\vivado\mux2\` 副本综合通过；LUT / FF / IO 写进 `notes/` |
| 可选 | 4-16 译码器（组合） | 30 min | 套 T1 模板，`TEST PASSED` |

> 进度：P0 ✅、P1 ✅（2026-11-17）；P2（T3 资源记录）留周六。
> 本周剩余：今晚 FIFO 语法预演（20 min）+ 周六 T3（90 min），有空再补译码器。

## 今天（周一晚）：T2

### A. 句柄实验（15 min）

文件：`sv-lab\demo\t2_class_probe.sv`（独立文件，不碰 mux2）

- `a = new(1); b = a; b.n = 2;` → 打印 a、b 都是 2（句柄共享，不是对象复制）
- `c` 只声明不 `new`，调方法 → XSim 运行时报错并中止：
  `Accessing non-static members of a null object is not allowed.`（退出码仍是 0）

坑：过程块里的声明必须放在所有语句之前；句柄声明放模块级最省事。

### B. `class Stim` 接进 TB（45 min）

文件：

```text
sv-lab\mux2\mux2_stim.sv       ← class Stim（文件作用域，XSim 跨文件可见）
sv-lab\mux2\mux2_tb_class.sv   ← module mux2_tb_class
```

- `Stim`：`logic a,b,sel`；`new(a=0,b=0,sel=0)`（`this.a = a`）；`exp_out()`；`print()`
- TB：`Stim s[8]`，第一个 for 创建 8 个对象，第二个 for 驱动 → `@(cb)` → `check`
- 句柄共享：`Stim t = s[0]; t.sel = ~t.sel;` 后断言 `s[0].sel` 也变了

命令（class 文件放 TB 前面）：

```powershell
$bin = 'D:\Vivado2024.2\Vivado\2024.2\bin'
cd C:\Users\jyd10\Desktop\question\sv-lab\mux2
& "$bin\xvlog.bat" -sv mux2.v mux2_if.sv mux2_stim.sv mux2_tb_class.sv
& "$bin\xelab.bat" -sv mux2_tb_class -s sim_mux2_class
& "$bin\xsim.bat" sim_mux2_class -runall
```

## 计数器（P1）要提前想的三件事

1. 复位：要几个沿？TB 怎么用 `cb.rst <= 1` 驱动、什么时候释放？
2. 采样：复位释放后的第几个沿开始检查？
3. 期望值：TB 里用一个本地变量模拟计数器，还是直接用 `(prev + 1) % 16`？

## 顺延说明

- SVA（W8）→ 等有 FIFO 之后再做，否则没有合适的 DUT 写属性
- FIFO / driver / monitor / scoreboard → 下周

## 下周（11.23–11.29）：同步 FIFO

| 时间 | 任务 | 验收 |
|---|---|---|
| 周一/二 | FIFO RTL：参数化同步 FIFO（`WIDTH` / `DEPTH`，先进计数法） | 综合/仿真能跑；空满标志正确 |
| 周三/四 | TB 结构：driver（task 封装写/读）+ monitor（采样）+ scoreboard（queue 参考模型） | 每一笔写入都能在读出侧对上 |
| 周五/周末 | 定向场景：填满 → full、读空 → empty、同时读写、指针回绕 | `TEST PASSED`，≥3 条 `$error` |
| 有余力 | 用 `class` 封装 transaction / driver | 能说清句柄与 scoreboard 的关系 |

## 本周不做

1. UVM、覆盖率数字分析
2. PS 侧软件开发（Vitis / 裸机 C）
3. 真实 OpenROAD / OpenSTA 报告适配
4. 回头迭代 Tcl 解析器

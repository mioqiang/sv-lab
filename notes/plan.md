# 当前任务（2026-11-10 修订）

> 上一版是 2026-11-03 的 T1/T2/T3。T1 主体已在 11-10 跑通（`TEST PASSED`，8/8）。
> 本周定为 **SV 验证为主，FPGA 放周末**（FPGA 侧已经上板验证过）。
> 工具链前提见 `notes/toolchain.md`：本地只有 XSim，三步命令必须 `-sv`。

## 状态

| 项 | 状态 |
|---|---|
| `mux2_if.sv`（interface + clocking + modport） | ✅ |
| `mux2_tb.sv`（clocking 驱动/采样 + 8 组穷举 + `$error` 自检 + `$finish`） | ✅ `TEST PASSED`，无 `Error:` |
| 三步命令（`xvlog` → `xelab` → `xsim`） | ✅ |
| T1 对照版（不用 clocking block） | ❌ ← 今天 P0 |
| 提交 | ❌ ← 今天 P0 |
| T2 `class Stim` | ❌ ← 明天 P1 |
| T3 Vivado 资源记录 | ⏸ 周末（已上板，缺仓库内可复现记录） |

## 本周（11.10–11.16）

| 优先级 | 任务 | 时间 | 验收 |
|---|---|---|---|
| **P0** | T1 收尾：`mux2_tb_nocb.sv` 对照版 | 40 min | 同一组 8 向量；`@(posedge clk)` + 阻塞赋值驱动；沿后**立刻读**与 `#1` **再读**各打一次，log 里能看到两次不一致；文件头注释写清"差在哪一拍" |
| **P0** | 提交 | 20 min | commit 含 `mux2/`、`demo/`、`notes/` |
| **P1** | T2：`class Stim`（第 5 章 5.1–5.3） | 60 min | 激励封装成 `class Stim`，TB 里 `new` + 调用；能说清 `Stim b = a` 改 `b` 后 `a` 是否可见、null 句柄报什么错 |
| **P2** | W6 补课：4-16 译码器或参数化 MUX（二选一） | 60 min | 套 T1 的 `interface + cb + check` 模板，`TEST PASSED` |
| **P3（周末）** | T3：资源记录 | 90 min | `sv-lab\vivado\mux2\` 副本综合通过；把 LUT / FF / IO 写进 `notes/`（已上板，这步只为留可复现记录） |

## T1 对照版（P0）要点

- **不要**简单把 `cb.` 删掉——那只会得到"时好时坏"的结果，不能当证据。
- 要**故意在沿后立刻采样**：

  ```text
  @(posedge clk);
  用阻塞赋值驱动 a/b/sel;
  立刻读 ifc.out -> 存到 v_now;
  #1;
  再读 ifc.out -> 存到 v_later;
  把 v_now / v_later 都打印出来;
  ```

- 预期：同一组向量下 `v_now != v_later`（或检查结果不稳定），这正是 clocking block 用
  `#1step` 消掉的东西。
- 文件头注释写两句：为什么不用 cb 会差一拍；cb 的 `#1step` 把采样点钉在沿前。

## 命令模板

```powershell
$bin = 'D:\Vivado2024.2\Vivado\2024.2\bin'
cd C:\Users\jyd10\Desktop\question\sv-lab\mux2
& "$bin\xvlog.bat" -sv mux2.v mux2_if.sv mux2_tb.sv
& "$bin\xelab.bat" -sv mux2_tb -s sim_mux2          # 若有 timescale 混用，加 --timescale 1ns/1ps
& "$bin\xsim.bat" sim_mux2 -runall
```

## 本周不做

1. UVM（W15 再说）、覆盖率的"数字分析"（第 9 章）
2. PS 侧软件开发（Vitis / 裸机 C），除非板子手册要求
3. 真实 OpenROAD / OpenSTA 报告适配（W18）
4. 回头迭代 Tcl 解析器

## 待确认

- FPGA 上板用的是 AC880 板子吗？工程建在哪个目录（AC880 原件还是别处）？
  **以后一律在 `sv-lab\vivado\` 的副本上做**，不再打开 AC880 原件。
- 周末 T3 是只记资源，还是顺带做一次实现后的时序报告（WNS）？

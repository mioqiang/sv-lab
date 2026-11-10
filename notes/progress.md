# SV / FPGA 进度（2026-11-10）

## 时间线

| 时间 | 内容 | 状态 |
|---|---|---|
| 2026.10.12–10.25 | Tcl：日志/时序报告解析器 v1（`tcl-practice` 仓库） | **完成**：53 条断言、9 条格式变体、批量 + CSV、`parser-design.md` |
| 2026.10 中下旬起 | SystemVerilog 语法学习 | 进行中 |
| 2026.11 初 | 《SystemVerilog 验证：测试平台编写指南》第 1–4 章 | **读完**：interface / modport / clocking block / program / 竞争与 race |
| 2026.11.03–11.09 | FPGA 开发学习：Vivado 流程 + **上板验证**（SV 暂停） | 已上板（工程位置/板卡细节待补） |
| 2026.11.10 | T1 主体：`mux2_if.sv` + `mux2_tb.sv` | **完成**：`TEST PASSED`，8/8 向量；clocking 驱动/采样 + `$error` 自检 + `$finish` |

## 已经具备的能力

- `interface` + `modport` 分方向（DUT 侧 input、TB 侧 output）
- `clocking block`：用 `cb.xxx <=` 驱动、`@(cb)` 对齐、`#1step` 采样；
  能解释"驱动在沿上生效、下一个沿采到的是这一拍"（`demo/demo_clocking_probe2.sv` 实测）
- 自检 TB 骨架：`function` 算期望 + `task check()` 里 `$error` 计数 + 末尾 `$fatal` / `$finish`
- `class` 基础（句柄 vs 对象、`new()`、方法）——还没用在 TB 里
- XSim 三步（`xvlog` → `xelab` → `xsim`），知道 timescale 必须一致（否则 43-4099）
- 知道 `$error` 不终止、`$fatal` 终止，但 **`xsim` 退出码恒为 0**，验收要看 log 文本

## 下一段要补的

1. **T1 对照版**（不用 clocking block）——把"差一拍"讲清楚，这是 T1 最后一项验收
2. **T2**：第 5 章 5.1–5.3，把激励封装成 `class Stim`
3. **W6 补课**：译码器 / 计数器 / 移位寄存器，套 T1 的 TB 模板
4. **T3**（周末）：`sv-lab\vivado\mux2\` 副本综合，记录 LUT / FF / IO——已上板，这次只是
   在仓库里留一份可复现记录

## 与周表的对照

按周表，11.09–11.15 已是 W7（TB 结构：driver / monitor / scoreboard）。
实际进度停在 W5 的 RTL 交付前段（只完成 `mux2`），W6 的 FSM/FIFO 还没开始。
策略：**不再往前读理论**，用 `mux2` 这套 `interface + clocking + $error` 模板快速补齐
2–3 个小模块（译码器 / 计数器 / 移位寄存器），FIFO 的 driver/scoreboard 留到下周。

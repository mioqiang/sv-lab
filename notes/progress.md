# SV / FPGA 进度（2026-11-17）

## 时间线

| 时间 | 内容 | 状态 |
|---|---|---|
| 2026.10.12–10.25 | Tcl：日志/时序报告解析器 v1（`tcl-practice` 仓库） | **完成**：53 条断言、9 条格式变体、批量 + CSV、`parser-design.md` |
| 2026.10 中下旬起 | SystemVerilog 语法学习 | 进行中 |
| 2026.11 初 | 《SystemVerilog 验证：测试平台编写指南》第 1–4 章 | **读完**：interface / modport / clocking block / program / 竞争与 race |
| 2026.11.03–11.09 | FPGA 开发学习：Vivado 流程 + **上板验证**（SV 暂停） | 已上板（工程位置/板卡细节待补） |
| 2026.11.10 | T1 主体：`mux2_if.sv` + `mux2_tb.sv` | **完成**：`TEST PASSED`，8/8 向量；clocking 驱动/采样 + `$error` 自检 + `$finish` |
| 2026.11.17 | T2：`class Stim` + `mux2_tb_class.sv` | **完成**：`TEST PASSED` 8/8；句柄共享、null 句柄报错均已实测 |
| 2026.11.17 | P1：4 位计数器 + `counter_tb` | **完成**：`TEST PASSED`；复位 / 计数 0–15 / 回绕 / 保持；第一次处理时序 DUT 的控制信号延迟 |
| 2026.11.24 | 同步 FIFO v1 + `fifo_tb` | **完成**：`TEST PASSED`；复位 / 写 3 读 3 / 写满 16（`full`）/ 读空 16（`empty`）；26 条断言；踩过"TB 输入未初始化 = X → case 落 default"的坑 |
| 2026.11.25 | FIFO 验证环境：scoreboard + 随机 + SVA | **完成**：queue 参考模型逐笔比对；200 拍随机读写；5 条并发断言（count 范围 / 满写 / 空读 / 指针守卫）；`TEST PASSED` |
| 2026.11.27 | FIFO 覆盖率 + 双 clocking block | **完成**：covergroup 4 个 coverpoint 跑到 100%（`xcrg` 报告出数）；driver 用 `cb`、monitor 用 `cb_mon`；`TEST PASSED` |

## 已经具备的能力

- `interface` + `modport` 分方向（DUT 侧 input、TB 侧 output）
- `clocking block`：用 `cb.xxx <=` 驱动、`@(cb)` 对齐、`#1step` 采样；
  能解释"驱动在沿上生效、下一个沿采到的是这一拍"（`demo/demo_clocking_probe2.sv` 实测）
- 自检 TB 骨架：`function` 算期望 + `task check()` 里 `$error` 计数 + 末尾 `$fatal` / `$finish`
- `class`：句柄 vs 对象、`new()` / `this.`、方法；已在 `mux2_tb_class` 里用 8 个 `Stim` 对象跑通 TB
- XSim 三步（`xvlog` → `xelab` → `xsim`），知道 timescale 必须一致（否则 43-4099）
- 知道 `$error` 不终止、`$fatal` 终止，但 **`xsim` 退出码恒为 0**，验收要看 log 文本

## 下一段要补的

1. **覆盖率**：covergroup 跑通，至少覆盖 `full` / `empty` / 同时读写 / 指针回绕
2. **结构重构**：driver 用 `cb`、monitor 用 `cb_mon`（双 clocking block），把"驱动/监控"彻底分开
3. **T3**（周末）：Vivado 资源记录，LUT / FF / IO 进 `notes/`
4. 下一个模块：FSM（序列检测）或参数化 FIFO 边界（非 2 的幂深度）

## 与周表的对照

按周表，11.16–11.22 已是 W8（SVA）。实际进度还在 W5 尾巴 / W6 开头：只完成 `mux2`，
FSM/FIFO 未开始，所以 SVA 顺延。
策略：**不再往前读理论**，用 `mux2` 这套 `interface + clocking + $error` 模板补齐
计数器 / 译码器 / 移位寄存器，FIFO 的 driver/scoreboard 留到下周。

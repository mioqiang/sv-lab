# 本周任务（2026-11-23 修订）

> 上周收口：T1（mux2 clocking TB）、T2（class Stim）、P1（4 位计数器）。
> 本周主线：**同步 FIFO**（RTL → 最小 TB → 定向场景 → scoreboard）。
> T3（Vivado 资源记录）顺延到周末 11-28/29；SVA 继续往后放。

## 今晚（周一）：补知识

1. 提交两个 FIFO 语法探针
2. 读：第 2 章"数组 / 队列"、第 3 章"always_ff / case"
3. 自测 8 题（见对话），答案明天开始前过一遍
4. 重读 `counter_tb.sv` 的时序部分（控制信号晚一拍）

## 明天（周二）：带着写

| 检查点 | 内容 | 时间 |
|---|---|---|
| CP1 | 端口 + 参数 + 声明，`xvlog -sv fifo.sv` 单编 | 20 min |
| CP2 | `full` / `empty` / `dout` 三个 assign | 15 min |
| CP3 | `always_ff` 复位分支 | 20 min |
| CP4 | 读写 + `count` 更新 | 20 min |
| CP5 | `fifo_if.sv` | 15 min |
| CP6 | TB：复位 + 写 1 读 1 | 30 min |
| CP7 | TB：写 3 读 3，`TEST PASSED` | 30 min |
| CP8 | 提交 | 5 min |

## 本周剩余

| 优先级 | 任务 | 时间 | 验收 |
|---|---|---|---|
| P1 | queue scoreboard | 60 min | 每笔写入在读出侧对上 |
| P1 | 定向场景补全 | 90 min | ≥4 条 `$error` |
| P2（周末） | T3 资源记录 | 90 min | LUT/FF/IO 进 `notes/` |

## FIFO v1 规格

- 参数：`WIDTH=8`、`DEPTH=16`
- 端口：`clk, rst, wr_en, rd_en, din[WIDTH-1:0]` → `dout[WIDTH-1:0], full, empty`
- `AW = $clog2(DEPTH)`；`count` 用 `[AW:0]`（0..DEPTH 需要 17 个值）
- `full = (count == DEPTH)`；`empty = (count == 0)`
- v1 用组合读：`assign dout = mem[rptr];`
- 写：`wr_en && !full`；读：`rd_en && !empty`；同时读写时 `count` 不变

## 关键时序

- 控制信号（rst / wr_en / rd_en）晚一拍被 DUT 看到
- 组合读的 `dout` 在"读沿前"有效，读之后指针才前进
- 写的时候 `wr_en` 要一直保持，`din` 每拍换

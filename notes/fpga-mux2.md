# mux2 综合资源（2026-11-28）

- 工具：Vivado ML 2024.2
- 器件：xc7z020clg484-2（Zynq-7020）
- 工程：`sv-lab\vivado\mux2\mux2.xpr`（AC880 `mux2` 的副本，原件只读）
- 设计：`assign out = (sel == 0) ? a : b;`
- 源码：`mux2.srcs\sources_1\new\mux2.v`

## 资源

| 资源 | 数量 | 依据 |
|---|---|---|
| LUT | 1 | `get_cells -hier -filter {REF_NAME =~ LUT*}` → 1（一个 LUT3 实现 2:1 mux） |
| FF | 0 | `REF_NAME =~ FD*` → 0；`Report Utilization` 不列零项 |
| IO | 4 | 顶层端口 a / b / sel / out |

## 说明

- 纯组合设计、无时钟，因此也没有 BUFG。
- IO 用顶层端口数：综合阶段不插入 IOB 原语（IBUF/OBUF 在实现的 `opt_design` 才出现），
  所以 `get_cells ... IOB*` 为 0 是正常的。
- 原件 `D:\Vivado2024.2\AC880\mux2\mux2.xpr` 未被打开或修改（时间戳仍是 2026-11-02）。

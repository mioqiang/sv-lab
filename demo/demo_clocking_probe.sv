`timescale 1ns/1ps
// 探针：clocking block 的驱动到底什么时候生效、采样到底拿到哪个值
// 编译: xvlog -sv demo_clocking_probe.sv
// 细化: xelab -sv demo_clocking_probe -s probe_cb --timescale 1ns/1ps
// 仿真: xsim probe_cb -runall
interface pr_if(input logic clk);
    logic d;          // TB 驱动
    logic q;          // DUT 侧输出，这里用 assign 模拟"组合逻辑"
    assign q = d;

    clocking cb @(posedge clk);
        default input #1step output #0;
        output d;
        input  q;
    endclocking
endinterface

module demo_clocking_probe;
    logic clk = 0;
    always #5 clk = ~clk;

    pr_if ifc(clk);

    initial begin
        $display("t=%0t  start            : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        ifc.cb.d <= 1'b0;                       // 在 t=0 驱动
        $display("t=%0t  drive 0 (t=0)    : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        @(ifc.cb);                              // 第一个沿 t=5
        $display("t=%0t  after edge1      : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        ifc.cb.d <= 1'b1;                       // 在 t=5 这个沿上驱动
        $display("t=%0t  drive 1 (t=5)    : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        @(ifc.cb);                              // 第二个沿 t=15
        $display("t=%0t  after edge2      : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        #1;
        $display("t=%0t  edge2 + 1ns      : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        @(ifc.cb);                              // 第三个沿 t=25
        $display("t=%0t  after edge3      : d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);
        $finish;
    end
endmodule

`timescale 1ns/1ps
// 探针 2：驱动到底在"沿上"生效，还是"下一个沿"生效？
interface pr2_if(input logic clk);
    logic d;
    logic q;
    assign q = d;

    clocking cb @(posedge clk);
        default input #1step output #0;
        output d;
        input  q;
    endclocking
endinterface

module demo_clocking_probe2;
    logic clk = 0;
    always #5 clk = ~clk;

    pr2_if ifc(clk);

    initial begin
        ifc.cb.d <= 1'b0;
        @(ifc.cb);                                  // t=5
        $display("t=%0t edge1:                d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        ifc.cb.d <= 1'b1;                           // 在 t=5 这个沿上驱动 1
        $display("t=%0t right after drive 1:  d=%b q=%b", $time, ifc.d, ifc.q);

        #4;                                         // t=9，两个沿的中间
        $display("t=%0t mid-cycle (t=9):      d=%b q=%b cb.q=%b  <-- 关键", $time, ifc.d, ifc.q, ifc.cb.q);

        @(ifc.cb);                                  // t=15
        $display("t=%0t edge2:                d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);

        #1;
        $display("t=%0t edge2 + 1ns:          d=%b q=%b cb.q=%b", $time, ifc.d, ifc.q, ifc.cb.q);
        $finish;
    end
endmodule

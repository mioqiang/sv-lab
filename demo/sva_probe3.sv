interface pif(input logic clk);
    logic rst;
    logic [3:0] v;
endinterface

module psub(input logic clk, input logic rst, output logic [3:0] v);
    always_ff @(posedge clk) begin
        if (rst) v <= '0;
        else     v <= v + 1'b1;
    end
endmodule

module sva_probe3;
    logic clk = 0;
    always #5 clk = ~clk;

    pif ifc(clk);
    psub dut(.clk(clk), .rst(ifc.rst), .v(ifc.v));

    property p_small;
        @(posedge clk) disable iff (ifc.rst) (dut.v < 4'd3);
    endproperty

    ap_small : assert property (p_small)
        else $error("v too big: %0d", dut.v);

    initial begin
        ifc.rst = 1'b1;
        repeat (2) @(posedge clk);
        @(negedge clk); ifc.rst = 1'b0;
        repeat (10) @(posedge clk);
        $finish;
    end
endmodule

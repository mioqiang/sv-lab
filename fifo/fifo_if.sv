interface fifo_if(input logic clk);
    logic rst, wr_en, rd_en;
    logic full, empty;
    logic [7:0] din, dout;

    clocking cb @(posedge clk);
        default input #1step output #0;
        output rst, din, wr_en, rd_en;
        input full, empty, dout;
    endclocking

    clocking cb_mon @(posedge clk);
        default input #1step;
        input rst, wr_en, rd_en, din, dout, full, empty;
    endclocking

    modport TB(clocking cb, clocking cb_mon);
endinterface
// 这版不需要 DUT modport，TB 里按名字连 dut(.rst(ifc.rst), ...) 就行
interface counter_if(input logic clk);
    logic rst,en;
    logic [3:0] q;

    clocking cb @(posedge clk);
        default input #1step output #0;
        output rst, en;
        input q;
    endclocking

    modport DUT (
        input rst,en,
        output q
    );
    modport TB (
        clocking cb
    );   
endinterface
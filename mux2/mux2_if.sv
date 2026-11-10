interface mux2_if(input logic clk);
    logic a,b,sel,out;

    clocking cb @(posedge clk);
        default input #1step output #0;
        output a,b,sel;
        input out;
    endclocking

    modport DUT (
    input a,b,sel,
    output out
    );
    modport TB (
    clocking cb
    );

endinterface

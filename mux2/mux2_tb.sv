module mux2_tb;
    logic clk;

    initial 
    clk = 0;
    always #5 clk = ~clk ;


    mux2_if ifc(clk);
    mux2 dut(.a(ifc.a), .b(ifc.b),
        .sel(ifc.sel), .out(ifc.out)
    );

    function automatic logic exp_out(input logic a, b, sel);
        return (sel == 1'b0) ? a : b;
    endfunction

    int err_cnt = 0;
    task automatic check(input logic exp, act, input string tag);
        if (exp !== act) begin
            $error("%s: exp=%b ; act=%b @%0t", tag, exp, act, $time);
            err_cnt++;
        end
    endtask 

    initial begin
        logic [2:0] cur;
        ifc.cb.a <= 1'b0; ifc.cb.b <= 1'b0; ifc.cb.sel <= 1'b0;
        @(ifc.cb);
        for (int i = 0; i < 8; i++) begin
            cur = i[2:0];
            ifc.cb.a <= cur[0]; ifc.cb.b <= cur[1]; ifc.cb.sel <= cur[2];
            @(ifc.cb);
            check(exp_out(cur[0],cur[1],cur[2]), ifc.cb.out, 
                  $sformatf("cur = %03b,act = %0b", cur, ifc.cb.out));
        end
        if (err_cnt == 0) $display("TEST PASSED");
        else    $fatal(1,"TEST FAILED: %0d error(s)",err_cnt);
        $finish;
    end
endmodule

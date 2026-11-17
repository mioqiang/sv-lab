module mux2_tb_class;
    logic clk;

    initial 
    clk = 0;
    always #5 clk = ~clk ;


    mux2_if ifc(clk);
    mux2 dut(.a(ifc.a), .b(ifc.b),
        .sel(ifc.sel), .out(ifc.out)
    );

 Stim s[8];

    int err_cnt = 0;
    task automatic check(input logic exp, act, input string tag);
        if (exp !== act) begin
            $error("%s: exp=%b ; act=%b @%0t", tag, exp, act, $time);
            err_cnt++;
        end
    endtask 

    initial begin
        for(int i = 0; i < 8; i++)
            s[i]=new(i[0],i[1],i[2]);
        
        ifc.cb.a <= 1'b0; ifc.cb.b <= 1'b0; ifc.cb.sel <= 1'b0;
        @(ifc.cb);
        for (int i = 0; i < 8; i++) begin
            ifc.cb.a <= s[i].a;
            ifc.cb.b <= s[i].b;
            ifc.cb.sel <= s[i].sel;
            @(ifc.cb);
            check(s[i].exp_out(), ifc.cb.out, $sformatf("i=%0d", i));
        end
        if (err_cnt == 0) $display("TEST PASSED");
        else    $fatal(1,"TEST FAILED: %0d error(s)",err_cnt);
        $finish;
    end
endmodule

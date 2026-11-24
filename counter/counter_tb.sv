// ============================================================
// counter_tb —— 4 位同步复位计数器的自检 TB
//
// 结构：interface + clocking block + function/task 自检
//
// 时序要点（实测，和 mux2 组合 DUT 的关键差别）：
//   1) cb.xxx <= v 的驱动落在时钟沿上（NBA 区）；而 always_ff 在沿前
//      （preponed）采样。所以 DUT 在"驱动落地后的下一个沿"才用上新值，
//      q 再下一个沿才被 #1step 采到。
//   2) 因此复位要等 3 个沿才检查 q==0：
//        5ns  驱动落地（DUT 沿前看到的还是 x）
//        15ns DUT 采到 rst=1，q<=0
//        25ns TB 才采到 q=0
//   3) en=0 同理：写下的那个沿 DUT 仍按 en=1 多计一次，
//      所以 hold 阶段先等一拍把稳定值记进 hold_val，再比较。
//
// 断言覆盖：
//   reset : 复位后 q==0
//   count : 0..15 逐值检查（16 次）
//   wrap  : 15 之后回绕到 0
//   hold  : en=0 后 q 连续 2 拍不变
// ============================================================
module counter_tb;
    logic clk;
    initial clk = 0;
    always #5 clk=~clk;

    counter_if ifc(clk);
    counter dut(.clk(clk), .rst(ifc.rst), 
            .en(ifc.en), .q(ifc.q));
    
    int err_cnt = 0;
    logic [3:0] hold_val;
    task automatic check (input logic [3:0] exp, input logic [3:0] act, input string tag);
            if(exp !== act) begin
                $error("%s: exp=%0d act=%0d @%0t", tag, exp, act, $time);
                err_cnt++;    
            end
    endtask

    initial begin
// 复位：cb.rst <= 1，等 3 个沿（见文件头时序要点），检查 q == 0        
        ifc.cb.rst <= 1'b1; ifc.cb.en <= 1'b0;
        repeat (3) @(ifc.cb);
        check(4'd0, ifc.cb.q, "reset");
// 计数：释放复位、en=1，逐拍检查 q 从 0 走到 15
        ifc.cb.rst <= 1'b0; ifc.cb.en <= 1'b1;
        for(int i = 0; i < 16; i++) begin
        @(ifc.cb);
        check(i[3:0], ifc.cb.q, $sformatf("count %0d",i));
        end
// 回绕：15 之后下一拍必须是 0
        @(ifc.cb);
        check(4'd0, ifc.cb.q, "wrap");
// 保持：en=0 两拍，q 不变
        ifc.cb.en <= 1'b0;
        @(ifc.cb);
        hold_val = ifc.cb.q;
        repeat (2) @(ifc.cb);
        check(hold_val, ifc.cb.q, "hold");

        if(err_cnt == 0)
            $display("TEST PASSED");
        else
            $fatal(1, "TEST FAILED: %0d error(s)", err_cnt);
        $finish;
    end
endmodule
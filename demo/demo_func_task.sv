`timescale 1ns/1ps
// 教学演示：function 与 task 的分工
// 编译: xvlog -sv demo_func_task.sv
// 细化: xelab -sv demo_func_task -s demo1
// 仿真: xsim demo1 -runall
module demo_func_task;

    int err_cnt = 0;

    // ---------- function：纯计算，调用即返回，必须返回值 ----------
    function automatic logic exp_out(input logic a, input logic b, input logic sel);
        return (sel == 1'b0) ? a : b;
        // 等价写法: exp_out = (sel == 1'b0) ? a : b;
    endfunction

    // ---------- task：可以耗时间、可以改外部变量、没有返回值 ----------
    task automatic check(input logic exp, input logic act, input string tag);
        if (exp !== act) begin
            $error("%s: exp=%b act=%b @%0t", tag, exp, act, $time);
            err_cnt++;
        end else begin
            $display("%s: exp=%b act=%b  OK", tag, exp, act);
        end
    endtask

    initial begin
        check(1'b1, exp_out(1'b1, 1'b0, 1'b0), "sel0 -> a");   // a=1,b=0,sel=0 -> 1
        check(1'b1, exp_out(1'b0, 1'b1, 1'b1), "sel1 -> b");   // a=0,b=1,sel=1 -> 1
        check(1'b1, exp_out(1'b1, 1'b1, 1'b0), "sel0, a=b=1"); // 把这里的 1'b1 改成 1'b0 就能看到失败路径

        #1;   // task 里能写 #；function 里写这个会直接报错
        if (err_cnt == 0) $display("TEST PASSED");
        else              $fatal(1, "TEST FAILED: %0d error(s)", err_cnt);
    end

endmodule

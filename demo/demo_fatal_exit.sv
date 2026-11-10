`timescale 1ns/1ps
// 演示 $error / $fatal 对"退出码"的影响（给你的验收标准提供依据）
module demo_fatal_exit;
    initial begin
        $display("before error");
        $error("this is $error: 打印错误，仿真继续");
        $display("after error");
        $fatal(1, "this is $fatal: 仿真立即停止");
        $display("never printed");
    end
endmodule

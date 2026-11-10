// 一、为什么沿后立刻读是上一拍？
// 因为 ifc.a/b/sel 在 @(posedge clk) 之后才赋值，而 ifc.out 是组合逻辑输出，
// 输入变化后要等 delta 周期才更新；紧接着读 ifc.out 仍看到更新前的值，
// 也就是上一拍输入对应的输出。
// 二、#1 为什么"能修"但不该依赖？
// 加 #1 只是等到组合逻辑稳定后再读，所以 v_later 看起来对了；
// 但依赖固定延时是仿真竞争/模型相关、不可综合也不可移植的
// 做法，不应作为同步采样手段。
// 三、cb 的 #1step 具体做了什么，让采样变确定？
// input #1step 表示在时钟事件前一个仿真 step 采样，
// 即放在 preponed 区域取沿前稳定值，避开沿后 delta 竞争；
// 因此时钟块采样确定，不依赖 #1 这种延时。
module mux2_tb_nocb;
    logic clk;

    initial 
    clk = 0;
    always #5 clk = ~clk;

    mux2_if ifc(clk);
    mux2 dut(.a(ifc.a), .b(ifc.b),
        .sel(ifc.sel), .out(ifc.out)
    );

    initial begin
        logic [2:0] cur;
        logic v_now, v_later;
        automatic int diff_cnt = 0;

        for (int i = 0; i < 8; i++) begin
            cur = i[2:0];
            @(posedge clk);
            ifc.a = cur [0]; ifc.b = cur [1]; ifc.sel = cur [2];
            v_now = ifc.out;
            #1
            v_later = ifc.out;
            $display("t=%0t  cur=%03b  v_now=%b  v_later=%b",$time,cur,v_now,v_later);
            if (v_now !== v_later) diff_cnt++;
        end

        $display("rows with v_now !== v_later: %0d/8",diff_cnt);
        $finish;
    end
endmodule
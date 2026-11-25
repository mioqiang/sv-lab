module sva_probe;
    logic clk = 0;
    logic [3:0] cnt = 0;
    always #5 clk = ~clk;
    always_ff @(posedge clk) cnt <= cnt + 1'b1;

    // 一条一定会失败的属性，用来看 assert 失败时输出什么
    assert property (@(posedge clk) cnt != 4'd5)
        else $error("cnt reached 5");

    initial begin
        repeat (10) @(posedge clk);
        $finish;
    end
endmodule
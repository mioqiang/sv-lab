module cov_probe;
    logic clk = 0;
    always #5 clk = ~clk;

    logic [3:0] cnt = 0;
    always_ff @(posedge clk) cnt <= cnt + 1'b1;

    covergroup cg @(posedge clk);
        cp_cnt : coverpoint cnt {
            bins b0    = {0};
            bins b1_5  = {[1:5]};
            bins b6_15 = {[6:15]};
        }
    endgroup

    cg c = new();

    initial begin
        repeat (20) @(posedge clk);
        $display("COV = %0.2f", c.get_coverage());
        $finish;
    end
endmodule

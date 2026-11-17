module counter(input logic clk,rst,en,
              output logic [3:0] q);
    always_ff @(posedge clk) begin
        if(rst)
            q <= '0;
        else if(en)
            q <= q + 1'b1;
    end
endmodule
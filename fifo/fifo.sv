module fifo #(parameter WIDTH = 8, parameter DEPTH = 16) (
    input logic clk, rst, wr_en, rd_en,
    input logic [WIDTH-1:0] din,
    output logic full, empty,
    output logic [WIDTH-1:0] dout
);

    localparam  int AW = $clog2(DEPTH);
    logic [WIDTH-1:0] mem [0:DEPTH-1];
    logic [AW-1:0] wptr, rptr;
    logic [AW:0] count;

    assign empty = (count == 0);
    assign  full = (count == DEPTH);
    assign  dout = mem[rptr];

    always_ff @(posedge clk) begin
        if(rst) begin
            wptr <= '0;
            rptr <= '0;
            count <= '0;
        end
        else begin
            if(wr_en && !full) begin
                mem[wptr] <= din;
                wptr <= wptr + 1'b1; 
        end
            if(rd_en && !empty) begin
                rptr <= rptr + 1'b1;
        end
            case ({wr_en && !full, rd_en && !empty})
                2'b10:  count <= count + 1'b1;
                2'b01:  count <= count - 1'b1; 
                default: count <= count;
            endcase    
        end
    end
endmodule
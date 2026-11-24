module demo_array_clog2;
    localparam int D  = 16;
    localparam int AW = $clog2(D);

    logic [7:0] mem [0:D-1];

    initial begin
        mem[0]  = 8'hA5;
        mem[15] = 8'h5A;
        $display("AW=%0d  mem[0]=%h  mem[15]=%h  size=%0d", AW, mem[0], mem[15], D);
        $finish;
    end
endmodule
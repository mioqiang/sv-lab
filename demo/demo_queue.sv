module demo_queue;
    logic [7:0] q[$];

    initial begin
        q.push_back(8'h11);
        q.push_back(8'h22);
        $display("size=%0d", q.size());
        $display("pop=%h", q.pop_front());
        $display("size=%0d", q.size());
        $finish;
    end
endmodule
module fifo_tb;
    localparam int WIDTH = 8;
    localparam int DEPTH = 16;
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    fifo_if ifc(clk);
    fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut(
        .clk(clk), .rst(ifc.rst), .wr_en(ifc.wr_en), .rd_en(ifc.rd_en),
        .din(ifc.din), .dout(ifc.dout), .full(ifc.full), .empty(ifc.empty));
    
    covergroup cg_fifo @(posedge clk);
        cp_wr_rd : coverpoint {ifc.wr_en, ifc.rd_en};
        cp_full  : coverpoint ifc.full;
        cp_empty : coverpoint ifc.empty;
        cp_count : coverpoint dut.count {
            bins all[] = {[0:DEPTH]};
        }
    endgroup

    cg_fifo cg = new();

    int err_cnt = 0;
    logic [7:0] sb_q[$];
    task automatic check(input logic [7:0] exp, input logic [7:0] act, input string tag);
        if(exp !== act) begin
            $error("%s: exp = %0d act = %0d @%0t", tag, exp, act, $time);
            err_cnt++;
        end
    endtask

    property p_count_range;
        @(posedge clk) disable iff (ifc.rst !== 1'b0) (dut.count <= DEPTH);
    endproperty

    property p_no_write_when_full;
        @(posedge clk) disable iff (ifc.rst !== 1'b0)
            (ifc.wr_en && ifc.full && !ifc.rd_en) |=> $stable(dut.count); 
    endproperty

    property p_no_read_when_empty;
        @(posedge clk) disable iff (ifc.rst !== 1'b0)
            (ifc.rd_en && ifc.empty && !ifc.wr_en) |=> $stable(dut.count); 
    endproperty

    property p_wptr_guard;
        @(posedge clk) disable iff (ifc.rst !== 1'b0)
            (ifc.wr_en && ifc.full) |=> $stable(dut.wptr);
    endproperty
    property p_rptr_guard;
        @(posedge clk) disable iff (ifc.rst !== 1'b0)
            (ifc.rd_en && ifc.empty) |=> $stable(dut.rptr);
    endproperty

    ap_count_range : assert property (p_count_range)
        else begin $error("count out of range: %0d", dut.count); err_cnt++; end
    ap_no_wr_full : assert property (p_no_write_when_full)
        else begin $error("write when full changed count"); err_cnt++; end
    ap_no_rd_full : assert property (p_no_read_when_empty)
        else begin $error("read when empty changed count"); err_cnt++; end
    ap_wptr_guard : assert property (p_wptr_guard)
        else begin $error("wptr moved on full write"); err_cnt++; end
    ap_rptr_guard : assert property (p_rptr_guard)
        else begin $error("rptr moved on empty read"); err_cnt++; end

    initial begin
        forever begin
            @(ifc.cb_mon);
            if(ifc.cb_mon.wr_en && !ifc.cb_mon.full) begin
                sb_q.push_back(ifc.cb_mon.din);
            end

            if(ifc.cb_mon.rd_en && !ifc.cb_mon.empty) begin
                if(sb_q.size() == 0)
                    $error("scoreboard empty on read");
                else
                    check(sb_q.pop_front(), ifc.cb_mon.dout, "sb");
            end
        end
    end

    initial begin
// 阶段 1 复位,TB 里每个 DUT 输入都要有初值.没驱动的信号是 X → 检查 empty=1、full=0
        ifc.cb.rst <= 1'b1; ifc.cb.din <= 8'h00;
        ifc.cb.wr_en <= 1'b0; ifc.cb.rd_en <= 1'b0; 
        repeat (3) @(ifc.cb);
        check(1'b1, ifc.cb.empty, "empty after reset");
        check(1'b0, ifc.cb.full, "full after reset");

        // // 阶段 2 写一个 8'hA5 → 检查 empty=0
        // ifc.cb.rst <= 1'b0; ifc.cb.wr_en <= 1'b1; ifc.cb.din <= 8'hA5;  //N时刻
        // @(ifc.cb); ifc.cb.wr_en <= 1'b0;                                //N+1时刻
        // @(ifc.cb);                                                      //N+2时刻
        // check(1'b0, ifc.cb.empty, "empty after write");                 //N+2时刻

// 阶段 2 写三个 → check(empty==0); check(full==0);
        ifc.cb.rst <= 1'b0; ifc.cb.wr_en <= 1'b1; ifc.cb.din <= 8'h11;  //N时刻
        @(ifc.cb);  ifc.cb.din <= 8'h22;                                //N+1时刻
        @(ifc.cb);  ifc.cb.din <= 8'h33;                                //N+2时刻
        @(ifc.cb);  ifc.cb.wr_en <= 1'b0;                               //N+3时刻
        @(ifc.cb);                                                      //N+4时刻
        check(1'b0, ifc.cb.empty, "empty after write");                 //N+4时刻
        check(1'b0, ifc.cb.full, "full after write");                   //N+4时刻

        // // 阶段 3 读出来 → 检查 dout=8'hA5、empty=1
        // ifc.cb.rd_en <= 1'b1;                                           //N+2时刻
        // @(ifc.cb);                                                      //N+3时刻
        // check(8'hA5, ifc.cb.dout, "read dout");                         //N+3时刻
        // ifc.cb.rd_en <= 1'b0;                                           //N+3时刻
        // @(ifc.cb);                                                      //N+4时刻
        // check(1'b1, ifc.cb.empty, "empty after read");                  //N+4时刻

// 阶段 3 读出来 → 检查 dout、empty=1.1124
        ifc.cb.rd_en <= 1'b1;                                           //N+4时刻
        @(ifc.cb);  check(8'h11, ifc.cb.dout, "read dout1");            //N+5时刻
        @(ifc.cb);  check(8'h22, ifc.cb.dout, "read dout2");            //N+6时刻
        @(ifc.cb);  check(8'h33, ifc.cb.dout, "read dout3");            //N+7时刻                        
        ifc.cb.rd_en <= 1'b0;                                           //N+7时刻                                           
        @(ifc.cb);                                                      //N+8时刻                                                      
        check(1'b1, ifc.cb.empty, "empty after read");                  //N+8时刻                 

// 阶段 4：写满 16 → full=1.1124
        ifc.cb.wr_en <= 1; ifc.cb.din <= 8'h00;
        for (int i = 0; i < 16; i++) begin
            @(ifc.cb);
            ifc.cb.din <= i + 1;
        end
        ifc.cb.wr_en <= 0;
        @(ifc.cb);
        check(1'b1, ifc.cb.full, "full after fill");
        check(1'b0, ifc.cb.empty, "not empty after fill");

// 阶段 5：读空 → empty=1.1124
        ifc.cb.rd_en <= 1;
        for (int i = 0; i < 16; i++) begin
            @(ifc.cb);
            check(i[7:0], ifc.cb.dout, $sformatf("drain %0d", i));
        end
        ifc.cb.rd_en <= 0;
        @(ifc.cb);
        check(1'b1, ifc.cb.empty, "empty after drain");

// 阶段 6：200拍随机读写1125
        repeat (200) begin
            ifc.cb.wr_en <= $urandom_range(1, 0);
            ifc.cb.rd_en <= $urandom_range(1, 0);
            ifc.cb.din   <= $urandom_range(255, 0);
            @(ifc.cb);
        end

// 阶段 7：排空 + 收尾
        ifc.cb.wr_en <= 1'b0;
        ifc.cb.rd_en <= 1'b1;
        repeat (16) @(ifc.cb);
        ifc.cb.rd_en <= 1'b0;
        @(ifc.cb);
        check(1'b1, ifc.cb.empty, "empty after random drain");

        if(err_cnt == 0)
            $display("TEST PASSED");
        else
            $fatal(1, "TEST FAILED: %0d error(s)", err_cnt);
        $finish;
    end
endmodule
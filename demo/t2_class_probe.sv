class Packet;
    int n;
    function new(int v = 0);
        n = v;
    endfunction

    function void show(string tag);
        $display("%s n=%0d",tag,n);
    endfunction
endclass

module t2_class_probe;
        Packet a,b,c;

        initial begin
            a = new(1); b = a; b.n = 2;
            a.show("a");
            b.show("b");
            c.show("c");
            $finish;
        end
endmodule
class Stim;
    logic a, b, sel;

    function new(logic a = 0, logic b = 0, logic sel = 0);
        this.a = a;      // 形参和成员同名，必须用 this.
        this.b = b;
        this.sel = sel;
    endfunction

    function logic exp_out();
        return (sel == 0) ? a : b;
    endfunction

    function void print(string tag);
        $display("%s a=%b b=%b sel=%b", tag, a, b, sel);
    endfunction
endclass
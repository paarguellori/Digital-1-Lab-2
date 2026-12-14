`timescale 1ns/1ps
// Testbench exhaustivo: sum1bit, sum1bit_prim, sum4bit y addsub4
module tb_sum;
    reg  [3:0] A, B;
    reg        Ci, Sel;
    wire       so_a, co_a, so_p, co_p;
    wire [3:0] S4, AS;
    wire       C4, CAS;
    integer i, j, k, errores;
    reg [4:0] esp;

    sum1bit      d1 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(so_a), .Co(co_a));
    sum1bit_prim d2 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(so_p), .Co(co_p));
    sum4bit      d3 (.A(A), .B(B), .Ci(Ci), .So(S4), .Co(C4));
    addsub4      d4 (.A(A), .B(B), .Sel(Sel), .So(AS), .Co(CAS));

    initial begin
        $dumpfile("tb_sum.vcd");
        $dumpvars(0, tb_sum);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; Ci = k; Sel = k;
                #5;
                // 1 bit
                esp = A[0] + B[0] + Ci;
                if ({co_a, so_a} !== esp[1:0] || {co_p, so_p} !== esp[1:0]) begin
                    errores = errores + 1;
                    $display("ERROR 1bit A=%b B=%b Ci=%b -> a:%b%b p:%b%b", A[0], B[0], Ci, co_a, so_a, co_p, so_p);
                end
                // 4 bits
                esp = A + B + Ci;
                if ({C4, S4} !== esp) begin
                    errores = errores + 1;
                    $display("ERROR 4bit A=%0d B=%0d Ci=%b -> %b%b", A, B, Ci, C4, S4);
                end
                // suma/resta
                esp = Sel ? ({1'b0, A} + {1'b0, ~B} + 5'd1) : ({1'b0, A} + {1'b0, B});
                if ({CAS, AS} !== esp) begin
                    errores = errores + 1;
                    $display("ERROR addsub A=%0d B=%0d Sel=%b -> %b%b", A, B, Sel, CAS, AS);
                end
            end
        // casos del enunciado: 7-5=2 ; 3-7 = 1100 (-4)
        A = 7; B = 5; Sel = 1; #5;
        $display("7-5 = %0d (esperado 2) Co=%b", AS, CAS);
        if (AS !== 4'd2 || CAS !== 1'b1) errores = errores + 1;
        A = 3; B = 7; Sel = 1; #5;
        $display("3-7 = %b (esperado 1100) Co=%b", AS, CAS);
        if (AS !== 4'b1100 || CAS !== 1'b0) errores = errores + 1;

        if (errores == 0) $display("PASS tb_sum: 512 combinaciones sin errores");
        else              $display("FAIL tb_sum: %0d errores", errores);
        $finish;
    end
endmodule

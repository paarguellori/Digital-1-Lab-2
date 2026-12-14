`timescale 1ns/1ps
// Testbench exhaustivo de la Parte 2 (A +/- B en displays), catodo comun
module tb_display;
    reg  [3:0] A, B;
    reg        Op;
    wire [6:0] su, sd;
    wire       sg;
    integer i, j, k, errores, v, mg, dd, uu;
    reg [6:0] tabla [0:9];

    top_display #(.COMMON_ANODE(0)) dut (.A(A), .B(B), .Op(Op),
        .seg_unidades(su), .seg_decenas(sd), .seg_signo_g(sg));

    initial begin
        tabla[0]=7'b0111111; tabla[1]=7'b0000110; tabla[2]=7'b1011011; tabla[3]=7'b1001111;
        tabla[4]=7'b1100110; tabla[5]=7'b1101101; tabla[6]=7'b1111101; tabla[7]=7'b0000111;
        tabla[8]=7'b1111111; tabla[9]=7'b1101111;
        $dumpfile("tb_display.vcd");
        $dumpvars(0, tb_display);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; Op = k; #5;
                v  = k ? (i - j) : (i + j);
                mg = (v < 0) ? -v : v;
                dd = mg / 10; uu = mg % 10;
                if (su !== tabla[uu] || sd !== tabla[dd] || sg !== (v < 0)) begin
                    errores = errores + 1;
                    $display("ERROR A=%0d B=%0d Op=%0d esperado %0d -> u=%b d=%b s=%b", A, B, Op, v, su, sd, sg);
                end
            end
        A = 4'd15; B = 4'd15; Op = 0; #5; $display("15+15 -> dec=%b uni=%b signo=%b (esperado 30)", sd, su, sg);
        A = 4'd3;  B = 4'd7;  Op = 1; #5; $display("3-7   -> dec=%b uni=%b signo=%b (esperado -4)", sd, su, sg);
        if (errores == 0) $display("PASS tb_display: 512 combinaciones sin errores");
        else              $display("FAIL tb_display: %0d errores", errores);
        $finish;
    end
endmodule

`timescale 1ns/1ps
// Testbench exhaustivo del reto de la caldera (Sel = 1)
module tb_caldera;
    reg  [3:0] T, L;
    wire       perfect, process, burn;
    integer i, j, errores;
    reg e_perfect, e_process, e_burn;

    caldera dut (.T(T), .L(L), .Sel(1'b1),
                 .PERFECT_LED(perfect), .PROCESS_LED(process), .BURN_LED(burn));

    initial begin
        $dumpfile("tb_caldera.vcd");
        $dumpvars(0, tb_caldera);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1) begin
            T = i; L = j; #5;
            e_process = (i < j);
            e_perfect = (i == j);
            e_burn    = (i > j);
            if ({perfect, process, burn} !== {e_perfect, e_process, e_burn}) begin
                errores = errores + 1;
                $display("ERROR T=%0d L=%0d -> PERFECT=%b PROCESS=%b BURN=%b", T, L, perfect, process, burn);
            end
          end
        // casos de validacion pedidos
        T = 4'd5;  L = 4'd9; #5; $display("T<L (5,9)  PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        T = 4'd9;  L = 4'd9; #5; $display("T=L (9,9)  PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        T = 4'd12; L = 4'd9; #5; $display("T>L (12,9) PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        if (errores == 0) $display("PASS tb_caldera: 256 combinaciones sin errores");
        else              $display("FAIL tb_caldera: %0d errores", errores);
        $finish;
    end
endmodule

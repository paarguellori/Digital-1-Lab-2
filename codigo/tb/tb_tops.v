`timescale 1ns/1ps
// Testbench de los modulos top de la placa: inversion de los LED (activos en bajo)
// y version de anodo comun del sistema de displays. Exhaustivo y autoverificado.
module tb_tops;
    reg  [3:0] A, B;
    reg        S;
    wire [3:0] led_as;  wire co_as;     // top_addsub
    wire [2:0] led_cal;                 // top_caldera
    wire [6:0] u_cc, d_cc, u_ca, d_ca;  // top_display, catodo y anodo comun
    wire       g_cc, g_ca;
    integer i, j, k, errores;

    top_addsub  t1 (.A(A), .B(B), .Sel(S), .LED(led_as), .Co(co_as));
    top_caldera t2 (.T(A), .L(B), .Sel(1'b1), .LED(led_cal));
    top_display #(.COMMON_ANODE(0)) t3 (.A(A), .B(B), .Op(S), .seg_unidades(u_cc), .seg_decenas(d_cc), .seg_signo_g(g_cc));
    top_display #(.COMMON_ANODE(1)) t4 (.A(A), .B(B), .Op(S), .seg_unidades(u_ca), .seg_decenas(d_ca), .seg_signo_g(g_ca));

    reg [4:0] esp;
    initial begin
        $dumpfile("tb_tops.vcd");
        $dumpvars(0, tb_tops);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; S = k; #5;
                // top_addsub: LED = ~So (activos en bajo), Co sin invertir
                esp = k ? ({1'b0, A} + {1'b0, ~B} + 5'd1) : ({1'b0, A} + {1'b0, B});
                if (led_as !== ~esp[3:0] || co_as !== esp[4]) begin
                    errores = errores + 1;
                    $display("ERROR top_addsub A=%0d B=%0d Sel=%0d LED=%b Co=%b", A, B, S, led_as, co_as);
                end
                // top_caldera: LED[0]=PROCESS, LED[1]=PERFECT, LED[2]=BURN, activos en bajo
                if (led_cal !== ~{(i > j), (i == j), (i < j)}) begin
                    errores = errores + 1;
                    $display("ERROR top_caldera T=%0d L=%0d LED=%b", A, B, led_cal);
                end
                // anodo comun = complemento exacto de catodo comun
                if (u_ca !== ~u_cc || d_ca !== ~d_cc || g_ca !== ~g_cc) begin
                    errores = errores + 1;
                    $display("ERROR anodo comun A=%0d B=%0d Op=%0d", A, B, S);
                end
            end
        if (errores == 0) $display("PASS tb_tops: 512 combinaciones sin errores");
        else              $display("FAIL tb_tops: %0d errores", errores);
        $finish;
    end
endmodule

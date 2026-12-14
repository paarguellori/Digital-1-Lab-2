`timescale 1ns/1ps
// Top Parte 2: A +/- B mostrado como signo, decenas y unidades en displays de 7 segmentos.
// COMMON_ANODE = 0 -> displays de catodo comun (segmento activo en 1). Cambiar a 1 para anodo comun.
module top_display #(parameter COMMON_ANODE = 0) (
    input  [3:0] A,
    input  [3:0] B,
    input        Op,          // 0 suma, 1 resta
    output [6:0] seg_unidades,
    output [6:0] seg_decenas,
    output       seg_signo_g  // solo el segmento g del display de signo
);
    wire       signo;
    wire [4:0] mag;
    wire [3:0] dec, uni;

    signo_mag u_sm (.A(A), .B(B), .Op(Op), .signo(signo), .mag(mag));
    bin2bcd   u_bcd (.mag(mag), .decenas(dec), .unidades(uni));
    bcd7seg #(.COMMON_ANODE(COMMON_ANODE)) u_u (.digito(uni), .seg(seg_unidades));
    bcd7seg #(.COMMON_ANODE(COMMON_ANODE)) u_d (.digito(dec), .seg(seg_decenas));

    assign seg_signo_g = COMMON_ANODE ? ~signo : signo;
endmodule

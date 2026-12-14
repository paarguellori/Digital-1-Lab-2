`timescale 1ns/1ps
// Reto: control termico de caldera. R = T - L con el sumador/restador (Sel = 1).
//   R < 0 -> PROCESS (en fabricacion)   R = 0 -> PERFECT   R > 0 -> BURN
// Solo logica combinacional; sin comparadores dedicados.
// Con Sel = 1: Co = 1 <=> T >= L ; So = T - L (mod 16).
module caldera (
    input  [3:0] T,
    input  [3:0] L,
    input        Sel,
    output       PERFECT_LED,
    output       PROCESS_LED,
    output       BURN_LED
);
    wire [3:0] R;
    wire       Co;

    addsub4 u_as (.A(T), .B(L), .Sel(Sel), .So(R), .Co(Co));

    wire zero = ~(R[3] | R[2] | R[1] | R[0]);   // R == 0

    assign PERFECT_LED = Co & zero;
    assign PROCESS_LED = ~Co;
    assign BURN_LED    = Co & ~zero;
endmodule

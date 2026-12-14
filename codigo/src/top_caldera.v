`timescale 1ns/1ps
// Top para la placa CoreEP4CE6: reto caldera.
// LED[0]=L1=PROCESS, LED[1]=L2=PERFECT, LED[2]=L3=BURN (activos en bajo en la placa)
module top_caldera (
    input  [3:0] T,
    input  [3:0] L,
    input        Sel,
    output [2:0] LED
);
    wire perfect, process, burn;
    caldera u (.T(T), .L(L), .Sel(Sel),
               .PERFECT_LED(perfect), .PROCESS_LED(process), .BURN_LED(burn));
    assign LED = ~{burn, perfect, process};
endmodule

`timescale 1ns/1ps
// Top para la placa CoreEP4CE6: sumador/restador de 4 bits
// Entradas A,B,Sel por interruptores externos; So en los LED L1-L4 (activos en bajo); Co en un pin.
module top_addsub (
    input  [3:0] A,
    input  [3:0] B,
    input        Sel,
    output [3:0] LED,   // L1..L4, activos en bajo
    output       Co
);
    wire [3:0] So;
    addsub4 u (.A(A), .B(B), .Sel(Sel), .So(So), .Co(Co));
    assign LED = ~So;
endmodule

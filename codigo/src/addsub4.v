`timescale 1ns/1ps
// Sumador/restador de 4 bits reutilizando sum4bit
//   Sel = 0 -> A + B
//   Sel = 1 -> A - B = A + (~B) + 1   (Sel entra como acarreo inicial)
// En resta: Co = 1 -> resultado >= 0 ; Co = 0 -> resultado negativo (complemento a 2)
module addsub4 (
    input  [3:0] A,
    input  [3:0] B,
    input        Sel,
    output [3:0] So,
    output       Co
);
    wire [3:0] Bx = B ^ {4{Sel}};   // XOR: invierte B cuando Sel = 1

    sum4bit u_sum (.A(A), .B(Bx), .Ci(Sel), .So(So), .Co(Co));
endmodule

`timescale 1ns/1ps
// Sumador completo de 1 bit (operadores logicos, ecuaciones de Karnaugh)
//   So = A xor B xor Ci
//   Co = A.B + Ci.(A xor B)
module sum1bit (
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);
    assign So = A ^ B ^ Ci;
    assign Co = (A & B) | (Ci & (A ^ B));
endmodule

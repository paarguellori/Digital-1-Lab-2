`timescale 1ns/1ps
// Sumador completo de 1 bit descrito con primitivas de Verilog
module sum1bit_prim (
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);
    wire x, a1, a2;

    xor g_x   (x,  A, B);      // x = A ^ B
    xor g_so  (So, x, Ci);     // So = x ^ Ci
    and g_a1  (a1, A, B);      // A.B
    and g_a2  (a2, Ci, x);     // Ci.(A^B)
    or  g_co  (Co, a1, a2);    // Co = A.B + Ci.(A^B)
endmodule

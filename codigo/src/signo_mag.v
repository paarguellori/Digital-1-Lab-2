`timescale 1ns/1ps
// Parte 2 (displays): A,B de 4 bits sin signo, Op (0 suma, 1 resta)
// Salidas: signo y magnitud de 5 bits (0..30)
module signo_mag (
    input  [3:0] A,
    input  [3:0] B,
    input        Op,
    output       signo,
    output [4:0] mag
);
    wire [3:0] So;
    wire       Co;

    addsub4 u_as (.A(A), .B(B), .Sel(Op), .So(So), .Co(Co));

    // resta con Co=0 -> negativo: magnitud = complemento a 2 de So
    assign signo = Op & ~Co;
    wire [3:0] neg = ~So + 4'd1;

    assign mag = signo ? {1'b0, neg}
               : Op    ? {1'b0, So}     // resta, resultado >= 0
               :         {Co, So};      // suma: el acarreo es el bit 4
endmodule

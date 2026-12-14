`timescale 1ns/1ps
// Decodificador BCD -> 7 segmentos. seg = {g,f,e,d,c,b,a}
// COMMON_ANODE = 1 -> segmento activo en 0 ; 0 -> activo en 1 (catodo comun)
// Entradas 10..15 (invalidas en BCD): display apagado.
module bcd7seg #(parameter COMMON_ANODE = 0) (
    input      [3:0] digito,
    output     [6:0] seg
);
    reg [6:0] s;   // activo en alto
    always @* begin
        case (digito)
            4'd0: s = 7'b0111111;
            4'd1: s = 7'b0000110;
            4'd2: s = 7'b1011011;
            4'd3: s = 7'b1001111;
            4'd4: s = 7'b1100110;
            4'd5: s = 7'b1101101;
            4'd6: s = 7'b1111101;
            4'd7: s = 7'b0000111;
            4'd8: s = 7'b1111111;
            4'd9: s = 7'b1101111;
            default: s = 7'b0000000;
        endcase
    end
    assign seg = COMMON_ANODE ? ~s : s;
endmodule

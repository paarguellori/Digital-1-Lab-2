`timescale 1ns/1ps
// Binario (0..30) -> BCD: decenas (0..3) y unidades (0..9)
module bin2bcd (
    input  [4:0] mag,
    output [3:0] decenas,
    output [3:0] unidades
);
    assign decenas  = (mag >= 5'd30) ? 4'd3 :
                      (mag >= 5'd20) ? 4'd2 :
                      (mag >= 5'd10) ? 4'd1 : 4'd0;

    wire [4:0] resto = mag - ((mag >= 5'd30) ? 5'd30 :
                              (mag >= 5'd20) ? 5'd20 :
                              (mag >= 5'd10) ? 5'd10 : 5'd0);
    assign unidades = resto[3:0];
endmodule

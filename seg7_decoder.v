`timescale 1ns / 1ps

module seg7_decoder (
    input  wire [3:0] code,
    output reg  [6:0] seg
);
    localparam SYM_BLANK = 4'd10,
               SYM_MINUS = 4'd11,
               SYM_E     = 4'd12,
               SYM_R     = 4'd13;

    reg [6:0] on;  

    always @* begin
        case (code)
            4'd0:      on = 7'b0111111;
            4'd1:      on = 7'b0000110;
            4'd2:      on = 7'b1011011;
            4'd3:      on = 7'b1001111;
            4'd4:      on = 7'b1100110;
            4'd5:      on = 7'b1101101;
            4'd6:      on = 7'b1111101;
            4'd7:      on = 7'b0000111;
            4'd8:      on = 7'b1111111;
            4'd9:      on = 7'b1101111;
            SYM_MINUS: on = 7'b1000000;   // g
            SYM_E:     on = 7'b1111001;   // a d e f g
            SYM_R:     on = 7'b1010000;   // e g  (lower-case r)
            default:   on = 7'b0000000;   // blank
        endcase
        seg = ~on;  
    end
endmodule

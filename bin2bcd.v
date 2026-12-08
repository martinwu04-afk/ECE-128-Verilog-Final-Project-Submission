`timescale 1ns / 1ps

module bin2bcd (
    input  wire [8:0] bin,
    output reg  [3:0] hundreds,
    output reg  [3:0] tens,
    output reg  [3:0] ones
);
    integer i;
    reg [20:0] shift;  

    always @* begin
        shift = {12'd0, bin};
        for (i = 0; i < 9; i = i + 1) begin
            if (shift[12:9]  >= 4'd5) shift[12:9]  = shift[12:9]  + 4'd3;
            if (shift[16:13] >= 4'd5) shift[16:13] = shift[16:13] + 4'd3;
            if (shift[20:17] >= 4'd5) shift[20:17] = shift[20:17] + 4'd3;
            shift = shift << 1;
        end
        hundreds = shift[20:17];
        tens     = shift[16:13];
        ones     = shift[12:9];
    end
endmodule

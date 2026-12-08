`timescale 1ns / 1ps

module seg7_mux #(
    parameter REFRESH_BITS = 18
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] d3,    
    input  wire [3:0] d2,
    input  wire [3:0] d1,
    input  wire [3:0] d0,     
    output wire [6:0] seg,   
    output reg  [3:0] an      
);
    reg [REFRESH_BITS-1:0] refresh_cnt = 0;
    reg [3:0] cur_code;

    always @(posedge clk) begin
        if (rst) refresh_cnt <= 0;
        else     refresh_cnt <= refresh_cnt + 1'b1;
    end

    wire [1:0] sel = refresh_cnt[REFRESH_BITS-1 -: 2];

    always @* begin
        case (sel)
            2'd0: begin an = 4'b1110; cur_code = d0; end
            2'd1: begin an = 4'b1101; cur_code = d1; end
            2'd2: begin an = 4'b1011; cur_code = d2; end
            default: begin an = 4'b0111; cur_code = d3; end
        endcase
    end

    seg7_decoder u_dec (.code(cur_code), .seg(seg));
endmodule

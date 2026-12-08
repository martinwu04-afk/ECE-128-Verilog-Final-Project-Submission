`timescale 1ns / 1ps

module debounce #(
    parameter N = 20
) (
    input  wire clk,
    input  wire btn_in,
    output reg  btn_out = 1'b0
);
    reg sync0 = 1'b0, sync1 = 1'b0;
    reg [N-1:0] cnt = 0;

    always @(posedge clk) begin
        sync0 <= btn_in;
        sync1 <= sync0;

        if (sync1 == btn_out) begin
            cnt <= 0;
        end else begin
            cnt <= cnt + 1'b1;
            if (&cnt) begin
                btn_out <= sync1;
                cnt     <= 0;
            end
        end
    end
endmodule

`timescale 1ns / 1ps

module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] op,
    output reg  [8:0] result,    // unsigned magnitude to display
    output reg        negative,  // SUB result is negative
    output reg        error,     // divide by zero
    output reg        carry,     // ADD result > 255
    output reg  [7:0] mul_high   // upper byte of A*B (MUL only)
);
    localparam OP_ADD = 3'b000,
               OP_SUB = 3'b001,
               OP_MUL = 3'b010,
               OP_DIV = 3'b011,
               OP_AND = 3'b100,
               OP_OR  = 3'b101,
               OP_XOR = 3'b110,
               OP_NOT = 3'b111;

    wire [15:0] product = a * b;

    always @* begin
        result   = 9'd0;
        negative = 1'b0;
        error    = 1'b0;
        carry    = 1'b0;
        mul_high = 8'd0;

        case (op)
            OP_ADD: begin
                result = {1'b0, a} + {1'b0, b};
                carry  = result[8];
            end
            OP_SUB: begin
                if (a >= b) begin
                    result = {1'b0, a - b};
                end else begin
                    result   = {1'b0, b - a};
                    negative = 1'b1;
                end
            end
            OP_MUL: begin
                result   = {1'b0, product[7:0]};
                mul_high = product[15:8];
            end
            OP_DIV: begin
                if (b == 8'd0)
                    error = 1'b1;
                else
                    result = {1'b0, a / b};
            end
            OP_AND: result = {1'b0, a & b};
            OP_OR:  result = {1'b0, a | b};
            OP_XOR: result = {1'b0, a ^ b};
            OP_NOT: result = {1'b0, ~a};
            default: result = 9'd0;
        endcase
    end
endmodule

`timescale 1ns / 1ps

module calculator_top #(
    parameter DEBOUNCE_BITS = 20,   // ~10 ms at 100 MHz
    parameter REFRESH_BITS  = 18    // ~380 Hz display refresh
) (
    input  wire        clk,         // 100 MHz
    input  wire [15:0] sw,
    input  wire        btnC,        // reset / clear
    input  wire        btnL,        // load A
    input  wire        btnR,        // load B
    output wire [6:0]  seg,
    output wire        dp,
    output wire [3:0]  an,
    output wire [15:0] led
);
    localparam SYM_BLANK = 4'd10,
               SYM_MINUS = 4'd11,
               SYM_E     = 4'd12,
               SYM_R     = 4'd13;

    // ---------------------------------------------------------------- buttons
    wire rst, load_a, load_b;
    debounce #(.N(DEBOUNCE_BITS)) db_c (.clk(clk), .btn_in(btnC), .btn_out(rst));
    debounce #(.N(DEBOUNCE_BITS)) db_l (.clk(clk), .btn_in(btnL), .btn_out(load_a));
    debounce #(.N(DEBOUNCE_BITS)) db_r (.clk(clk), .btn_in(btnR), .btn_out(load_b));

    // ------------------------------------------------------ operand registers
    reg [7:0] reg_a = 8'd0;
    reg [7:0] reg_b = 8'd0;

    always @(posedge clk) begin
        if (rst) begin
            reg_a <= 8'd0;
            reg_b <= 8'd0;
        end else begin
            if (load_a) reg_a <= sw[7:0];
            if (load_b) reg_b <= sw[7:0];
        end
    end

    wire [2:0] op = sw[15:13];

    // -------------------------------------------------------------------- ALU
    wire [8:0] alu_result;
    wire       negative, error, carry;
    wire [7:0] mul_high;

    alu u_alu (
        .a(reg_a), .b(reg_b), .op(op),
        .result(alu_result), .negative(negative), .error(error),
        .carry(carry), .mul_high(mul_high)
    );

    // ---------------------------------------------- binary -> decimal digits
    wire [3:0] bcd_h, bcd_t, bcd_o;
    bin2bcd u_bcd (.bin(alu_result), .hundreds(bcd_h), .tens(bcd_t), .ones(bcd_o));

    // --------------------------- format: blank leading zeros, place minus
    reg [3:0] d3, d2, d1, d0;

    always @* begin
        if (error) begin
            d3 = SYM_E; d2 = SYM_R; d1 = SYM_R; d0 = SYM_BLANK;      // "Err "
        end else begin
            d0 = bcd_o;
            d1 = (bcd_h == 0 && bcd_t == 0) ? SYM_BLANK : bcd_t;
            d2 = (bcd_h == 0)               ? SYM_BLANK : bcd_h;
            d3 = SYM_BLANK;
            if (negative) begin
                // put the minus sign directly left of the first digit
                if (bcd_h != 0)      d3 = SYM_MINUS;
                else if (bcd_t != 0) d2 = SYM_MINUS;
                else                 d1 = SYM_MINUS;
            end
        end
    end

    seg7_mux #(.REFRESH_BITS(REFRESH_BITS)) u_mux (
        .clk(clk), .rst(rst),
        .d3(d3), .d2(d2), .d1(d1), .d0(d0),
        .seg(seg), .an(an)
    );

    assign dp = 1'b1;   // decimal point off (active low)

    // ------------------------------------------------------------ status LEDs
    assign led[0]    = carry;
    assign led[1]    = negative;
    assign led[2]    = error;
    assign led[3]    = (op == 3'b010) && (mul_high != 8'd0);
    assign led[7:4]  = 4'b0000;
    assign led[15:8] = mul_high;
endmodule
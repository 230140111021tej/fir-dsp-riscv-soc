module fir_core #(
    parameter DATA_W = 16,
    parameter COEFF_W = 16,
    parameter TAPS = 8,
    parameter ACC_W = 40
)(
    input clk,
    input rst,

    input sample_valid,
    input signed [DATA_W-1:0] sample_in,

    input coeff_wr_en,
    input [2:0] coeff_addr,
    input signed [COEFF_W-1:0] coeff_data,

    output reg signed [ACC_W-1:0] sample_out,
    output reg output_valid
);

reg signed [COEFF_W-1:0] coeffs [0:TAPS-1];

integer k;

always @(posedge clk) begin

    if (rst) begin

        coeffs[0] <= 1;
        coeffs[1] <= 2;
        coeffs[2] <= 3;
        coeffs[3] <= 4;
        coeffs[4] <= 4;
        coeffs[5] <= 3;
        coeffs[6] <= 2;
        coeffs[7] <= 1;

    end
    else if (coeff_wr_en) begin

        coeffs[coeff_addr] <= coeff_data;

    end
end

reg signed [DATA_W-1:0] shift_reg [0:TAPS-1];

integer i;

always @(posedge clk) begin

    if (rst) begin

        for (i=0; i<TAPS; i=i+1)
            shift_reg[i] <= 0;

    end
    else if (sample_valid) begin

        shift_reg[0] <= sample_in;

        for (i=1; i<TAPS; i=i+1)
            shift_reg[i] <= shift_reg[i-1];

    end
end

reg signed [ACC_W-1:0] acc_comb;
reg signed [ACC_W-1:0] acc_reg;

integer j;

always @(*) begin

    acc_comb = 0;

    for (j=0; j<TAPS; j=j+1)
        acc_comb = acc_comb + shift_reg[j] * coeffs[j];

end

always @(posedge clk) begin

    if (rst)
        acc_reg <= 0;
    else
        acc_reg <= acc_comb;

end

always @(posedge clk) begin

    if (rst) begin

        sample_out <= 0;
        output_valid <= 0;

    end
    else begin
sample_out  <= acc_reg;
        output_valid <= sample_valid;

        

    end
end

endmodule

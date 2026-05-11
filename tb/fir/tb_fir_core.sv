`timescale 1ns/1ps

module tb_fir_core;

reg clk;
reg rst;

reg signed [15:0] sample_in;
reg sample_valid;

reg coeff_wr_en;
reg [2:0] coeff_addr;
reg signed [15:0] coeff_data;

wire signed [39:0] sample_out;
wire output_valid;

fir_core dut(
    .clk(clk),
    .rst(rst),

    .sample_valid(sample_valid),
    .sample_in(sample_in),

    .coeff_wr_en(coeff_wr_en),
    .coeff_addr(coeff_addr),
    .coeff_data(coeff_data),

    .sample_out(sample_out),
    .output_valid(output_valid)
);

initial clk = 0;
always #5 clk = ~clk;

initial begin

    $dumpfile("sim/waves/fir.vcd");
    $dumpvars(0, tb_fir_core);

    rst = 1;

    sample_valid = 0;
    sample_in = 0;

    coeff_wr_en = 0;
    coeff_addr = 0;
    coeff_data = 0;

    #50;

    rst = 0;

    // -------------------------------------------------
    // Program NEW coefficients
    // -------------------------------------------------

    write_coeff(0, 1);
    write_coeff(1, 1);
    write_coeff(2, 1);
    write_coeff(3, 1);
    write_coeff(4, 1);
    write_coeff(5, 1);
    write_coeff(6, 1);
    write_coeff(7, 1);

    // -------------------------------------------------
    // Send impulse
    // -------------------------------------------------

    send_sample(100);

    repeat(15)
        send_sample(0);

    #100;

    $finish;

end

// -------------------------------------------------
// Coefficient write task
// -------------------------------------------------

task write_coeff;
input [2:0] addr;
input signed [15:0] data;
begin

    @(posedge clk);

    coeff_wr_en = 1;
    coeff_addr = addr;
    coeff_data = data;

    @(posedge clk);

    coeff_wr_en = 0;

end
endtask

// -------------------------------------------------
// Sample input task
// -------------------------------------------------

task send_sample;
input signed [15:0] data;
begin

    @(posedge clk);

    sample_valid = 1;
    sample_in = data;

    @(posedge clk);

    sample_valid = 0;
    sample_in = 0;

end
endtask

always @(posedge clk) begin

    if (output_valid)
        $display("OUTPUT = %0d", sample_out);

end

endmodule

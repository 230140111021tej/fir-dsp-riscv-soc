`timescale 1ns/1ps

module tb_wb_fir_wrapper;

reg clk;
reg rst;

reg wb_cyc_i;
reg wb_stb_i;
reg wb_we_i;

reg [31:0] wb_addr_i;
reg [31:0] wb_data_i;

wire [31:0] wb_data_o;
wire wb_ack_o;

// ----------------------------------------------------
// DUT
// ----------------------------------------------------

wb_fir_wrapper dut (

    .clk(clk),
    .rst(rst),

    .wb_cyc_i(wb_cyc_i),
    .wb_stb_i(wb_stb_i),
    .wb_we_i(wb_we_i),

    .wb_addr_i(wb_addr_i),
    .wb_data_i(wb_data_i),

    .wb_data_o(wb_data_o),
    .wb_ack_o(wb_ack_o)
);

// ----------------------------------------------------
// CLOCK
// ----------------------------------------------------

initial clk = 0;
always #5 clk = ~clk;

// ----------------------------------------------------
// TEST
// ----------------------------------------------------

initial begin

    $dumpfile("sim/waves/wb_fir.vcd");
    $dumpvars(0, tb_wb_fir_wrapper);

    rst = 1;

    wb_cyc_i = 0;
    wb_stb_i = 0;
    wb_we_i  = 0;

    wb_addr_i = 0;
    wb_data_i = 0;

    #50;

    rst = 0;

    // Program coefficients

    wb_write(32'h10, 1);
    wb_write(32'h14, 1);
    wb_write(32'h18, 1);
    wb_write(32'h1C, 1);
    wb_write(32'h20, 1);
    wb_write(32'h24, 1);
    wb_write(32'h28, 1);
    wb_write(32'h2C, 1);

    // Send impulse

    wb_write(32'h00, 100);

    repeat(10)
        wb_write(32'h00, 0);

    #500;

    $finish;

end

// ----------------------------------------------------
// WB WRITE
// ----------------------------------------------------

task wb_write;

input [31:0] addr;
input [31:0] data;

begin

    @(posedge clk);

    wb_addr_i <= addr;
    wb_data_i <= data;

    wb_we_i  <= 1;
    wb_cyc_i <= 1;
    wb_stb_i <= 1;

    @(posedge clk);

    while (!wb_ack_o)
        @(posedge clk);

    wb_cyc_i <= 0;
    wb_stb_i <= 0;
    wb_we_i  <= 0;

end

endtask

// ----------------------------------------------------
// DEBUG MONITOR
// ----------------------------------------------------

always @(posedge clk) begin

    if (dut.output_valid) begin

        $display(
            "TIME=%0t OUTPUT_VALID sample_out=%0d",
            $time,
            dut.sample_out
        );

    end

end

endmodule

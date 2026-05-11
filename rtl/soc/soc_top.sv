module soc_top (

    input clk,
    input rst
);

// --------------------------------------------------
// CPU Interface
// --------------------------------------------------

wire        mem_valid;
wire        mem_instr;
wire        mem_ready;

wire [31:0] mem_addr;
wire [31:0] mem_wdata;
wire [3:0]  mem_wstrb;

wire [31:0] mem_rdata;

// --------------------------------------------------
// RAM Interface
// --------------------------------------------------

wire ram_sel;

wire [31:0] ram_rdata;

// --------------------------------------------------
// FIR Interface
// --------------------------------------------------

wire fir_sel;

wire [31:0] fir_rdata;
wire fir_ready;

// --------------------------------------------------
// ADDRESS DECODE
// --------------------------------------------------

assign ram_sel = (mem_addr < 32'h40000000);

assign fir_sel = (mem_addr >= 32'h40000000);

// --------------------------------------------------
// PicoRV32
// --------------------------------------------------

picorv32 #(

    .ENABLE_COUNTERS(0),
    .ENABLE_MUL(1),
    .ENABLE_DIV(1)

) cpu (

    .clk         (clk),
    .resetn      (~rst),

    .mem_valid   (mem_valid),
    .mem_instr   (mem_instr),
    .mem_ready   (mem_ready),

    .mem_addr    (mem_addr),
    .mem_wdata   (mem_wdata),
    .mem_wstrb   (mem_wstrb),

    .mem_rdata   (mem_rdata),

    .irq         (32'b0),
    .eoi         (),

    .trace_valid (),
    .trace_data  ()
);

// --------------------------------------------------
// RAM
// --------------------------------------------------

simple_ram ram (

    .clk(clk),

    .mem_valid(mem_valid && ram_sel),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_wstrb(mem_wstrb),

    .mem_rdata(ram_rdata)
);

// --------------------------------------------------
// FIR WRAPPER
// --------------------------------------------------

wb_fir_wrapper fir (

    .clk(clk),
    .rst(rst),

    .wb_cyc_i(mem_valid && fir_sel),
    .wb_stb_i(mem_valid && fir_sel),
    .wb_we_i(|mem_wstrb),

    .wb_addr_i(mem_addr),
    .wb_data_i(mem_wdata),

    .wb_data_o(fir_rdata),
    .wb_ack_o(fir_ready)
);

// --------------------------------------------------
// READ MUX
// --------------------------------------------------

assign mem_rdata =
    ram_sel ? ram_rdata :
    fir_sel ? fir_rdata :
    32'h00000000;

// --------------------------------------------------
// READY
// --------------------------------------------------

assign mem_ready =
    ram_sel ? 1'b1 :
    fir_sel ? fir_ready :
    1'b1;

endmodule

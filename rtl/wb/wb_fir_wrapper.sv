module wb_fir_wrapper (

    input clk,
    input rst,

    // Wishbone
    input         wb_cyc_i,
    input         wb_stb_i,
    input         wb_we_i,

    input  [31:0] wb_addr_i,
    input  [31:0] wb_data_i,

    output reg [31:0] wb_data_o,
    output reg        wb_ack_o
);


// --------------------------------------------------
// FIR INTERFACE
// --------------------------------------------------

reg sample_valid;
reg signed [15:0] sample_in;

reg pending_sample_valid;
reg signed [15:0] pending_sample;


// --------------------------------------------------
// SIMPLE BUS EDGE DETECT
// --------------------------------------------------

reg wb_access_d;

wire wb_access;
wire wb_access_pulse;

assign wb_access =
    wb_cyc_i && wb_stb_i;

assign wb_access_pulse =
    wb_access && !wb_access_d;


// --------------------------------------------------
// FIR FIXED COEFF CONNECTIONS
// --------------------------------------------------

wire coeff_wr_en;
wire [2:0] coeff_addr;
wire signed [15:0] coeff_data;

assign coeff_wr_en = 0;
assign coeff_addr  = 0;
assign coeff_data  = 0;


// --------------------------------------------------
// FIR OUTPUTS
// --------------------------------------------------

wire signed [39:0] sample_out;
wire output_valid;

reg [31:0] debug_last_output;


// --------------------------------------------------
// FIR CORE
// --------------------------------------------------

fir_core fir_inst (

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


// --------------------------------------------------
// MAIN LOGIC
// --------------------------------------------------

always @(posedge clk) begin

    if (rst) begin

        wb_ack_o <= 0;

        sample_valid <= 0;
        sample_in <= 0;

        pending_sample_valid <= 0;
        pending_sample <= 0;

        debug_last_output <= 0;

        wb_access_d <= 0;

    end
    else begin

        // ------------------------------------------
        // defaults
        // ------------------------------------------

        wb_ack_o <= 0;

        sample_valid <= pending_sample_valid;
        sample_in <= pending_sample;

        pending_sample_valid <= 0;

        wb_access_d <= wb_access;

        // ------------------------------------------
        // capture FIR output
        // ------------------------------------------

        if (output_valid)
            debug_last_output <= sample_out[31:0];

        // ------------------------------------------
        // new WB transaction
        // ------------------------------------------

        if (wb_access_pulse) begin

            wb_ack_o <= 1;

            // --------------------------------------
            // WRITE
            // --------------------------------------

            if (wb_we_i) begin

                case (wb_addr_i)

                    // sample input register

                    32'h40000000: begin

                        pending_sample <= wb_data_i[15:0];
                        pending_sample_valid <= 1;

                    end

                endcase

            end

            // --------------------------------------
            // READ
            // --------------------------------------

            else begin

                case (wb_addr_i)

32'h40000008:
    wb_data_o <= sample_out[31:0];

32'h4000000C:
    wb_data_o <= {31'b0, output_valid};                    // output_valid

            

                    default:
                        wb_data_o <= 0;

                endcase

            end

        end

    end

end

endmodule

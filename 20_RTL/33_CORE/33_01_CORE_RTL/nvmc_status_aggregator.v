`timescale 1ns/1ps

module nvmc_status_aggregator #(
    parameter STATUS_W = 12,
    parameter ERROR_W  = 16,
    parameter RS_LV    = 0
) (
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     status_clr,
    input  wire [STATUS_W-1:0]      stream_status_i,
    input  wire [STATUS_W-1:0]      rx_status_i,
    input  wire [STATUS_W-1:0]      parse_status_i,
    input  wire [STATUS_W-1:0]      len_status_i,
    input  wire [STATUS_W-1:0]      mem_status_i,
    input  wire [STATUS_W-1:0]      cq_status_i,
    input  wire [STATUS_W-1:0]      queue_status_i,
    input  wire [STATUS_W-1:0]      axi_status_i,
    input  wire [STATUS_W-1:0]      intr_status_i,
    output wire                     status_valid_o,
    output wire [7:0]               status_code_o,
    output wire [ERROR_W-1:0]       error_o
);

    reg [1:0] rst_sync;
    wire      rst_n_sync;

    generate
        if (RS_LV == 0) begin : g_rst_low
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end else begin : g_rst_high
            always @(posedge clk or posedge rst_n) begin
                if (rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end
    endgenerate

    assign rst_n_sync = rst_sync[1];

    wire [8:0] valid_vec;
    assign valid_vec = {parse_status_i[STATUS_W-1],
                        mem_status_i[STATUS_W-1],
                        cq_status_i[STATUS_W-1],
                        axi_status_i[STATUS_W-1],
                        rx_status_i[STATUS_W-1],
                        len_status_i[STATUS_W-1],
                        queue_status_i[STATUS_W-1],
                        intr_status_i[STATUS_W-1],
                        stream_status_i[STATUS_W-1]};

    assign status_valid_o = |valid_vec;

    reg [6:0] code_mux;
    always @(*) begin
        code_mux = 7'd0;
        if (parse_status_i[STATUS_W-1])
            code_mux = parse_status_i[6:0];
        else if (mem_status_i[STATUS_W-1])
            code_mux = mem_status_i[6:0];
        else if (cq_status_i[STATUS_W-1])
            code_mux = cq_status_i[6:0];
        else if (axi_status_i[STATUS_W-1])
            code_mux = axi_status_i[6:0];
        else if (rx_status_i[STATUS_W-1])
            code_mux = rx_status_i[6:0];
        else if (len_status_i[STATUS_W-1])
            code_mux = len_status_i[6:0];
        else if (queue_status_i[STATUS_W-1])
            code_mux = queue_status_i[6:0];
        else if (intr_status_i[STATUS_W-1])
            code_mux = intr_status_i[6:0];
        else if (stream_status_i[STATUS_W-1])
            code_mux = stream_status_i[6:0];
    end

    assign status_code_o = {1'b0, code_mux};

    wire [3:0] err_drbb  = rx_status_i[STATUS_W-2:STATUS_W-5] |
                           parse_status_i[STATUS_W-2:STATUS_W-5] |
                           len_status_i[STATUS_W-2:STATUS_W-5] |
                           mem_status_i[STATUS_W-2:STATUS_W-5];
    wire [3:0] err_cq    = cq_status_i[STATUS_W-2:STATUS_W-5] |
                           queue_status_i[STATUS_W-2:STATUS_W-5];
    wire [3:0] err_axi   = axi_status_i[STATUS_W-2:STATUS_W-5];
    wire [3:0] err_sti   = stream_status_i[STATUS_W-2:STATUS_W-5] |
                           intr_status_i[STATUS_W-2:STATUS_W-5];

    wire [ERROR_W-1:0] err_next = {err_sti, err_axi, err_cq, err_drbb};

    reg [ERROR_W-1:0] error_ff;
    assign error_o = error_ff;

    always @(posedge clk) begin
        if (!rst_n_sync)
            error_ff <= {ERROR_W{1'b0}};
        else if (status_clr)
            error_ff <= err_next;
        else
            error_ff <= error_ff | err_next;
    end

endmodule

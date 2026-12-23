`timescale 1ns/1ps

module nvmc_drbb_mem_shell #(
    parameter DATA_W      = 512,
    parameter UID_W       = 16,
    parameter CH_W        = 2,
    parameter LEN_W       = 16,
    parameter DRBB_ADDR_W = 32,
    parameter ECC_W       = 8,
    parameter STATUS_W    = 12,
    parameter RS_LV       = 0
) (
    input  wire                       clk,
    input  wire                       rst_n,
    input  wire                       s_len_valid,
    output wire                       s_len_ready,
    input  wire [DRBB_ADDR_W-1:0]     s_len_addr,
    input  wire [LEN_W-1:0]           s_len_len,
    input  wire [UID_W-1:0]           s_len_uid,
    input  wire [CH_W-1:0]            s_len_channel,
    input  wire [2:0]                 s_len_op,
    input  wire [DATA_W-1:0]          s_len_wdata,
    output wire                       m_cq_valid,
    input  wire                       m_cq_ready,
    output wire [DATA_W-1:0]          m_cq_data,
    output wire [UID_W-1:0]           m_cq_uid,
    output wire [CH_W-1:0]            m_cq_channel,
    output wire [ECC_W-1:0]           m_cq_ecc,
    output wire                       m_cq_last,
    output wire [STATUS_W-1:0]        status_o
);

    localparam integer BANK_COUNT = 4;
    localparam integer BANK_DEPTH = 64;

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

    reg [DATA_W-1:0] bank_data [0:BANK_COUNT-1][0:BANK_DEPTH-1];
    reg [ECC_W-1:0]  bank_ecc  [0:BANK_COUNT-1][0:BANK_DEPTH-1];

    wire [1:0]  bank_sel = s_len_channel[1:0];



    wire [5:0]  bank_idx = s_len_addr[11:6];

    reg [ECC_W-1:0] ecc_write;
    integer e;
    integer j;
    always @(*) begin
        ecc_write = {ECC_W{1'b0}};
        for (e = 0; e < (DATA_W/8); e = e + 1)
            for (j = 0; j < 8; j = j + 1)
                ecc_write[j] = ecc_write[j] ^ s_len_wdata[(e*8)+j];
    end

    wire [DATA_W-1:0] read_data = bank_data[bank_sel][bank_idx];
    wire [ECC_W-1:0]  read_ecc  = bank_ecc[bank_sel][bank_idx];

    reg [ECC_W-1:0] ecc_read;
    integer r;
    always @(*) begin
        ecc_read = {ECC_W{1'b0}};
        for (r = 0; r < (DATA_W/8); r = r + 1)
            for (j = 0; j < 8; j = j + 1)
                ecc_read[j] = ecc_read[j] ^ read_data[(r*8)+j];
    end

    reg                 out_valid;
    reg [DATA_W-1:0]    out_data;
    reg [UID_W-1:0]     out_uid;
    reg [CH_W-1:0]      out_ch;
    reg [ECC_W-1:0]     out_ecc;

    assign m_cq_valid   = out_valid;
    assign m_cq_data    = out_data;
    assign m_cq_uid     = out_uid;
    assign m_cq_channel = out_ch;
    assign m_cq_ecc     = out_ecc;
    assign m_cq_last    = 1'b1;

    assign s_len_ready = !out_valid || m_cq_ready;

    reg [STATUS_W-1:0] status_ff;
    assign status_o = status_ff;

    integer f;
    integer b;

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            out_valid <= 1'b0;
            out_data  <= {DATA_W{1'b0}};
            out_uid   <= {UID_W{1'b0}};
            out_ch    <= {CH_W{1'b0}};
            out_ecc   <= {ECC_W{1'b0}};
            status_ff <= {STATUS_W{1'b0}};
            for (b = 0; b < BANK_COUNT; b = b + 1) begin
                for (f = 0; f < BANK_DEPTH; f = f + 1) begin
                    bank_data[b][f] <= {DATA_W{1'b0}};
                    bank_ecc[b][f]  <= {ECC_W{1'b0}};
                end
            end
        end else begin
            if (out_valid && m_cq_ready)
                out_valid <= 1'b0;

            if (s_len_valid && s_len_ready) begin
                case (s_len_op)
                    3'd0: begin
                        out_data  <= read_data;
                        out_ecc   <= read_ecc;
                        out_uid   <= s_len_uid;
                        out_ch    <= s_len_channel;
                        out_valid <= 1'b1;
                        if (read_ecc != ecc_read)
                            status_ff <= {1'b1, 4'd1,
                                          {(STATUS_W-5){1'b0}}};
                    end
                    3'd1: begin
                        bank_data[bank_sel][bank_idx] <= s_len_wdata;
                        bank_ecc[bank_sel][bank_idx]  <= ecc_write;
                        out_data  <= s_len_wdata;
                        out_ecc   <= ecc_write;
                        out_uid   <= s_len_uid;
                        out_ch    <= s_len_channel;
                        out_valid <= 1'b1;
                    end
                    3'd2: begin
                        out_valid <= 1'b0;
                        if (read_ecc != ecc_read)
                            status_ff <= {1'b1, 4'd1,
                                          {(STATUS_W-5){1'b0}}};
                        else
                            status_ff <= {1'b1, 4'd0,
                                          {(STATUS_W-5){1'b0}}};
                    end
                    3'd3: begin
                        for (f = 0; f < BANK_DEPTH; f = f + 1) begin
                            bank_data[s_len_channel[1:0]][f] <= {DATA_W{1'b0}};
                            bank_ecc[s_len_channel[1:0]][f]  <= {ECC_W{1'b0}};
                        end
                        out_valid <= 1'b0;
                        status_ff <= {1'b1, 4'd3,
                                      {(STATUS_W-5){1'b0}}};
                    end
                    default: begin
                        out_valid <= 1'b0;
                        status_ff <= {1'b1, 4'd2,
                                      {(STATUS_W-5){1'b0}}};
                    end
                endcase
            end
        end
    end

endmodule

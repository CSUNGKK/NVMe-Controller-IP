`timescale 1ns/1ps

module nvmc_cq_ring_engine #(
    parameter DATA_W      = 512,
    parameter UID_W       = 16,
    parameter CH_W        = 2,
    parameter CQ_CMD_W    = 128,
    parameter AXI_ID_W    = 12,
    parameter AXI_ADDR_W  = 64,
    parameter CQ_VEC_W    = 11,
    parameter ECC_W       = 8,
    parameter QUEUE_DEPTH = 32,
    parameter STATUS_W    = 12,
    parameter RS_LV       = 0
) (
    input  wire                       clk,
    input  wire                       rst_n,
    input  wire                       s_parse_valid,
    output wire                       s_parse_ready,
    input  wire [CQ_CMD_W-1:0]        s_parse_cmd,
    input  wire [UID_W-1:0]           s_parse_uid,
    input  wire [CH_W-1:0]            s_parse_channel,
    input  wire                       s_mem_valid,
    output wire                       s_mem_ready,
    input  wire [DATA_W-1:0]          s_mem_data,
    input  wire [UID_W-1:0]           s_mem_uid,
    input  wire [CH_W-1:0]            s_mem_channel,
    input  wire [ECC_W-1:0]           s_mem_ecc,
    input  wire                       s_mem_last,
    input  wire                       s_axi_bvalid,
    input  wire [AXI_ID_W-1:0]        s_axi_bid,
    input  wire [1:0]                 s_axi_bresp,
    output wire                       m_queue_valid,
    input  wire                       m_queue_ready,
    output wire [DATA_W-1:0]          m_queue_data,
    output wire [UID_W-1:0]           m_queue_uid,
    output wire [CH_W-1:0]            m_queue_channel,
    output wire [AXI_ADDR_W-1:0]      m_queue_addr,
    output wire [AXI_ID_W-1:0]        m_queue_id,
    output wire                       m_queue_last,
    output wire                       m_intr_valid,
    output wire [CQ_VEC_W-1:0]        m_intr_vector,
    output wire                       m_intr_level,
    input  wire                       s_intr_ack,
    output wire [STATUS_W-1:0]        status_o
);



    localparam integer IDX_W  = (QUEUE_DEPTH <= 2) ? 1 : $clog2(QUEUE_DEPTH);
    localparam integer IDX_AW = IDX_W + 1;

    localparam [1:0] ST_FREE = 2'd0;
    localparam [1:0] ST_ALLOC = 2'd1;
    localparam [1:0] ST_WRITTEN = 2'd2;
    localparam [1:0] ST_SENT = 2'd3;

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

    reg [1:0]              entry_state [0:QUEUE_DEPTH-1];
    reg [UID_W-1:0]        entry_uid   [0:QUEUE_DEPTH-1];
    reg [CH_W-1:0]         entry_ch    [0:QUEUE_DEPTH-1];
    reg [CQ_CMD_W-1:0]     entry_cmd   [0:QUEUE_DEPTH-1];
    reg [AXI_ADDR_W-1:0]   entry_addr  [0:QUEUE_DEPTH-1];
    reg [AXI_ID_W-1:0]     entry_id    [0:QUEUE_DEPTH-1];
    reg [CQ_VEC_W-1:0]     entry_vec   [0:QUEUE_DEPTH-1];
    reg [DATA_W-1:0]       entry_data  [0:QUEUE_DEPTH-1];
    reg [ECC_W-1:0]        entry_ecc   [0:QUEUE_DEPTH-1];
    reg                    entry_last  [0:QUEUE_DEPTH-1];

    reg [IDX_W-1:0] alloc_bin;
    reg [IDX_W-1:0] alloc_gray;
    reg [IDX_W-1:0] retire_bin;
    reg [IDX_W-1:0] retire_gray;


    reg        free_valid;
    reg [IDX_AW-1:0] free_idx;
    reg        uid_dup;
    integer i;
    always @(*) begin
        free_valid = 1'b0;
        free_idx   = {IDX_AW{1'b0}};
        uid_dup    = 1'b0;
        for (i = 0; i < QUEUE_DEPTH; i = i + 1) begin
            if ((entry_state[i] == ST_FREE) && !free_valid) begin
                free_valid = 1'b1;
                free_idx   = i[IDX_AW-1:0];
            end
            if ((entry_state[i] != ST_FREE) &&
                (entry_uid[i] == s_parse_uid))
                uid_dup = 1'b1;
        end
    end


    reg        mem_hit;
    reg [IDX_AW-1:0] mem_hit_idx;
    integer j;
    always @(*) begin
        mem_hit     = 1'b0;
        mem_hit_idx = {IDX_AW{1'b0}};
        for (j = 0; j < QUEUE_DEPTH; j = j + 1) begin
            if ((entry_state[j] == ST_ALLOC) &&
                (entry_uid[j] == s_mem_uid)) begin
                mem_hit     = 1'b1;
                mem_hit_idx = j[IDX_AW-1:0];
            end
        end
    end


    reg        out_written;
    reg [IDX_AW-1:0] out_idx;
    integer k;
    always @(*) begin
        out_written = 1'b0;
        out_idx     = {IDX_AW{1'b0}};
        for (k = 0; k < QUEUE_DEPTH; k = k + 1) begin
            if ((entry_state[k] == ST_WRITTEN) && !out_written) begin
                out_written = 1'b1;
                out_idx     = k[IDX_AW-1:0];
            end
        end
    end


    reg        b_hit;
    reg [IDX_AW-1:0] b_idx;
    integer b;
    always @(*) begin
        b_hit = 1'b0;
        b_idx = {IDX_AW{1'b0}};
        for (b = 0; b < QUEUE_DEPTH; b = b + 1) begin
            if ((entry_state[b] == ST_SENT) &&
                (entry_id[b] == s_axi_bid) && !b_hit) begin
                b_hit = 1'b1;
                b_idx = b[IDX_AW-1:0];
            end
        end
    end

    wire parse_fire = s_parse_valid && s_parse_ready;
    wire mem_fire   = s_mem_valid && s_mem_ready;
    wire queue_fire = m_queue_valid && m_queue_ready;
    wire b_fire     = s_axi_bvalid && b_hit;




    assign s_parse_ready = free_valid;
    assign s_mem_ready    = mem_hit;

    assign m_queue_valid   = out_written;
    assign m_queue_data    = out_written ? entry_data[out_idx[IDX_W-1:0]] :
                             {DATA_W{1'b0}};
    assign m_queue_uid     = out_written ? entry_uid[out_idx[IDX_W-1:0]] :
                             {UID_W{1'b0}};
    assign m_queue_channel = out_written ? entry_ch[out_idx[IDX_W-1:0]] :
                             {CH_W{1'b0}};
    assign m_queue_addr    = out_written ? entry_addr[out_idx[IDX_W-1:0]] :
                             {AXI_ADDR_W{1'b0}};
    assign m_queue_id      = out_written ? entry_id[out_idx[IDX_W-1:0]] :
                             {AXI_ID_W{1'b0}};
    assign m_queue_last    = out_written ? entry_last[out_idx[IDX_W-1:0]] : 1'b0;

    reg                 intr_pending;
    reg [CQ_VEC_W-1:0]  intr_vector;
    assign m_intr_valid  = intr_pending;
    assign m_intr_vector = intr_vector;
    assign m_intr_level  = intr_pending;

    reg [STATUS_W-1:0] status_ff;
    assign status_o = status_ff;

    integer r;

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            alloc_bin  <= {IDX_W{1'b0}};
            alloc_gray <= {IDX_W{1'b0}};
            retire_bin <= {IDX_W{1'b0}};
            retire_gray <= {IDX_W{1'b0}};
            intr_pending <= 1'b0;
            intr_vector  <= {CQ_VEC_W{1'b0}};
            status_ff    <= {STATUS_W{1'b0}};
            for (r = 0; r < QUEUE_DEPTH; r = r + 1) begin
                entry_state[r] <= ST_FREE;
                entry_uid[r]   <= {UID_W{1'b0}};
                entry_ch[r]    <= {CH_W{1'b0}};
                entry_cmd[r]   <= {CQ_CMD_W{1'b0}};
                entry_addr[r]  <= {AXI_ADDR_W{1'b0}};
                entry_id[r]    <= {AXI_ID_W{1'b0}};
                entry_vec[r]   <= {CQ_VEC_W{1'b0}};
                entry_data[r]  <= {DATA_W{1'b0}};
                entry_ecc[r]   <= {ECC_W{1'b0}};
                entry_last[r]  <= 1'b0;
            end
        end else begin
            if (parse_fire) begin
                entry_state[free_idx[IDX_W-1:0]] <= ST_ALLOC;
                entry_uid[free_idx[IDX_W-1:0]]   <= s_parse_uid;
                entry_ch[free_idx[IDX_W-1:0]]    <= s_parse_channel;
                entry_cmd[free_idx[IDX_W-1:0]]   <= s_parse_cmd;
                entry_addr[free_idx[IDX_W-1:0]]  <= s_parse_cmd[125:62];
                entry_id[free_idx[IDX_W-1:0]]    <= s_parse_cmd[29:18];
                entry_vec[free_idx[IDX_W-1:0]]   <= s_parse_cmd[17:7];
                entry_last[free_idx[IDX_W-1:0]]  <= 1'b0;
                alloc_bin  <= alloc_bin + 1'b1;
                alloc_gray <= (alloc_bin + 1'b1) ^
                              ((alloc_bin + 1'b1) >> 1);
            end

            if (mem_fire) begin
                entry_data[mem_hit_idx[IDX_W-1:0]] <= s_mem_data;
                entry_ecc[mem_hit_idx[IDX_W-1:0]]  <= s_mem_ecc;
                entry_last[mem_hit_idx[IDX_W-1:0]] <= s_mem_last;
                if (s_mem_last)
                    entry_state[mem_hit_idx[IDX_W-1:0]] <= ST_WRITTEN;
            end

            if (queue_fire) begin
                entry_state[out_idx[IDX_W-1:0]] <= ST_SENT;
                intr_pending <= 1'b1;
                intr_vector  <= entry_vec[out_idx[IDX_W-1:0]];
            end

            if (b_fire) begin
                entry_state[b_idx[IDX_W-1:0]] <= ST_FREE;
                retire_bin  <= retire_bin + 1'b1;
                retire_gray <= (retire_bin + 1'b1) ^
                               ((retire_bin + 1'b1) >> 1);
                if (s_axi_bresp != 2'b00)
                    status_ff <= {1'b1, 4'd4,
                                  {(STATUS_W-5){1'b0}}};
            end

            if (s_parse_valid && !s_parse_ready)
                status_ff <= {1'b1, uid_dup ? 4'd2 : 4'd1,
                              {(STATUS_W-5){1'b0}}};
            if (s_mem_valid && !s_mem_ready)
                status_ff <= {1'b1, 4'd3,
                              {(STATUS_W-5){1'b0}}};

            if (s_intr_ack)
                intr_pending <= 1'b0;
        end
    end


endmodule

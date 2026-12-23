module nvmc_pcie6_queue_router #(
    parameter integer BANKS = 8,
    parameter integer QIDW  = 11,
    parameter integer LQIDW = 8
) (

    input  wire                   cfg_wr,
    input  wire [QIDW-1:0]        cfg_qid,
    output wire [BANKS-1:0]       bank_cfg_wr,
    output wire [BANKS*LQIDW-1:0] bank_cfg_qid,


    input  wire                   db_wr,
    input  wire [QIDW-1:0]        db_qid,
    output wire [BANKS-1:0]       bank_db_wr,
    output wire [BANKS*LQIDW-1:0] bank_db_qid,


    input  wire [QIDW-1:0]        rd_qid,
    output wire [LQIDW-1:0]       rd_local,


    input  wire [BANKS*64-1:0]    bank_rd_base,
    input  wire [BANKS*16-1:0]    bank_rd_size,
    input  wire [BANKS*16-1:0]    bank_rd_head,
    input  wire [BANKS*16-1:0]    bank_rd_tail,
    input  wire [BANKS*16-1:0]    bank_rd_cqid,
    input  wire [BANKS*16-1:0]    bank_rd_vector,
    input  wire [BANKS*7-1:0]     bank_rd_ctrl,
    input  wire [BANKS-1:0]       bank_rd_port,
    input  wire [BANKS*4-1:0]     bank_rd_index,
    input  wire [BANKS-1:0]       bank_rd_en,
    output wire [63:0]            rd_base,
    output wire [15:0]            rd_size,
    output wire [15:0]            rd_head,
    output wire [15:0]            rd_tail,
    output wire [15:0]            rd_cqid,
    output wire [15:0]            rd_vector,
    output wire [6:0]             rd_ctrl,
    output wire                   rd_port,
    output wire [3:0]             rd_index,
    output wire                   rd_en
);
    wire [2:0] cfg_bank = cfg_qid[QIDW-1:LQIDW];
    wire [2:0] db_bank  = db_qid[QIDW-1:LQIDW];

    assign bank_cfg_wr = cfg_wr ? ({{(BANKS-1){1'b0}}, 1'b1} << cfg_bank) : {BANKS{1'b0}};
    assign bank_db_wr  = db_wr  ? ({{(BANKS-1){1'b0}}, 1'b1} << db_bank)  : {BANKS{1'b0}};

    genvar gi;
    generate
        for (gi = 0; gi < BANKS; gi = gi + 1) begin: g_qid_slice
            assign bank_cfg_qid[gi*LQIDW +: LQIDW] = cfg_qid[LQIDW-1:0];
            assign bank_db_qid[gi*LQIDW +: LQIDW]  = db_qid[LQIDW-1:0];
        end
    endgenerate

    assign rd_local = rd_qid[LQIDW-1:0];
    wire [2:0] rd_bank      = rd_qid[QIDW-1:LQIDW];

    assign rd_base   = bank_rd_base[rd_bank*64 +: 64];
    assign rd_size   = bank_rd_size[rd_bank*16 +: 16];
    assign rd_head   = bank_rd_head[rd_bank*16 +: 16];
    assign rd_tail   = bank_rd_tail[rd_bank*16 +: 16];
    assign rd_cqid   = bank_rd_cqid[rd_bank*16 +: 16];
    assign rd_vector = bank_rd_vector[rd_bank*16 +: 16];
    assign rd_ctrl   = bank_rd_ctrl[rd_bank*7 +: 7];
    assign rd_port   = bank_rd_port[rd_bank];
    assign rd_index  = bank_rd_index[rd_bank*4 +: 4];
    assign rd_en     = bank_rd_en[rd_bank];

endmodule

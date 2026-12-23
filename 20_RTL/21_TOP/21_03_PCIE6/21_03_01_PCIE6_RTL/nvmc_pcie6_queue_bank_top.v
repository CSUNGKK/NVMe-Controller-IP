module nvmc_pcie6_queue_bank_top (
    input  wire          clk,
    input  wire          rst_n,

    input  wire          cfg_wr,
    input  wire [10:0]   cfg_qid,
    input  wire [2:0]    cfg_fld,
    input  wire [63:0]   cfg_data,

    input  wire          db_wr,
    input  wire [10:0]   db_qid,
    input  wire [15:0]   db_tail,

    input  wire [10:0]   rd_qid,
    output wire [63:0]   rd_base,
    output wire [15:0]   rd_size,
    output wire [15:0]   rd_head,
    output wire [15:0]   rd_tail,
    output wire [15:0]   rd_cqid,
    output wire [15:0]   rd_vector,
    output wire [6:0]    rd_ctrl,
    output wire          rd_port,
    output wire [3:0]    rd_index,
    output wire          rd_en,

    output wire [2047:0] db_pulse,
    output wire [2047:0] q_en
);
    wire [7:0]   bank_cfg_wr;
    wire [63:0]  bank_cfg_qid;
    wire [7:0]   bank_db_wr;
    wire [63:0]  bank_db_qid;

    wire [7:0]   rd_local;

    wire [511:0] bank_rd_base;
    wire [127:0] bank_rd_size;
    wire [127:0] bank_rd_head;
    wire [127:0] bank_rd_tail;
    wire [127:0] bank_rd_cqid;
    wire [127:0] bank_rd_vector;
    wire [55:0]  bank_rd_ctrl;
    wire [7:0]   bank_rd_port;
    wire [31:0]  bank_rd_index;
    wire [7:0]   bank_rd_en;

    nvmc_pcie6_queue_router u_router (
        .cfg_wr         (cfg_wr        ),
        .cfg_qid        (cfg_qid       ),
        .bank_cfg_wr    (bank_cfg_wr   ),
        .bank_cfg_qid   (bank_cfg_qid  ),
        .db_wr          (db_wr         ),
        .db_qid         (db_qid        ),
        .bank_db_wr     (bank_db_wr    ),
        .bank_db_qid    (bank_db_qid   ),
        .rd_qid         (rd_qid        ),
        .rd_local       (rd_local      ),
        .bank_rd_base   (bank_rd_base  ),
        .bank_rd_size   (bank_rd_size  ),
        .bank_rd_head   (bank_rd_head  ),
        .bank_rd_tail   (bank_rd_tail  ),
        .bank_rd_cqid   (bank_rd_cqid  ),
        .bank_rd_vector (bank_rd_vector),
        .bank_rd_ctrl   (bank_rd_ctrl  ),
        .bank_rd_port   (bank_rd_port  ),
        .bank_rd_index  (bank_rd_index ),
        .bank_rd_en     (bank_rd_en    ),
        .rd_base        (rd_base       ),
        .rd_size        (rd_size       ),
        .rd_head        (rd_head       ),
        .rd_tail        (rd_tail       ),
        .rd_cqid        (rd_cqid       ),
        .rd_vector      (rd_vector     ),
        .rd_ctrl        (rd_ctrl       ),
        .rd_port        (rd_port       ),
        .rd_index       (rd_index      ),
        .rd_en          (rd_en         )
    );

    genvar gi;
    generate
        for (gi = 0; gi < 8; gi = gi + 1) begin: g_bank
            nvmc_pcie6_queue_bank_ctx #(
                .QUEUES (256),
                .QIDW   (8  ),
                .PORT   ((gi < 4) ? 0 : 1)
            ) u_bank (
                .clk       (clk                        ),
                .rst_n     (rst_n                      ),
                .cfg_wr    (bank_cfg_wr[gi]            ),
                .cfg_qid   (bank_cfg_qid[gi*8 +: 8]    ),
                .cfg_fld   (cfg_fld                    ),
                .cfg_data  (cfg_data                   ),
                .db_wr     (bank_db_wr[gi]             ),
                .db_qid    (bank_db_qid[gi*8 +: 8]     ),
                .db_tail   (db_tail                    ),
                .db_pulse  (db_pulse[gi*256 +: 256]    ),
                .q_en      (q_en[gi*256 +: 256]        ),
                .rd_qid    (rd_local                   ),
                .rd_base   (bank_rd_base[gi*64 +: 64]  ),
                .rd_size   (bank_rd_size[gi*16 +: 16]  ),
                .rd_head   (bank_rd_head[gi*16 +: 16]  ),
                .rd_tail   (bank_rd_tail[gi*16 +: 16]  ),
                .rd_cqid   (bank_rd_cqid[gi*16 +: 16]  ),
                .rd_vector (bank_rd_vector[gi*16 +: 16]),
                .rd_ctrl   (bank_rd_ctrl[gi*7 +: 7]    ),
                .rd_port   (bank_rd_port[gi]           ),
                .rd_index  (bank_rd_index[gi*4 +: 4]   ),
                .rd_en     (bank_rd_en[gi]             )
            );
        end
    endgenerate
endmodule

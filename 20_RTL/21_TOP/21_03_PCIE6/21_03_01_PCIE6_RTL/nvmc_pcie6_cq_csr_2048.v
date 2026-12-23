module nvmc_pcie6_cq_csr_2048 #(
    parameter integer QUEUES = 2048,
    parameter integer QIDW   = 11
) (
    input  wire              clk,
    input  wire              rst_n,


    input  wire              cfg_wr,
    input  wire [QIDW-1:0]   cfg_qid,
    input  wire [2:0]        cfg_fld,
    input  wire [63:0]       cfg_data,


    input  wire [QIDW-1:0]   rd_qid,
    input  wire [2:0]        rd_fld,
    output reg  [63:0]       rd_data,


    output wire [QUEUES-1:0] q_en_vec,
    output wire [QUEUES-1:0] q_intr_en_vec,
    output wire [QUEUES-1:0] q_contiguous_vec,
    output wire [63:0]       base_vec[QUEUES-1:0],
    output wire [15:0]       size_vec[QUEUES-1:0],
    output wire [15:0]       vector_vec[QUEUES-1:0],
    output wire [6:0]        ctrl_id_vec[QUEUES-1:0],
    output wire [12:0]       almost_full_thr_vec[QUEUES-1:0]
);
    reg [63:0]       base_q[0:QUEUES-1];
    reg [15:0]       size_q[0:QUEUES-1];
    reg [15:0]       vector_q[0:QUEUES-1];
    reg [6:0]        ctrl_id_q[0:QUEUES-1];
    reg [12:0]       almost_full_thr_q[0:QUEUES-1];
    reg [QUEUES-1:0] q_en;
    reg [QUEUES-1:0] q_intr_en;
    reg [QUEUES-1:0] q_contiguous;

    assign q_en_vec         = q_en;
    assign q_intr_en_vec    = q_intr_en;
    assign q_contiguous_vec = q_contiguous;

    genvar gi;
    generate
        for (gi = 0; gi < QUEUES; gi = gi + 1) begin: g_ctx_out
            assign base_vec[gi]            = base_q[gi];
            assign size_vec[gi]            = size_q[gi];
            assign vector_vec[gi]          = vector_q[gi];
            assign ctrl_id_vec[gi]         = ctrl_id_q[gi];
            assign almost_full_thr_vec[gi] = almost_full_thr_q[gi];
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q_en         <= {QUEUES{1'b0}};
            q_intr_en    <= {QUEUES{1'b0}};
            q_contiguous <= {QUEUES{1'b0}};
        end else if (cfg_wr) begin
            case (cfg_fld)
                3'd0: base_q[cfg_qid]            <= cfg_data;
                3'd1: size_q[cfg_qid]            <= cfg_data[15:0];
                3'd2: vector_q[cfg_qid]          <= cfg_data[15:0];
                3'd3: ctrl_id_q[cfg_qid]         <= cfg_data[6:0];
                3'd4: almost_full_thr_q[cfg_qid] <= cfg_data[12:0];
                3'd5: q_en[cfg_qid]              <= cfg_data[0];
                3'd6: q_intr_en[cfg_qid]         <= cfg_data[0];
                3'd7: q_contiguous[cfg_qid]      <= cfg_data[0];
                default: ;
            endcase
        end
    end

    always @(*) begin
        case (rd_fld)
            3'd0: rd_data = base_q[rd_qid];
            3'd1: rd_data = {48'd0, size_q[rd_qid]};
            3'd2: rd_data = {48'd0, vector_q[rd_qid]};
            3'd3: rd_data = {57'd0, ctrl_id_q[rd_qid]};
            3'd4: rd_data = {51'd0, almost_full_thr_q[rd_qid]};
            3'd5: rd_data = {63'd0, q_en[rd_qid]};
            3'd6: rd_data = {63'd0, q_intr_en[rd_qid]};
            3'd7: rd_data = {63'd0, q_contiguous[rd_qid]};
            default: rd_data = 64'd0;
        endcase
    end
endmodule

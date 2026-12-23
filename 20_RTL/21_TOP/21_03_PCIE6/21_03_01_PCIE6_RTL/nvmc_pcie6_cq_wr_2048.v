module nvmc_pcie6_cq_wr_2048 #(
    parameter integer QUEUES = 2048,
    parameter integer QIDW   = 11,
    parameter integer DW     = 512
) (
    input  wire              clk,
    input  wire              rst_n,


    input  wire [QUEUES-1:0] cq_en_vec,
    input  wire [QUEUES-1:0] cq_intr_en_vec,
    input  wire [63:0]       cq_base_vec[QUEUES-1:0],
    input  wire [15:0]       cq_vector_vec[QUEUES-1:0],
    input  wire [15:0]       cq_tail_vec[QUEUES-1:0],


    input  wire              cmp_valid,
    input  wire [QIDW-1:0]   cmp_qid,
    input  wire [15:0]       cmp_status,
    input  wire [15:0]       cmp_sq_head,
    input  wire [15:0]       cmp_sq_id,
    input  wire [15:0]       cmp_cmd_id,
    input  wire [31:0]       cmp_dw2,
    input  wire [31:0]       cmp_dw3,


    output reg               m_wr_valid,
    input  wire              m_wr_ready,
    output reg  [63:0]       m_wr_addr,
    output reg  [DW-1:0]     m_wr_data,
    output reg  [DW/8-1:0]   m_wr_strb,
    output reg               m_wr_last,
    output reg  [QIDW-1:0]   m_wr_reqid,


    output wire [15:0]       cq_head_vec[QUEUES-1:0],
    output reg               cq_full,


    output reg               intr_valid,
    output reg               intr_port,
    output reg  [10:0]       intr_vec
);
    reg [15:0]     head_q[0:QUEUES-1];
    reg            pend_valid;
    reg [QIDW-1:0] pend_qid;
    reg [15:0]     pend_status;
    reg [15:0]     pend_sq_head;
    reg [15:0]     pend_sq_id;
    reg [15:0]     pend_cmd_id;
    reg [31:0]     pend_dw2;
    reg [31:0]     pend_dw3;

    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < QUEUES; i = i + 1)
                head_q[i] <= 16'h0000;
        end
        else if (m_wr_valid && m_wr_ready) begin
            head_q[pend_qid] <= head_q[pend_qid] + 16'h0001;
        end
    end

    genvar gi;
    generate
        for (gi = 0; gi < QUEUES; gi = gi + 1) begin: g_head
            assign cq_head_vec[gi] = head_q[gi];
        end
    endgenerate


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_valid  <= 1'b0;
            pend_qid    <= {QIDW{1'b0}};
            pend_status <= 16'h0000;
            pend_sq_head <= 16'h0000;
            pend_sq_id  <= 16'h0000;
            pend_cmd_id <= 16'h0000;
            pend_dw2    <= 32'h0000_0000;
            pend_dw3    <= 32'h0000_0000;
            cq_full     <= 1'b0;
            m_wr_valid  <= 1'b0;
            m_wr_addr   <= 64'h0000_0000_0000_0000;
            m_wr_data   <= {DW{1'b0}};
            m_wr_strb   <= {(DW/8){1'b0}};
            m_wr_last   <= 1'b0;
            m_wr_reqid  <= {QIDW{1'b0}};
            intr_valid  <= 1'b0;
            intr_port   <= 1'b0;
            intr_vec    <= 11'h000;
        end
        else begin
            cq_full    <= 1'b0;
            intr_valid <= 1'b0;


            if (m_wr_valid && m_wr_ready) begin
                head_q[pend_qid] <= head_q[pend_qid] + 16'h0001;
                pend_valid <= 1'b0;
                m_wr_valid <= 1'b0;
                if (cq_intr_en_vec[pend_qid]) begin
                    intr_valid <= 1'b1;
                    intr_port  <= pend_qid[QIDW-1];
                    intr_vec   <= cq_vector_vec[pend_qid][10:0];
                end
            end

            if (!m_wr_valid) begin
                if (pend_valid) begin

                    m_wr_valid <= 1'b1;
                    m_wr_addr  <= cq_base_vec[pend_qid] +
                                  {44'd0, head_q[pend_qid], 4'b0000};
                    m_wr_data  <= {{(DW-128){1'b0}}, pend_dw3, pend_dw2,
                                   pend_sq_id, pend_sq_head, pend_status, pend_cmd_id};
                    m_wr_strb  <= {{(DW/8-2){1'b0}}, 2'h3};
                    m_wr_last  <= 1'b1;
                    m_wr_reqid <= pend_qid;
                end
                else if (cmp_valid) begin
                    if (cq_en_vec[cmp_qid] &&
                        (head_q[cmp_qid] != cq_tail_vec[cmp_qid])) begin
                        pend_valid  <= 1'b1;
                        pend_qid    <= cmp_qid;
                        pend_status <= cmp_status;
                        pend_sq_head <= cmp_sq_head;
                        pend_sq_id  <= cmp_sq_id;
                        pend_cmd_id <= cmp_cmd_id;
                        pend_dw2    <= cmp_dw2;
                        pend_dw3    <= cmp_dw3;
                    end
                    else begin
                        cq_full <= 1'b1;
                    end
                end
            end
        end
    end
endmodule

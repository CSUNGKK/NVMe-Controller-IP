module nvmc_pcie6_queue_bank_ctx #(
    parameter integer QUEUES = 256,
    parameter integer QIDW   = 8,
    parameter integer PORT   = 0
) (
    input  wire              clk,
    input  wire              rst_n,

    input  wire              cfg_wr,
    input  wire [QIDW-1:0]   cfg_qid,
    input  wire [2:0]        cfg_fld,
    input  wire [63:0]       cfg_data,

    input  wire              db_wr,
    input  wire [QIDW-1:0]   db_qid,
    input  wire [15:0]       db_tail,
    output reg  [QUEUES-1:0] db_pulse,
    output reg  [QUEUES-1:0] q_en,

    input  wire [QIDW-1:0]   rd_qid,
    output wire [63:0]       rd_base,
    output wire [15:0]       rd_size,
    output wire [15:0]       rd_head,
    output wire [15:0]       rd_tail,
    output wire [15:0]       rd_cqid,
    output wire [15:0]       rd_vector,
    output wire [6:0]        rd_ctrl,
    output wire              rd_port,
    output wire [3:0]        rd_index,
    output wire              rd_en
);
    reg [63:0] base_q[0:QUEUES-1];
    reg [15:0] size_q[0:QUEUES-1];
    reg [15:0] head_q[0:QUEUES-1];
    reg [15:0] tail_q[0:QUEUES-1];
    reg [15:0] cqid_q[0:QUEUES-1];
    reg [15:0] vector_q[0:QUEUES-1];
    reg [6:0]  ctrl_q[0:QUEUES-1];

    assign rd_base   = base_q[rd_qid];
    assign rd_size   = size_q[rd_qid];
    assign rd_head   = head_q[rd_qid];
    assign rd_tail   = tail_q[rd_qid];
    assign rd_cqid   = cqid_q[rd_qid];
    assign rd_vector = vector_q[rd_qid];
    assign rd_ctrl   = ctrl_q[rd_qid];
    assign rd_port   = (PORT != 0);
    assign rd_index  = rd_qid[3:0];
    assign rd_en     = q_en[rd_qid];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q_en     <= {QUEUES{1'b0}};
            db_pulse <= {QUEUES{1'b0}};
        end else begin
            db_pulse <= {QUEUES{1'b0}};
            if (cfg_wr) begin
                case (cfg_fld)
                    3'd0: base_q[cfg_qid]   <= cfg_data;
                    3'd1: size_q[cfg_qid]   <= cfg_data[15:0];
                    3'd2: head_q[cfg_qid]   <= cfg_data[15:0];
                    3'd3: tail_q[cfg_qid]   <= cfg_data[15:0];
                    3'd4: cqid_q[cfg_qid]   <= cfg_data[15:0];
                    3'd5: vector_q[cfg_qid] <= cfg_data[15:0];
                    3'd6: ctrl_q[cfg_qid]   <= cfg_data[6:0];
                    default: ;
                endcase
                if (cfg_fld == 3'd6)
                    q_en[cfg_qid] <= cfg_data[63];
            end
            if (db_wr) begin
                tail_q[db_qid] <= db_tail;
                db_pulse[db_qid] <= 1'b1;
            end
        end
    end
endmodule

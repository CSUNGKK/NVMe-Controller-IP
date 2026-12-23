module nvmc_pcie6_cq_map_2048 #(
    parameter integer QUEUES = 2048,
    parameter integer QIDW   = 11
) (
    input  wire              clk,
    input  wire              rst_n,


    input  wire [QUEUES-1:0] cq_en_vec,
    input  wire [15:0]       cq_size_vec[QUEUES-1:0],


    input  wire              db_wr,
    input  wire [QIDW-1:0]   db_qid,
    input  wire [15:0]       db_tail,


    output reg  [QUEUES-1:0] db_pulse_vec,
    output wire [QUEUES-1:0] hdbl_wr_vec,
    output wire [15:0]       tail_vec[QUEUES-1:0],


    output reg               inv_valid,
    output reg  [QIDW-1:0]   inv_qid,
    output reg  [2:0]        inv_err
);
    reg [15:0] tail_q[0:QUEUES-1];

    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < QUEUES; i = i + 1)
                tail_q[i] <= 16'h0000;
        end
        else if (db_wr && cq_en_vec[db_qid] && (db_tail < cq_size_vec[db_qid]) &&
                 (db_tail != tail_q[db_qid])) begin
            tail_q[db_qid] <= db_tail;
        end
    end

    genvar gi;
    generate
        for (gi = 0; gi < QUEUES; gi = gi + 1) begin: g_tail
            assign tail_vec[gi] = tail_q[gi];
        end
    endgenerate


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            db_pulse_vec <= {QUEUES{1'b0}};
        else begin
            db_pulse_vec <= {QUEUES{1'b0}};
            if (db_wr && cq_en_vec[db_qid] && (db_tail < cq_size_vec[db_qid]) &&
                (db_tail != tail_q[db_qid]))
                db_pulse_vec[db_qid] <= 1'b1;
        end
    end

    assign hdbl_wr_vec = db_pulse_vec;


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            inv_valid <= 1'b0;
            inv_qid   <= {QIDW{1'b0}};
            inv_err   <= 3'b000;
        end
        else begin
            inv_valid <= 1'b0;
            inv_err   <= 3'b000;
            if (db_wr) begin
                inv_qid <= db_qid;
                if (!cq_en_vec[db_qid]) begin
                    inv_valid <= 1'b1;
                    inv_err   <= 3'b001;
                end
                else if (db_tail >= cq_size_vec[db_qid]) begin
                    inv_valid <= 1'b1;
                    inv_err   <= 3'b010;
                end
                else if (db_tail == tail_q[db_qid]) begin
                    inv_valid <= 1'b1;
                    inv_err   <= 3'b100;
                end
            end
        end
    end
endmodule

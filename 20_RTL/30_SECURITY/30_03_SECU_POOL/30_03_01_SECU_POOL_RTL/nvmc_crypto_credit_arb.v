`timescale 1ns/1ps

module nvmc_crypto_credit_arb #(
    parameter CREDIT_W = 8,
    parameter REQ_N    = 4
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire [REQ_N-1:0]     s_req,
    input  wire [REQ_N-1:0]     s_release,
    input  wire [REQ_N*CREDIT_W-1:0] cfg_credit,
    input  wire                 cfg_load,

    output wire                 m_valid,
    input  wire                 m_ready,
    output wire [1:0]           m_sel,
    output wire [CREDIT_W-1:0]  m_credit,

    output wire [3:0]           status_code
);

    wire rst_n_sync;

    nvmc_c1_reset_sync u_rst_sync (
        .clk        (clk),
        .rst_n      (rst_n),
        .rst_n_sync (rst_n_sync)
    );

    reg [CREDIT_W-1:0] credit0;
    reg [CREDIT_W-1:0] credit1;
    reg [CREDIT_W-1:0] credit2;
    reg [CREDIT_W-1:0] credit3;
    reg [1:0]          rr_ptr;

    wire [CREDIT_W-1:0] credit_sel0;
    wire [CREDIT_W-1:0] credit_sel1;
    wire [CREDIT_W-1:0] credit_sel2;
    wire [CREDIT_W-1:0] credit_sel3;

    wire req0_ok;
    wire req1_ok;
    wire req2_ok;
    wire req3_ok;
    wire [3:0] req_ok;
    reg  [3:0] grant_oh;
    wire       fire;

    assign credit_sel0 = credit0;
    assign credit_sel1 = credit1;
    assign credit_sel2 = credit2;
    assign credit_sel3 = credit3;

    assign req0_ok = s_req[0] && (credit0 != {CREDIT_W{1'b0}});
    assign req1_ok = s_req[1] && (credit1 != {CREDIT_W{1'b0}});
    assign req2_ok = s_req[2] && (credit2 != {CREDIT_W{1'b0}});
    assign req3_ok = s_req[3] && (credit3 != {CREDIT_W{1'b0}});
    assign req_ok  = {req3_ok, req2_ok, req1_ok, req0_ok};



    always @(*) begin
        grant_oh = 4'b0000;
        case (rr_ptr)
            2'd0: begin
                if      (req_ok[0]) grant_oh[0] = 1'b1;
                else if (req_ok[1]) grant_oh[1] = 1'b1;
                else if (req_ok[2]) grant_oh[2] = 1'b1;
                else if (req_ok[3]) grant_oh[3] = 1'b1;
            end
            2'd1: begin
                if      (req_ok[1]) grant_oh[1] = 1'b1;
                else if (req_ok[2]) grant_oh[2] = 1'b1;
                else if (req_ok[3]) grant_oh[3] = 1'b1;
                else if (req_ok[0]) grant_oh[0] = 1'b1;
            end
            2'd2: begin
                if      (req_ok[2]) grant_oh[2] = 1'b1;
                else if (req_ok[3]) grant_oh[3] = 1'b1;
                else if (req_ok[0]) grant_oh[0] = 1'b1;
                else if (req_ok[1]) grant_oh[1] = 1'b1;
            end
            default: begin
                if      (req_ok[3]) grant_oh[3] = 1'b1;
                else if (req_ok[0]) grant_oh[0] = 1'b1;
                else if (req_ok[1]) grant_oh[1] = 1'b1;
                else if (req_ok[2]) grant_oh[2] = 1'b1;
            end
        endcase
    end

    assign m_valid = |grant_oh;
    assign fire    = m_valid && m_ready;

    assign m_sel = grant_oh[3] ? 2'd3 :
                   grant_oh[2] ? 2'd2 :
                   grant_oh[1] ? 2'd1 : 2'd0;

    assign m_credit = (m_sel == 2'd3) ? credit_sel3 :
                      (m_sel == 2'd2) ? credit_sel2 :
                      (m_sel == 2'd1) ? credit_sel1 : credit_sel0;

    assign status_code = 4'h0;

    always @(posedge clk or negedge rst_n_sync) begin
        if (!rst_n_sync) begin
            credit0 <= {CREDIT_W{1'b0}};
            credit1 <= {CREDIT_W{1'b0}};
            credit2 <= {CREDIT_W{1'b0}};
            credit3 <= {CREDIT_W{1'b0}};
            rr_ptr  <= 2'd0;
        end else begin
            if (cfg_load) begin
                credit0 <= cfg_credit[CREDIT_W-1:0];
                credit1 <= cfg_credit[(2*CREDIT_W)-1:CREDIT_W];
                credit2 <= cfg_credit[(3*CREDIT_W)-1:(2*CREDIT_W)];
                credit3 <= cfg_credit[(4*CREDIT_W)-1:(3*CREDIT_W)];
            end else begin
                if (fire && (m_sel == 2'd0))
                    credit0 <= credit0 - {{(CREDIT_W-1){1'b0}}, 1'b1}
                               + {{(CREDIT_W-1){1'b0}}, s_release[0]};
                else if (s_release[0])
                    credit0 <= credit0 + {{(CREDIT_W-1){1'b0}}, 1'b1};

                if (fire && (m_sel == 2'd1))
                    credit1 <= credit1 - {{(CREDIT_W-1){1'b0}}, 1'b1}
                               + {{(CREDIT_W-1){1'b0}}, s_release[1]};
                else if (s_release[1])
                    credit1 <= credit1 + {{(CREDIT_W-1){1'b0}}, 1'b1};

                if (fire && (m_sel == 2'd2))
                    credit2 <= credit2 - {{(CREDIT_W-1){1'b0}}, 1'b1}
                               + {{(CREDIT_W-1){1'b0}}, s_release[2]};
                else if (s_release[2])
                    credit2 <= credit2 + {{(CREDIT_W-1){1'b0}}, 1'b1};

                if (fire && (m_sel == 2'd3))
                    credit3 <= credit3 - {{(CREDIT_W-1){1'b0}}, 1'b1}
                               + {{(CREDIT_W-1){1'b0}}, s_release[3]};
                else if (s_release[3])
                    credit3 <= credit3 + {{(CREDIT_W-1){1'b0}}, 1'b1};
            end

            if (fire)
                rr_ptr <= (m_sel == 2'd3) ? 2'd0 : (m_sel + 2'd1);
        end
    end

endmodule

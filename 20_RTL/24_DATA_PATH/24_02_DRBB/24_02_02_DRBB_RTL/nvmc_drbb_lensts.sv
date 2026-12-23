module nvmc_drbb_lensts
(
 input                       eng_cq_req,
 input         [9+11-1:0]    eng_cq_req_info,
 output logic                eng_cq_ack,

 input                       cfg_uid_en,
 input         [1+16+11-1:0] cfg_uid_prtinfo,

 output logic                rls_uid_en,
 output logic  [18:0]        uid_sts,

 input                       clr_uid_en,
 input                       hwrls_uid_en,

 output logic                rd_uidinfo_req,
 input                       rd_uidinfo_ack,

 input                       test_mode,
 input                       scan_en,

 input                       clk,
 input                       rst_n
);

localparam [1:0] HS_IDLE  = 2'b00;
localparam [1:0] HS_PROBE = 2'b01;
localparam [1:0] HS_ACK   = 2'b10;

logic [8:0]  req_len;
logic [15:0] cfg_len_in;
logic        cfg_updcq_in;

logic        active_q;
logic [15:0] cfg_len_q;
logic        updcq_q;
logic        req_seen_q;
logic [16:0] acc_len_q;
logic [1:0]  hs_q;
logic [1:0]  hs_d;
logic        read_req_q;
logic        release_q;

logic        target_reached;
logic        read_done;
logic        poll_now;

assign req_len      = eng_cq_req_info[8:0];
assign cfg_len_in   = cfg_uid_prtinfo[26:11];
assign cfg_updcq_in = cfg_uid_prtinfo[27];

assign target_reached = (acc_len_q == ({1'b0, cfg_len_q} + 17'd1));
assign read_done      = read_req_q & rd_uidinfo_ack;
assign poll_now       = hs_q[0];

assign eng_cq_ack     = hs_q[1];
assign rd_uidinfo_req = read_req_q;
assign rls_uid_en     = release_q;
assign uid_sts        = {acc_len_q, updcq_q, active_q};

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    active_q  <= 1'b0;
    cfg_len_q <= 16'd0;
    updcq_q   <= 1'b0;
  end else begin
    if (cfg_uid_en) begin
      active_q <= 1'b1;
    end else if (clr_uid_en || hwrls_uid_en) begin
      active_q <= 1'b0;
    end

    if (clr_uid_en) begin
      cfg_len_q <= 16'd0;
      updcq_q   <= 1'b0;
    end else if (cfg_uid_en) begin
      cfg_len_q <= cfg_len_in;
      updcq_q   <= cfg_updcq_in;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    acc_len_q  <= 17'd0;
    req_seen_q <= 1'b0;
  end else begin
    if (clr_uid_en || cfg_uid_en) begin
      acc_len_q <= 17'd0;
    end else if (eng_cq_req && !req_seen_q) begin
      acc_len_q <= acc_len_q + {8'd0, req_len};
    end

    if (eng_cq_req) begin
      req_seen_q <= ~hs_q[1];
    end
  end
end

always_comb begin
  hs_d = hs_q;
  case (hs_q)
    HS_IDLE: begin
      if (target_reached && read_done) begin
        hs_d = HS_ACK;
      end else if (eng_cq_req) begin
        hs_d = HS_PROBE;
      end
    end
    HS_PROBE: begin
      if (!target_reached || read_done) begin
        hs_d = HS_ACK;
      end
    end
    HS_ACK: begin
      if (!(target_reached && read_done)) begin
        hs_d = HS_IDLE;
      end
    end
    default: begin
      if (target_reached && !read_done) begin
        hs_d = HS_IDLE;
      end else begin
        hs_d = HS_ACK;
      end
    end
  endcase
end

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hs_q       <= HS_IDLE;
    read_req_q <= 1'b0;
    release_q  <= 1'b0;
  end else begin
    hs_q <= hs_d;

    if (read_done) begin
      read_req_q <= 1'b0;
    end else if (poll_now && target_reached) begin
      read_req_q <= 1'b1;
    end

    release_q <= hwrls_uid_en | clr_uid_en;
  end
end

endmodule

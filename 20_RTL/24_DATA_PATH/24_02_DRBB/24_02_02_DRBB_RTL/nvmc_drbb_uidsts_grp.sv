module nvmc_drbb_uidsts_grp
(
  input               cfg_uid_en,
  input        [5:0]  cfg_uid,
  input               rls_uid_en,
  input        [5:0]  rls_uid,
  output logic [63:0] uid_inuse_grp,
  input               clk,
  input               rst_n
);




  wire [1:0]  cfg_lane;
  wire [1:0]  rls_lane;
  wire [3:0]  cfg_hit;
  wire [3:0]  rls_hit;

  assign cfg_lane = cfg_uid[5:4];
  assign rls_lane = rls_uid[5:4];
  assign cfg_hit  = cfg_uid_en ? (4'b1 << cfg_lane) : 4'h0;
  assign rls_hit  = rls_uid_en ? (4'b1 << rls_lane) : 4'h0;

  logic [3:0]  cfg_en_r;
  logic [3:0]  rls_en_r;
  logic [15:0] cfg_id_r;
  logic [15:0] rls_id_r;

  wire [15:0] cfg_id_nxt;
  wire [15:0] rls_id_nxt;

  genvar gi;
  generate
    for (gi = 0; gi < 4; gi = gi + 1) begin : g_id_cap
      assign cfg_id_nxt[gi*4 +: 4] = cfg_hit[gi] ? cfg_uid[3:0] : cfg_id_r[gi*4 +: 4];
      assign rls_id_nxt[gi*4 +: 4] = rls_hit[gi] ? rls_uid[3:0] : rls_id_r[gi*4 +: 4];
    end
  endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cfg_en_r <= 4'h0;
      rls_en_r <= 4'h0;
      cfg_id_r <= 16'h0;
      rls_id_r <= 16'h0;
    end else begin
      cfg_en_r <= cfg_hit;
      rls_en_r <= rls_hit;
      cfg_id_r <= cfg_id_nxt;
      rls_id_r <= rls_id_nxt;
    end
  end

  wire [63:0] inuse_p;

  generate
    for (gi = 0; gi < 4; gi = gi + 1) begin : g_sub
      nvmc_drbb_uidsts_subgrp u_sub (
        .cfg_uid_en       (cfg_en_r[gi]),
        .cfg_uid          (cfg_id_r[gi*4 +: 4]),
        .rls_uid_en       (rls_en_r[gi]),
        .rls_uid          (rls_id_r[gi*4 +: 4]),
        .uid_inuse_subgrp (inuse_p[gi*16 +: 16]),
        .clk              (clk),
        .rst_n            (rst_n));
    end
  endgenerate

  assign uid_inuse_grp = inuse_p;

endmodule

`include "nvmc_sq_def.svh"





















module nvmc_wrr_arbiter257 (
                 clk,
                 rst_n,
                 nvmc_wrr_arb_en,
                 nvmc_wrr_req,
                 nvmc_wrr_pri_urgent,
                 nvmc_wrr_pri_high,
                 nvmc_wrr_pri_medium,
                 nvmc_wrr_pri_low,
                 nvmc_wrr_hi_wt,
                 nvmc_wrr_med_wt,
                 nvmc_wrr_low_wt,
                 nvmc_wrr_cmd_done,
                 nvmc_wrr_gnt,
                 nvmc_wrr_sel,
                 nvmc_wrr_class,
                 nvmc_wrr_rem_wt
);

input          clk;
input          rst_n;
input          nvmc_wrr_arb_en;
input  [256:0] nvmc_wrr_req;
input  [255:0] nvmc_wrr_pri_urgent;
input  [255:0] nvmc_wrr_pri_high;
input  [255:0] nvmc_wrr_pri_medium;
input  [255:0] nvmc_wrr_pri_low;
input  [7:0]   nvmc_wrr_hi_wt;
input  [7:0]   nvmc_wrr_med_wt;
input  [7:0]   nvmc_wrr_low_wt;
input          nvmc_wrr_cmd_done;
output         nvmc_wrr_gnt;
output [8:0]   nvmc_wrr_sel;
output [1:0]   nvmc_wrr_class;
output [7:0]   nvmc_wrr_rem_wt;




wire         admin_req;
wire [256:0] urgent_req;
wire [256:0] hi_req;
wire [256:0] med_req;
wire [256:0] lo_req;

wire         admin_has;
wire         urgent_has;
wire         hi_has;
wire         med_has;
wire         lo_has;

wire [8:0]   arb_idx;
wire         arb_vld;
wire [8:0]   arb_nxt;
wire [8:0]   arb_ptr;
wire [256:0] arb_req;





reg  [1:0]   wrr_class;
reg  [7:0]   wrr_burst_cnt;
reg          cur_urgent;
reg          wrr_init;
reg  [8:0]   rr_start_urgent;
reg  [8:0]   rr_start_hi;
reg  [8:0]   rr_start_med;
reg  [8:0]   rr_start_lo;

wire [1:0]   cur_class = wrr_class;
wire         cur_has   = (cur_class == 2'd0) ? hi_has :
                         (cur_class == 2'd1) ? med_has : lo_has;
wire         cur_servable = cur_has & (wrr_burst_cnt != 8'd0);


reg  [1:0]   nxt_class;
always @(*) begin
  case (cur_class)
    2'd0 : nxt_class = med_has ? 2'd1 : (lo_has ? 2'd2 : 2'd0);
    2'd1 : nxt_class = lo_has  ? 2'd2 : (hi_has ? 2'd0 : 2'd1);
    default : nxt_class = hi_has ? 2'd0 : (med_has ? 2'd1 : 2'd2);
  endcase
end

wire [1:0]   serve_class = cur_servable ? cur_class : nxt_class;
wire [8:0]   class_win   = arb_idx;

wire         selection_valid = admin_has | arb_vld;
wire         wrr_sel_fire    = nvmc_wrr_arb_en & nvmc_wrr_gnt;

assign nvmc_wrr_gnt = nvmc_wrr_arb_en & selection_valid;



assign nvmc_wrr_sel = admin_has ? 9'd0 : (arb_vld ? arb_idx : 9'h1FF);

assign nvmc_wrr_class = (admin_has | urgent_has) ? 2'd0 : (serve_class + 2'd1);




assign admin_req  = nvmc_wrr_req[0];
assign urgent_req = {nvmc_wrr_req[256:1] & nvmc_wrr_pri_urgent, 1'b0};
assign hi_req     = {nvmc_wrr_req[256:1] & nvmc_wrr_pri_high,   1'b0};
assign med_req    = {nvmc_wrr_req[256:1] & nvmc_wrr_pri_medium, 1'b0};
assign lo_req     = {nvmc_wrr_req[256:1] & nvmc_wrr_pri_low,    1'b0};

assign admin_has  = admin_req;
assign urgent_has = |urgent_req;
assign hi_has     = |hi_req;
assign med_has    = |med_req;
assign lo_has     = |lo_req;








assign arb_req = urgent_has         ? urgent_req :
                 (serve_class == 2'd0) ? hi_req :
                 (serve_class == 2'd1) ? med_req : lo_req;
assign arb_ptr = urgent_has         ? rr_start_urgent :
                 (serve_class == 2'd0) ? rr_start_hi :
                 (serve_class == 2'd1) ? rr_start_med : rr_start_lo;

nvmc_arb_sel #(
    .N     (257),
    .IDX_W (9)
) u_class_sel (
    .req     (arb_req),
    .ptr     (arb_ptr),
    .gnt_vld (arb_vld),
    .gnt_idx (arb_idx)
);

assign arb_nxt = (arb_idx == 9'd256) ? 9'd0 : (arb_idx + 9'd1);





wire [7:0] nxt_wt     = (nxt_class   == 2'd0) ? nvmc_wrr_hi_wt :
                        (nxt_class   == 2'd1) ? nvmc_wrr_med_wt : nvmc_wrr_low_wt;
wire [7:0] serve_wt   = (serve_class == 2'd0) ? nvmc_wrr_hi_wt :
                        (serve_class == 2'd1) ? nvmc_wrr_med_wt : nvmc_wrr_low_wt;
wire [7:0] nxt_wt_g   = nxt_wt + 8'd1;
wire [7:0] serve_wt_g = serve_wt + 8'd1;




assign nvmc_wrr_rem_wt = (admin_has | urgent_has) ? 8'hFF :
                         (wrr_init & cur_servable) ? wrr_burst_cnt : serve_wt_g;




always @(posedge clk or negedge rst_n) begin
  if (~rst_n) begin
    wrr_class       <= 2'd0;
    wrr_burst_cnt   <= 8'd1;
    cur_urgent      <= 1'b0;
    wrr_init        <= 1'b0;
    rr_start_urgent <= 9'd0;
    rr_start_hi     <= 9'd0;
    rr_start_med    <= 9'd0;
    rr_start_lo     <= 9'd0;
  end
  else if (wrr_sel_fire) begin
    if (admin_has) begin

      cur_urgent      <= 1'b1;
      rr_start_urgent <= rr_start_urgent;
    end
    else if (urgent_has) begin

      cur_urgent      <= 1'b1;
      rr_start_urgent <= arb_nxt;
    end
    else begin

      cur_urgent <= 1'b0;
      case (serve_class)
        2'd0 : rr_start_hi  <= arb_nxt;
        2'd1 : rr_start_med <= arb_nxt;
        default : rr_start_lo <= arb_nxt;
      endcase
      if (!wrr_init) begin


        wrr_class     <= serve_class;
        wrr_burst_cnt <= serve_wt_g;
        wrr_init      <= 1'b1;
      end
      else if (cur_servable) begin

        wrr_class     <= wrr_class;
        wrr_burst_cnt <= wrr_burst_cnt;
      end
      else begin

        wrr_class     <= nxt_class;
        wrr_burst_cnt <= nxt_wt_g;
      end
    end
  end
  else if (nvmc_wrr_cmd_done) begin


    if (!cur_urgent) begin
      wrr_burst_cnt <= (wrr_burst_cnt == 8'd0) ? 8'd0 : (wrr_burst_cnt - 8'd1);
    end
    wrr_class      <= wrr_class;
    cur_urgent     <= cur_urgent;
    wrr_init       <= wrr_init;
    rr_start_urgent<= rr_start_urgent;
    rr_start_hi    <= rr_start_hi;
    rr_start_med   <= rr_start_med;
    rr_start_lo    <= rr_start_lo;
  end
  else begin

    wrr_class      <= wrr_class;
    wrr_burst_cnt  <= wrr_burst_cnt;
    cur_urgent     <= cur_urgent;
    wrr_init       <= wrr_init;
    rr_start_urgent<= rr_start_urgent;
    rr_start_hi    <= rr_start_hi;
    rr_start_med   <= rr_start_med;
    rr_start_lo    <= rr_start_lo;
  end
end

endmodule

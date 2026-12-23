module nvmc_aen_router #(
  parameter CODE_W = 8,
  parameter INFO_W = 32,
  parameter DEPTH  = 4,
  parameter PTR_W  = 2,
  parameter CNT_W  = 3
) (
  input  wire                  clk,
  input  wire                  rst_n,
  input  wire [1:0]            port_rst_n,

  input  wire                  evt_vld,
  input  wire [CODE_W-1:0]     evt_code,
  input  wire [INFO_W-1:0]     evt_info,
  input  wire [1:0]            evt_port_mask,
  output wire                  evt_ready,

  output wire [1:0]            aen_vld,
  output wire [CODE_W-1:0]     aen_code0,
  output wire [CODE_W-1:0]     aen_code1,
  output wire [INFO_W-1:0]     aen_info0,
  output wire [INFO_W-1:0]     aen_info1,
  input  wire [1:0]            aen_ack,
  output wire [1:0]            aen_busy,
  output reg  [15:0]           drop_cnt
);

  localparam [CNT_W-1:0] DEPTH_CNT = DEPTH;

  reg [CODE_W-1:0] q_code [0:DEPTH-1];
  reg [INFO_W-1:0] q_info [0:DEPTH-1];
  reg [1:0]        q_mask [0:DEPTH-1];

  reg [PTR_W-1:0] q_wp;
  reg [PTR_W-1:0] q_rp;
  reg [CNT_W-1:0] q_cnt;

  wire [1:0] wr_mask;
  wire       acc_ok;
  wire       no_target;

  wire [1:0] head_mask;
  wire [1:0] ack_eff;
  wire [1:0] mask_next;
  wire       pop_now;

  integer i;

  assign wr_mask   = evt_port_mask & port_rst_n;
  assign evt_ready = (q_cnt != DEPTH_CNT);
  assign acc_ok    = evt_vld && evt_ready && (wr_mask != 2'b00);
  assign no_target = evt_vld && evt_ready && (wr_mask == 2'b00);

  assign aen_vld[0] = (q_cnt != {CNT_W{1'b0}}) && q_mask[q_rp][0] && port_rst_n[0];
  assign aen_vld[1] = (q_cnt != {CNT_W{1'b0}}) && q_mask[q_rp][1] && port_rst_n[1];

  assign aen_code0 = q_code[q_rp];
  assign aen_code1 = q_code[q_rp];
  assign aen_info0 = q_info[q_rp];
  assign aen_info1 = q_info[q_rp];

  assign aen_busy = q_mask[q_rp] & port_rst_n;


  assign head_mask = (q_cnt != {CNT_W{1'b0}}) ? q_mask[q_rp] : 2'b00;

  assign ack_eff[0] = aen_ack[0] && aen_vld[0];
  assign ack_eff[1] = aen_ack[1] && aen_vld[1];
  assign mask_next = head_mask & ~ack_eff & port_rst_n;
  assign pop_now   = (q_cnt != {CNT_W{1'b0}}) && (mask_next == 2'b00);



  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      q_wp    <= {PTR_W{1'b0}};
      q_rp    <= {PTR_W{1'b0}};
      q_cnt   <= {CNT_W{1'b0}};
      drop_cnt <= 16'd0;
      for (i = 0; i < DEPTH; i = i + 1) begin
        q_mask[i] <= 2'b00;
      end
    end else begin
      if (!port_rst_n[0]) begin
        for (i = 0; i < DEPTH; i = i + 1) begin
          q_mask[i][0] <= 1'b0;
        end
      end
      if (!port_rst_n[1]) begin
        for (i = 0; i < DEPTH; i = i + 1) begin
          q_mask[i][1] <= 1'b0;
        end
      end

      if (acc_ok) begin
        q_code[q_wp] <= evt_code;
        q_info[q_wp] <= evt_info;
        q_mask[q_wp] <= wr_mask;
        q_wp <= q_wp + {{(PTR_W-1){1'b0}}, 1'b1};
      end

      if ((q_cnt != {CNT_W{1'b0}}) && (mask_next != 2'b00)) begin
        q_mask[q_rp] <= mask_next;
      end

      if (acc_ok && pop_now) begin
        q_cnt <= q_cnt;
      end else if (acc_ok) begin
        q_cnt <= q_cnt + {{(CNT_W-1){1'b0}}, 1'b1};
      end else if (pop_now) begin
        q_cnt <= q_cnt - {{(CNT_W-1){1'b0}}, 1'b1};
      end

      if (pop_now) begin
        q_rp <= q_rp + {{(PTR_W-1){1'b0}}, 1'b1};
      end

      if (no_target) begin
        if (drop_cnt != 16'hFFFF) begin
          drop_cnt <= drop_cnt + 16'd1;
        end
      end
    end
  end

endmodule

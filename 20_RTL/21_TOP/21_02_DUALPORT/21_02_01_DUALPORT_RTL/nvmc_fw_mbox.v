module nvmc_fw_mbox #(
  parameter MSG_W       = 32,
  parameter SLOT_W      = 2,
  parameter DEPTH       = 4,
  parameter PTR_W       = 2,
  parameter CNT_W       = 3,
  parameter TIMEOUT_W   = 16,
  parameter TIMEOUT_VAL = 60000
) (
  input  wire                  clk,
  input  wire                  rst_n,
  input  wire [1:0]            port_rst_n,

  input  wire [1:0]            host_in_wr,
  input  wire [MSG_W-1:0]      host_in_data0,
  input  wire [MSG_W-1:0]      host_in_data1,
  output wire [1:0]            fw_in_vld,
  output wire [MSG_W-1:0]      fw_in_data0,
  output wire [MSG_W-1:0]      fw_in_data1,
  input  wire [1:0]            fw_in_ack,
  output reg  [1:0]            in_drop,

  input  wire [1:0]            fw_out_wr,
  input  wire [MSG_W-1:0]      fw_out_data0,
  input  wire [MSG_W-1:0]      fw_out_data1,
  output wire [1:0]            host_out_vld,
  output wire [MSG_W-1:0]      host_out_data0,
  output wire [MSG_W-1:0]      host_out_data1,
  input  wire [1:0]            host_out_ack,
  output reg  [1:0]            out_drop,

  input  wire                  fw_act_req,
  input  wire [SLOT_W-1:0]     fw_act_slot,
  input  wire                  fw_act_cancel,
  input  wire [1:0]            port_act_ack,
  output wire                  act_busy,
  output reg                   act_commit,
  output reg                   act_abort,
  output reg                   act_reject,
  output reg                   act_timeout,
  output reg  [SLOT_W-1:0]     active_slot
);

  localparam [CNT_W-1:0] DEPTH_CNT = DEPTH;
  localparam [TIMEOUT_W-1:0] TIMEOUT_LAST = TIMEOUT_VAL - 1;

  reg [MSG_W-1:0] in_mem0 [0:DEPTH-1];
  reg [PTR_W-1:0] in_wp0;
  reg [PTR_W-1:0] in_rp0;
  reg [CNT_W-1:0] in_cnt0;

  reg [MSG_W-1:0] in_mem1 [0:DEPTH-1];
  reg [PTR_W-1:0] in_wp1;
  reg [PTR_W-1:0] in_rp1;
  reg [CNT_W-1:0] in_cnt1;

  reg [MSG_W-1:0] out_mem0 [0:DEPTH-1];
  reg [PTR_W-1:0] out_wp0;
  reg [PTR_W-1:0] out_rp0;
  reg [CNT_W-1:0] out_cnt0;

  reg [MSG_W-1:0] out_mem1 [0:DEPTH-1];
  reg [PTR_W-1:0] out_wp1;
  reg [PTR_W-1:0] out_rp1;
  reg [CNT_W-1:0] out_cnt1;

  wire in_wr_ok0;
  wire in_rd_ok0;
  wire in_wr_ok1;
  wire in_rd_ok1;
  wire out_wr_ok0;
  wire out_rd_ok0;
  wire out_wr_ok1;
  wire out_rd_ok1;

  assign in_wr_ok0  = host_in_wr[0] && (in_cnt0 != DEPTH_CNT);
  assign in_rd_ok0  = fw_in_ack[0] && (in_cnt0 != {CNT_W{1'b0}});
  assign in_wr_ok1  = host_in_wr[1] && (in_cnt1 != DEPTH_CNT);
  assign in_rd_ok1  = fw_in_ack[1] && (in_cnt1 != {CNT_W{1'b0}});
  assign out_wr_ok0 = fw_out_wr[0] && (out_cnt0 != DEPTH_CNT);
  assign out_rd_ok0 = host_out_ack[0] && (out_cnt0 != {CNT_W{1'b0}});
  assign out_wr_ok1 = fw_out_wr[1] && (out_cnt1 != DEPTH_CNT);
  assign out_rd_ok1 = host_out_ack[1] && (out_cnt1 != {CNT_W{1'b0}});

  assign fw_in_vld[0]    = (in_cnt0 != {CNT_W{1'b0}});
  assign fw_in_vld[1]    = (in_cnt1 != {CNT_W{1'b0}});
  assign host_out_vld[0] = (out_cnt0 != {CNT_W{1'b0}});
  assign host_out_vld[1] = (out_cnt1 != {CNT_W{1'b0}});

  assign fw_in_data0    = in_mem0[in_rp0];
  assign fw_in_data1    = in_mem1[in_rp1];
  assign host_out_data0 = out_mem0[out_rp0];
  assign host_out_data1 = out_mem1[out_rp1];


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      in_wp0  <= {PTR_W{1'b0}};
      in_rp0  <= {PTR_W{1'b0}};
      in_cnt0 <= {CNT_W{1'b0}};
      in_drop[0] <= 1'b0;
    end else if (!port_rst_n[0]) begin
      in_wp0  <= {PTR_W{1'b0}};
      in_rp0  <= {PTR_W{1'b0}};
      in_cnt0 <= {CNT_W{1'b0}};
      in_drop[0] <= host_in_wr[0];
    end else begin
      if (in_wr_ok0) begin
        in_mem0[in_wp0] <= host_in_data0;
        in_wp0 <= in_wp0 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (in_rd_ok0) begin
        in_rp0 <= in_rp0 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (in_wr_ok0 && in_rd_ok0) begin
        in_cnt0 <= in_cnt0;
      end else if (in_wr_ok0) begin
        in_cnt0 <= in_cnt0 + {{(CNT_W-1){1'b0}}, 1'b1};
      end else if (in_rd_ok0) begin
        in_cnt0 <= in_cnt0 - {{(CNT_W-1){1'b0}}, 1'b1};
      end
      in_drop[0] <= host_in_wr[0] && !in_wr_ok0;
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      in_wp1  <= {PTR_W{1'b0}};
      in_rp1  <= {PTR_W{1'b0}};
      in_cnt1 <= {CNT_W{1'b0}};
      in_drop[1] <= 1'b0;
    end else if (!port_rst_n[1]) begin
      in_wp1  <= {PTR_W{1'b0}};
      in_rp1  <= {PTR_W{1'b0}};
      in_cnt1 <= {CNT_W{1'b0}};
      in_drop[1] <= host_in_wr[1];
    end else begin
      if (in_wr_ok1) begin
        in_mem1[in_wp1] <= host_in_data1;
        in_wp1 <= in_wp1 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (in_rd_ok1) begin
        in_rp1 <= in_rp1 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (in_wr_ok1 && in_rd_ok1) begin
        in_cnt1 <= in_cnt1;
      end else if (in_wr_ok1) begin
        in_cnt1 <= in_cnt1 + {{(CNT_W-1){1'b0}}, 1'b1};
      end else if (in_rd_ok1) begin
        in_cnt1 <= in_cnt1 - {{(CNT_W-1){1'b0}}, 1'b1};
      end
      in_drop[1] <= host_in_wr[1] && !in_wr_ok1;
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_wp0  <= {PTR_W{1'b0}};
      out_rp0  <= {PTR_W{1'b0}};
      out_cnt0 <= {CNT_W{1'b0}};
      out_drop[0] <= 1'b0;
    end else if (!port_rst_n[0]) begin
      out_wp0  <= {PTR_W{1'b0}};
      out_rp0  <= {PTR_W{1'b0}};
      out_cnt0 <= {CNT_W{1'b0}};
      out_drop[0] <= fw_out_wr[0];
    end else begin
      if (out_wr_ok0) begin
        out_mem0[out_wp0] <= fw_out_data0;
        out_wp0 <= out_wp0 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (out_rd_ok0) begin
        out_rp0 <= out_rp0 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (out_wr_ok0 && out_rd_ok0) begin
        out_cnt0 <= out_cnt0;
      end else if (out_wr_ok0) begin
        out_cnt0 <= out_cnt0 + {{(CNT_W-1){1'b0}}, 1'b1};
      end else if (out_rd_ok0) begin
        out_cnt0 <= out_cnt0 - {{(CNT_W-1){1'b0}}, 1'b1};
      end
      out_drop[0] <= fw_out_wr[0] && !out_wr_ok0;
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_wp1  <= {PTR_W{1'b0}};
      out_rp1  <= {PTR_W{1'b0}};
      out_cnt1 <= {CNT_W{1'b0}};
      out_drop[1] <= 1'b0;
    end else if (!port_rst_n[1]) begin
      out_wp1  <= {PTR_W{1'b0}};
      out_rp1  <= {PTR_W{1'b0}};
      out_cnt1 <= {CNT_W{1'b0}};
      out_drop[1] <= fw_out_wr[1];
    end else begin
      if (out_wr_ok1) begin
        out_mem1[out_wp1] <= fw_out_data1;
        out_wp1 <= out_wp1 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (out_rd_ok1) begin
        out_rp1 <= out_rp1 + {{(PTR_W-1){1'b0}}, 1'b1};
      end
      if (out_wr_ok1 && out_rd_ok1) begin
        out_cnt1 <= out_cnt1;
      end else if (out_wr_ok1) begin
        out_cnt1 <= out_cnt1 + {{(CNT_W-1){1'b0}}, 1'b1};
      end else if (out_rd_ok1) begin
        out_cnt1 <= out_cnt1 - {{(CNT_W-1){1'b0}}, 1'b1};
      end
      out_drop[1] <= fw_out_wr[1] && !out_wr_ok1;
    end
  end





  localparam ST_IDLE = 1'b0;
  localparam ST_WAIT = 1'b1;

  reg              act_state;
  reg [SLOT_W-1:0] act_slot_lat;
  reg [1:0]        act_ack_lat;
  reg [TIMEOUT_W-1:0] act_tout;

  wire [1:0] ack_next;
  wire       both_ack_next;

  assign ack_next[0] = (act_ack_lat[0] || port_act_ack[0]) && port_rst_n[0];
  assign ack_next[1] = (act_ack_lat[1] || port_act_ack[1]) && port_rst_n[1];
  assign both_ack_next = ack_next[0] && ack_next[1];
  assign act_busy = (act_state == ST_WAIT);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      act_state     <= ST_IDLE;
      act_slot_lat  <= {SLOT_W{1'b0}};
      act_ack_lat   <= 2'b00;
      act_tout      <= {TIMEOUT_W{1'b0}};
      act_commit    <= 1'b0;
      act_abort     <= 1'b0;
      act_reject    <= 1'b0;
      act_timeout   <= 1'b0;
      active_slot   <= {SLOT_W{1'b0}};
    end else begin
      act_commit  <= 1'b0;
      act_abort   <= 1'b0;
      act_reject  <= 1'b0;
      act_timeout <= 1'b0;

      if (act_state == ST_IDLE) begin
        act_tout    <= {TIMEOUT_W{1'b0}};
        act_ack_lat <= 2'b00;
        if (fw_act_req) begin
          act_state    <= ST_WAIT;
          act_slot_lat <= fw_act_slot;
          act_ack_lat  <= port_act_ack & port_rst_n;
        end
      end else begin
        act_ack_lat <= ack_next;
        if (both_ack_next) begin
          act_commit  <= 1'b1;
          active_slot <= act_slot_lat;
          act_state   <= ST_IDLE;
          act_tout    <= {TIMEOUT_W{1'b0}};
        end else if (fw_act_req) begin
          act_reject <= 1'b1;
        end else if (fw_act_cancel) begin
          act_abort <= 1'b1;
          act_state <= ST_IDLE;
          act_tout  <= {TIMEOUT_W{1'b0}};
        end else if (act_tout == TIMEOUT_LAST) begin
          act_abort   <= 1'b1;
          act_timeout <= 1'b1;
          act_state   <= ST_IDLE;
          act_tout    <= {TIMEOUT_W{1'b0}};
        end else begin
          act_tout <= act_tout + {{(TIMEOUT_W-1){1'b0}}, 1'b1};
        end
      end
    end
  end

endmodule

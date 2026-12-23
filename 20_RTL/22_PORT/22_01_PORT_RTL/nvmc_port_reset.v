module nvmc_port_reset #(
  parameter DRAIN_TMOUT_W = 16
) (
  input  wire  clk,
  input  wire  rst_n,

  input  wire  perst_n,
  input  wire  flr_req,
  input  wire  drain_ack,

  output wire  port_rst_n,
  output wire  drain_req,
  output wire  isolate,
  output wire  reset_busy,
  output reg   reset_done,
  output reg   drain_timeout
);

  localparam [1:0] ST_IDLE  = 2'd0;
  localparam [1:0] ST_DRAIN = 2'd1;
  localparam [1:0] ST_RESET = 2'd2;
  localparam [1:0] ST_REL   = 2'd3;

  reg [1:0]  state;
  reg [2:0]  quiet_cnt;
  reg        flr_pending;
  reg [1:0]  perst_sync;
  reg        reset_active;
  reg [DRAIN_TMOUT_W-1:0] drain_cnt;

  localparam [DRAIN_TMOUT_W-1:0] DRAIN_TMOUT_MAX = {DRAIN_TMOUT_W{1'b1}};

  wire start_req;

  assign start_req  = (!perst_sync[1]) || flr_pending;
  assign port_rst_n = rst_n && perst_n && !reset_active;
  assign drain_req  = reset_active && (state == ST_DRAIN);
  assign isolate    = !port_rst_n;
  assign reset_busy = reset_active;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      perst_sync <= 2'b11;
    else
      perst_sync <= {perst_sync[0], perst_n};
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state        <= ST_IDLE;
      quiet_cnt    <= 3'd0;
      flr_pending  <= 1'b0;
      reset_active <= 1'b0;
      reset_done   <= 1'b0;
      drain_cnt    <= {DRAIN_TMOUT_W{1'b0}};
      drain_timeout <= 1'b0;
    end else begin
      reset_done <= 1'b0;
      if (flr_req)
        flr_pending <= 1'b1;

      case (state)
        ST_IDLE: begin
          quiet_cnt <= 3'd0;
          drain_cnt <= {DRAIN_TMOUT_W{1'b0}};
          if (start_req) begin
            reset_active <= 1'b1;
            drain_timeout <= 1'b0;
            state        <= ST_DRAIN;
          end
        end

        ST_DRAIN: begin
          if (drain_ack) begin
            quiet_cnt <= 3'd0;
            state     <= ST_RESET;
          end else if (drain_cnt == DRAIN_TMOUT_MAX) begin
            quiet_cnt     <= 3'd0;
            drain_timeout <= 1'b1;
            state         <= ST_RESET;
          end else begin
            drain_cnt <= drain_cnt + 1'b1;
          end
        end

        ST_RESET: begin
          if (quiet_cnt == 3'd7) begin
            quiet_cnt <= 3'd0;
            state     <= ST_REL;
          end else begin
            quiet_cnt <= quiet_cnt + 1'b1;
          end
        end

        ST_REL: begin
          reset_active <= 1'b0;
          if (quiet_cnt == 3'd3) begin
            quiet_cnt  <= 3'd0;
            reset_done <= 1'b1;
            flr_pending <= 1'b0;
            state       <= ST_IDLE;
          end else begin
            quiet_cnt <= quiet_cnt + 1'b1;
          end
        end

        default: begin
          state        <= ST_IDLE;
          reset_active <= 1'b0;
          quiet_cnt    <= 3'd0;
        end
      endcase
    end
  end

endmodule

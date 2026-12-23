module nvmc_port_csr_route #(
  parameter ADDR_W       = 32,
  parameter DATA_W       = 32,
  parameter BE_W         = 4,
  parameter CTRL_ID_W    = 4,
  parameter CTRL_STRIDE  = 32'h0000_8000
) (
  input  wire                  clk,
  input  wire                  rst_n,

  input  wire                  p0_rst_n,
  input  wire                  p0_req,
  input  wire                  p0_we,
  input  wire [ADDR_W-1:0]     p0_addr,
  input  wire [DATA_W-1:0]     p0_wdata,
  input  wire [BE_W-1:0]       p0_be,
  input  wire [CTRL_ID_W-1:0]  p0_ctrl_id,
  output wire                  p0_gnt,
  output wire                  p0_done,
  output wire                  p0_err,
  output wire [DATA_W-1:0]     p0_rdata,

  input  wire                  p1_rst_n,
  input  wire                  p1_req,
  input  wire                  p1_we,
  input  wire [ADDR_W-1:0]     p1_addr,
  input  wire [DATA_W-1:0]     p1_wdata,
  input  wire [BE_W-1:0]       p1_be,
  input  wire [CTRL_ID_W-1:0]  p1_ctrl_id,
  output wire                  p1_gnt,
  output wire                  p1_done,
  output wire                  p1_err,
  output wire [DATA_W-1:0]     p1_rdata,

  output wire                  csr_we,
  output wire                  csr_re,
  output wire [ADDR_W-1:0]     csr_addr,
  output wire [DATA_W-1:0]     csr_wdata,
  output wire [BE_W-1:0]       csr_be,
  input  wire [DATA_W-1:0]     csr_rdata
);

  localparam STATE_IDLE = 1'b0;
  localparam STATE_RESP = 1'b1;

  reg              state;
  reg              sel;
  reg              sel_we;
  reg              sel_err;
  reg [ADDR_W-1:0] sel_addr;
  reg [DATA_W-1:0] sel_wdata;
  reg [BE_W-1:0]   sel_be;
  reg [1:0]        rst_sync;

  wire rst_s;

  assign rst_s = rst_sync[1];

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      rst_sync <= 2'b00;
    else
      rst_sync <= {rst_sync[0], 1'b1};
  end

  wire p0_ok;
  wire p1_ok;
  wire p0_sel;
  wire p1_sel;
  wire req_we;
  wire req_err;
  wire [CTRL_ID_W-1:0] req_ctrl;
  wire [ADDR_W-1:0]    req_addr;
  wire [DATA_W-1:0]    req_wdata;
  wire [BE_W-1:0]      req_be;
  wire [ADDR_W-1:0]    req_base;
  wire [ADDR_W-1:0]    req_abs_addr;
  wire                 gnt;

  assign p0_ok = p0_req && p0_rst_n;
  assign p1_ok = p1_req && p1_rst_n;
  assign p0_sel = p0_ok;
  assign p1_sel = !p0_ok && p1_ok;

  assign req_we    = p0_sel ? p0_we    : p1_we;
  assign req_ctrl  = p0_sel ? p0_ctrl_id : p1_ctrl_id;
  assign req_addr  = p0_sel ? p0_addr  : p1_addr;
  assign req_wdata = p0_sel ? p0_wdata : p1_wdata;
  assign req_be    = p0_sel ? p0_be    : p1_be;
  assign req_err   = (req_addr >= CTRL_STRIDE);

  assign req_base     = {{(ADDR_W-CTRL_ID_W){1'b0}}, req_ctrl} << 15;
  assign req_abs_addr = req_err ? {ADDR_W{1'b0}} : (req_base | req_addr);

  assign gnt = (state == STATE_IDLE) && (p0_sel || p1_sel);

  assign p0_gnt   = gnt && p0_sel;
  assign p1_gnt   = gnt && p1_sel;
  assign p0_done  = (state == STATE_RESP) && !sel;
  assign p1_done  = (state == STATE_RESP) &&  sel;
  assign p0_err   = p0_done && sel_err;
  assign p1_err   = p1_done && sel_err;
  assign p0_rdata = p0_done ? (sel_we ? {DATA_W{1'b0}} : csr_rdata) : {DATA_W{1'b0}};
  assign p1_rdata = p1_done ? (sel_we ? {DATA_W{1'b0}} : csr_rdata) : {DATA_W{1'b0}};

  assign csr_we    = gnt &&  req_we && !req_err;
  assign csr_re    = gnt && !req_we && !req_err;
  assign csr_addr  = (state == STATE_IDLE) ? req_abs_addr : sel_addr;
  assign csr_wdata = (state == STATE_IDLE) ? req_wdata    : sel_wdata;
  assign csr_be    = (state == STATE_IDLE) ? req_be       : sel_be;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state     <= STATE_IDLE;
      sel       <= 1'b0;
      sel_we    <= 1'b0;
      sel_err   <= 1'b0;
      sel_addr  <= {ADDR_W{1'b0}};
      sel_wdata <= {DATA_W{1'b0}};
      sel_be    <= {BE_W{1'b0}};
    end else if (!rst_s) begin
      state     <= STATE_IDLE;
      sel       <= 1'b0;
      sel_we    <= 1'b0;
      sel_err   <= 1'b0;
      sel_addr  <= {ADDR_W{1'b0}};
      sel_wdata <= {DATA_W{1'b0}};
      sel_be    <= {BE_W{1'b0}};
    end else begin
      case (state)
        STATE_IDLE: begin
          if (gnt) begin
            state     <= STATE_RESP;
            sel       <= p0_sel ? 1'b0 : 1'b1;
            sel_we    <= req_we;
            sel_err   <= req_err;
            sel_addr  <= req_abs_addr;
            sel_wdata <= req_wdata;
            sel_be    <= req_be;
          end
        end

        STATE_RESP: begin
          state <= STATE_IDLE;
        end

        default: begin
          state <= STATE_IDLE;
        end
      endcase
    end
  end

endmodule

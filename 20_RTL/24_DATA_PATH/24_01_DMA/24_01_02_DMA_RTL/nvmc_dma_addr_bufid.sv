module nvmc_dma_addr_bufid #(
  parameter INTIDW     = 19,
  parameter USERW      = 8,
  parameter DATAW      = 256,
  parameter CRYP_CTRLW = 14,
  parameter IS_WR_PTR  = 0
)(
  output reg                    amst_rd_req,
  input                         amst_rd_ack,
  output       [63:0]           amst_rd_addr,
  output       [12:0]           amst_rd_size,
  output       [INTIDW-1:0]     amst_rd_intid,
  output       [USERW-1:0]      amst_rd_aruser,
  input                         amst_rd_avail,
  output                        amst_rd_cnsum,
  input        [DATAW-1:0]      amst_rd_data,
  input        [(DATAW/8)-1:0]  amst_rd_parity,
  input        [1:0]            amst_rd_resp,
  input        [INTIDW-1:0]     amst_rd_retid,
  input                         amst_rd_eop,
  output reg                    hww_buf_req,
  output reg   [7:0]            hww_buf_req_id,
  input                         hww_buf_ack,
  input        [15:0]           hww_buf_bid,
  input        [7:0]            hww_buf_num,
  input        [1:0]            hww_buf_grp,
  input        [1:0]            cmd_dptr_type,
  input        [63:0]           cmd_dptr_value,
  input        [31:0]           cmd_dptr_size,
  input        [2:0]            cmd_dptr_lbads,
  input        [3:0]            cmd_dptr_lbams,
  input                         cmd_port_id,
  input        [6:0]            cmd_ctrl_id,
  input        [7:0]            cmd_index,
  input                         cmd_valid,
  output                        cmd_ready,
  input                         cmd_discard,
  output reg   [47:0]           rslt_dblk_addr,
  output reg   [31:0]           rslt_dblk_size,
  output reg   [CRYP_CTRLW-1:0] rslt_dblk_cryp,
  output reg                    rslt_dblk_last,
  output reg                    rslt_dblk_vld,
  input                         rslt_dblk_rdy,
  output reg   [1:0]            rslt_err_info,
  output reg                    rslt_err_vld,
  input                         rslt_err_rdy,
  input        [47:6]           scfg_buf_grp0_base,
  input        [47:6]           scfg_buf_grp1_base,
  input        [47:6]           scfg_buf_grp2_base,
  input        [47:6]           scfg_buf_grp3_base,
  input                         clk,
  input                         rst_n
);

localparam DATA_BN        = (DATAW/8);
localparam ADDR_LSB       = $clog2(DATAW/8);
localparam DLKN_W         = ADDR_LSB-3;
localparam LKFFD_W        = $clog2(8)+1;
localparam BUFID_PHYADDR  = 2'd0;
localparam BUFID_ADJACEN  = 2'd1;
localparam BUFID_LINK     = 2'd2;
localparam BUFID_HWW      = 2'd3;
localparam IS_WR_PTR_B    = (IS_WR_PTR != 0) ? 1'b1 : 1'b0;


reg  [31:0] ab_dw8;
reg  [31:0] ab_dw9;
reg  [31:0] ab_total_size;
reg  [2:0]  ab_lbads;
reg  [3:0]  ab_lbams;
reg         ab_port_id;
reg  [6:0]  ab_ctrl_id;
reg         ab_cmd_ongo;
reg  [3:0]  ab_one_sect_num;
reg  [31:0] ab_req_size_remn;
wire [32:0] ab_nxt_size_remn;
wire        ab_req_almost_ok;

wire [15:0] ab_dw8_sect_num;
wire [15:0] ab_dw8_buf_id;
wire [1:0]  ab_dptr_type;
wire [1:0]  ab_cryp_type;
wire [1:0]  ab_cryp_mode;
wire [7:0]  ab_cryp_key;
wire        ab_cryp_sm4;
wire        ab_cryp_aes;
wire [1:0]  ab_buf_grp;
wire [2:0]  ab_cmd_sect_ofst;
wire [2:0]  ab_md_size;
wire        ab_md_true;

reg  [47:0] ab_link_req_addr;
reg         ab_link_req_await;
reg         ab_rd_eop_q;
wire        ab_rd_req_nxt;
wire        ab_rd_dvld;
wire [48:0] ab_link_stop_addr;
wire [ADDR_LSB:0] ab_start_size;
wire [47:0] ab_grp_base0;
wire [47:0] ab_grp_base1;
wire [47:0] ab_grp_base2;
wire [47:0] ab_grp_base3;
wire [47:0] ab_grp_base_sel;

reg         ab_push_en;
reg  [DLKN_W-1:0] ab_push_ofst;
reg  [DLKN_W-1:0] ab_push_size;
reg  [DATAW-1:0]  ab_push_din;

wire [63:0] ab_pop_dout;
wire        ab_fifo_full;
wire        ab_fifo_empty;
wire [LKFFD_W:0] ab_fifo_avail;
reg         ab_flush;
wire [15:0] ab_pop_sect_num;
wire [15:0] ab_pop_buf_id;
wire [1:0]  ab_pop_dptr;
wire [1:0]  ab_pop_cryp_type;
wire [1:0]  ab_pop_cryp_mode;
wire [7:0]  ab_pop_cryp_key;
wire        ab_pop_cryp_sm4;
wire        ab_pop_cryp_aes;
wire [1:0]  ab_pop_buf_grp;
wire [2:0]  ab_pop_sect_ofst;
wire        ab_vck_sect_ofst;
wire        ab_pop_en;
wire        ab_pop_actv;
wire        ab_pop_dark;

reg  [63:0] ab_store_arr [0:3];
reg  [2:0]  ab_store_cnt;
wire [15:0] ab_store_sect_num;
wire [15:0] ab_store_buf_id;
wire [1:0]  ab_store_dptr;
wire [1:0]  ab_store_cryp_type;
wire [1:0]  ab_store_cryp_mode;
wire [7:0]  ab_store_cryp_key;
wire        ab_store_cryp_sm4;
wire        ab_store_cryp_aes;
wire [1:0]  ab_store_buf_grp;
wire [2:0]  ab_store_sect_ofst;
wire        ab_store_avail;
wire [2:0]  ab_store_ptr;
wire        ab_store_want;
reg         ab_list_faded;

reg         ab_hww_avail;
reg  [15:0] ab_hww_bufid;
reg  [8:0]  ab_hww_buf_remn;
reg  [1:0]  ab_hww_bufgrp;
wire        ab_hww_want;

reg  [15:0] ab_sect_cnt;
reg  [16:0] ab_sect_cnt_m1;
wire        ab_sect_avail;
wire        ab_sect_ale;
wire [4:0]  ab_singl_remn;
wire [4:0]  ab_link_remn;
reg  [1:0]  ab_sect_bufgrp;
reg  [15:0] ab_sect_bufid;
reg  [2:0]  ab_sect_ofst;
reg  [4:0]  ab_sect_size;
reg  [CRYP_CTRLW-1:0] ab_sect_cryp;
wire        ab_sect_cnsm;

reg  [47:0] ab_phys_buf_start;
reg  [11:0] ab_phys_ofst_ds;
reg  [6:0]  ab_phys_ofst_ms;
reg  [48:0] ab_phys_eb0;
reg  [48:0] ab_phys_eb1;
reg  [47:0] ab_phys_addr_calc;
reg  [12:0] ab_size_data;
reg  [7:0]  ab_size_meta;
reg  [13:0] ab_size_eb;
reg  [12:0] ab_size_calc;
wire [3:0]  ab_sect_num4;
wire [47:0] ab_rslt_buf_addr;
wire [12:0] ab_rslt_buf_size;
reg  [48:0] ab_rslt_addr_eb;

wire        ab_err_raise0;
wire        ab_err_raise1;
wire        ab_err_raise2;
wire        ab_err_raise;
wire        ab_obit_raise;
reg         ab_obit_clr;
reg         ab_obit_ocurd;


assign ab_dw8_sect_num = ab_dw8[31:16];
assign ab_dw8_buf_id   = ab_dw8[15:0];
assign ab_dptr_type    = ab_dw9[31:30];
assign ab_cryp_type    = ab_dw9[29:28];
assign ab_cryp_mode    = ab_dw9[27:26];
assign ab_cryp_key     = ab_dw9[15:8];
assign ab_cryp_sm4     = ab_dw9[7];
assign ab_cryp_aes     = ab_dw9[6];
assign ab_buf_grp      = ab_dw9[5:4];
assign ab_cmd_sect_ofst = ab_dw9[2:0];
assign ab_md_size      = ab_lbams[2:0];
assign ab_md_true      = ab_lbams[3];

assign cmd_ready       = ~(ab_cmd_ongo | amst_rd_req | ab_link_req_await);
assign ab_grp_base0    = {scfg_buf_grp0_base, 6'h0};
assign ab_grp_base1    = {scfg_buf_grp1_base, 6'h0};
assign ab_grp_base2    = {scfg_buf_grp2_base, 6'h0};
assign ab_grp_base3    = {scfg_buf_grp3_base, 6'h0};
assign ab_grp_base_sel = (ab_sect_bufgrp == 2'd0) ? ab_grp_base0 :
                         (ab_sect_bufgrp == 2'd1) ? ab_grp_base1 :
                         (ab_sect_bufgrp == 2'd2) ? ab_grp_base2 : ab_grp_base3;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_cmd_ongo <= 1'b0;
  end else if (ab_obit_clr) begin
    ab_cmd_ongo <= 1'b0;
  end else if (cmd_valid & cmd_ready) begin
    ab_cmd_ongo <= 1'b1;
  end else if (ab_req_almost_ok & (rslt_dblk_vld & rslt_dblk_rdy)) begin
    ab_cmd_ongo <= 1'b0;
  end
end








always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_dw8 <= 32'h0;
    ab_dw9 <= 32'h0;
    ab_total_size <= 32'h0;
    ab_lbads <= 3'h0;
    ab_lbams <= 4'h0;
    ab_port_id <= 1'b0;
    ab_ctrl_id <= 7'h0;
    hww_buf_req_id <= 8'h0;
  end else if (~ab_cmd_ongo & cmd_valid & cmd_ready) begin
    ab_dw8 <= cmd_dptr_value[31:0];
    ab_dw9 <= cmd_dptr_value[63:32];
    ab_total_size <= cmd_dptr_size;
    ab_lbads <= cmd_dptr_lbads;
    ab_lbams <= cmd_dptr_lbams;
    ab_port_id <= cmd_port_id;
    ab_ctrl_id <= cmd_ctrl_id;
    hww_buf_req_id <= cmd_index[7:0];
  end
end

assign ab_nxt_size_remn  = {1'b0, ab_req_size_remn} - {1'b0, rslt_dblk_size};
assign ab_req_almost_ok  = (ab_req_size_remn <= rslt_dblk_size);

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_req_size_remn <= 32'h0;
  end else if (ab_obit_clr) begin
    ab_req_size_remn <= 32'h0;
  end else if (~ab_cmd_ongo & cmd_valid & cmd_ready) begin
    ab_req_size_remn <= cmd_dptr_size;
  end else if (rslt_dblk_vld & rslt_dblk_rdy) begin
    ab_req_size_remn <= ab_req_almost_ok ? 32'h0 : ab_nxt_size_remn[31:0];
  end
end

always @(*) begin
  case (ab_lbads)
    3'd0:    ab_one_sect_num = 4'd8;
    3'd1:    ab_one_sect_num = 4'd4;
    3'd2:    ab_one_sect_num = 4'd2;
    3'd3:    ab_one_sect_num = 4'd1;
    default: ab_one_sect_num = 4'd8;
  endcase
end


assign ab_rd_req_nxt = ab_cmd_ongo & (ab_dptr_type == 2'h2)
                       & ab_fifo_empty & (~ab_list_faded)
                       & (~ab_link_req_await) & (~amst_rd_req);
assign amst_rd_addr  = {16'h0, ab_link_req_addr[47:3], 3'h0};
assign amst_rd_size  = {{(13-ADDR_LSB-1){1'b0}}, ab_start_size};
assign amst_rd_intid = {{(INTIDW-2){1'b0}}, 1'b1, IS_WR_PTR_B};
assign amst_rd_aruser = {ab_port_id, ab_ctrl_id};
assign ab_rd_dvld    = amst_rd_avail & (amst_rd_retid == amst_rd_intid);
assign amst_rd_cnsum = 1'b1;
assign ab_link_stop_addr = ({1'b0, ab_link_req_addr} + {1'b0, 35'h0, amst_rd_size});
assign ab_start_size[ADDR_LSB] = ~|ab_link_req_addr[ADDR_LSB-1:0];
assign ab_start_size[ADDR_LSB-1:0] = (~ab_link_req_addr[ADDR_LSB-1:0]) + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_link_req_addr <= 48'h0;
  end else if (~ab_cmd_ongo & cmd_valid & cmd_ready) begin
    ab_link_req_addr <= cmd_dptr_value[47:0];
  end else if (amst_rd_req & amst_rd_ack) begin
    ab_link_req_addr <= ab_link_stop_addr[47:0];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_link_req_await <= 1'b0;
  end else if (amst_rd_req & amst_rd_ack) begin
    ab_link_req_await <= 1'b1;
  end else if (ab_link_req_await & ab_rd_eop_q) begin
    ab_link_req_await <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    amst_rd_req <= 1'b0;
  end else if (amst_rd_req & amst_rd_ack) begin
    amst_rd_req <= 1'b0;
  end else if (ab_rd_req_nxt) begin
    amst_rd_req <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_rd_eop_q <= 1'b0;
  end else begin
    ab_rd_eop_q <= (ab_rd_dvld & amst_rd_eop);
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_push_en <= 1'b0;
  end else begin
    ab_push_en <= (ab_link_req_await & ab_rd_dvld
                   & ~(ab_obit_raise | ab_obit_ocurd));
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_push_ofst <= {DLKN_W{1'b0}};
  end else if (amst_rd_req & amst_rd_ack) begin
    ab_push_ofst <= amst_rd_addr[3 +: DLKN_W];
  end else if (ab_push_en) begin
    ab_push_ofst <= {DLKN_W{1'b0}};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_push_size <= {DLKN_W{1'b0}};
  end else if (amst_rd_req & amst_rd_ack) begin
    ab_push_size <= ab_start_size[3 +: DLKN_W];
  end else if (ab_rd_dvld) begin
    ab_push_size <= ab_link_stop_addr[3 +: DLKN_W];
  end else if (ab_push_en) begin
    ab_push_size <= {DLKN_W{1'b0}};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_push_din <= {DATAW{1'b0}};
  end else if (ab_rd_dvld) begin
    ab_push_din <= amst_rd_data;
  end
end


assign ab_pop_sect_num = ab_pop_dout[31:16];
assign ab_pop_buf_id   = ab_pop_dout[15:0];
assign ab_pop_dptr     = ab_pop_dout[63:62];
assign ab_pop_cryp_type = ab_pop_dout[61:60];
assign ab_pop_cryp_mode = ab_pop_dout[59:58];
assign ab_pop_cryp_key  = ab_pop_dout[47:40];
assign ab_pop_cryp_sm4  = ab_pop_dout[39];
assign ab_pop_cryp_aes  = ab_pop_dout[38];
assign ab_pop_buf_grp   = ab_pop_dout[37:36];
assign ab_pop_sect_ofst = ab_pop_dout[34:32];

assign ab_vck_sect_ofst =
  ((ab_lbads == 3'h3) & (|ab_pop_sect_ofst[2:0])) |
  ((ab_lbads == 3'h2) & (|ab_pop_sect_ofst[2:1])) |
  ((ab_lbads == 3'h1) & ( ab_pop_sect_ofst[2]));
assign ab_pop_en   = ~ab_fifo_empty & ~ab_list_faded & ~ab_store_cnt[2] & ab_cmd_ongo;
assign ab_pop_actv = ab_pop_en & ab_pop_dptr[0];
assign ab_pop_dark = ab_pop_en & (~ab_pop_dptr[0] | ab_pop_dptr[1]);
assign ab_store_avail = |ab_store_cnt;
assign ab_store_ptr = (ab_store_avail & ab_store_want) ?
                      (ab_store_cnt - 1'b1) : ab_store_cnt;
assign ab_store_sect_num = ab_store_arr[0][31:16];
assign ab_store_buf_id   = ab_store_arr[0][15:0];
assign ab_store_dptr     = ab_store_arr[0][63:62];
assign ab_store_cryp_type = ab_store_arr[0][61:60];
assign ab_store_cryp_mode = ab_store_arr[0][59:58];
assign ab_store_cryp_key  = ab_store_arr[0][47:40];
assign ab_store_cryp_sm4  = ab_store_arr[0][39];
assign ab_store_cryp_aes  = ab_store_arr[0][38];
assign ab_store_buf_grp   = ab_store_arr[0][37:36];
assign ab_store_sect_ofst = ab_store_arr[0][34:32];

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_store_cnt <= 3'h0;
  end else if (ab_obit_clr) begin
    ab_store_cnt <= 3'h0;
  end else if (ab_pop_actv & (ab_store_avail & ab_store_want)) begin
    ab_store_cnt <= ab_store_cnt;
  end else if (ab_pop_actv) begin
    ab_store_cnt <= ab_store_cnt + 1'b1;
  end else if (ab_store_avail & ab_store_want) begin
    ab_store_cnt <= ab_store_cnt - 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_store_arr[0] <= 64'h0;
  end else if (ab_pop_actv & (ab_store_ptr[1:0] == 2'h0)) begin
    ab_store_arr[0] <= ab_pop_dout;
  end else if (ab_store_avail & ab_store_want) begin
    ab_store_arr[0] <= ab_store_arr[1];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_store_arr[1] <= 64'h0;
  end else if (ab_pop_actv & (ab_store_ptr[1:0] == 2'h1)) begin
    ab_store_arr[1] <= ab_pop_dout;
  end else if (ab_store_avail & ab_store_want) begin
    ab_store_arr[1] <= ab_store_arr[2];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_store_arr[2] <= 64'h0;
  end else if (ab_pop_actv & (ab_store_ptr[1:0] == 2'h2)) begin
    ab_store_arr[2] <= ab_pop_dout;
  end else if (ab_store_avail & ab_store_want) begin
    ab_store_arr[2] <= ab_store_arr[3];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_store_arr[3] <= 64'h0;
  end else if (ab_pop_actv & (ab_store_ptr[1:0] == 2'h3)) begin
    ab_store_arr[3] <= ab_pop_dout;
  end else if (ab_store_avail & ab_store_want) begin
    ab_store_arr[3] <= 64'h0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_list_faded <= 1'b0;
  end else if ((cmd_valid & cmd_ready) | (amst_rd_req & amst_rd_ack)) begin
    ab_list_faded <= 1'b0;
  end else if (ab_pop_dark) begin
    ab_list_faded <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_obit_clr <= 1'b0;
    ab_flush <= 1'b0;
  end else begin
    ab_obit_clr <= ab_obit_raise;
    ab_flush <= (ab_pop_dark | ab_obit_clr);
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hww_buf_req <= 1'b0;
  end else if (hww_buf_req & hww_buf_ack) begin
    hww_buf_req <= 1'b0;
  end else if (~ab_hww_avail & ab_hww_want & ab_cmd_ongo) begin
    hww_buf_req <= 1'b1;
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_hww_avail <= 1'b0;
  end else if (ab_obit_clr) begin
    ab_hww_avail <= 1'b0;
  end else if (hww_buf_req & hww_buf_ack) begin
    ab_hww_avail <= 1'b1;
  end else if (ab_hww_avail & ab_hww_want & (ab_hww_buf_remn == 9'h1)) begin
    ab_hww_avail <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_hww_bufid <= 16'h0;
  end else if (hww_buf_req & hww_buf_ack) begin
    ab_hww_bufid <= hww_buf_bid;
  end else if (ab_hww_avail & ab_hww_want) begin
    ab_hww_bufid <= hww_buf_bid + 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_hww_buf_remn <= 9'h0;
  end else if (ab_obit_clr) begin
    ab_hww_buf_remn <= 9'h0;
  end else if (hww_buf_req & hww_buf_ack) begin
    ab_hww_buf_remn <= {1'b0, hww_buf_num} + 1'b1;
  end else if (ab_hww_avail & ab_hww_want) begin
    ab_hww_buf_remn <= {1'b0, ab_hww_buf_remn[7:0]} - 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_hww_bufgrp <= 2'h0;
  end else if (hww_buf_req & hww_buf_ack) begin
    ab_hww_bufgrp <= hww_buf_grp;
  end
end


assign ab_store_want = ~ab_sect_avail & (~rslt_dblk_vld) & (ab_dptr_type == BUFID_LINK);
assign ab_hww_want   = ~ab_sect_avail & (~rslt_dblk_vld) & (ab_dptr_type == BUFID_HWW);
assign ab_sect_avail = |ab_sect_cnt;
assign ab_sect_ale   = (ab_sect_cnt <= {12'h0, ab_sect_size[3:0]});
assign ab_singl_remn = {1'b0, ab_one_sect_num} - {1'b0, 1'b0, ab_cmd_sect_ofst};
assign ab_link_remn  = {1'b0, ab_one_sect_num} - {1'b0, 1'b0, ab_store_sect_ofst};

always @(*) begin
  if (ab_sect_ale | (~|ab_sect_cnt)) begin
    ab_sect_cnt_m1 = 17'h0;
  end else begin
    ab_sect_cnt_m1 = {1'b0, ab_sect_cnt} - {1'b0, 12'h0, ab_sect_size[3:0]};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_sect_cnt <= 16'h0;
  end else if (ab_obit_clr) begin
    ab_sect_cnt <= 16'h0;
  end else if (~ab_sect_avail) begin
    if (ab_cmd_ongo & (~rslt_dblk_vld) & (ab_dptr_type == BUFID_ADJACEN)) begin
      if (~|ab_dw8_sect_num)
        ab_sect_cnt <= {11'h0, ab_singl_remn};
      else
        ab_sect_cnt <= ab_dw8_sect_num;
    end else if (ab_cmd_ongo & (ab_store_avail & ab_store_want)) begin
      if (~|ab_store_sect_num)
        ab_sect_cnt <= {11'h0, ab_link_remn};
      else
        ab_sect_cnt <= ab_store_sect_num;
    end else if (ab_cmd_ongo & (ab_hww_avail & ab_hww_want)) begin
      ab_sect_cnt <= {12'h0, ab_one_sect_num};
    end
  end else if (ab_sect_cnsm) begin
    ab_sect_cnt <= ab_sect_cnt_m1[15:0];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_sect_bufgrp <= 2'h0;
    ab_sect_bufid <= 16'h0;
    ab_sect_ofst <= 3'h0;
  end else if (~ab_sect_avail) begin
    if (ab_cmd_ongo & (ab_dptr_type == BUFID_ADJACEN)) begin
      ab_sect_bufgrp <= ab_buf_grp;
      ab_sect_bufid <= ab_dw8_buf_id;
      ab_sect_ofst <= ab_cmd_sect_ofst;
    end else if (ab_cmd_ongo & (ab_store_avail & ab_store_want)) begin
      ab_sect_bufgrp <= ab_store_buf_grp;
      ab_sect_bufid <= ab_store_buf_id;
      ab_sect_ofst <= ab_store_sect_ofst;
    end else if (ab_cmd_ongo & (ab_hww_avail & ab_hww_want)) begin
      ab_sect_bufgrp <= ab_hww_bufgrp;
      ab_sect_bufid <= ab_hww_bufid;
      ab_sect_ofst <= 3'h0;
    end
  end else if (ab_sect_cnsm) begin
    ab_sect_bufid <= ab_sect_bufid + 1'b1;
    ab_sect_ofst <= 3'h0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_sect_size <= 5'h0;
  end else if (~ab_sect_avail) begin
    if (ab_cmd_ongo & (ab_dptr_type == BUFID_ADJACEN)) begin
      if (({11'h0, ab_singl_remn} > ab_dw8_sect_num) & (|ab_dw8_sect_num))
        ab_sect_size <= {1'b0, ab_dw8_sect_num[3:0]};
      else
        ab_sect_size <= {1'b0, ab_one_sect_num} - {1'b0, 1'b0, ab_cmd_sect_ofst};
    end else if (ab_cmd_ongo & (ab_store_avail & ab_store_want)) begin
      if (({11'h0, ab_link_remn} > ab_store_sect_num) & (|ab_store_sect_num))
        ab_sect_size <= {1'b0, ab_store_sect_num[3:0]};
      else
        ab_sect_size <= {1'b0, ab_one_sect_num} - {1'b0, 1'b0, ab_store_sect_ofst};
    end else if (ab_cmd_ongo & (ab_hww_avail & ab_hww_want)) begin
      ab_sect_size <= {1'b0, ab_one_sect_num};
    end
  end else if (ab_sect_cnsm) begin
    ab_sect_size <= (ab_sect_cnt_m1 > {13'h0, ab_one_sect_num}) ?
                    {1'b0, ab_one_sect_num} : {1'b0, ab_sect_cnt_m1[3:0]};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_sect_cryp <= {CRYP_CTRLW{1'b0}};
  end else if (~ab_sect_avail) begin
    if (ab_cmd_ongo & (ab_dptr_type == BUFID_ADJACEN)) begin
      ab_sect_cryp <= {ab_cryp_sm4, ab_cryp_aes, ab_cryp_type,
                       ab_cryp_mode, ab_cryp_key};
    end else if (ab_cmd_ongo & (ab_store_avail & ab_store_want)) begin
      ab_sect_cryp <= {ab_store_cryp_sm4, ab_store_cryp_aes, ab_store_cryp_type,
                       ab_store_cryp_mode, ab_store_cryp_key};
    end
  end
end


always @(*) begin
  ab_phys_buf_start = {20'h0, ab_sect_bufid, 12'h0} +
                      {25'h0, ab_sect_bufid, 7'h0};
  case (ab_lbads)
    3'd0:    ab_phys_ofst_ds = {ab_sect_ofst[2:0], 9'h0};
    3'd1:    ab_phys_ofst_ds = {ab_sect_ofst[1:0], 10'h0};
    3'd2:    ab_phys_ofst_ds = {ab_sect_ofst[0], 11'h0};
    3'd3:    ab_phys_ofst_ds = 12'h0;
    default: ab_phys_ofst_ds = 12'h0;
  endcase
  if (ab_md_true) begin
    case (ab_md_size)
      3'd0:    ab_phys_ofst_ms = {1'b0, ab_sect_ofst[2:0], 3'h0};
      3'd1:    ab_phys_ofst_ms = {ab_sect_ofst[2:0], 4'h0};
      3'd2:    ab_phys_ofst_ms = {ab_sect_ofst[1:0], 5'h0};
      3'd3:    ab_phys_ofst_ms = {ab_sect_ofst[0], 6'h0};
      3'd4:    ab_phys_ofst_ms = 7'h0;
      default: ab_phys_ofst_ms = 7'h0;
    endcase
  end else begin
    ab_phys_ofst_ms = 7'h0;
  end
  ab_phys_eb0 = {1'b0, ab_phys_buf_start} + {1'b0, 36'h0, ab_phys_ofst_ds};
  ab_phys_eb1 = {1'b0, ab_phys_eb0[47:0]} + {1'b0, 41'h0, ab_phys_ofst_ms};
  ab_phys_addr_calc = ab_phys_eb1[47:0];
end
assign ab_rslt_buf_addr = ab_phys_addr_calc;

always @(*) begin
  case (ab_lbads)
    3'd0:    ab_size_data = {(~|ab_sect_num4[2:0]), ab_sect_num4[2:0], 9'h0};
    3'd1:    ab_size_data = {(~|ab_sect_num4[1:0]), ab_sect_num4[1:0], 10'h0};
    3'd2:    ab_size_data = {(~ab_sect_num4[0]), ab_sect_num4[0], 11'h0};
    3'd3:    ab_size_data = {1'b1, 12'h0};
    default: ab_size_data = {(~|ab_sect_num4[2:0]), ab_sect_num4[2:0], 9'h0};
  endcase
  if (ab_md_true) begin
    case (ab_md_size)
      3'd0:    ab_size_meta = {1'b0, (~|ab_sect_num4[2:0]), ab_sect_num4[2:0], 3'h0};
      3'd1:    ab_size_meta = {(~|ab_sect_num4[2:0]), ab_sect_num4[2:0], 4'h0};
      3'd2:    ab_size_meta = {(~|ab_sect_num4[1:0]), ab_sect_num4[1:0], 5'h0};
      3'd3:    ab_size_meta = {(~|ab_sect_num4[0]), ab_sect_num4[0], 6'h0};
      3'd4:    ab_size_meta = {1'b1, 7'h0};
      default: ab_size_meta = {1'b0, (~|ab_sect_num4[2:0]), ab_sect_num4[2:0], 3'h0};
    endcase
  end else begin
    ab_size_meta = 8'h0;
  end
  ab_size_eb = {1'b0, ab_size_data} + {1'b0, 5'h0, ab_size_meta};
  ab_size_calc = ab_size_eb[12:0];
end
assign ab_sect_num4 = ab_sect_size[3:0];
assign ab_rslt_buf_size = ab_size_calc;

assign ab_sect_cnsm = (~rslt_dblk_vld) & (ab_dptr_type != BUFID_PHYADDR);

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rslt_dblk_vld <= 1'b0;
  end else if (~rslt_dblk_vld) begin
    if (ab_cmd_ongo) begin
      if (ab_dptr_type == BUFID_PHYADDR)
        rslt_dblk_vld <= 1'b1;
      else
        rslt_dblk_vld <= ab_sect_avail;
    end
  end else if (rslt_dblk_rdy) begin
    rslt_dblk_vld <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_rslt_addr_eb <= 49'h0;
  end else if (~rslt_dblk_vld) begin
    if (ab_cmd_ongo & (ab_dptr_type == BUFID_PHYADDR)) begin
      ab_rslt_addr_eb <= {1'b0, ab_dw9[15:0], ab_dw8};
    end else if (ab_cmd_ongo & ab_sect_avail) begin
      ab_rslt_addr_eb <= {1'b0, ab_grp_base_sel} + {1'b0, ab_rslt_buf_addr};
    end
  end
end
always @(*) begin
  rslt_dblk_addr = ab_rslt_addr_eb[47:0];
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rslt_dblk_size <= 32'h0;
    rslt_dblk_cryp <= {CRYP_CTRLW{1'b0}};
    rslt_dblk_last <= 1'b0;
  end else if (~rslt_dblk_vld) begin
    if (ab_cmd_ongo & (ab_dptr_type == BUFID_PHYADDR)) begin
      rslt_dblk_size <= ab_total_size;
      rslt_dblk_cryp <= {CRYP_CTRLW{1'b0}};
      rslt_dblk_last <= 1'b1;
    end else if (ab_cmd_ongo & ab_sect_avail) begin
      rslt_dblk_size[31:13] <= 19'h0;
      rslt_dblk_size[12:0]  <= ab_rslt_buf_size;
      rslt_dblk_cryp <= ab_sect_cryp;
      rslt_dblk_last <= ({19'h0, ab_rslt_buf_size} >= ab_req_size_remn);
    end
  end
end

assign ab_err_raise0 = (ab_rd_dvld & (|amst_rd_resp));
assign ab_err_raise1 = (ab_pop_en & ab_vck_sect_ofst);
assign ab_err_raise2 = (ab_cmd_ongo & ab_store_want
                        & (~ab_store_avail & ab_list_faded));
assign ab_err_raise  = ab_err_raise0 | ab_err_raise1 | ab_err_raise2;
assign ab_obit_raise = ab_err_raise | cmd_discard;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rslt_err_vld <= 1'b0;
  end else if (rslt_err_vld & rslt_err_rdy) begin
    rslt_err_vld <= 1'b0;
  end else if (ab_err_raise) begin
    rslt_err_vld <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rslt_err_info <= 2'h0;
  end else if (rslt_err_vld & rslt_err_rdy) begin
    rslt_err_info <= 2'h0;
  end else if (ab_err_raise1 | ab_err_raise2) begin
    rslt_err_info[1] <= 1'b1;
    rslt_err_info[0] <= rslt_err_info[0];
  end else if (ab_err_raise0) begin
    rslt_err_info[1] <= rslt_err_info[1];
    rslt_err_info[0] <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ab_obit_ocurd <= 1'b0;
  end else if (cmd_valid & cmd_ready) begin
    ab_obit_ocurd <= 1'b0;
  end else if (ab_obit_raise) begin
    ab_obit_ocurd <= 1'b1;
  end
end


nvmc_dma_cmn_miso_fifo #(
  .DOUT_W   (64),
  .LEN_LOG2 (DLKN_W),
  .DEP_LOG2 (LKFFD_W)
) links_miso_fifo (
  .push_en   (ab_push_en),
  .push_ofst (ab_push_ofst),
  .push_size (ab_push_size),
  .push_din  (ab_push_din),
  .pop_en    (ab_pop_en),
  .pop_dout  (ab_pop_dout),
  .full      (ab_fifo_full),
  .empty     (ab_fifo_empty),
  .avail     (ab_fifo_avail),
  .flush     (ab_flush),
  .clk       (clk),
  .rst_n     (rst_n)
);

endmodule

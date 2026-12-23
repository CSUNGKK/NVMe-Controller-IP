module nvmc_burst_cutter #(
  parameter DATAW = 512
) (
  input               ibnd_vld,
  output logic        ibnd_rdy,
  input        [63:0] ibnd_start_addr,
  input        [16:0] ibnd_total_size,
  output logic [3:0]  obnd_rslt_vld,
  output logic        obnd_rslt_done,
  input               obnd_rslt_rdy,
  output logic [12:0] obnd_first_burst_size,
  output logic [9:0]  obnd_mid_burst_len,
  output logic [12:0] obnd_last_burst_size,
  output logic [5:0]  obnd_tail_single_size,
  output logic [63:0] obnd_mid_burst_addr,
  output logic [63:0] obnd_last_burst_addr,
  output logic [63:0] obnd_tail_single_addr,
  output logic [63:0] obnd_total_end_addr,
  input        [2:0]  scfg_max_burst_size,
  input               clk,
  input               rst_n
);
  localparam DW_LSB = $clog2((DATAW/8));





  wire [3:0] nlg_in = (scfg_max_burst_size > 3'd4) ? 4'd12
                                                   : (4'd7 + {1'b0, scfg_max_burst_size});

  logic [2:0]  cls_r;
  wire [3:0]   nlg   = (cls_r > 3'd4) ? 4'd12 : (4'd7 + {1'b0, cls_r});




  wire accept   = ibnd_vld & ibnd_rdy;
  wire complete = obnd_rslt_done & obnd_rslt_rdy;
  wire go_first = ~obnd_rslt_vld[1] & obnd_rslt_vld[0];
  wire go_last  = ~obnd_rslt_vld[2] & obnd_rslt_vld[1];

  assign ibnd_rdy       = ~|obnd_rslt_vld;
  assign obnd_rslt_done = &obnd_rslt_vld;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      obnd_rslt_vld <= 4'h0;
    end else begin
      if (accept)                     obnd_rslt_vld[0] <= 1'b1;
      else if (complete)              obnd_rslt_vld[0] <= 1'b0;
      if (~obnd_rslt_vld[1] & obnd_rslt_vld[0]) obnd_rslt_vld[1] <= 1'b1;
      else if (complete)              obnd_rslt_vld[1] <= 1'b0;
      if (~obnd_rslt_vld[2] & obnd_rslt_vld[1]) obnd_rslt_vld[2] <= 1'b1;
      else if (complete)              obnd_rslt_vld[2] <= 1'b0;
      if (~obnd_rslt_vld[3] & obnd_rslt_vld[1]) obnd_rslt_vld[3] <= 1'b1;
      else if (complete)              obnd_rslt_vld[3] <= 1'b0;
    end
  end






  logic [63:0] first_addr_r;
  logic [16:0] remn_r;
  logic [64:0] end_addr_r;
  logic [12:0] first_size_r;

  wire [16:0] win       = 17'd1 << nlg_in;
  wire [16:0] head_off  = ibnd_start_addr[16:0] & (win - 17'd1);
  wire [12:0] head_room = (win - head_off);
  wire [12:0] first_pick = ({5'd0, head_room} > {5'd0, ibnd_total_size})
                         ? ibnd_total_size[12:0] : head_room;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      first_addr_r <= 64'h0;
      remn_r       <= 17'h0;
      end_addr_r   <= 65'h0;
      first_size_r <= 13'h0;
      cls_r        <= 3'h0;
    end else if (accept) begin
      first_addr_r <= ibnd_start_addr;
      remn_r       <= ibnd_total_size;
      end_addr_r   <= {1'b0, ibnd_start_addr} + {1'b0, {(64-17){1'b0}}, ibnd_total_size};
      first_size_r <= first_pick;
      cls_r        <= scfg_max_burst_size;
    end
  end

  assign obnd_total_end_addr = end_addr_r[63:0];
  assign obnd_first_burst_size = first_size_r;





  logic [63:0] mid_addr_r;
  logic [9:0]  mid_len_r;

  wire [64:0] mid_start = {1'b0, first_addr_r} + {1'b0, {(64-13){1'b0}}, first_size_r};
  wire [17:0] remn_mid  = (remn_r > {4'h0, first_size_r})
                        ? ({1'b0, remn_r} - {1'b0, 4'h0, first_size_r}) : 18'h0;

  wire [16:0] win_r     = 17'd1 << nlg;
  wire [16:0] mid_off   = mid_start[16:0] & (win_r - 17'd1);
  wire [16:0] remn_mid17 = remn_mid[16:0];
  wire [9:0]  mid_pick  = ((remn_mid17 >= win_r) && (mid_off == 17'h0))
                        ? remn_mid17[16:0] >> nlg : 10'h0;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      mid_addr_r <= 64'h0;
      mid_len_r  <= 10'h0;
    end else if (go_first) begin
      mid_addr_r <= mid_start[63:0];
      mid_len_r  <= mid_pick;
    end
  end

  assign obnd_mid_burst_addr = mid_addr_r;
  assign obnd_mid_burst_len  = mid_len_r;

  wire [16:0] total_mid = mid_len_r << nlg;





  logic [63:0] last_addr_r;
  logic [63:0] tail_addr_r;
  logic [12:0] last_size_r;
  logic [5:0]  tail_size_r;

  wire [64:0] last_start = {1'b0, mid_addr_r} + {1'b0, {(64-17){1'b0}}, total_mid};
  wire [17:0] remn_last  = (remn_mid17 > total_mid)
                         ? ({1'b0, remn_mid17} - {1'b0, total_mid[16:0]}) : 18'h0;
  wire [63:0] tail_start = {end_addr_r[63:DW_LSB], {DW_LSB{1'b0}}};

`ifdef D_NVMC_BURST_CUTTER_TAIL_REQ
  wire [63:0] last_end   = last_start[63:0] + {(64-17){1'b0}, remn_last[16:0]};
  wire        cross_dw   = (last_end[63:DW_LSB] != last_start[63:DW_LSB]);
  wire [12:0] last_pick  = cross_dw ? (remn_last[16:0] - last_end[DW_LSB-1:0]) : 13'h0;
  wire [5:0]  tail_pick  = last_end[DW_LSB-1:0];
`else
  wire [12:0] last_pick  = remn_last[12:0];
  wire [5:0]  tail_pick  = 6'h0;
`endif

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      last_addr_r <= 64'h0;
      tail_addr_r <= 64'h0;
      last_size_r <= 13'h0;
      tail_size_r <= 6'h0;
    end else if (go_last) begin
      last_addr_r <= last_start[63:0];
      tail_addr_r <= tail_start;
      last_size_r <= last_pick;
      tail_size_r <= tail_pick;
    end
  end

  assign obnd_last_burst_addr  = last_addr_r;
  assign obnd_tail_single_addr = tail_addr_r;
  assign obnd_last_burst_size  = last_size_r;
  assign obnd_tail_single_size = tail_size_r;

endmodule

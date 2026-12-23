module nvmc_media_aes_cfg #(
  parameter integer ENTRIES = 32,
  parameter integer IDX_W   = 5,
  parameter integer CFG_W   = 242
) (
  input              clk,
  input              rst_n,
  input              sec_rst_n,


  input              cfg_prog_en,
  input              cfg_we,
  input  [IDX_W-1:0] cfg_idx,
  input  [CFG_W-1:0] cfg_wdata,
  input              cfg_lock,
  input              cfg_ren,
  input  [7:0]       cfg_raddr,
  output [31:0]      cfg_rdata,
  output             cfg_locked,
  output             cfg_parity_err,
  input              cfg_parity_err_clr,
  output             cfg_range_bad,
  output             cfg_range_err,
  output             cfg_fatal,


  input  [63:0]      lba_rd,
  input              req_rd,
  output             hit_rd,
  output             en_rd,
  output             aes_rd,
  output             sm4_rd,
  output [7:0]       key_rd,
  output [1:0]       mode_rd,
  output [1:0]       type_rd,


  input  [63:0]      lba_wr,
  input              req_wr,
  output             hit_wr,
  output             en_wr,
  output             aes_wr,
  output             sm4_wr,
  output [7:0]       key_wr,
  output [1:0]       mode_wr,
  output [1:0]       type_wr
);

  logic [CFG_W-1:0]   entry[0:ENTRIES-1];
  reg                 cfg_locked_r;
  reg   [ENTRIES-1:0] parity;
  reg                 parity_err_r;
  reg                 range_err_r;
  integer i;

  always @(posedge clk or negedge rst_n or negedge sec_rst_n) begin
    if (!rst_n || !sec_rst_n) begin
      cfg_locked_r <= 1'b0;
    end else if (cfg_lock) begin
      cfg_locked_r <= 1'b1;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < ENTRIES; i = i + 1) begin
        entry[i] <= {CFG_W{1'b0}};
        parity[i] <= 1'b0;
      end
    end else if (cfg_we && cfg_prog_en && !cfg_lock && !cfg_locked_r &&
                 !cfg_range_bad && !parity_err_r) begin
      entry[cfg_idx] <= cfg_wdata;
      parity[cfg_idx] <= ^cfg_wdata;
    end
  end

  wire  [ENTRIES-1:0] parity_bad;
  genvar pg;
  generate
    for (pg = 0; pg < ENTRIES; pg = pg + 1) begin : gen_parity
      assign parity_bad[pg] = (^entry[pg]) ^ parity[pg];
    end
  endgenerate

  always @(posedge clk or negedge rst_n or negedge sec_rst_n) begin
    if (!rst_n || !sec_rst_n) begin
      parity_err_r <= 1'b0;
    end else if (cfg_parity_err_clr) begin
      parity_err_r <= 1'b0;
    end else if (|parity_bad) begin
      parity_err_r <= 1'b1;
    end
  end




  wire  [63:0]        wr_first;
  wire  [63:0]        wr_last;
  assign wr_first = cfg_wdata[113:50];
  assign wr_last  = wr_first + {32'b0, cfg_wdata[49:18]} - 64'd1;

  reg                 range_conflict;
  integer k;
  always @* begin
    range_conflict = 1'b0;
    if (cfg_wdata[0]) begin
      if (cfg_wdata[49:18] == 32'd0) begin
        range_conflict = 1'b1;
      end else if (wr_last < wr_first) begin
        range_conflict = 1'b1;
      end else begin
        for (k = 0; k < ENTRIES; k = k + 1) begin
          if ((k != {{27{1'b0}}, cfg_idx}) && entry[k][0]) begin
            if (cfg_wdata[1]) begin
              if (entry[k][1]) range_conflict = 1'b1;
            end else if (!entry[k][1]) begin
              if ((wr_first <= (entry[k][113:50] + {32'b0, entry[k][49:18]} - 64'd1)) &&
                  (entry[k][113:50] <= wr_last)) begin
                range_conflict = 1'b1;
              end
            end
          end
        end
      end
    end
  end
  assign cfg_range_bad = range_conflict;

  always @(posedge clk or negedge rst_n or negedge sec_rst_n) begin
    if (!rst_n || !sec_rst_n) begin
      range_err_r <= 1'b0;
    end else if (cfg_parity_err_clr) begin
      range_err_r <= 1'b0;
    end else if (cfg_we && cfg_range_bad) begin
      range_err_r <= 1'b1;
    end
  end



  function automatic [4:0] lookup;
    input [63:0] lba;
    input        is_wr;
    input        valid;
    input        is_global;
    input [63:0] first;
    input [31:0] nlb;
    input        rd_en;
    input        wr_en;
    input        aes_en;
    input        sm4_en;
    logic [63:0] last;
    begin
      last = first + {32'b0, nlb} - 64'b1;
      lookup[0] = valid && (is_global || ((lba >= first) && (lba <= last)));
      lookup[1] = is_global;
      lookup[2] = is_wr ? wr_en : rd_en;
      lookup[3] = aes_en;
      lookup[4] = sm4_en;
    end
  endfunction

  wire  [4:0]         rd_local[0:ENTRIES-1];
  wire  [4:0]         wr_local[0:ENTRIES-1];

  genvar g;
  generate
    for (g = 0; g < ENTRIES; g = g + 1) begin : gen_lookup
      assign rd_local[g] = lookup(lba_rd, 1'b0, entry[g][0], entry[g][1],
                                  entry[g][113:50], entry[g][49:18],
                                  entry[g][2], entry[g][3], entry[g][4], entry[g][5]);
      assign wr_local[g] = lookup(lba_wr, 1'b1, entry[g][0], entry[g][1],
                                  entry[g][113:50], entry[g][49:18],
                                  entry[g][2], entry[g][3], entry[g][4], entry[g][5]);
    end
  endgenerate



  logic hit_rd_r, hit_wr_r;
  logic [7:0] key_rd_r, key_wr_r;
  logic [1:0] mode_rd_r, mode_wr_r, type_rd_r, type_wr_r;
  logic en_rd_r, en_wr_r, aes_rd_r, aes_wr_r, sm4_rd_r, sm4_wr_r;
  integer j;

  always @* begin
    hit_rd_r = 1'b0;
    key_rd_r = 8'h0;
    mode_rd_r = 2'h0;
    type_rd_r = 2'h0;
    en_rd_r = 1'b0;
    aes_rd_r = 1'b0;
    sm4_rd_r = 1'b0;
    hit_wr_r = 1'b0;
    key_wr_r = 8'h0;
    mode_wr_r = 2'h0;
    type_wr_r = 2'h0;
    en_wr_r = 1'b0;
    aes_wr_r = 1'b0;
    sm4_wr_r = 1'b0;

    for (j = 0; j < ENTRIES; j = j + 1) begin
      if (!hit_rd_r && rd_local[j][0] && !rd_local[j][1]) begin
        hit_rd_r = 1'b1;
        en_rd_r  = rd_local[j][2];
        aes_rd_r = rd_local[j][3];
        sm4_rd_r = rd_local[j][4];
        key_rd_r = entry[j][17:10];
        mode_rd_r = entry[j][7:6];
        type_rd_r = entry[j][9:8];
      end
      if (!hit_wr_r && wr_local[j][0] && !wr_local[j][1]) begin
        hit_wr_r = 1'b1;
        en_wr_r  = wr_local[j][2];
        aes_wr_r = wr_local[j][3];
        sm4_wr_r = wr_local[j][4];
        key_wr_r = entry[j][17:10];
        mode_wr_r = entry[j][7:6];
        type_wr_r = entry[j][9:8];
      end
    end


    for (j = 0; j < ENTRIES; j = j + 1) begin
      if (!hit_rd_r && rd_local[j][0] && rd_local[j][1]) begin
        hit_rd_r = 1'b1;
        en_rd_r  = rd_local[j][2];
        aes_rd_r = rd_local[j][3];
        sm4_rd_r = rd_local[j][4];
        key_rd_r = entry[j][17:10];
        mode_rd_r = entry[j][7:6];
        type_rd_r = entry[j][9:8];
      end
      if (!hit_wr_r && wr_local[j][0] && wr_local[j][1]) begin
        hit_wr_r = 1'b1;
        en_wr_r  = wr_local[j][2];
        aes_wr_r = wr_local[j][3];
        sm4_wr_r = wr_local[j][4];
        key_wr_r = entry[j][17:10];
        mode_wr_r = entry[j][7:6];
        type_wr_r = entry[j][9:8];
      end
    end
  end




  wire                rd_act;
  wire                wr_act;
  assign rd_act = req_rd && !parity_err_r;
  assign wr_act = req_wr && !parity_err_r;

  assign hit_rd  = rd_act ? hit_rd_r : 1'b0;
  assign en_rd   = rd_act ? en_rd_r : 1'b0;
  assign aes_rd  = rd_act ? aes_rd_r : 1'b0;
  assign sm4_rd  = rd_act ? sm4_rd_r : 1'b0;
  assign key_rd  = rd_act ? key_rd_r : 8'h0;
  assign mode_rd = rd_act ? mode_rd_r : 2'h0;
  assign type_rd = rd_act ? type_rd_r : 2'h0;

  assign hit_wr  = wr_act ? hit_wr_r : 1'b0;
  assign en_wr   = wr_act ? en_wr_r : 1'b0;
  assign aes_wr  = wr_act ? aes_wr_r : 1'b0;
  assign sm4_wr  = wr_act ? sm4_wr_r : 1'b0;
  assign key_wr  = wr_act ? key_wr_r : 8'h0;
  assign mode_wr = wr_act ? mode_wr_r : 2'h0;
  assign type_wr = wr_act ? type_wr_r : 2'h0;



  reg   [31:0]        cfg_rdata_r;
  always @* begin
    cfg_rdata_r = 32'h0;
    case (cfg_raddr[2:0])
      3'd0: cfg_rdata_r = entry[cfg_raddr[7:3]][31:0];
      3'd1: cfg_rdata_r = entry[cfg_raddr[7:3]][63:32];
      3'd2: cfg_rdata_r = entry[cfg_raddr[7:3]][95:64];
      3'd3: cfg_rdata_r = entry[cfg_raddr[7:3]][127:96];
      3'd4: cfg_rdata_r = entry[cfg_raddr[7:3]][159:128];
      3'd5: cfg_rdata_r = entry[cfg_raddr[7:3]][191:160];
      3'd6: cfg_rdata_r = entry[cfg_raddr[7:3]][223:192];
      3'd7: cfg_rdata_r = {14'b0, entry[cfg_raddr[7:3]][241:224]};
      default: cfg_rdata_r = 32'h0;
    endcase
  end

  assign cfg_rdata      = (cfg_ren && !parity_err_r) ? cfg_rdata_r : 32'h0;
  assign cfg_locked     = cfg_locked_r;
  assign cfg_parity_err = parity_err_r;
  assign cfg_range_err  = range_err_r;
  assign cfg_fatal      = parity_err_r | range_err_r;

endmodule

module nvmc_media_aes_csr #(
  parameter integer ENTRIES = 32,
  parameter integer IDX_W   = 5,
  parameter integer CFG_W   = 242
) (
  input                  clk,
  input                  rst_n,
  input                  sec_rst_n,


  input      [11:0]      paddr,
  input                  psel,
  input                  penable,
  input                  pwrite,
  input      [31:0]      pwdata,
  input      [2:0]       pprot,
  input      [3:0]       pstrb,
  output reg [31:0]      prdata,
  output                 pready,
  output                 pslverr,


  output                 cfg_we,
  output     [IDX_W-1:0] cfg_idx,
  output     [CFG_W-1:0] cfg_wdata,
  output                 cfg_lock,
  output                 cfg_ren,
  output     [7:0]       cfg_raddr,
  input      [31:0]      cfg_rdata,
  input                  cfg_locked,
  input                  cfg_parity_err,
  input                  cfg_range_bad,
  input                  cfg_range_err,
  output                 cfg_parity_err_clr
);

  reg  [CFG_W-1:0] stage_data;
  reg  [7:0]       stage_mask;
  reg              stage_dirty;
  reg  [IDX_W-1:0] stage_entry;

  wire             apb_access;
  wire             apb_priv_ok;
  wire             apb_strobe_ok;
  wire             apb_write;
  wire             apb_read;
  wire             apb_attr_bad;
  wire             entry_region;
  wire             word_aligned;
  wire [IDX_W-1:0] wr_entry;
  wire [2:0]       wr_word;
  wire             addr_control;
  wire             addr_id;
  wire             commit_req;
  wire             lock_req;
  wire             clear_req;
  wire             stage_conflict;
  wire             commit_bad;
  wire             write_entry_bad;
  wire             control_conflict;
  wire             fatal;

  assign apb_access    = psel && penable;
  assign apb_priv_ok   = !pprot[2] && !pprot[1] && pprot[0];
  assign apb_strobe_ok = (pstrb == 4'hF);
  assign apb_write     = apb_access && pwrite && apb_priv_ok && apb_strobe_ok;
  assign apb_read      = apb_access && !pwrite && apb_priv_ok;
  assign apb_attr_bad  = apb_access && (!apb_priv_ok || (pwrite && !apb_strobe_ok));
  assign entry_region  = (paddr[11:10] == 2'b00);
  assign word_aligned  = (paddr[1:0] == 2'b00);
  assign wr_entry      = paddr[9:5];
  assign wr_word       = paddr[4:2];
  assign addr_control  = (paddr == 12'h400);
  assign addr_id       = (paddr == 12'h404);
  assign fatal         = cfg_parity_err;

  assign commit_req = apb_write && addr_control && pwdata[0];
  assign lock_req   = apb_write && addr_control && pwdata[1];
  assign clear_req  = apb_write && addr_control && pwdata[2];

  assign stage_conflict = stage_dirty && (stage_entry != wr_entry);
  assign commit_bad     = !stage_dirty || (stage_mask != 8'hFF) || cfg_locked ||
                          cfg_range_bad || fatal || !sec_rst_n;
  assign write_entry_bad  = cfg_locked || stage_conflict || fatal || !sec_rst_n;
  assign control_conflict = pwdata[0] && pwdata[1];

  assign cfg_we = commit_req && stage_dirty && (stage_mask == 8'hFF) &&
                  !cfg_locked && !fatal && sec_rst_n && !control_conflict;
  assign cfg_idx            = stage_entry;
  assign cfg_wdata          = stage_data;
  assign cfg_lock           = lock_req && sec_rst_n && !control_conflict;
  assign cfg_ren            = apb_read && entry_region && word_aligned && !fatal;
  assign cfg_raddr          = paddr[9:2];
  assign cfg_parity_err_clr = clear_req && sec_rst_n;

  assign pready = 1'b1;
  assign pslverr = apb_access &&
                   (apb_attr_bad ||
                    (!entry_region && !addr_control && !addr_id) ||
                    (entry_region && !word_aligned) ||
                    (apb_write && entry_region && write_entry_bad) ||
                    (apb_write && addr_control && !sec_rst_n) ||
                    (apb_write && addr_control && commit_req && commit_bad) ||
                    (apb_write && addr_control && control_conflict) ||
                    (apb_write && addr_id) ||
                    (apb_read && entry_region && word_aligned && fatal));


  always @* begin
    prdata = 32'h0;
    if (apb_read) begin
      if (cfg_ren) begin
        prdata = cfg_rdata;
      end else if (addr_control) begin
        prdata[0]    = cfg_locked;
        prdata[1]    = cfg_parity_err;
        prdata[2]    = (stage_mask == 8'hFF);
        prdata[3]    = stage_dirty;
        prdata[8:4]  = stage_entry;
        prdata[16:9] = stage_mask;
        prdata[17]   = cfg_range_err;
        prdata[18]   = fatal;
      end else if (addr_id) begin
        prdata = 32'h4D41_4553;
      end
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      stage_data  <= {CFG_W{1'b0}};
      stage_mask  <= 8'h00;
      stage_dirty <= 1'b0;
      stage_entry <= {IDX_W{1'b0}};
    end else if (apb_write && entry_region && word_aligned && !write_entry_bad) begin
      stage_entry <= wr_entry;
      stage_mask[wr_word] <= 1'b1;
      stage_dirty <= 1'b1;
      case (wr_word)
        3'd0: stage_data[31:0]   <= pwdata;
        3'd1: stage_data[63:32]  <= pwdata;
        3'd2: stage_data[95:64]  <= pwdata;
        3'd3: stage_data[127:96] <= pwdata;
        3'd4: stage_data[159:128] <= pwdata;
        3'd5: stage_data[191:160] <= pwdata;
        3'd6: stage_data[223:192] <= pwdata;
        3'd7: stage_data[241:224] <= pwdata[17:0];
        default: stage_data <= stage_data;
      endcase
    end else if (cfg_we) begin
      stage_mask  <= 8'h00;
      stage_dirty <= 1'b0;
    end
  end

endmodule

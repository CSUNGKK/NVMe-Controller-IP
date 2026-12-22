`timescale 1ns/1ps
module tc10_arch_cq_completion_msix_tb;
  reg clk;
  reg rst_n;

  reg cfg_wr;
  reg [2:0] cfg_qid;
  reg [2:0] cfg_fld;
  reg [63:0] cfg_data;
  reg [2:0] rd_qid;
  reg [2:0] rd_fld;
  wire [63:0] csr_rd_data;
  wire [7:0] q_en_vec;
  wire [7:0] q_intr_en_vec;
  wire [7:0] q_contiguous_vec;
  wire [63:0] base_vec [0:7];
  wire [15:0] size_vec [0:7];
  wire [15:0] vector_vec [0:7];
  wire [6:0] ctrl_id_vec [0:7];
  wire [12:0] almost_full_thr_vec [0:7];

  reg db_wr;
  reg [2:0] db_qid;
  reg [15:0] db_tail;
  wire [7:0] db_pulse_vec;
  wire [7:0] hdbl_wr_vec;
  wire [15:0] tail_vec [0:7];
  wire inv_valid;
  wire [2:0] inv_qid;
  wire [2:0] inv_err;

  reg cmp_valid;
  reg [2:0] cmp_qid;
  reg [15:0] cmp_status;
  reg [15:0] cmp_sq_head;
  reg [15:0] cmp_sq_id;
  reg [15:0] cmp_cmd_id;
  reg [31:0] cmp_dw2;
  reg [31:0] cmp_dw3;
  wire m_wr_valid;
  reg m_wr_ready;
  wire [63:0] m_wr_addr;
  wire [511:0] m_wr_data;
  wire [63:0] m_wr_strb;
  wire m_wr_last;
  wire [2:0] m_wr_reqid;
  wire [15:0] cq_head_vec [0:7];
  wire cq_full;
  wire intr_valid;
  wire intr_port;
  wire [10:0] intr_vec;

  reg s_awid;
  reg [63:0] s_awaddr;
  reg [127:0] s_wdata;
  reg s_awvalid;
  reg s_wvalid;
  wire s_bvalid;
  wire [1:0] s_bresp;
  reg [10:0] rd_vec;
  reg rd_port;
  wire [127:0] rd_data;
  reg [1:0] set_pending;
  reg [10:0] set_vec;
  reg [1:0] clr_pending;
  reg [10:0] clr_vec;
  wire [1:0] pending;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_pcie6_cq_csr_2048 #(.QUEUES(8), .QIDW(3)) u_csr (
    .clk(clk),
    .rst_n(rst_n),
    .cfg_wr(cfg_wr),
    .cfg_qid(cfg_qid),
    .cfg_fld(cfg_fld),
    .cfg_data(cfg_data),
    .rd_qid(rd_qid),
    .rd_fld(rd_fld),
    .rd_data(csr_rd_data),
    .q_en_vec(q_en_vec),
    .q_intr_en_vec(q_intr_en_vec),
    .q_contiguous_vec(q_contiguous_vec),
    .base_vec(base_vec),
    .size_vec(size_vec),
    .vector_vec(vector_vec),
    .ctrl_id_vec(ctrl_id_vec),
    .almost_full_thr_vec(almost_full_thr_vec)
  );

  nvmc_pcie6_cq_map_2048 #(.QUEUES(8), .QIDW(3)) u_map (
    .clk(clk),
    .rst_n(rst_n),
    .cq_en_vec(q_en_vec),
    .cq_size_vec(size_vec),
    .db_wr(db_wr),
    .db_qid(db_qid),
    .db_tail(db_tail),
    .db_pulse_vec(db_pulse_vec),
    .hdbl_wr_vec(hdbl_wr_vec),
    .tail_vec(tail_vec),
    .inv_valid(inv_valid),
    .inv_qid(inv_qid),
    .inv_err(inv_err)
  );

  nvmc_pcie6_cq_wr_2048 #(.QUEUES(8), .QIDW(3), .DW(512)) u_cqwr (
    .clk(clk),
    .rst_n(rst_n),
    .cq_en_vec(q_en_vec),
    .cq_intr_en_vec(q_intr_en_vec),
    .cq_base_vec(base_vec),
    .cq_vector_vec(vector_vec),
    .cq_tail_vec(tail_vec),
    .cmp_valid(cmp_valid),
    .cmp_qid(cmp_qid),
    .cmp_status(cmp_status),
    .cmp_sq_head(cmp_sq_head),
    .cmp_sq_id(cmp_sq_id),
    .cmp_cmd_id(cmp_cmd_id),
    .cmp_dw2(cmp_dw2),
    .cmp_dw3(cmp_dw3),
    .m_wr_valid(m_wr_valid),
    .m_wr_ready(m_wr_ready),
    .m_wr_addr(m_wr_addr),
    .m_wr_data(m_wr_data),
    .m_wr_strb(m_wr_strb),
    .m_wr_last(m_wr_last),
    .m_wr_reqid(m_wr_reqid),
    .cq_head_vec(cq_head_vec),
    .cq_full(cq_full),
    .intr_valid(intr_valid),
    .intr_port(intr_port),
    .intr_vec(intr_vec)
  );

  nvmc_pcie6_msix_2178 #(
    .PORTS(2),
    .VEC_PER_PORT(8),
    .ADDRW(64),
    .DATAW(128),
    .IDW(1)
  ) u_msix (
    .clk(clk),
    .rst_n(rst_n),
    .s_awid(s_awid),
    .s_awaddr(s_awaddr),
    .s_awlen(8'd0),
    .s_awsize(3'd4),
    .s_awburst(2'b01),
    .s_awvalid(s_awvalid),
    .s_awready(),
    .s_wdata(s_wdata),
    .s_wstrb(16'hFFFF),
    .s_wlast(1'b1),
    .s_wvalid(s_wvalid),
    .s_wready(),
    .s_bid(),
    .s_bresp(s_bresp),
    .s_bvalid(s_bvalid),
    .s_bready(1'b1),
    .s_arid(1'b0),
    .s_araddr(64'd0),
    .s_arlen(8'd0),
    .s_arsize(3'd4),
    .s_arburst(2'b01),
    .s_arvalid(1'b0),
    .s_arready(),
    .s_rid(),
    .s_rdata(),
    .s_rresp(),
    .s_rlast(),
    .s_rvalid(),
    .s_rready(1'b1),
    .rd_vec(rd_vec),
    .rd_port(rd_port),
    .rd_data(rd_data),
    .set_pending(set_pending),
    .set_vec(set_vec),
    .clr_pending(clr_pending),
    .clr_vec(clr_vec),
    .pending(pending)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic cfg_write(input [2:0] qid, input [2:0] fld, input [63:0] data);
    begin
      @(negedge clk);
      cfg_qid = qid;
      cfg_fld = fld;
      cfg_data = data;
      cfg_wr = 1'b1;
      @(negedge clk);
      cfg_wr = 1'b0;
    end
  endtask

  task automatic msix_write(input [63:0] addr, input [127:0] data);
    begin
      @(negedge clk);
      s_awid = 1'b0;
      s_awaddr = addr;
      s_awvalid = 1'b1;
      s_wdata = data;
      s_wvalid = 1'b1;
      @(negedge clk);
      s_awvalid = 1'b0;
      s_wvalid = 1'b0;
      #1;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    cfg_wr = 1'b0;
    cfg_qid = 3'd0;
    cfg_fld = 3'd0;
    cfg_data = 64'd0;
    rd_qid = 3'd0;
    rd_fld = 3'd0;
    db_wr = 1'b0;
    db_qid = 3'd0;
    db_tail = 16'd0;
    cmp_valid = 1'b0;
    cmp_qid = 3'd0;
    cmp_status = 16'd0;
    cmp_sq_head = 16'd0;
    cmp_sq_id = 16'd0;
    cmp_cmd_id = 16'd0;
    cmp_dw2 = 32'd0;
    cmp_dw3 = 32'd0;
    m_wr_ready = 1'b1;
    s_awid = 1'b0;
    s_awaddr = 64'd0;
    s_wdata = 128'd0;
    s_awvalid = 1'b0;
    s_wvalid = 1'b0;
    rd_vec = 11'd0;
    rd_port = 1'b0;
    set_pending = 2'b00;
    set_vec = 11'd0;
    clr_pending = 2'b00;
    clr_vec = 11'd0;

    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    cfg_write(3'd3, 3'd0, 64'h0000_0000_0000_1000);
    cfg_write(3'd3, 3'd1, 64'd16);
    cfg_write(3'd3, 3'd2, 64'd5);
    cfg_write(3'd3, 3'd3, 64'd2);
    cfg_write(3'd3, 3'd4, 64'd4);
    cfg_write(3'd3, 3'd5, 64'd1);
    cfg_write(3'd3, 3'd6, 64'd1);
    cfg_write(3'd3, 3'd7, 64'd0);

    check(base_vec[3] === 64'h1000, "queue base configured");
    check(size_vec[3] === 16'd16, "queue size configured");
    check(vector_vec[3] === 16'd5, "queue vector configured");
    check(q_en_vec[3] === 1'b1, "queue enabled");
    check(q_intr_en_vec[3] === 1'b1, "queue interrupt enabled");

    @(negedge clk);
    db_wr = 1'b1;
    db_qid = 3'd3;
    db_tail = 16'd4;
    @(negedge clk);
    db_wr = 1'b0;
    #1;
    check(db_pulse_vec[3] === 1'b1, "doorbell pulse");
    check(tail_vec[3] === 16'd4, "doorbell tail update");

    msix_write(64'h50, 128'hA5A5_5A5A_1234_5678_9ABC_DEF0_0F1E_2D3C);
    check(s_bvalid === 1'b1, "msix write response");
    check(s_bresp === 2'b00, "msix write ok");
    rd_port = 1'b0;
    rd_vec = 11'd5;
    #1;
    check(rd_data === 128'hA5A5_5A5A_1234_5678_9ABC_DEF0_0F1E_2D3C, "msix table readback");

    @(negedge clk);
    cmp_valid = 1'b1;
    cmp_qid = 3'd3;
    cmp_status = 16'h0001;
    cmp_sq_head = 16'h0005;
    cmp_sq_id = 16'h0007;
    cmp_cmd_id = 16'h0009;
    cmp_dw2 = 32'hAABB_CCDD;
    cmp_dw3 = 32'h1122_3344;
    @(negedge clk);
    cmp_valid = 1'b0;

    wait (m_wr_valid === 1'b1);
    @(negedge clk);
    check(m_wr_addr === 64'h1000, "completion address head0");
    check(m_wr_data[127:0] === {32'h1122_3344, 32'hAABB_CCDD, 16'h0007, 16'h0005, 16'h0001, 16'h0009}, "completion payload");
    check(m_wr_strb === 64'h3, "completion strobe");
    check(m_wr_last === 1'b1, "completion last");
    check(m_wr_reqid === 3'd3, "completion reqid");
    @(negedge clk);
    check(cq_head_vec[3] === 16'd1, "completion head increment");
    check(intr_valid === 1'b1, "interrupt valid");
    check(intr_port === 1'b0, "interrupt port");
    check(intr_vec === 11'd5, "interrupt vector");

    @(negedge clk);
    set_pending = 2'b01;
    set_vec = intr_vec;
    @(negedge clk);
    set_pending = 2'b00;
    #1;
    check(pending[0] === 1'b1, "msix pending set");
    check(pending[1] === 1'b0, "msix peer pending idle");

    @(negedge clk);
    cmp_valid = 1'b1;
    cmp_qid = 3'd3;
    @(negedge clk);
    cmp_valid = 1'b0;
    wait (m_wr_valid === 1'b1);
    @(negedge clk);
    check(m_wr_addr === 64'h1010, "completion address head1");
    @(negedge clk);
    check(cq_head_vec[3] === 16'd2, "second completion head increment");
    check(intr_valid === 1'b1, "second interrupt valid");

    @(negedge clk);
    db_wr = 1'b1;
    db_qid = 3'd3;
    db_tail = 16'd2;
    @(negedge clk);
    db_wr = 1'b0;
    @(negedge clk);
    cmp_valid = 1'b1;
    cmp_qid = 3'd3;
    @(negedge clk);
    cmp_valid = 1'b0;
    #1;
    check(cq_full === 1'b1, "cq full detected");

    $display("TEST_PASS tc10_arch_cq_completion_msix");
    $finish;
  end
endmodule
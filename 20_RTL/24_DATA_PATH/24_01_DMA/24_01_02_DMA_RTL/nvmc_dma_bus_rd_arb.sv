module nvmc_dma_bus_rd_arb #(
  parameter INTIDW = 16,
  parameter USERW  = 8,
  parameter DATAW  = 512
) (
  input                        aslv0_rd_req,
  output logic                 aslv0_rd_ack,
  input        [63:0]          aslv0_rd_addr,
  input        [12:0]          aslv0_rd_size,
  input        [INTIDW-1:0]    aslv0_rd_intid,
  input        [USERW-1:0]     aslv0_rd_aruser,
  output logic                 aslv0_rd_avail,
  input                        aslv0_rd_cnsum,
  output logic [USERW-1:0]     aslv0_rd_ruser,
  output logic [DATAW-1:0]     aslv0_rd_data,
  output logic [(DATAW/8)-1:0] aslv0_rd_parity,
  output logic [1:0]           aslv0_rd_resp,
  output logic [INTIDW-1:0]    aslv0_rd_retid,
  output logic                 aslv0_rd_eop,

  input                        aslv1_rd_req,
  output logic                 aslv1_rd_ack,
  input        [63:0]          aslv1_rd_addr,
  input        [12:0]          aslv1_rd_size,
  input        [INTIDW-1:0]    aslv1_rd_intid,
  input        [USERW-1:0]     aslv1_rd_aruser,
  output logic                 aslv1_rd_avail,
  input                        aslv1_rd_cnsum,
  output logic [USERW-1:0]     aslv1_rd_ruser,
  output logic [DATAW-1:0]     aslv1_rd_data,
  output logic [(DATAW/8)-1:0] aslv1_rd_parity,
  output logic [1:0]           aslv1_rd_resp,
  output logic [INTIDW-1:0]    aslv1_rd_retid,
  output logic                 aslv1_rd_eop,

  output logic                 amst_rd_req,
  input                        amst_rd_ack,
  output logic [63:0]          amst_rd_addr,
  output logic [12:0]          amst_rd_size,
  output logic [INTIDW-1:0]    amst_rd_intid,
  output logic [USERW-1:0]     amst_rd_aruser,
  input                        amst_rd_avail,
  output logic                 amst_rd_cnsum,
  input        [USERW-1:0]     amst_rd_ruser,
  input        [DATAW-1:0]     amst_rd_data,
  input        [(DATAW/8)-1:0] amst_rd_parity,
  input        [1:0]           amst_rd_resp,
  input        [INTIDW-1:0]    amst_rd_retid,
  input                        amst_rd_eop,

  input                        clk,
  input                        rst_n
);
  localparam SLV_NUM_LOG2   = 1;
  localparam SLV_NUM        = 2;
  localparam FULWID_SLV_NUM = (2**SLV_NUM_LOG2);

  localparam SDBD_W         = (USERW+INTIDW+13+64);
  typedef struct packed {
    logic [USERW-1:0]  rd_aruser;
    logic [INTIDW-1:0] rd_intid;
    logic [12:0]       rd_size;
    logic [63:0]       rd_addr;
  } sdbd_s;

  logic [FULWID_SLV_NUM-1:0] fulwid_arb_req;
  logic [FULWID_SLV_NUM-1:0] fulwid_arb_ack;
  sdbd_s                      fulwid_sdbd_arr [FULWID_SLV_NUM-1:0];
  sdbd_s                      sdbd_dout     ;




  assign fulwid_arb_req  = { aslv1_rd_req,
                             aslv0_rd_req };
  assign fulwid_sdbd_arr[0].rd_addr   = aslv0_rd_addr;
  assign fulwid_sdbd_arr[0].rd_size   = aslv0_rd_size;
  assign fulwid_sdbd_arr[0].rd_intid  = aslv0_rd_intid;
  assign fulwid_sdbd_arr[0].rd_aruser = aslv0_rd_aruser;
  assign fulwid_sdbd_arr[1].rd_addr   = aslv1_rd_addr;
  assign fulwid_sdbd_arr[1].rd_size   = aslv1_rd_size;
  assign fulwid_sdbd_arr[1].rd_intid  = aslv1_rd_intid;
  assign fulwid_sdbd_arr[1].rd_aruser = aslv1_rd_aruser;
  assign amst_rd_addr                 = (sdbd_dout.rd_addr);
  assign amst_rd_size                 = (sdbd_dout.rd_size);
  assign amst_rd_intid                = (sdbd_dout.rd_intid);
  assign amst_rd_aruser               = (sdbd_dout.rd_aruser);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      amst_rd_req <= 1'b0;
    else if(amst_rd_ack |(|fulwid_arb_req))
      amst_rd_req <= ~(amst_rd_req &amst_rd_ack);
  end
  assign amst_rd_cnsum = (aslv0_rd_cnsum |aslv1_rd_cnsum);


  assign aslv0_rd_ack    = amst_rd_ack &fulwid_arb_ack[0];
  assign aslv1_rd_ack    = amst_rd_ack &fulwid_arb_ack[1];
  assign aslv0_rd_avail  = amst_rd_avail;
  assign aslv1_rd_avail  = amst_rd_avail;
  assign aslv0_rd_ruser  = amst_rd_ruser;
  assign aslv1_rd_ruser  = amst_rd_ruser;
  assign aslv0_rd_data   = amst_rd_data;
  assign aslv1_rd_data   = amst_rd_data;
  assign aslv0_rd_parity = amst_rd_parity;
  assign aslv1_rd_parity = amst_rd_parity;
  assign aslv0_rd_resp   = amst_rd_resp;
  assign aslv1_rd_resp   = amst_rd_resp;
  assign aslv0_rd_retid  = amst_rd_retid;
  assign aslv1_rd_retid  = amst_rd_retid;
  assign aslv0_rd_eop    = amst_rd_eop;
  assign aslv1_rd_eop    = amst_rd_eop;


nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (SLV_NUM_LOG2),
  .SDBD_W       (SDBD_W      )
) rd_req_arbiter (
  .arb_req_vec  (fulwid_arb_req ),
  .arb_ack_vec  (fulwid_arb_ack ),
  .arb_sel_idx  (),
  .arb_sel_rls  (amst_rd_ack    ),
  .sdbd_din_arr (fulwid_sdbd_arr),
  .sdbd_dout    (sdbd_dout      ),
  .clk          (clk            ),
  .rst_n        (rst_n          )
);


endmodule

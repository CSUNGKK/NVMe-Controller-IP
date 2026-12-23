module nvmc_secu_pool #(
  parameter PORT_NUM = 2,
  parameter ENG_NUM  = 2
) (
  input  wire                  clk,
  input  wire                  rst_n,

  input  wire [PORT_NUM-1:0]   req,
  input  wire [PORT_NUM-1:0]   port_rst_n,

  input  wire                  done_vld,
  input  wire [0:0]            done_eng,

  output reg  [PORT_NUM-1:0]   grant,
  output reg  [PORT_NUM-1:0]   grant_vld,
  output reg  [0:0]            grant_eng0,
  output reg  [0:0]            grant_eng1,

  output wire [ENG_NUM-1:0]    eng_busy,
  output wire [PORT_NUM-1:0]   port_busy,
  output wire [ENG_NUM-1:0]    eng_owner_flat,

  output wire                  cfg_err
);

  reg  [0:0] eng_owner [0:ENG_NUM-1];
  reg        eng_busy_r [0:ENG_NUM-1];
  reg        rr;

  integer i;
  reg found0;
  reg found1;
  reg free0;
  reg free1;
  reg [0:0] free_idx0;
  reg [0:0] free_idx1;

  assign cfg_err = 1'b0;

  always @(*) begin
    free0 = 1'b0;
    free1 = 1'b0;
    free_idx0 = 1'b0;
    free_idx1 = 1'b0;
    for (i = 0; i < ENG_NUM; i = i + 1) begin
      if (!eng_busy_r[i] && !free0) begin
        free0 = 1'b1;
        free_idx0 = i[0:0];
      end
      if (!eng_busy_r[i] && (i[0:0] != free_idx0) && !free1 && free0) begin
        free1 = 1'b1;
        free_idx1 = i[0:0];
      end
    end
  end



  always @(*) begin
    grant     = {PORT_NUM{1'b0}};
    grant_vld = {PORT_NUM{1'b0}};
    grant_eng0 = 1'b0;
    grant_eng1 = 1'b0;
    if (free0 && free1) begin
      if (req[0]) begin
        grant[0] = 1'b1;
        grant_eng0 = free_idx0;
      end
      if (req[1]) begin
        grant[1] = 1'b1;
        grant_eng1 = free1 ? free_idx1 : 1'b0;
      end
    end else if (free0) begin
      if (req[0] && req[1]) begin
        if (rr) begin
          grant[1] = 1'b1;
          grant_eng1 = free_idx0;
        end else begin
          grant[0] = 1'b1;
          grant_eng0 = free_idx0;
        end
      end else if (req[0]) begin
        grant[0] = 1'b1;
        grant_eng0 = free_idx0;
      end else if (req[1]) begin
        grant[1] = 1'b1;
        grant_eng1 = free_idx0;
      end
    end
    grant_vld = grant;
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < ENG_NUM; i = i + 1) begin
        eng_owner[i] <= 1'b0;
        eng_busy_r[i] <= 1'b0;
      end
      rr <= 1'b0;
    end else begin

      if (!port_rst_n[0]) begin
        for (i = 0; i < ENG_NUM; i = i + 1) begin
          if (eng_busy_r[i] && (eng_owner[i] == 1'b0))
            eng_busy_r[i] <= 1'b0;
        end
      end
      if (!port_rst_n[1]) begin
        for (i = 0; i < ENG_NUM; i = i + 1) begin
          if (eng_busy_r[i] && (eng_owner[i] == 1'b1))
            eng_busy_r[i] <= 1'b0;
        end
      end

      if (done_vld && eng_busy_r[done_eng])
        eng_busy_r[done_eng] <= 1'b0;

      if (grant[0] && !eng_busy_r[grant_eng0]) begin
        eng_busy_r[grant_eng0] <= 1'b1;
        eng_owner[grant_eng0] <= 1'b0;
      end
      if (grant[1] && !eng_busy_r[grant_eng1]) begin
        eng_busy_r[grant_eng1] <= 1'b1;
        eng_owner[grant_eng1] <= 1'b1;
      end

      if (free0 && !free1 && req[0] && req[1]) begin
        if (rr) rr <= 1'b0;
        else    rr <= 1'b1;
      end
    end
  end

  assign eng_busy[0] = eng_busy_r[0];
  assign eng_busy[1] = eng_busy_r[1];
  assign port_busy[0] = (eng_busy_r[0] && (eng_owner[0] == 1'b0)) ||
                        (eng_busy_r[1] && (eng_owner[1] == 1'b0));
  assign port_busy[1] = (eng_busy_r[0] && (eng_owner[0] == 1'b1)) ||
                        (eng_busy_r[1] && (eng_owner[1] == 1'b1));
  assign eng_owner_flat = {eng_owner[1], eng_owner[0]};

endmodule

module nvmc_drbb_uid_free_search #(
  parameter  int UID_NUM     = 2048,
  parameter  int GROUP_SIZE  = 32,
  parameter  int GROUP_NUM   = UID_NUM / GROUP_SIZE
) (
  input  logic [UID_NUM-1:0]         uid_inuse,
  output logic                       free_vld,
  output logic [$clog2(UID_NUM)-1:0] free_idx
);

  localparam int GROUP_LSB   = $clog2(GROUP_SIZE);
  localparam int GROUP_IDX_W = (GROUP_NUM > 1) ? $clog2(GROUP_NUM) : 1;

  logic [GROUP_NUM-1:0]   group_free;
  logic                   group_vld;
  logic [GROUP_IDX_W-1:0] group_idx;
  logic [GROUP_SIZE-1:0]  selected_free;
  logic                   uid_vld;
  logic [GROUP_LSB-1:0]   uid_ofs;


  generate
    for (genvar g = 0; g < GROUP_NUM; g++) begin : gen_group_free
      assign group_free[g] = ~(&uid_inuse[g*GROUP_SIZE +: GROUP_SIZE]);
    end
  endgenerate


  always_comb begin
    group_vld = 1'b0;
    group_idx = '0;
    for (int unsigned g = 0; g < GROUP_NUM; g++) begin
      if (!group_vld && group_free[g]) begin
        group_vld = 1'b1;
        group_idx = g[GROUP_IDX_W-1:0];
      end
    end
  end


  assign selected_free = ~uid_inuse[group_idx*GROUP_SIZE +: GROUP_SIZE];

  always_comb begin
    uid_vld = 1'b0;
    uid_ofs = '0;
    for (int unsigned b = 0; b < GROUP_SIZE; b++) begin
      if (!uid_vld && selected_free[b]) begin
        uid_vld = 1'b1;
        uid_ofs = b[GROUP_LSB-1:0];
      end
    end
  end

  assign free_vld = group_vld & uid_vld;
  assign free_idx = {group_idx, uid_ofs};

  initial begin
    if (UID_NUM % GROUP_SIZE != 0) begin
      $error("nvmc_drbb_uid_free_search: UID_NUM must be a multiple of GROUP_SIZE");
    end
  end

endmodule

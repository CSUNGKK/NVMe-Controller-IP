module nvmc_pcie6_admin_cmd_proc (
    input  wire         clk,
    input  wire         rst_n,

    input  wire         cmd_valid,
    output wire         cmd_ready,
    input  wire [511:0] cmd_data,
    input  wire         cmd_admin_qid,
    input  wire [15:0]  cmd_sq_head,

    input  wire         event_valid,
    input  wire [15:0]  event_info,

    output reg          q_cfg_wr,
    output reg  [10:0]  q_cfg_qid,
    output reg  [2:0]   q_cfg_fld,
    output reg  [63:0]  q_cfg_data,

    output reg          cq_cfg_wr,
    output reg  [10:0]  cq_cfg_qid,
    output reg  [2:0]   cq_cfg_fld,
    output reg  [63:0]  cq_cfg_data,

    output reg          data_valid,
    input  wire         data_ready,
    output reg  [63:0]  data_addr,
    output reg  [511:0] data,
    output reg          data_last,

    output reg          comp_valid,
    output reg          comp_qid,
    output reg  [15:0]  comp_status,
    output reg  [15:0]  comp_sq_head,
    output reg  [15:0]  comp_sq_id,
    output reg  [15:0]  comp_cmd_id,
    output reg  [31:0]  comp_dw2,
    output reg  [31:0]  comp_dw3,

    output wire         busy
);
    localparam [3:0] ST_IDLE    = 4'd0;
    localparam [3:0] ST_WRITE   = 4'd1;
    localparam [3:0] ST_DATA    = 4'd2;
    localparam [3:0] ST_FEAT    = 4'd3;
    localparam [3:0] ST_ASYNC   = 4'd4;
    localparam [3:0] ST_COMP    = 4'd5;

    localparam [7:0] OP_DEL_SQ  = 8'h00;
    localparam [7:0] OP_CRE_SQ  = 8'h01;
    localparam [7:0] OP_LOG     = 8'h02;
    localparam [7:0] OP_DEL_CQ  = 8'h04;
    localparam [7:0] OP_CRE_CQ  = 8'h05;
    localparam [7:0] OP_IDENT   = 8'h06;
    localparam [7:0] OP_SETFEAT = 8'h09;
    localparam [7:0] OP_GETFEAT = 8'h0A;
    localparam [7:0] OP_ASYNC   = 8'h0C;

    reg [3:0]  state;
    reg [2:0]  step;
    reg [2:0]  last_step;
    reg [7:0]  opcode_q;
    reg        admin_qid_q;
    reg [10:0] qid_q;
    reg [10:0] cqid_q;
    reg [15:0] qsize_q;
    reg [63:0] prp1_q;
    reg [14:0] iv_q;
    reg        ien_q;
    reg [15:0] cid_q;
    reg [15:0] sq_head_q;
    reg        legal_q;
    reg [2:0]  data_kind;
    reg [3:0]  data_cnt;
    reg [3:0]  data_total;
    reg [2:0]  fid_q;
    reg [31:0] feat_val_q;
    reg [31:0] feat_reg[7:0];

    wire [7:0]  dw0_opcode = cmd_data[7:0];
    wire [15:0] dw0_cid    = cmd_data[31:16];
    wire [15:0] dw1_qid    = cmd_data[47:32];
    wire [15:0] dw2_qsize  = cmd_data[79:64];
    wire [14:0] dw3_iv     = cmd_data[126:112];
    wire        dw3_ien    = cmd_data[111];
    wire [63:0] dw45_prp1  = {cmd_data[191:160], cmd_data[159:128]};
    wire [15:0] dw10_qid   = cmd_data[335:320];
    wire [7:0]  dw10_lid   = cmd_data[327:320];
    wire [15:0] dw10_fid   = cmd_data[351:336];
    wire [31:0] dw11_val   = cmd_data[383:352];

    integer i;
    assign busy      = (state != ST_IDLE);
    assign cmd_ready = (state == ST_IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1) feat_reg[i] <= 32'd0;
            feat_reg[7] <= 32'd2048;
            feat_reg[0] <= 32'd0;
        end else if (state == ST_FEAT) begin
            feat_reg[fid_q] <= feat_val_q;
        end
    end


    always @* begin
        q_cfg_wr   = 1'b0;
        q_cfg_qid  = qid_q;
        q_cfg_fld  = 3'd0;
        q_cfg_data = 64'd0;
        cq_cfg_wr  = 1'b0;
        cq_cfg_qid = qid_q;
        cq_cfg_fld = 3'd0;
        cq_cfg_data= 64'd0;

        if (state == ST_WRITE) begin
            if (opcode_q == OP_CRE_CQ) begin
                cq_cfg_wr = 1'b1;
                case (step)
                    3'd0: begin cq_cfg_fld = 3'd0; cq_cfg_data = prp1_q; end
                    3'd1: begin cq_cfg_fld = 3'd1; cq_cfg_data = {48'd0, qsize_q}; end
                    3'd2: begin cq_cfg_fld = 3'd2; cq_cfg_data = {49'd0, iv_q}; end
                    3'd3: begin cq_cfg_fld = 3'd3; cq_cfg_data = {57'd0, qid_q[6:0]}; end
                    3'd4: begin cq_cfg_fld = 3'd5; cq_cfg_data = 64'd1; end
                    3'd5: begin cq_cfg_fld = 3'd6; cq_cfg_data = {63'd0, ien_q}; end
                    3'd6: begin cq_cfg_fld = 3'd7; cq_cfg_data = 64'd1; end
                    default: cq_cfg_wr = 1'b0;
                endcase
            end else if (opcode_q == OP_CRE_SQ) begin
                q_cfg_wr = 1'b1;
                case (step)
                    3'd0: begin q_cfg_fld = 3'd0; q_cfg_data = prp1_q; end
                    3'd1: begin q_cfg_fld = 3'd1; q_cfg_data = {48'd0, qsize_q}; end
                    3'd2: begin q_cfg_fld = 3'd3; q_cfg_data = 64'd0; end
                    3'd3: begin q_cfg_fld = 3'd4; q_cfg_data = {53'd0, cqid_q}; end
                    3'd4: begin q_cfg_fld = 3'd6; q_cfg_data = {1'b1, 56'd0, qid_q[6:0]}; end
                    default: q_cfg_wr = 1'b0;
                endcase
            end else if (opcode_q == OP_DEL_SQ) begin
                q_cfg_wr = 1'b1;
                q_cfg_fld = 3'd6;
                q_cfg_data = {1'b0, 56'd0, qid_q[6:0]};
            end else if (opcode_q == OP_DEL_CQ) begin
                cq_cfg_wr = 1'b1;
                cq_cfg_fld = 3'd5;
                cq_cfg_data = 64'd0;
            end
        end
    end


    always @* begin
        data_valid = 1'b0;
        data_addr  = 64'd0;
        data       = 512'd0;
        data_last  = 1'b0;
        if (state == ST_DATA) begin
            data_valid = 1'b1;
            data_addr  = prp1_q + {58'd0, data_cnt, 6'd0};
            data_last  = (data_cnt == data_total);
            if (data_kind == 3'd0) begin
                case (data_cnt)
                    4'd0: begin
                        data = 512'd0;
                        data[15:0]   = 16'h1234;
                        data[31:16]  = 16'h5678;
                        data[47:32]  = 16'h0000;
                        data[63:48]  = 16'h0000;
                        data[191:160]= 32'h0002_0300;
                        data[223:192]= 32'h0001_0000;
                    end
                    4'd1: begin data = 512'd0; data[31:0] = 32'h0000_0001; end
                    4'd2: begin data = 512'd0; data[31:0] = 32'h0000_0002; end
                    4'd3: begin data = 512'd0; data[31:0] = 32'h0000_0003; end
                    4'd4: begin data = 512'd0; data[31:0] = 32'h0000_0004; end
                    4'd5: begin data = 512'd0; data[31:0] = 32'h0000_0005; end
                    4'd6: begin data = 512'd0; data[31:0] = 32'h0000_0006; end
                    4'd7: begin data = 512'd0; data[31:0] = 32'h0000_0007; end
                    default: data = 512'd0;
                endcase
            end else begin
                data = 512'd0;
                data[7:0]   = dw10_lid;
                data[31:8]  = 24'h000001;
                data[63:32] = 32'h0000_0001;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= ST_IDLE;
            step        <= 3'd0;
            last_step   <= 3'd0;
            opcode_q    <= 8'd0;
            admin_qid_q <= 1'b0;
            qid_q       <= 11'd0;
            cqid_q      <= 11'd0;
            qsize_q     <= 16'd0;
            prp1_q      <= 64'd0;
            iv_q        <= 15'd0;
            ien_q       <= 1'b0;
            cid_q       <= 16'd0;
            sq_head_q   <= 16'd0;
            legal_q     <= 1'b1;
            data_kind   <= 3'd0;
            data_cnt    <= 4'd0;
            data_total  <= 4'd0;
            fid_q       <= 3'd0;
            feat_val_q  <= 32'd0;
            comp_valid  <= 1'b0;
            comp_qid    <= 1'b0;
            comp_status <= 16'd0;
            comp_sq_head<= 16'd0;
            comp_sq_id  <= 16'd0;
            comp_cmd_id <= 16'd0;
            comp_dw2    <= 32'd0;
            comp_dw3    <= 32'd0;
        end else begin
            comp_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (cmd_valid) begin
                        opcode_q    <= dw0_opcode;
                        admin_qid_q <= cmd_admin_qid;
                        cid_q       <= dw0_cid;
                        sq_head_q   <= cmd_sq_head;
                        qsize_q     <= dw2_qsize;
                        prp1_q      <= dw45_prp1;
                        iv_q        <= dw3_iv;
                        ien_q       <= dw3_ien;
                        fid_q       <= dw10_fid[2:0];
                        feat_val_q  <= dw11_val;
                        data_cnt    <= 4'd0;
                        step        <= 3'd0;
                        legal_q     <= 1'b1;
                        comp_dw2    <= 32'd0;

                        if (dw0_opcode == OP_CRE_SQ) begin
                            qid_q    <= dw1_qid[10:0];
                            cqid_q   <= dw10_qid[10:0];
                            last_step<= 3'd4;
                            state    <= ST_WRITE;
                        end else if (dw0_opcode == OP_CRE_CQ) begin
                            qid_q    <= dw1_qid[10:0];
                            cqid_q   <= 11'd0;
                            last_step<= 3'd6;
                            state    <= ST_WRITE;
                        end else if (dw0_opcode == OP_DEL_SQ) begin
                            qid_q    <= dw10_qid[10:0];
                            cqid_q   <= 11'd0;
                            last_step<= 3'd0;
                            state    <= ST_WRITE;
                        end else if (dw0_opcode == OP_DEL_CQ) begin
                            qid_q    <= dw10_qid[10:0];
                            cqid_q   <= 11'd0;
                            last_step<= 3'd0;
                            state    <= ST_WRITE;
                        end else if (dw0_opcode == OP_IDENT) begin
                            data_kind <= 3'd0;
                            data_total<= 4'd7;
                            state     <= ST_DATA;
                        end else if (dw0_opcode == OP_LOG) begin
                            data_kind <= 3'd1;
                            data_total<= 4'd0;
                            state     <= ST_DATA;
                        end else if (dw0_opcode == OP_GETFEAT) begin
                            if (dw10_fid[15:3] != 13'd0) begin
                                legal_q <= 1'b0;
                                comp_status <= 16'h0001;
                            end
                            comp_dw2 <= feat_reg[dw10_fid[2:0]];
                            state    <= ST_COMP;
                        end else if (dw0_opcode == OP_SETFEAT) begin
                            if (dw10_fid[15:3] != 13'd0) begin
                                legal_q <= 1'b0;
                                comp_status <= 16'h0001;
                                state    <= ST_COMP;
                            end else begin
                                state <= ST_FEAT;
                            end
                        end else if (dw0_opcode == OP_ASYNC) begin
                            if (event_valid) begin
                                comp_dw2 <= {16'd0, event_info};
                                state    <= ST_COMP;
                            end else begin
                                state    <= ST_ASYNC;
                            end
                        end else begin
                            qid_q    <= 11'd0;
                            cqid_q   <= 11'd0;
                            last_step<= 3'd0;
                            legal_q  <= 1'b0;
                            state    <= ST_COMP;
                        end
                    end
                end

                ST_WRITE: begin
                    if (step == last_step) state <= ST_COMP;
                    else step <= step + 3'd1;
                end

                ST_DATA: begin
                    if (data_valid && data_ready) begin
                        if (data_cnt == data_total) state <= ST_COMP;
                        else data_cnt <= data_cnt + 4'd1;
                    end
                end

                ST_FEAT: begin
                    state <= ST_COMP;
                end

                ST_ASYNC: begin
                    if (event_valid) begin
                        comp_dw2 <= {16'd0, event_info};
                        state    <= ST_COMP;
                    end
                end

                ST_COMP: begin
                    comp_valid  <= 1'b1;
                    comp_qid    <= admin_qid_q;
                    if (legal_q)
                        comp_status <= 16'h0000;
                    else if (opcode_q == OP_GETFEAT || opcode_q == OP_SETFEAT)
                        comp_status <= 16'h0001;
                    else
                        comp_status <= 16'h0002;
                    comp_sq_head<= sq_head_q;
                    comp_sq_id  <= {5'd0, qid_q};
                    comp_cmd_id <= cid_q;
                    if (legal_q)
                        comp_dw3 <= 32'h0000_0000;
                    else if (opcode_q == OP_GETFEAT || opcode_q == OP_SETFEAT)
                        comp_dw3 <= 32'h0000_0001;
                    else
                        comp_dw3 <= 32'h0000_0002;
                    state       <= ST_IDLE;
                    step        <= 3'd0;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule

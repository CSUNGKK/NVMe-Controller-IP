module nvmc_prp_sgl_fetch_aligner
(
    input              clk,
    input              rstn,
    input              flush,
    input              req,
    input      [12:0]  length_in,
    input      [5:0]   address_in,
    input              valid,
    input              eop,
    input      [511:0] data,
    output reg         push_out,
    output reg [511:0] data_out,
    output reg [63:0]  data_out_be,
    output reg         eop_out,
    output reg [3:0]   num_qw,
    output reg         ptr_inc
);




    reg  [12:0] len_q;
    reg  [5:0]  adr_q;

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
        begin
            len_q <= 13'd0;
            adr_q <= 6'd0;
        end
        else if (req)
        begin
            len_q <= length_in;
            adr_q <= address_in;
        end
    end




    reg  [511:0] beat_d;
    reg          vld_d;
    reg  [2:0]   eop_pipe;

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            vld_d <= 1'b0;
        else
            vld_d <= valid;
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            beat_d <= 512'd0;
        else if (valid)
            beat_d <= data;
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            eop_pipe <= 3'd0;
        else
            eop_pipe <= {eop_pipe[1:0], eop};
    end




    wire [8:0]   rot_ofs;
    wire [9:0]   rot_sh;
    wire [511:0] beat_rot;
    reg  [511:0] rot_q;
    wire [511:0] rot_sel;

    assign rot_ofs  = {adr_q[5:3], 6'd0};
    assign rot_sh   = 10'd512 - {1'b0, rot_ofs};
    assign beat_rot = (beat_d >> rot_ofs) | (data << rot_sh);
    assign rot_sel  = vld_d ? beat_rot : rot_q;

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            rot_q <= 512'd0;
        else if (vld_d)
            rot_q <= beat_rot;
    end




    wire [6:0] byte_en;
    reg  [12:0] room_q;

    assign byte_en = (room_q > 13'd63) ? 7'h40 :
                     (|room_q)         ? {1'b0, len_q[5:0]} : 7'h0;

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            room_q <= 13'd0;
        else if (flush)
            room_q <= 13'd0;
        else if (valid && !vld_d)
            room_q <= len_q;
        else if (vld_d && (room_q > 13'd63))
            room_q <= room_q - 13'd64;
        else if (vld_d && (|room_q))
            room_q <= room_q - {6'd0, byte_en};
    end




    reg  [6:0]  fill_q;
    wire        push_en;
    reg  [6:0]  fill_nxt;

    assign push_en = (fill_q > 7'd63) ||
                     ((fill_q != 7'd0) && eop_pipe[2] && (fill_q < 7'd63));

    always @(*)
    begin
        if (flush)
            fill_nxt = 7'd0;
        else if (vld_d && push_en)
            fill_nxt = fill_q + {1'b0, byte_en} - 7'd64;
        else if (vld_d)
            fill_nxt = fill_q + {1'b0, byte_en};
        else if (push_en)
            fill_nxt = (fill_q < 7'd64) ? fill_q : (fill_q - 7'd64);
        else
            fill_nxt = fill_q;
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            fill_q <= 7'd0;
        else
            fill_q <= fill_nxt;
    end









    wire          pack_drain;
    wire [3:0]    pack_step;
    wire [3:0]    pack_k;
    wire [10:0]   pack_ofs;
    wire          pack_lgl;
    wire [1023:0] pack_keep;
    wire [1023:0] pack_src;
    wire [1023:0] pack_nxt;
    reg  [1023:0] packed_q;

    assign pack_drain = fill_q[6];
    assign pack_step  = {1'b0, fill_q[6:3]};
    assign pack_k     = pack_drain ? (pack_step - 4'd8) : pack_step;
    assign pack_ofs   = {7'd0, pack_k} << 6;
    assign pack_lgl   = (fill_q[2:0] == 3'd0);
    assign pack_keep  = ~({1024{1'b1}} << pack_ofs);
    assign pack_src   = pack_drain ? {512'd0, packed_q[1023:512]} : packed_q;
    assign pack_nxt   = pack_lgl ? (({512'd0, rot_sel} << pack_ofs) |
                                    (pack_src & pack_keep)) : 1024'd0;

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            packed_q <= 1024'd0;
        else if (vld_d && push_en)
            packed_q <= pack_drain ? pack_nxt : 1024'd0;
        else if (pack_drain)
            packed_q <= {512'd0, packed_q[1023:512]};
        else if (vld_d)
            packed_q <= pack_nxt;
    end




    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            push_out <= 1'b0;
        else
            push_out <= push_en;
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            ptr_inc <= 1'b0;
        else
            ptr_inc <= push_en && (fill_q > 7'd63);
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            num_qw <= 4'd0;
        else if (push_en && (fill_q > 7'd63))
            num_qw <= 4'd8;
        else if (push_en)
            num_qw <= {1'b0, fill_q[5:3]};
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            data_out <= 512'd0;
        else if (push_en)
            data_out <= packed_q[511:0];
    end



    wire [3:0]  be_step;
    wire [6:0]  be_cnt;
    wire [63:0] be_mask;

    assign be_step = {1'b0, fill_q[6:3]};
    assign be_cnt  = {be_step, 3'd0};
    assign be_mask = ((be_cnt == 7'd0) || (be_cnt >= 7'd64)) ? {64{1'b1}} :
                     ({64{1'b1}} >> (7'd64 - be_cnt));

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            data_out_be <= 64'd0;
        else if (push_en)
            data_out_be <= be_mask;
    end

    always @(posedge clk or negedge rstn)
    begin
        if (!rstn)
            eop_out <= 1'b0;
        else
            eop_out <= eop_pipe[2];
    end

endmodule

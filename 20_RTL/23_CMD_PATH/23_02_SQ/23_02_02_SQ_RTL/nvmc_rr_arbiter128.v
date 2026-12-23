module nvmc_rr_arbiter128 (
    clk              ,
    rst_n            ,
    nvmc_arb_gnt     ,
    nvmc_arb_sel     ,
    nvmc_arb_req_0   ,
    nvmc_arb_req_1   ,
    nvmc_arb_req_2   ,
    nvmc_arb_req_3   ,
    nvmc_arb_req_4   ,
    nvmc_arb_req_5   ,
    nvmc_arb_req_6   ,
    nvmc_arb_req_7   ,
    nvmc_arb_req_8   ,
    nvmc_arb_req_9   ,
    nvmc_arb_req_10  ,
    nvmc_arb_req_11  ,
    nvmc_arb_req_12  ,
    nvmc_arb_req_13  ,
    nvmc_arb_req_14  ,
    nvmc_arb_req_15  ,
    nvmc_arb_req_16  ,
    nvmc_arb_req_17  ,
    nvmc_arb_req_18  ,
    nvmc_arb_req_19  ,
    nvmc_arb_req_20  ,
    nvmc_arb_req_21  ,
    nvmc_arb_req_22  ,
    nvmc_arb_req_23  ,
    nvmc_arb_req_24  ,
    nvmc_arb_req_25  ,
    nvmc_arb_req_26  ,
    nvmc_arb_req_27  ,
    nvmc_arb_req_28  ,
    nvmc_arb_req_29  ,
    nvmc_arb_req_30  ,
    nvmc_arb_req_31  ,
    nvmc_arb_req_32  ,
    nvmc_arb_req_33  ,
    nvmc_arb_req_34  ,
    nvmc_arb_req_35  ,
    nvmc_arb_req_36  ,
    nvmc_arb_req_37  ,
    nvmc_arb_req_38  ,
    nvmc_arb_req_39  ,
    nvmc_arb_req_40  ,
    nvmc_arb_req_41  ,
    nvmc_arb_req_42  ,
    nvmc_arb_req_43  ,
    nvmc_arb_req_44  ,
    nvmc_arb_req_45  ,
    nvmc_arb_req_46  ,
    nvmc_arb_req_47  ,
    nvmc_arb_req_48  ,
    nvmc_arb_req_49  ,
    nvmc_arb_req_50  ,
    nvmc_arb_req_51  ,
    nvmc_arb_req_52  ,
    nvmc_arb_req_53  ,
    nvmc_arb_req_54  ,
    nvmc_arb_req_55  ,
    nvmc_arb_req_56  ,
    nvmc_arb_req_57  ,
    nvmc_arb_req_58  ,
    nvmc_arb_req_59  ,
    nvmc_arb_req_60  ,
    nvmc_arb_req_61  ,
    nvmc_arb_req_62  ,
    nvmc_arb_req_63  ,
    nvmc_arb_req_64  ,
    nvmc_arb_req_65  ,
    nvmc_arb_req_66  ,
    nvmc_arb_req_67  ,
    nvmc_arb_req_68  ,
    nvmc_arb_req_69  ,
    nvmc_arb_req_70  ,
    nvmc_arb_req_71  ,
    nvmc_arb_req_72  ,
    nvmc_arb_req_73  ,
    nvmc_arb_req_74  ,
    nvmc_arb_req_75  ,
    nvmc_arb_req_76  ,
    nvmc_arb_req_77  ,
    nvmc_arb_req_78  ,
    nvmc_arb_req_79  ,
    nvmc_arb_req_80  ,
    nvmc_arb_req_81  ,
    nvmc_arb_req_82  ,
    nvmc_arb_req_83  ,
    nvmc_arb_req_84  ,
    nvmc_arb_req_85  ,
    nvmc_arb_req_86  ,
    nvmc_arb_req_87  ,
    nvmc_arb_req_88  ,
    nvmc_arb_req_89  ,
    nvmc_arb_req_90  ,
    nvmc_arb_req_91  ,
    nvmc_arb_req_92  ,
    nvmc_arb_req_93  ,
    nvmc_arb_req_94  ,
    nvmc_arb_req_95  ,
    nvmc_arb_req_96  ,
    nvmc_arb_req_97  ,
    nvmc_arb_req_98  ,
    nvmc_arb_req_99  ,
    nvmc_arb_req_100 ,
    nvmc_arb_req_101 ,
    nvmc_arb_req_102 ,
    nvmc_arb_req_103 ,
    nvmc_arb_req_104 ,
    nvmc_arb_req_105 ,
    nvmc_arb_req_106 ,
    nvmc_arb_req_107 ,
    nvmc_arb_req_108 ,
    nvmc_arb_req_109 ,
    nvmc_arb_req_110 ,
    nvmc_arb_req_111 ,
    nvmc_arb_req_112 ,
    nvmc_arb_req_113 ,
    nvmc_arb_req_114 ,
    nvmc_arb_req_115 ,
    nvmc_arb_req_116 ,
    nvmc_arb_req_117 ,
    nvmc_arb_req_118 ,
    nvmc_arb_req_119 ,
    nvmc_arb_req_120 ,
    nvmc_arb_req_121 ,
    nvmc_arb_req_122 ,
    nvmc_arb_req_123 ,
    nvmc_arb_req_124 ,
    nvmc_arb_req_125 ,
    nvmc_arb_req_126 ,
    nvmc_arb_req_127
);

input          clk;
input          rst_n;
output         nvmc_arb_gnt;
output [7-1:0] nvmc_arb_sel;
input          nvmc_arb_req_0;
input          nvmc_arb_req_1;
input          nvmc_arb_req_2;
input          nvmc_arb_req_3;
input          nvmc_arb_req_4;
input          nvmc_arb_req_5;
input          nvmc_arb_req_6;
input          nvmc_arb_req_7;
input          nvmc_arb_req_8;
input          nvmc_arb_req_9;
input          nvmc_arb_req_10;
input          nvmc_arb_req_11;
input          nvmc_arb_req_12;
input          nvmc_arb_req_13;
input          nvmc_arb_req_14;
input          nvmc_arb_req_15;
input          nvmc_arb_req_16;
input          nvmc_arb_req_17;
input          nvmc_arb_req_18;
input          nvmc_arb_req_19;
input          nvmc_arb_req_20;
input          nvmc_arb_req_21;
input          nvmc_arb_req_22;
input          nvmc_arb_req_23;
input          nvmc_arb_req_24;
input          nvmc_arb_req_25;
input          nvmc_arb_req_26;
input          nvmc_arb_req_27;
input          nvmc_arb_req_28;
input          nvmc_arb_req_29;
input          nvmc_arb_req_30;
input          nvmc_arb_req_31;
input          nvmc_arb_req_32;
input          nvmc_arb_req_33;
input          nvmc_arb_req_34;
input          nvmc_arb_req_35;
input          nvmc_arb_req_36;
input          nvmc_arb_req_37;
input          nvmc_arb_req_38;
input          nvmc_arb_req_39;
input          nvmc_arb_req_40;
input          nvmc_arb_req_41;
input          nvmc_arb_req_42;
input          nvmc_arb_req_43;
input          nvmc_arb_req_44;
input          nvmc_arb_req_45;
input          nvmc_arb_req_46;
input          nvmc_arb_req_47;
input          nvmc_arb_req_48;
input          nvmc_arb_req_49;
input          nvmc_arb_req_50;
input          nvmc_arb_req_51;
input          nvmc_arb_req_52;
input          nvmc_arb_req_53;
input          nvmc_arb_req_54;
input          nvmc_arb_req_55;
input          nvmc_arb_req_56;
input          nvmc_arb_req_57;
input          nvmc_arb_req_58;
input          nvmc_arb_req_59;
input          nvmc_arb_req_60;
input          nvmc_arb_req_61;
input          nvmc_arb_req_62;
input          nvmc_arb_req_63;
input          nvmc_arb_req_64;
input          nvmc_arb_req_65;
input          nvmc_arb_req_66;
input          nvmc_arb_req_67;
input          nvmc_arb_req_68;
input          nvmc_arb_req_69;
input          nvmc_arb_req_70;
input          nvmc_arb_req_71;
input          nvmc_arb_req_72;
input          nvmc_arb_req_73;
input          nvmc_arb_req_74;
input          nvmc_arb_req_75;
input          nvmc_arb_req_76;
input          nvmc_arb_req_77;
input          nvmc_arb_req_78;
input          nvmc_arb_req_79;
input          nvmc_arb_req_80;
input          nvmc_arb_req_81;
input          nvmc_arb_req_82;
input          nvmc_arb_req_83;
input          nvmc_arb_req_84;
input          nvmc_arb_req_85;
input          nvmc_arb_req_86;
input          nvmc_arb_req_87;
input          nvmc_arb_req_88;
input          nvmc_arb_req_89;
input          nvmc_arb_req_90;
input          nvmc_arb_req_91;
input          nvmc_arb_req_92;
input          nvmc_arb_req_93;
input          nvmc_arb_req_94;
input          nvmc_arb_req_95;
input          nvmc_arb_req_96;
input          nvmc_arb_req_97;
input          nvmc_arb_req_98;
input          nvmc_arb_req_99;
input          nvmc_arb_req_100;
input          nvmc_arb_req_101;
input          nvmc_arb_req_102;
input          nvmc_arb_req_103;
input          nvmc_arb_req_104;
input          nvmc_arb_req_105;
input          nvmc_arb_req_106;
input          nvmc_arb_req_107;
input          nvmc_arb_req_108;
input          nvmc_arb_req_109;
input          nvmc_arb_req_110;
input          nvmc_arb_req_111;
input          nvmc_arb_req_112;
input          nvmc_arb_req_113;
input          nvmc_arb_req_114;
input          nvmc_arb_req_115;
input          nvmc_arb_req_116;
input          nvmc_arb_req_117;
input          nvmc_arb_req_118;
input          nvmc_arb_req_119;
input          nvmc_arb_req_120;
input          nvmc_arb_req_121;
input          nvmc_arb_req_122;
input          nvmc_arb_req_123;
input          nvmc_arb_req_124;
input          nvmc_arb_req_125;
input          nvmc_arb_req_126;
input          nvmc_arb_req_127;



wire [128-1:0] req_vec;

assign req_vec[0] = nvmc_arb_req_0;
assign req_vec[1] = nvmc_arb_req_1;
assign req_vec[2] = nvmc_arb_req_2;
assign req_vec[3] = nvmc_arb_req_3;
assign req_vec[4] = nvmc_arb_req_4;
assign req_vec[5] = nvmc_arb_req_5;
assign req_vec[6] = nvmc_arb_req_6;
assign req_vec[7] = nvmc_arb_req_7;
assign req_vec[8] = nvmc_arb_req_8;
assign req_vec[9] = nvmc_arb_req_9;
assign req_vec[10] = nvmc_arb_req_10;
assign req_vec[11] = nvmc_arb_req_11;
assign req_vec[12] = nvmc_arb_req_12;
assign req_vec[13] = nvmc_arb_req_13;
assign req_vec[14] = nvmc_arb_req_14;
assign req_vec[15] = nvmc_arb_req_15;
assign req_vec[16] = nvmc_arb_req_16;
assign req_vec[17] = nvmc_arb_req_17;
assign req_vec[18] = nvmc_arb_req_18;
assign req_vec[19] = nvmc_arb_req_19;
assign req_vec[20] = nvmc_arb_req_20;
assign req_vec[21] = nvmc_arb_req_21;
assign req_vec[22] = nvmc_arb_req_22;
assign req_vec[23] = nvmc_arb_req_23;
assign req_vec[24] = nvmc_arb_req_24;
assign req_vec[25] = nvmc_arb_req_25;
assign req_vec[26] = nvmc_arb_req_26;
assign req_vec[27] = nvmc_arb_req_27;
assign req_vec[28] = nvmc_arb_req_28;
assign req_vec[29] = nvmc_arb_req_29;
assign req_vec[30] = nvmc_arb_req_30;
assign req_vec[31] = nvmc_arb_req_31;
assign req_vec[32] = nvmc_arb_req_32;
assign req_vec[33] = nvmc_arb_req_33;
assign req_vec[34] = nvmc_arb_req_34;
assign req_vec[35] = nvmc_arb_req_35;
assign req_vec[36] = nvmc_arb_req_36;
assign req_vec[37] = nvmc_arb_req_37;
assign req_vec[38] = nvmc_arb_req_38;
assign req_vec[39] = nvmc_arb_req_39;
assign req_vec[40] = nvmc_arb_req_40;
assign req_vec[41] = nvmc_arb_req_41;
assign req_vec[42] = nvmc_arb_req_42;
assign req_vec[43] = nvmc_arb_req_43;
assign req_vec[44] = nvmc_arb_req_44;
assign req_vec[45] = nvmc_arb_req_45;
assign req_vec[46] = nvmc_arb_req_46;
assign req_vec[47] = nvmc_arb_req_47;
assign req_vec[48] = nvmc_arb_req_48;
assign req_vec[49] = nvmc_arb_req_49;
assign req_vec[50] = nvmc_arb_req_50;
assign req_vec[51] = nvmc_arb_req_51;
assign req_vec[52] = nvmc_arb_req_52;
assign req_vec[53] = nvmc_arb_req_53;
assign req_vec[54] = nvmc_arb_req_54;
assign req_vec[55] = nvmc_arb_req_55;
assign req_vec[56] = nvmc_arb_req_56;
assign req_vec[57] = nvmc_arb_req_57;
assign req_vec[58] = nvmc_arb_req_58;
assign req_vec[59] = nvmc_arb_req_59;
assign req_vec[60] = nvmc_arb_req_60;
assign req_vec[61] = nvmc_arb_req_61;
assign req_vec[62] = nvmc_arb_req_62;
assign req_vec[63] = nvmc_arb_req_63;
assign req_vec[64] = nvmc_arb_req_64;
assign req_vec[65] = nvmc_arb_req_65;
assign req_vec[66] = nvmc_arb_req_66;
assign req_vec[67] = nvmc_arb_req_67;
assign req_vec[68] = nvmc_arb_req_68;
assign req_vec[69] = nvmc_arb_req_69;
assign req_vec[70] = nvmc_arb_req_70;
assign req_vec[71] = nvmc_arb_req_71;
assign req_vec[72] = nvmc_arb_req_72;
assign req_vec[73] = nvmc_arb_req_73;
assign req_vec[74] = nvmc_arb_req_74;
assign req_vec[75] = nvmc_arb_req_75;
assign req_vec[76] = nvmc_arb_req_76;
assign req_vec[77] = nvmc_arb_req_77;
assign req_vec[78] = nvmc_arb_req_78;
assign req_vec[79] = nvmc_arb_req_79;
assign req_vec[80] = nvmc_arb_req_80;
assign req_vec[81] = nvmc_arb_req_81;
assign req_vec[82] = nvmc_arb_req_82;
assign req_vec[83] = nvmc_arb_req_83;
assign req_vec[84] = nvmc_arb_req_84;
assign req_vec[85] = nvmc_arb_req_85;
assign req_vec[86] = nvmc_arb_req_86;
assign req_vec[87] = nvmc_arb_req_87;
assign req_vec[88] = nvmc_arb_req_88;
assign req_vec[89] = nvmc_arb_req_89;
assign req_vec[90] = nvmc_arb_req_90;
assign req_vec[91] = nvmc_arb_req_91;
assign req_vec[92] = nvmc_arb_req_92;
assign req_vec[93] = nvmc_arb_req_93;
assign req_vec[94] = nvmc_arb_req_94;
assign req_vec[95] = nvmc_arb_req_95;
assign req_vec[96] = nvmc_arb_req_96;
assign req_vec[97] = nvmc_arb_req_97;
assign req_vec[98] = nvmc_arb_req_98;
assign req_vec[99] = nvmc_arb_req_99;
assign req_vec[100] = nvmc_arb_req_100;
assign req_vec[101] = nvmc_arb_req_101;
assign req_vec[102] = nvmc_arb_req_102;
assign req_vec[103] = nvmc_arb_req_103;
assign req_vec[104] = nvmc_arb_req_104;
assign req_vec[105] = nvmc_arb_req_105;
assign req_vec[106] = nvmc_arb_req_106;
assign req_vec[107] = nvmc_arb_req_107;
assign req_vec[108] = nvmc_arb_req_108;
assign req_vec[109] = nvmc_arb_req_109;
assign req_vec[110] = nvmc_arb_req_110;
assign req_vec[111] = nvmc_arb_req_111;
assign req_vec[112] = nvmc_arb_req_112;
assign req_vec[113] = nvmc_arb_req_113;
assign req_vec[114] = nvmc_arb_req_114;
assign req_vec[115] = nvmc_arb_req_115;
assign req_vec[116] = nvmc_arb_req_116;
assign req_vec[117] = nvmc_arb_req_117;
assign req_vec[118] = nvmc_arb_req_118;
assign req_vec[119] = nvmc_arb_req_119;
assign req_vec[120] = nvmc_arb_req_120;
assign req_vec[121] = nvmc_arb_req_121;
assign req_vec[122] = nvmc_arb_req_122;
assign req_vec[123] = nvmc_arb_req_123;
assign req_vec[124] = nvmc_arb_req_124;
assign req_vec[125] = nvmc_arb_req_125;
assign req_vec[126] = nvmc_arb_req_126;
assign req_vec[127] = nvmc_arb_req_127;

nvmc_arb_rr_snap #(
    .N        (128),
    .SEL_W    (7)
) u_rr_snap (
    .clk      (clk),
    .rst_n    (rst_n),
    .req      (req_vec),
    .gnt      (nvmc_arb_gnt),
    .sel      (nvmc_arb_sel)
);

endmodule

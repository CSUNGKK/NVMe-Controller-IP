`ifndef D_NVMC_ENCRYPT_DEF
`define D_NVMC_ENCRYPT_DEF

`define S_BOX_0_H   8'h63
`define S_BOX_1_H   8'h7c
`define S_BOX_2_H   8'h77
`define S_BOX_3_H   8'h7b
`define S_BOX_4_H   8'hf2
`define S_BOX_5_H   8'h6b
`define S_BOX_6_H   8'h6f
`define S_BOX_7_H   8'hc5
`define S_BOX_8_H   8'h30
`define S_BOX_9_H   8'h1
`define S_BOX_10_H  8'h67
`define S_BOX_11_H  8'h2b
`define S_BOX_12_H  8'hfe
`define S_BOX_13_H  8'hd7
`define S_BOX_14_H  8'hab
`define S_BOX_15_H  8'h76
`define S_BOX_16_H  8'hca
`define S_BOX_17_H  8'h82
`define S_BOX_18_H  8'hc9
`define S_BOX_19_H  8'h7d
`define S_BOX_20_H  8'hfa
`define S_BOX_21_H  8'h59
`define S_BOX_22_H  8'h47
`define S_BOX_23_H  8'hf0
`define S_BOX_24_H  8'had
`define S_BOX_25_H  8'hd4
`define S_BOX_26_H  8'ha2
`define S_BOX_27_H  8'haf
`define S_BOX_28_H  8'h9c
`define S_BOX_29_H  8'ha4
`define S_BOX_30_H  8'h72
`define S_BOX_31_H  8'hc0
`define S_BOX_32_H  8'hb7
`define S_BOX_33_H  8'hfd
`define S_BOX_34_H  8'h93
`define S_BOX_35_H  8'h26
`define S_BOX_36_H  8'h36
`define S_BOX_37_H  8'h3f
`define S_BOX_38_H  8'hf7
`define S_BOX_39_H  8'hcc
`define S_BOX_40_H  8'h34
`define S_BOX_41_H  8'ha5
`define S_BOX_42_H  8'he5
`define S_BOX_43_H  8'hf1
`define S_BOX_44_H  8'h71
`define S_BOX_45_H  8'hd8
`define S_BOX_46_H  8'h31
`define S_BOX_47_H  8'h15
`define S_BOX_48_H  8'h4
`define S_BOX_49_H  8'hc7
`define S_BOX_50_H  8'h23
`define S_BOX_51_H  8'hc3
`define S_BOX_52_H  8'h18
`define S_BOX_53_H  8'h96
`define S_BOX_54_H  8'h5
`define S_BOX_55_H  8'h9a
`define S_BOX_56_H  8'h7
`define S_BOX_57_H  8'h12
`define S_BOX_58_H  8'h80
`define S_BOX_59_H  8'he2
`define S_BOX_60_H  8'heb
`define S_BOX_61_H  8'h27
`define S_BOX_62_H  8'hb2
`define S_BOX_63_H  8'h75
`define S_BOX_64_H  8'h9
`define S_BOX_65_H  8'h83
`define S_BOX_66_H  8'h2c
`define S_BOX_67_H  8'h1a
`define S_BOX_68_H  8'h1b
`define S_BOX_69_H  8'h6e
`define S_BOX_70_H  8'h5a
`define S_BOX_71_H  8'ha0
`define S_BOX_72_H  8'h52
`define S_BOX_73_H  8'h3b
`define S_BOX_74_H  8'hd6
`define S_BOX_75_H  8'hb3
`define S_BOX_76_H  8'h29
`define S_BOX_77_H  8'he3
`define S_BOX_78_H  8'h2f
`define S_BOX_79_H  8'h84
`define S_BOX_80_H  8'h53
`define S_BOX_81_H  8'hd1
`define S_BOX_82_H  8'h0
`define S_BOX_83_H  8'hed
`define S_BOX_84_H  8'h20
`define S_BOX_85_H  8'hfc
`define S_BOX_86_H  8'hb1
`define S_BOX_87_H  8'h5b
`define S_BOX_88_H  8'h6a
`define S_BOX_89_H  8'hcb
`define S_BOX_90_H  8'hbe
`define S_BOX_91_H  8'h39
`define S_BOX_92_H  8'h4a
`define S_BOX_93_H  8'h4c
`define S_BOX_94_H  8'h58
`define S_BOX_95_H  8'hcf
`define S_BOX_96_H  8'hd0
`define S_BOX_97_H  8'hef
`define S_BOX_98_H  8'haa
`define S_BOX_99_H  8'hfb
`define S_BOX_100_H 8'h43
`define S_BOX_101_H 8'h4d
`define S_BOX_102_H 8'h33
`define S_BOX_103_H 8'h85
`define S_BOX_104_H 8'h45
`define S_BOX_105_H 8'hf9
`define S_BOX_106_H 8'h2
`define S_BOX_107_H 8'h7f
`define S_BOX_108_H 8'h50
`define S_BOX_109_H 8'h3c
`define S_BOX_110_H 8'h9f
`define S_BOX_111_H 8'ha8
`define S_BOX_112_H 8'h51
`define S_BOX_113_H 8'ha3
`define S_BOX_114_H 8'h40
`define S_BOX_115_H 8'h8f
`define S_BOX_116_H 8'h92
`define S_BOX_117_H 8'h9d
`define S_BOX_118_H 8'h38
`define S_BOX_119_H 8'hf5
`define S_BOX_120_H 8'hbc
`define S_BOX_121_H 8'hb6
`define S_BOX_122_H 8'hda
`define S_BOX_123_H 8'h21
`define S_BOX_124_H 8'h10
`define S_BOX_125_H 8'hff
`define S_BOX_126_H 8'hf3
`define S_BOX_127_H 8'hd2
`define S_BOX_128_H 8'hcd
`define S_BOX_129_H 8'h0c
`define S_BOX_130_H 8'h13
`define S_BOX_131_H 8'hec
`define S_BOX_132_H 8'h5f
`define S_BOX_133_H 8'h97
`define S_BOX_134_H 8'h44
`define S_BOX_135_H 8'h17
`define S_BOX_136_H 8'hc4
`define S_BOX_137_H 8'ha7
`define S_BOX_138_H 8'h7e
`define S_BOX_139_H 8'h3d
`define S_BOX_140_H 8'h64
`define S_BOX_141_H 8'h5d
`define S_BOX_142_H 8'h19
`define S_BOX_143_H 8'h73
`define S_BOX_144_H 8'h60
`define S_BOX_145_H 8'h81
`define S_BOX_146_H 8'h4f
`define S_BOX_147_H 8'hdc
`define S_BOX_148_H 8'h22
`define S_BOX_149_H 8'h2a
`define S_BOX_150_H 8'h90
`define S_BOX_151_H 8'h88
`define S_BOX_152_H 8'h46
`define S_BOX_153_H 8'hee
`define S_BOX_154_H 8'hb8
`define S_BOX_155_H 8'h14
`define S_BOX_156_H 8'hde
`define S_BOX_157_H 8'h5e
`define S_BOX_158_H 8'h0b
`define S_BOX_159_H 8'hdb
`define S_BOX_160_H 8'he0
`define S_BOX_161_H 8'h32
`define S_BOX_162_H 8'h3a
`define S_BOX_163_H 8'h0a
`define S_BOX_164_H 8'h49
`define S_BOX_165_H 8'h6
`define S_BOX_166_H 8'h24
`define S_BOX_167_H 8'h5c
`define S_BOX_168_H 8'hc2
`define S_BOX_169_H 8'hd3
`define S_BOX_170_H 8'hac
`define S_BOX_171_H 8'h62
`define S_BOX_172_H 8'h91
`define S_BOX_173_H 8'h95
`define S_BOX_174_H 8'he4
`define S_BOX_175_H 8'h79
`define S_BOX_176_H 8'he7
`define S_BOX_177_H 8'hc8
`define S_BOX_178_H 8'h37
`define S_BOX_179_H 8'h6d
`define S_BOX_180_H 8'h8d
`define S_BOX_181_H 8'hd5
`define S_BOX_182_H 8'h4e
`define S_BOX_183_H 8'ha9
`define S_BOX_184_H 8'h6c
`define S_BOX_185_H 8'h56
`define S_BOX_186_H 8'hf4
`define S_BOX_187_H 8'hea
`define S_BOX_188_H 8'h65
`define S_BOX_189_H 8'h7a
`define S_BOX_190_H 8'hae
`define S_BOX_191_H 8'h8
`define S_BOX_192_H 8'hba
`define S_BOX_193_H 8'h78
`define S_BOX_194_H 8'h25
`define S_BOX_195_H 8'h2e
`define S_BOX_196_H 8'h1c
`define S_BOX_197_H 8'ha6
`define S_BOX_198_H 8'hb4
`define S_BOX_199_H 8'hc6
`define S_BOX_200_H 8'he8
`define S_BOX_201_H 8'hdd
`define S_BOX_202_H 8'h74
`define S_BOX_203_H 8'h1f
`define S_BOX_204_H 8'h4b
`define S_BOX_205_H 8'hbd
`define S_BOX_206_H 8'h8b
`define S_BOX_207_H 8'h8a
`define S_BOX_208_H 8'h70
`define S_BOX_209_H 8'h3e
`define S_BOX_210_H 8'hb5
`define S_BOX_211_H 8'h66
`define S_BOX_212_H 8'h48
`define S_BOX_213_H 8'h3
`define S_BOX_214_H 8'hf6
`define S_BOX_215_H 8'h0e
`define S_BOX_216_H 8'h61
`define S_BOX_217_H 8'h35
`define S_BOX_218_H 8'h57
`define S_BOX_219_H 8'hb9
`define S_BOX_220_H 8'h86
`define S_BOX_221_H 8'hc1
`define S_BOX_222_H 8'h1d
`define S_BOX_223_H 8'h9e
`define S_BOX_224_H 8'he1
`define S_BOX_225_H 8'hf8
`define S_BOX_226_H 8'h98
`define S_BOX_227_H 8'h11
`define S_BOX_228_H 8'h69
`define S_BOX_229_H 8'hd9
`define S_BOX_230_H 8'h8e
`define S_BOX_231_H 8'h94
`define S_BOX_232_H 8'h9b
`define S_BOX_233_H 8'h1e
`define S_BOX_234_H 8'h87
`define S_BOX_235_H 8'he9
`define S_BOX_236_H 8'hce
`define S_BOX_237_H 8'h55
`define S_BOX_238_H 8'h28
`define S_BOX_239_H 8'hdf
`define S_BOX_240_H 8'h8c
`define S_BOX_241_H 8'ha1
`define S_BOX_242_H 8'h89
`define S_BOX_243_H 8'h0d
`define S_BOX_244_H 8'hbf
`define S_BOX_245_H 8'he6
`define S_BOX_246_H 8'h42
`define S_BOX_247_H 8'h68
`define S_BOX_248_H 8'h41
`define S_BOX_249_H 8'h99
`define S_BOX_250_H 8'h2d
`define S_BOX_251_H 8'h0f
`define S_BOX_252_H 8'hb0
`define S_BOX_253_H 8'h54
`define S_BOX_254_H 8'hbb
`define S_BOX_255_H 8'h16
`define INS_BOX_0_H   8'h52
`define INS_BOX_1_H   8'h9
`define INS_BOX_2_H   8'h6a
`define INS_BOX_3_H   8'hd5
`define INS_BOX_4_H   8'h30
`define INS_BOX_5_H   8'h36
`define INS_BOX_6_H   8'ha5
`define INS_BOX_7_H   8'h38
`define INS_BOX_8_H   8'hbf
`define INS_BOX_9_H   8'h40
`define INS_BOX_10_H  8'ha3
`define INS_BOX_11_H  8'h9e
`define INS_BOX_12_H  8'h81
`define INS_BOX_13_H  8'hf3
`define INS_BOX_14_H  8'hd7
`define INS_BOX_15_H  8'hfb
`define INS_BOX_16_H  8'h7c
`define INS_BOX_17_H  8'he3
`define INS_BOX_18_H  8'h39
`define INS_BOX_19_H  8'h82
`define INS_BOX_20_H  8'h9b
`define INS_BOX_21_H  8'h2f
`define INS_BOX_22_H  8'hff
`define INS_BOX_23_H  8'h87
`define INS_BOX_24_H  8'h34
`define INS_BOX_25_H  8'h8e
`define INS_BOX_26_H  8'h43
`define INS_BOX_27_H  8'h44
`define INS_BOX_28_H  8'hc4
`define INS_BOX_29_H  8'hde
`define INS_BOX_30_H  8'he9
`define INS_BOX_31_H  8'hcb
`define INS_BOX_32_H  8'h54
`define INS_BOX_33_H  8'h7b
`define INS_BOX_34_H  8'h94
`define INS_BOX_35_H  8'h32
`define INS_BOX_36_H  8'ha6
`define INS_BOX_37_H  8'hc2
`define INS_BOX_38_H  8'h23
`define INS_BOX_39_H  8'h3d
`define INS_BOX_40_H  8'hee
`define INS_BOX_41_H  8'h4c
`define INS_BOX_42_H  8'h95
`define INS_BOX_43_H  8'h0b
`define INS_BOX_44_H  8'h42
`define INS_BOX_45_H  8'hfa
`define INS_BOX_46_H  8'hc3
`define INS_BOX_47_H  8'h4e
`define INS_BOX_48_H  8'h8
`define INS_BOX_49_H  8'h2e
`define INS_BOX_50_H  8'ha1
`define INS_BOX_51_H  8'h66
`define INS_BOX_52_H  8'h28
`define INS_BOX_53_H  8'hd9
`define INS_BOX_54_H  8'h24
`define INS_BOX_55_H  8'hb2
`define INS_BOX_56_H  8'h76
`define INS_BOX_57_H  8'h5b
`define INS_BOX_58_H  8'ha2
`define INS_BOX_59_H  8'h49
`define INS_BOX_60_H  8'h6d
`define INS_BOX_61_H  8'h8b
`define INS_BOX_62_H  8'hd1
`define INS_BOX_63_H  8'h25
`define INS_BOX_64_H  8'h72
`define INS_BOX_65_H  8'hf8
`define INS_BOX_66_H  8'hf6
`define INS_BOX_67_H  8'h64
`define INS_BOX_68_H  8'h86
`define INS_BOX_69_H  8'h68
`define INS_BOX_70_H  8'h98
`define INS_BOX_71_H  8'h16
`define INS_BOX_72_H  8'hd4
`define INS_BOX_73_H  8'ha4
`define INS_BOX_74_H  8'h5c
`define INS_BOX_75_H  8'hcc
`define INS_BOX_76_H  8'h5d
`define INS_BOX_77_H  8'h65
`define INS_BOX_78_H  8'hb6
`define INS_BOX_79_H  8'h92
`define INS_BOX_80_H  8'h6c
`define INS_BOX_81_H  8'h70
`define INS_BOX_82_H  8'h48
`define INS_BOX_83_H  8'h50
`define INS_BOX_84_H  8'hfd
`define INS_BOX_85_H  8'hed
`define INS_BOX_86_H  8'hb9
`define INS_BOX_87_H  8'hda
`define INS_BOX_88_H  8'h5e
`define INS_BOX_89_H  8'h15
`define INS_BOX_90_H  8'h46
`define INS_BOX_91_H  8'h57
`define INS_BOX_92_H  8'ha7
`define INS_BOX_93_H  8'h8d
`define INS_BOX_94_H  8'h9d
`define INS_BOX_95_H  8'h84
`define INS_BOX_96_H  8'h90
`define INS_BOX_97_H  8'hd8
`define INS_BOX_98_H  8'hab
`define INS_BOX_99_H  8'h0
`define INS_BOX_100_H 8'h8c
`define INS_BOX_101_H 8'hbc
`define INS_BOX_102_H 8'hd3
`define INS_BOX_103_H 8'h0a
`define INS_BOX_104_H 8'hf7
`define INS_BOX_105_H 8'he4
`define INS_BOX_106_H 8'h58
`define INS_BOX_107_H 8'h5
`define INS_BOX_108_H 8'hb8
`define INS_BOX_109_H 8'hb3
`define INS_BOX_110_H 8'h45
`define INS_BOX_111_H 8'h6
`define INS_BOX_112_H 8'hd0
`define INS_BOX_113_H 8'h2c
`define INS_BOX_114_H 8'h1e
`define INS_BOX_115_H 8'h8f
`define INS_BOX_116_H 8'hca
`define INS_BOX_117_H 8'h3f
`define INS_BOX_118_H 8'h0f
`define INS_BOX_119_H 8'h2
`define INS_BOX_120_H 8'hc1
`define INS_BOX_121_H 8'haf
`define INS_BOX_122_H 8'hbd
`define INS_BOX_123_H 8'h3
`define INS_BOX_124_H 8'h1
`define INS_BOX_125_H 8'h13
`define INS_BOX_126_H 8'h8a
`define INS_BOX_127_H 8'h6b
`define INS_BOX_128_H 8'h3a
`define INS_BOX_129_H 8'h91
`define INS_BOX_130_H 8'h11
`define INS_BOX_131_H 8'h41
`define INS_BOX_132_H 8'h4f
`define INS_BOX_133_H 8'h67
`define INS_BOX_134_H 8'hdc
`define INS_BOX_135_H 8'hea
`define INS_BOX_136_H 8'h97
`define INS_BOX_137_H 8'hf2
`define INS_BOX_138_H 8'hcf
`define INS_BOX_139_H 8'hce
`define INS_BOX_140_H 8'hf0
`define INS_BOX_141_H 8'hb4
`define INS_BOX_142_H 8'he6
`define INS_BOX_143_H 8'h73
`define INS_BOX_144_H 8'h96
`define INS_BOX_145_H 8'hac
`define INS_BOX_146_H 8'h74
`define INS_BOX_147_H 8'h22
`define INS_BOX_148_H 8'he7
`define INS_BOX_149_H 8'had
`define INS_BOX_150_H 8'h35
`define INS_BOX_151_H 8'h85
`define INS_BOX_152_H 8'he2
`define INS_BOX_153_H 8'hf9
`define INS_BOX_154_H 8'h37
`define INS_BOX_155_H 8'he8
`define INS_BOX_156_H 8'h1c
`define INS_BOX_157_H 8'h75
`define INS_BOX_158_H 8'hdf
`define INS_BOX_159_H 8'h6e
`define INS_BOX_160_H 8'h47
`define INS_BOX_161_H 8'hf1
`define INS_BOX_162_H 8'h1a
`define INS_BOX_163_H 8'h71
`define INS_BOX_164_H 8'h1d
`define INS_BOX_165_H 8'h29
`define INS_BOX_166_H 8'hc5
`define INS_BOX_167_H 8'h89
`define INS_BOX_168_H 8'h6f
`define INS_BOX_169_H 8'hb7
`define INS_BOX_170_H 8'h62
`define INS_BOX_171_H 8'h0e
`define INS_BOX_172_H 8'haa
`define INS_BOX_173_H 8'h18
`define INS_BOX_174_H 8'hbe
`define INS_BOX_175_H 8'h1b
`define INS_BOX_176_H 8'hfc
`define INS_BOX_177_H 8'h56
`define INS_BOX_178_H 8'h3e
`define INS_BOX_179_H 8'h4b
`define INS_BOX_180_H 8'hc6
`define INS_BOX_181_H 8'hd2
`define INS_BOX_182_H 8'h79
`define INS_BOX_183_H 8'h20
`define INS_BOX_184_H 8'h9a
`define INS_BOX_185_H 8'hdb
`define INS_BOX_186_H 8'hc0
`define INS_BOX_187_H 8'hfe
`define INS_BOX_188_H 8'h78
`define INS_BOX_189_H 8'hcd
`define INS_BOX_190_H 8'h5a
`define INS_BOX_191_H 8'hf4
`define INS_BOX_192_H 8'h1f
`define INS_BOX_193_H 8'hdd
`define INS_BOX_194_H 8'ha8
`define INS_BOX_195_H 8'h33
`define INS_BOX_196_H 8'h88
`define INS_BOX_197_H 8'h7
`define INS_BOX_198_H 8'hc7
`define INS_BOX_199_H 8'h31
`define INS_BOX_200_H 8'hb1
`define INS_BOX_201_H 8'h12
`define INS_BOX_202_H 8'h10
`define INS_BOX_203_H 8'h59
`define INS_BOX_204_H 8'h27
`define INS_BOX_205_H 8'h80
`define INS_BOX_206_H 8'hec
`define INS_BOX_207_H 8'h5f
`define INS_BOX_208_H 8'h60
`define INS_BOX_209_H 8'h51
`define INS_BOX_210_H 8'h7f
`define INS_BOX_211_H 8'ha9
`define INS_BOX_212_H 8'h19
`define INS_BOX_213_H 8'hb5
`define INS_BOX_214_H 8'h4a
`define INS_BOX_215_H 8'h0d
`define INS_BOX_216_H 8'h2d
`define INS_BOX_217_H 8'he5
`define INS_BOX_218_H 8'h7a
`define INS_BOX_219_H 8'h9f
`define INS_BOX_220_H 8'h93
`define INS_BOX_221_H 8'hc9
`define INS_BOX_222_H 8'h9c
`define INS_BOX_223_H 8'hef
`define INS_BOX_224_H 8'ha0
`define INS_BOX_225_H 8'he0
`define INS_BOX_226_H 8'h3b
`define INS_BOX_227_H 8'h4d
`define INS_BOX_228_H 8'hae
`define INS_BOX_229_H 8'h2a
`define INS_BOX_230_H 8'hf5
`define INS_BOX_231_H 8'hb0
`define INS_BOX_232_H 8'hc8
`define INS_BOX_233_H 8'heb
`define INS_BOX_234_H 8'hbb
`define INS_BOX_235_H 8'h3c
`define INS_BOX_236_H 8'h83
`define INS_BOX_237_H 8'h53
`define INS_BOX_238_H 8'h99
`define INS_BOX_239_H 8'h61
`define INS_BOX_240_H 8'h17
`define INS_BOX_241_H 8'h2b
`define INS_BOX_242_H 8'h4
`define INS_BOX_243_H 8'h7e
`define INS_BOX_244_H 8'hba
`define INS_BOX_245_H 8'h77
`define INS_BOX_246_H 8'hd6
`define INS_BOX_247_H 8'h26
`define INS_BOX_248_H 8'he1
`define INS_BOX_249_H 8'h69
`define INS_BOX_250_H 8'h14
`define INS_BOX_251_H 8'h63
`define INS_BOX_252_H 8'h55
`define INS_BOX_253_H 8'h21
`define INS_BOX_254_H 8'h0c
`define INS_BOX_255_H 8'h7d

`define AES_BASE_ADDR     12'h000
`define AES_CTL          `AES_BASE_ADDR + 10'h000
`define AES_KEY_START    `AES_BASE_ADDR + 10'h004
`define AES_XTS_START    `AES_BASE_ADDR + 10'h008
`define AES_INTR_STATUS  `AES_BASE_ADDR + 10'h00C
`define AES_INTR_EN      `AES_BASE_ADDR + 10'h010
`define AES_CNT_INCR     `AES_BASE_ADDR + 10'h014
`define AES_KEY_SEL      `AES_BASE_ADDR + 10'h018
`define AES_KEY_VLD      `AES_BASE_ADDR + 10'h01C


`define AES_INIT_KEY_0   `AES_BASE_ADDR + 10'h020
`define AES_INIT_KEY_1   `AES_BASE_ADDR + 10'h024
`define AES_INIT_KEY_2   `AES_BASE_ADDR + 10'h028
`define AES_INIT_KEY_3   `AES_BASE_ADDR + 10'h02C
`define AES_INIT_KEY_4   `AES_BASE_ADDR + 10'h030
`define AES_INIT_KEY_5   `AES_BASE_ADDR + 10'h034
`define AES_INIT_KEY_6   `AES_BASE_ADDR + 10'h038
`define AES_INIT_KEY_7   `AES_BASE_ADDR + 10'h03C
`define AES_INIT_KEY_8   `AES_BASE_ADDR + 10'h040
`define AES_INIT_KEY_9   `AES_BASE_ADDR + 10'h044
`define AES_INIT_KEY_10  `AES_BASE_ADDR + 10'h048
`define AES_INIT_KEY_11  `AES_BASE_ADDR + 10'h04C
`define AES_INIT_KEY_12  `AES_BASE_ADDR + 10'h050
`define AES_INIT_KEY_13  `AES_BASE_ADDR + 10'h054
`define AES_INIT_KEY_14  `AES_BASE_ADDR + 10'h058
`define AES_INIT_KEY_15  `AES_BASE_ADDR + 10'h05C
`define AES_INIT_KEY_16  `AES_BASE_ADDR + 10'h060
`define AES_INIT_KEY_17  `AES_BASE_ADDR + 10'h064
`define AES_INIT_KEY_18  `AES_BASE_ADDR + 10'h068
`define AES_INIT_KEY_19  `AES_BASE_ADDR + 10'h06C
`define AES_INIT_KEY_20  `AES_BASE_ADDR + 10'h070
`define AES_INIT_KEY_21  `AES_BASE_ADDR + 10'h074
`define AES_INIT_KEY_22  `AES_BASE_ADDR + 10'h078
`define AES_INIT_KEY_23  `AES_BASE_ADDR + 10'h07C
`define AES_INIT_KEY_24  `AES_BASE_ADDR + 10'h080
`define AES_INIT_KEY_25  `AES_BASE_ADDR + 10'h084
`define AES_INIT_KEY_26  `AES_BASE_ADDR + 10'h088
`define AES_INIT_KEY_27  `AES_BASE_ADDR + 10'h08C
`define AES_INIT_KEY_28  `AES_BASE_ADDR + 10'h090
`define AES_INIT_KEY_29  `AES_BASE_ADDR + 10'h094
`define AES_INIT_KEY_30  `AES_BASE_ADDR + 10'h098
`define AES_INIT_KEY_31  `AES_BASE_ADDR + 10'h09C
`define AES_INIT_KEY_32  `AES_BASE_ADDR + 10'h0a0
`define AES_INIT_KEY_33  `AES_BASE_ADDR + 10'h0a4
`define AES_INIT_KEY_34  `AES_BASE_ADDR + 10'h0a8
`define AES_INIT_KEY_35  `AES_BASE_ADDR + 10'h0aC
`define AES_INIT_KEY_36  `AES_BASE_ADDR + 10'h0b0
`define AES_INIT_KEY_37  `AES_BASE_ADDR + 10'h0b4
`define AES_INIT_KEY_38  `AES_BASE_ADDR + 10'h0b8
`define AES_INIT_KEY_39  `AES_BASE_ADDR + 10'h0bC
`define AES_INIT_KEY_40  `AES_BASE_ADDR + 10'h0c0
`define AES_INIT_KEY_41  `AES_BASE_ADDR + 10'h0c4
`define AES_INIT_KEY_42  `AES_BASE_ADDR + 10'h0c8
`define AES_INIT_KEY_43  `AES_BASE_ADDR + 10'h0cC
`define AES_INIT_KEY_44  `AES_BASE_ADDR + 10'h0d0
`define AES_INIT_KEY_45  `AES_BASE_ADDR + 10'h0d4
`define AES_INIT_KEY_46  `AES_BASE_ADDR + 10'h0d8
`define AES_INIT_KEY_47  `AES_BASE_ADDR + 10'h0dC
`define AES_INIT_KEY_48  `AES_BASE_ADDR + 10'h0e0
`define AES_INIT_KEY_49  `AES_BASE_ADDR + 10'h0e4
`define AES_INIT_KEY_50  `AES_BASE_ADDR + 10'h0e8
`define AES_INIT_KEY_51  `AES_BASE_ADDR + 10'h0eC
`define AES_INIT_KEY_52  `AES_BASE_ADDR + 10'h0f0
`define AES_INIT_KEY_53  `AES_BASE_ADDR + 10'h0f4
`define AES_INIT_KEY_54  `AES_BASE_ADDR + 10'h0f8
`define AES_INIT_KEY_55  `AES_BASE_ADDR + 10'h0fC
`define AES_INIT_KEY_56  `AES_BASE_ADDR + 10'h100
`define AES_INIT_KEY_57  `AES_BASE_ADDR + 10'h104
`define AES_INIT_KEY_58  `AES_BASE_ADDR + 10'h108
`define AES_INIT_KEY_59  `AES_BASE_ADDR + 10'h10C
`define AES_INIT_KEY_60  `AES_BASE_ADDR + 10'h110
`define AES_INIT_KEY_61  `AES_BASE_ADDR + 10'h114
`define AES_INIT_KEY_62  `AES_BASE_ADDR + 10'h118
`define AES_INIT_KEY_63  `AES_BASE_ADDR + 10'h11C
`define AES_INIT_KEY_64  `AES_BASE_ADDR + 10'h120
`define AES_INIT_KEY_65  `AES_BASE_ADDR + 10'h124
`define AES_INIT_KEY_66  `AES_BASE_ADDR + 10'h128
`define AES_INIT_KEY_67  `AES_BASE_ADDR + 10'h12C
`define AES_INIT_KEY_68  `AES_BASE_ADDR + 10'h130
`define AES_INIT_KEY_69  `AES_BASE_ADDR + 10'h134
`define AES_INIT_KEY_70  `AES_BASE_ADDR + 10'h138
`define AES_INIT_KEY_71  `AES_BASE_ADDR + 10'h13C
`define AES_INIT_KEY_72  `AES_BASE_ADDR + 10'h140
`define AES_INIT_KEY_73  `AES_BASE_ADDR + 10'h144
`define AES_INIT_KEY_74  `AES_BASE_ADDR + 10'h148
`define AES_INIT_KEY_75  `AES_BASE_ADDR + 10'h14C
`define AES_INIT_KEY_76  `AES_BASE_ADDR + 10'h150
`define AES_INIT_KEY_77  `AES_BASE_ADDR + 10'h154
`define AES_INIT_KEY_78  `AES_BASE_ADDR + 10'h158
`define AES_INIT_KEY_79  `AES_BASE_ADDR + 10'h15C
`define AES_INIT_KEY_80  `AES_BASE_ADDR + 10'h160
`define AES_INIT_KEY_81  `AES_BASE_ADDR + 10'h164
`define AES_INIT_KEY_82  `AES_BASE_ADDR + 10'h168
`define AES_INIT_KEY_83  `AES_BASE_ADDR + 10'h16C
`define AES_INIT_KEY_84  `AES_BASE_ADDR + 10'h170
`define AES_INIT_KEY_85  `AES_BASE_ADDR + 10'h174
`define AES_INIT_KEY_86  `AES_BASE_ADDR + 10'h178
`define AES_INIT_KEY_87  `AES_BASE_ADDR + 10'h17C
`define AES_INIT_KEY_88  `AES_BASE_ADDR + 10'h180
`define AES_INIT_KEY_89  `AES_BASE_ADDR + 10'h184
`define AES_INIT_KEY_90  `AES_BASE_ADDR + 10'h188
`define AES_INIT_KEY_91  `AES_BASE_ADDR + 10'h18C
`define AES_INIT_KEY_92  `AES_BASE_ADDR + 10'h190
`define AES_INIT_KEY_93  `AES_BASE_ADDR + 10'h194
`define AES_INIT_KEY_94  `AES_BASE_ADDR + 10'h198
`define AES_INIT_KEY_95  `AES_BASE_ADDR + 10'h19C
`define AES_INIT_KEY_96  `AES_BASE_ADDR + 10'h1a0
`define AES_INIT_KEY_97  `AES_BASE_ADDR + 10'h1a4
`define AES_INIT_KEY_98  `AES_BASE_ADDR + 10'h1a8
`define AES_INIT_KEY_99  `AES_BASE_ADDR + 10'h1aC
`define AES_INIT_KEY_100 `AES_BASE_ADDR +  10'h1b0
`define AES_INIT_KEY_101 `AES_BASE_ADDR +  10'h1b4
`define AES_INIT_KEY_102 `AES_BASE_ADDR +  10'h1b8
`define AES_INIT_KEY_103 `AES_BASE_ADDR +  10'h1bC
`define AES_INIT_KEY_104 `AES_BASE_ADDR +  10'h1c0
`define AES_INIT_KEY_105 `AES_BASE_ADDR +  10'h1c4
`define AES_INIT_KEY_106 `AES_BASE_ADDR +  10'h1c8
`define AES_INIT_KEY_107 `AES_BASE_ADDR +  10'h1cC
`define AES_INIT_KEY_108 `AES_BASE_ADDR +  10'h1d0
`define AES_INIT_KEY_109 `AES_BASE_ADDR +  10'h1d4
`define AES_INIT_KEY_110 `AES_BASE_ADDR +  10'h1d8
`define AES_INIT_KEY_111 `AES_BASE_ADDR +  10'h1dC
`define AES_INIT_KEY_112 `AES_BASE_ADDR +  10'h1e0
`define AES_INIT_KEY_113 `AES_BASE_ADDR +  10'h1e4
`define AES_INIT_KEY_114 `AES_BASE_ADDR +  10'h1e8
`define AES_INIT_KEY_115 `AES_BASE_ADDR +  10'h1eC
`define AES_INIT_KEY_116 `AES_BASE_ADDR +  10'h1f0
`define AES_INIT_KEY_117 `AES_BASE_ADDR +  10'h1f4
`define AES_INIT_KEY_118 `AES_BASE_ADDR +  10'h1f8
`define AES_INIT_KEY_119 `AES_BASE_ADDR +  10'h1fC
`define AES_INIT_KEY_120 `AES_BASE_ADDR +  10'h200
`define AES_INIT_KEY_121 `AES_BASE_ADDR +  10'h204
`define AES_INIT_KEY_122 `AES_BASE_ADDR +  10'h208
`define AES_INIT_KEY_123 `AES_BASE_ADDR +  10'h20C
`define AES_INIT_KEY_124 `AES_BASE_ADDR +  10'h210
`define AES_INIT_KEY_125 `AES_BASE_ADDR +  10'h214
`define AES_INIT_KEY_126 `AES_BASE_ADDR +  10'h218
`define AES_INIT_KEY_127 `AES_BASE_ADDR +  10'h21C


`define AES_CNT_0         `AES_BASE_ADDR + 10'h220
`define AES_CNT_1         `AES_BASE_ADDR + 10'h224
`define AES_CNT_2         `AES_BASE_ADDR + 10'h228
`define AES_CNT_3         `AES_BASE_ADDR + 10'h22c
`define AES_CNT_4         `AES_BASE_ADDR + 10'h230
`define AES_CNT_5         `AES_BASE_ADDR + 10'h234
`define AES_CNT_6         `AES_BASE_ADDR + 10'h238
`define AES_CNT_7         `AES_BASE_ADDR + 10'h23c
`define AES_CNT_8         `AES_BASE_ADDR + 10'h240
`define AES_CNT_9         `AES_BASE_ADDR + 10'h244
`define AES_CNT_10        `AES_BASE_ADDR + 10'h248
`define AES_CNT_11        `AES_BASE_ADDR + 10'h24c
`define AES_CNT_12        `AES_BASE_ADDR + 10'h250
`define AES_CNT_13        `AES_BASE_ADDR + 10'h254
`define AES_CNT_14        `AES_BASE_ADDR + 10'h258
`define AES_CNT_15        `AES_BASE_ADDR + 10'h25c
`define AES_CNT_16        `AES_BASE_ADDR + 10'h260
`define AES_CNT_17        `AES_BASE_ADDR + 10'h264
`define AES_CNT_18        `AES_BASE_ADDR + 10'h268
`define AES_CNT_19        `AES_BASE_ADDR + 10'h26c
`define AES_CNT_20        `AES_BASE_ADDR + 10'h270
`define AES_CNT_21        `AES_BASE_ADDR + 10'h274
`define AES_CNT_22        `AES_BASE_ADDR + 10'h278
`define AES_CNT_23        `AES_BASE_ADDR + 10'h27c
`define AES_CNT_24        `AES_BASE_ADDR + 10'h280
`define AES_CNT_25        `AES_BASE_ADDR + 10'h284
`define AES_CNT_26        `AES_BASE_ADDR + 10'h288
`define AES_CNT_27        `AES_BASE_ADDR + 10'h28c
`define AES_CNT_28        `AES_BASE_ADDR + 10'h290
`define AES_CNT_29        `AES_BASE_ADDR + 10'h294
`define AES_CNT_30        `AES_BASE_ADDR + 10'h298
`define AES_CNT_31        `AES_BASE_ADDR + 10'h29c
`define AES_CNT_32        `AES_BASE_ADDR + 10'h2a0
`define AES_CNT_33        `AES_BASE_ADDR + 10'h2a4
`define AES_CNT_34        `AES_BASE_ADDR + 10'h2a8
`define AES_CNT_35        `AES_BASE_ADDR + 10'h2ac
`define AES_CNT_36        `AES_BASE_ADDR + 10'h2b0
`define AES_CNT_37        `AES_BASE_ADDR + 10'h2b4
`define AES_CNT_38        `AES_BASE_ADDR + 10'h2b8
`define AES_CNT_39        `AES_BASE_ADDR + 10'h2bc
`define AES_CNT_40        `AES_BASE_ADDR + 10'h2c0
`define AES_CNT_41        `AES_BASE_ADDR + 10'h2c4
`define AES_CNT_42        `AES_BASE_ADDR + 10'h2c8
`define AES_CNT_43        `AES_BASE_ADDR + 10'h2cc
`define AES_CNT_44        `AES_BASE_ADDR + 10'h2d0
`define AES_CNT_45        `AES_BASE_ADDR + 10'h2d4
`define AES_CNT_46        `AES_BASE_ADDR + 10'h2d8
`define AES_CNT_47        `AES_BASE_ADDR + 10'h2dc
`define AES_CNT_48        `AES_BASE_ADDR + 10'h2e0
`define AES_CNT_49        `AES_BASE_ADDR + 10'h2e4
`define AES_CNT_50        `AES_BASE_ADDR + 10'h2e8
`define AES_CNT_51        `AES_BASE_ADDR + 10'h2ec
`define AES_CNT_52        `AES_BASE_ADDR + 10'h2f0
`define AES_CNT_53        `AES_BASE_ADDR + 10'h2f4
`define AES_CNT_54        `AES_BASE_ADDR + 10'h2f8
`define AES_CNT_55        `AES_BASE_ADDR + 10'h2fc
`define AES_CNT_56        `AES_BASE_ADDR + 10'h300
`define AES_CNT_57        `AES_BASE_ADDR + 10'h304
`define AES_CNT_58        `AES_BASE_ADDR + 10'h308
`define AES_CNT_59        `AES_BASE_ADDR + 10'h30c
`define AES_CNT_60        `AES_BASE_ADDR + 10'h310
`define AES_CNT_61        `AES_BASE_ADDR + 10'h314
`define AES_CNT_62        `AES_BASE_ADDR + 10'h318
`define AES_CNT_63        `AES_BASE_ADDR + 10'h31c

`ifndef CRYPTO_STREAM_CHIHER
`define CRYPTO_STREAM_CHIHER
`endif
`ifndef CRYPTO_APB_CFG
`define CRYPTO_APB_CFG
`endif



`define CRYPTO_CTL             12'h800
`define AAD_BYTE               12'h804
`define MSG_BYTE               12'h808
`define GCM_TAG_0              12'h80C
`define GCM_TAG_1              12'h810
`define GCM_TAG_2              12'h814
`define GCM_TAG_3              12'h818
`define GCM_INTR_STATUS        12'h81C
`define CRYPTO_PENDING         12'h820

`define SM4_SBOX_0_H   8'hd6
`define SM4_SBOX_1_H   8'h90
`define SM4_SBOX_2_H   8'he9
`define SM4_SBOX_3_H   8'hfe
`define SM4_SBOX_4_H   8'hcc
`define SM4_SBOX_5_H   8'he1
`define SM4_SBOX_6_H   8'h3d
`define SM4_SBOX_7_H   8'hb7
`define SM4_SBOX_8_H   8'h16
`define SM4_SBOX_9_H   8'hb6
`define SM4_SBOX_10_H  8'h14
`define SM4_SBOX_11_H  8'hc2
`define SM4_SBOX_12_H  8'h28
`define SM4_SBOX_13_H  8'hfb
`define SM4_SBOX_14_H  8'h2c
`define SM4_SBOX_15_H  8'h5
`define SM4_SBOX_16_H  8'h2b
`define SM4_SBOX_17_H  8'h67
`define SM4_SBOX_18_H  8'h9a
`define SM4_SBOX_19_H  8'h76
`define SM4_SBOX_20_H  8'h2a
`define SM4_SBOX_21_H  8'hbe
`define SM4_SBOX_22_H  8'h4
`define SM4_SBOX_23_H  8'hc3
`define SM4_SBOX_24_H  8'haa
`define SM4_SBOX_25_H  8'h44
`define SM4_SBOX_26_H  8'h13
`define SM4_SBOX_27_H  8'h26
`define SM4_SBOX_28_H  8'h49
`define SM4_SBOX_29_H  8'h86
`define SM4_SBOX_30_H  8'h6
`define SM4_SBOX_31_H  8'h99
`define SM4_SBOX_32_H  8'h9c
`define SM4_SBOX_33_H  8'h42
`define SM4_SBOX_34_H  8'h50
`define SM4_SBOX_35_H  8'hf4
`define SM4_SBOX_36_H  8'h91
`define SM4_SBOX_37_H  8'hef
`define SM4_SBOX_38_H  8'h98
`define SM4_SBOX_39_H  8'h7a
`define SM4_SBOX_40_H  8'h33
`define SM4_SBOX_41_H  8'h54
`define SM4_SBOX_42_H  8'h0b
`define SM4_SBOX_43_H  8'h43
`define SM4_SBOX_44_H  8'hed
`define SM4_SBOX_45_H  8'hcf
`define SM4_SBOX_46_H  8'hac
`define SM4_SBOX_47_H  8'h62
`define SM4_SBOX_48_H  8'he4
`define SM4_SBOX_49_H  8'hb3
`define SM4_SBOX_50_H  8'h1c
`define SM4_SBOX_51_H  8'ha9
`define SM4_SBOX_52_H  8'hc9
`define SM4_SBOX_53_H  8'h8
`define SM4_SBOX_54_H  8'he8
`define SM4_SBOX_55_H  8'h95
`define SM4_SBOX_56_H  8'h80
`define SM4_SBOX_57_H  8'hdf
`define SM4_SBOX_58_H  8'h94
`define SM4_SBOX_59_H  8'hfa
`define SM4_SBOX_60_H  8'h75
`define SM4_SBOX_61_H  8'h8f
`define SM4_SBOX_62_H  8'h3f
`define SM4_SBOX_63_H  8'ha6
`define SM4_SBOX_64_H  8'h47
`define SM4_SBOX_65_H  8'h7
`define SM4_SBOX_66_H  8'ha7
`define SM4_SBOX_67_H  8'hfc
`define SM4_SBOX_68_H  8'hf3
`define SM4_SBOX_69_H  8'h73
`define SM4_SBOX_70_H  8'h17
`define SM4_SBOX_71_H  8'hba
`define SM4_SBOX_72_H  8'h83
`define SM4_SBOX_73_H  8'h59
`define SM4_SBOX_74_H  8'h3c
`define SM4_SBOX_75_H  8'h19
`define SM4_SBOX_76_H  8'he6
`define SM4_SBOX_77_H  8'h85
`define SM4_SBOX_78_H  8'h4f
`define SM4_SBOX_79_H  8'ha8
`define SM4_SBOX_80_H  8'h68
`define SM4_SBOX_81_H  8'h6b
`define SM4_SBOX_82_H  8'h81
`define SM4_SBOX_83_H  8'hb2
`define SM4_SBOX_84_H  8'h71
`define SM4_SBOX_85_H  8'h64
`define SM4_SBOX_86_H  8'hda
`define SM4_SBOX_87_H  8'h8b
`define SM4_SBOX_88_H  8'hf8
`define SM4_SBOX_89_H  8'heb
`define SM4_SBOX_90_H  8'h0f
`define SM4_SBOX_91_H  8'h4b
`define SM4_SBOX_92_H  8'h70
`define SM4_SBOX_93_H  8'h56
`define SM4_SBOX_94_H  8'h9d
`define SM4_SBOX_95_H  8'h35
`define SM4_SBOX_96_H  8'h1e
`define SM4_SBOX_97_H  8'h24
`define SM4_SBOX_98_H  8'h0e
`define SM4_SBOX_99_H  8'h5e
`define SM4_SBOX_100_H 8'h63
`define SM4_SBOX_101_H 8'h58
`define SM4_SBOX_102_H 8'hd1
`define SM4_SBOX_103_H 8'ha2
`define SM4_SBOX_104_H 8'h25
`define SM4_SBOX_105_H 8'h22
`define SM4_SBOX_106_H 8'h7c
`define SM4_SBOX_107_H 8'h3b
`define SM4_SBOX_108_H 8'h1
`define SM4_SBOX_109_H 8'h21
`define SM4_SBOX_110_H 8'h78
`define SM4_SBOX_111_H 8'h87
`define SM4_SBOX_112_H 8'hd4
`define SM4_SBOX_113_H 8'h0
`define SM4_SBOX_114_H 8'h46
`define SM4_SBOX_115_H 8'h57
`define SM4_SBOX_116_H 8'h9f
`define SM4_SBOX_117_H 8'hd3
`define SM4_SBOX_118_H 8'h27
`define SM4_SBOX_119_H 8'h52
`define SM4_SBOX_120_H 8'h4c
`define SM4_SBOX_121_H 8'h36
`define SM4_SBOX_122_H 8'h2
`define SM4_SBOX_123_H 8'he7
`define SM4_SBOX_124_H 8'ha0
`define SM4_SBOX_125_H 8'hc4
`define SM4_SBOX_126_H 8'hc8
`define SM4_SBOX_127_H 8'h9e
`define SM4_SBOX_128_H 8'hea
`define SM4_SBOX_129_H 8'hbf
`define SM4_SBOX_130_H 8'h8a
`define SM4_SBOX_131_H 8'hd2
`define SM4_SBOX_132_H 8'h40
`define SM4_SBOX_133_H 8'hc7
`define SM4_SBOX_134_H 8'h38
`define SM4_SBOX_135_H 8'hb5
`define SM4_SBOX_136_H 8'ha3
`define SM4_SBOX_137_H 8'hf7
`define SM4_SBOX_138_H 8'hf2
`define SM4_SBOX_139_H 8'hce
`define SM4_SBOX_140_H 8'hf9
`define SM4_SBOX_141_H 8'h61
`define SM4_SBOX_142_H 8'h15
`define SM4_SBOX_143_H 8'ha1
`define SM4_SBOX_144_H 8'he0
`define SM4_SBOX_145_H 8'hae
`define SM4_SBOX_146_H 8'h5d
`define SM4_SBOX_147_H 8'ha4
`define SM4_SBOX_148_H 8'h9b
`define SM4_SBOX_149_H 8'h34
`define SM4_SBOX_150_H 8'h1a
`define SM4_SBOX_151_H 8'h55
`define SM4_SBOX_152_H 8'had
`define SM4_SBOX_153_H 8'h93
`define SM4_SBOX_154_H 8'h32
`define SM4_SBOX_155_H 8'h30
`define SM4_SBOX_156_H 8'hf5
`define SM4_SBOX_157_H 8'h8c
`define SM4_SBOX_158_H 8'hb1
`define SM4_SBOX_159_H 8'he3
`define SM4_SBOX_160_H 8'h1d
`define SM4_SBOX_161_H 8'hf6
`define SM4_SBOX_162_H 8'he2
`define SM4_SBOX_163_H 8'h2e
`define SM4_SBOX_164_H 8'h82
`define SM4_SBOX_165_H 8'h66
`define SM4_SBOX_166_H 8'hca
`define SM4_SBOX_167_H 8'h60
`define SM4_SBOX_168_H 8'hc0
`define SM4_SBOX_169_H 8'h29
`define SM4_SBOX_170_H 8'h23
`define SM4_SBOX_171_H 8'hab
`define SM4_SBOX_172_H 8'h0d
`define SM4_SBOX_173_H 8'h53
`define SM4_SBOX_174_H 8'h4e
`define SM4_SBOX_175_H 8'h6f
`define SM4_SBOX_176_H 8'hd5
`define SM4_SBOX_177_H 8'hdb
`define SM4_SBOX_178_H 8'h37
`define SM4_SBOX_179_H 8'h45
`define SM4_SBOX_180_H 8'hde
`define SM4_SBOX_181_H 8'hfd
`define SM4_SBOX_182_H 8'h8e
`define SM4_SBOX_183_H 8'h2f
`define SM4_SBOX_184_H 8'h3
`define SM4_SBOX_185_H 8'hff
`define SM4_SBOX_186_H 8'h6a
`define SM4_SBOX_187_H 8'h72
`define SM4_SBOX_188_H 8'h6d
`define SM4_SBOX_189_H 8'h6c
`define SM4_SBOX_190_H 8'h5b
`define SM4_SBOX_191_H 8'h51
`define SM4_SBOX_192_H 8'h8d
`define SM4_SBOX_193_H 8'h1b
`define SM4_SBOX_194_H 8'haf
`define SM4_SBOX_195_H 8'h92
`define SM4_SBOX_196_H 8'hbb
`define SM4_SBOX_197_H 8'hdd
`define SM4_SBOX_198_H 8'hbc
`define SM4_SBOX_199_H 8'h7f
`define SM4_SBOX_200_H 8'h11
`define SM4_SBOX_201_H 8'hd9
`define SM4_SBOX_202_H 8'h5c
`define SM4_SBOX_203_H 8'h41
`define SM4_SBOX_204_H 8'h1f
`define SM4_SBOX_205_H 8'h10
`define SM4_SBOX_206_H 8'h5a
`define SM4_SBOX_207_H 8'hd8
`define SM4_SBOX_208_H 8'h0a
`define SM4_SBOX_209_H 8'hc1
`define SM4_SBOX_210_H 8'h31
`define SM4_SBOX_211_H 8'h88
`define SM4_SBOX_212_H 8'ha5
`define SM4_SBOX_213_H 8'hcd
`define SM4_SBOX_214_H 8'h7b
`define SM4_SBOX_215_H 8'hbd
`define SM4_SBOX_216_H 8'h2d
`define SM4_SBOX_217_H 8'h74
`define SM4_SBOX_218_H 8'hd0
`define SM4_SBOX_219_H 8'h12
`define SM4_SBOX_220_H 8'hb8
`define SM4_SBOX_221_H 8'he5
`define SM4_SBOX_222_H 8'hb4
`define SM4_SBOX_223_H 8'hb0
`define SM4_SBOX_224_H 8'h89
`define SM4_SBOX_225_H 8'h69
`define SM4_SBOX_226_H 8'h97
`define SM4_SBOX_227_H 8'h4a
`define SM4_SBOX_228_H 8'h0c
`define SM4_SBOX_229_H 8'h96
`define SM4_SBOX_230_H 8'h77
`define SM4_SBOX_231_H 8'h7e
`define SM4_SBOX_232_H 8'h65
`define SM4_SBOX_233_H 8'hb9
`define SM4_SBOX_234_H 8'hf1
`define SM4_SBOX_235_H 8'h9
`define SM4_SBOX_236_H 8'hc5
`define SM4_SBOX_237_H 8'h6e
`define SM4_SBOX_238_H 8'hc6
`define SM4_SBOX_239_H 8'h84
`define SM4_SBOX_240_H 8'h18
`define SM4_SBOX_241_H 8'hf0
`define SM4_SBOX_242_H 8'h7d
`define SM4_SBOX_243_H 8'hec
`define SM4_SBOX_244_H 8'h3a
`define SM4_SBOX_245_H 8'hdc
`define SM4_SBOX_246_H 8'h4d
`define SM4_SBOX_247_H 8'h20
`define SM4_SBOX_248_H 8'h79
`define SM4_SBOX_249_H 8'hee
`define SM4_SBOX_250_H 8'h5f
`define SM4_SBOX_251_H 8'h3e
`define SM4_SBOX_252_H 8'hd7
`define SM4_SBOX_253_H 8'hcb
`define SM4_SBOX_254_H 8'h39
`define SM4_SBOX_255_H 8'h48


`define SM4_BASE_ADDR       12'h400
`define LB_SM4_CTL          `SM4_BASE_ADDR + 12'h000
`define LB_SM4_KEY_START    `SM4_BASE_ADDR + 12'h004
`define LB_SM4_INTR_STAT    `SM4_BASE_ADDR + 12'h008
`define LB_SM4_INTR_MASK    `SM4_BASE_ADDR + 12'h00c
`define LB_SM4_KEY_SEL      `SM4_BASE_ADDR + 12'h010
`define LB_SM4_XTS_TW_START `SM4_BASE_ADDR + 12'h014
`define LB_SM4_IV_RELOAD    `SM4_BASE_ADDR + 12'h018
`define LB_SM4_CNT_STEP     `SM4_BASE_ADDR + 12'h01c

`define LB_SM4_KEY0_MK0      `SM4_BASE_ADDR + 12'h100
`define LB_SM4_KEY0_MK1      `SM4_BASE_ADDR + 12'h104
`define LB_SM4_KEY0_MK2      `SM4_BASE_ADDR + 12'h108
`define LB_SM4_KEY0_MK3      `SM4_BASE_ADDR + 12'h10c
`define LB_SM4_KEY0_MK4      `SM4_BASE_ADDR + 12'h110
`define LB_SM4_KEY0_MK5      `SM4_BASE_ADDR + 12'h114
`define LB_SM4_KEY0_MK6      `SM4_BASE_ADDR + 12'h118
`define LB_SM4_KEY0_MK7      `SM4_BASE_ADDR + 12'h11c
`define LB_SM4_KEY0_MK8      `SM4_BASE_ADDR + 12'h120
`define LB_SM4_KEY0_MK9      `SM4_BASE_ADDR + 12'h124
`define LB_SM4_KEY0_MK10     `SM4_BASE_ADDR + 12'h128
`define LB_SM4_KEY0_MK11     `SM4_BASE_ADDR + 12'h12c
`define LB_SM4_KEY0_MK12     `SM4_BASE_ADDR + 12'h130
`define LB_SM4_KEY0_MK13     `SM4_BASE_ADDR + 12'h134
`define LB_SM4_KEY0_MK14     `SM4_BASE_ADDR + 12'h138
`define LB_SM4_KEY0_MK15     `SM4_BASE_ADDR + 12'h13c
`define LB_SM4_KEY0_MK16     `SM4_BASE_ADDR + 12'h140
`define LB_SM4_KEY0_MK17     `SM4_BASE_ADDR + 12'h144
`define LB_SM4_KEY0_MK18     `SM4_BASE_ADDR + 12'h148
`define LB_SM4_KEY0_MK19     `SM4_BASE_ADDR + 12'h14c
`define LB_SM4_KEY0_MK20     `SM4_BASE_ADDR + 12'h150
`define LB_SM4_KEY0_MK21     `SM4_BASE_ADDR + 12'h154
`define LB_SM4_KEY0_MK22     `SM4_BASE_ADDR + 12'h158
`define LB_SM4_KEY0_MK23     `SM4_BASE_ADDR + 12'h15c
`define LB_SM4_KEY0_MK24     `SM4_BASE_ADDR + 12'h160
`define LB_SM4_KEY0_MK25     `SM4_BASE_ADDR + 12'h164
`define LB_SM4_KEY0_MK26     `SM4_BASE_ADDR + 12'h168
`define LB_SM4_KEY0_MK27     `SM4_BASE_ADDR + 12'h16c
`define LB_SM4_KEY0_MK28     `SM4_BASE_ADDR + 12'h170
`define LB_SM4_KEY0_MK29     `SM4_BASE_ADDR + 12'h174
`define LB_SM4_KEY0_MK30     `SM4_BASE_ADDR + 12'h178
`define LB_SM4_KEY0_MK31     `SM4_BASE_ADDR + 12'h17c
`define LB_SM4_KEY0_MK32     `SM4_BASE_ADDR + 12'h180
`define LB_SM4_KEY0_MK33     `SM4_BASE_ADDR + 12'h184
`define LB_SM4_KEY0_MK34     `SM4_BASE_ADDR + 12'h188
`define LB_SM4_KEY0_MK35     `SM4_BASE_ADDR + 12'h18c
`define LB_SM4_KEY0_MK36     `SM4_BASE_ADDR + 12'h190
`define LB_SM4_KEY0_MK37     `SM4_BASE_ADDR + 12'h194
`define LB_SM4_KEY0_MK38     `SM4_BASE_ADDR + 12'h198
`define LB_SM4_KEY0_MK39     `SM4_BASE_ADDR + 12'h19c
`define LB_SM4_KEY0_MK40     `SM4_BASE_ADDR + 12'h1a0
`define LB_SM4_KEY0_MK41     `SM4_BASE_ADDR + 12'h1a4
`define LB_SM4_KEY0_MK42     `SM4_BASE_ADDR + 12'h1a8
`define LB_SM4_KEY0_MK43     `SM4_BASE_ADDR + 12'h1ac
`define LB_SM4_KEY0_MK44     `SM4_BASE_ADDR + 12'h1b0
`define LB_SM4_KEY0_MK45     `SM4_BASE_ADDR + 12'h1b4
`define LB_SM4_KEY0_MK46     `SM4_BASE_ADDR + 12'h1b8
`define LB_SM4_KEY0_MK47     `SM4_BASE_ADDR + 12'h1bc
`define LB_SM4_KEY0_MK48     `SM4_BASE_ADDR + 12'h1c0
`define LB_SM4_KEY0_MK49     `SM4_BASE_ADDR + 12'h1c4
`define LB_SM4_KEY0_MK50     `SM4_BASE_ADDR + 12'h1c8
`define LB_SM4_KEY0_MK51     `SM4_BASE_ADDR + 12'h1cc
`define LB_SM4_KEY0_MK52     `SM4_BASE_ADDR + 12'h1d0
`define LB_SM4_KEY0_MK53     `SM4_BASE_ADDR + 12'h1d4
`define LB_SM4_KEY0_MK54     `SM4_BASE_ADDR + 12'h1d8
`define LB_SM4_KEY0_MK55     `SM4_BASE_ADDR + 12'h1dc
`define LB_SM4_KEY0_MK56     `SM4_BASE_ADDR + 12'h1e0
`define LB_SM4_KEY0_MK57     `SM4_BASE_ADDR + 12'h1e4
`define LB_SM4_KEY0_MK58     `SM4_BASE_ADDR + 12'h1e8
`define LB_SM4_KEY0_MK59     `SM4_BASE_ADDR + 12'h1ec
`define LB_SM4_KEY0_MK60     `SM4_BASE_ADDR + 12'h1f0
`define LB_SM4_KEY0_MK61     `SM4_BASE_ADDR + 12'h1f4
`define LB_SM4_KEY0_MK62     `SM4_BASE_ADDR + 12'h1f8
`define LB_SM4_KEY0_MK63     `SM4_BASE_ADDR + 12'h1fc


`define LB_SM4_INIT0_VAL0    `SM4_BASE_ADDR + 12'h200
`define LB_SM4_INIT0_VAL1    `SM4_BASE_ADDR + 12'h204
`define LB_SM4_INIT0_VAL2    `SM4_BASE_ADDR + 12'h208
`define LB_SM4_INIT0_VAL3    `SM4_BASE_ADDR + 12'h20c
`define LB_SM4_INIT0_VAL4    `SM4_BASE_ADDR + 12'h210
`define LB_SM4_INIT0_VAL5    `SM4_BASE_ADDR + 12'h214
`define LB_SM4_INIT0_VAL6    `SM4_BASE_ADDR + 12'h218
`define LB_SM4_INIT0_VAL7    `SM4_BASE_ADDR + 12'h21c
`define LB_SM4_INIT0_VAL8    `SM4_BASE_ADDR + 12'h220
`define LB_SM4_INIT0_VAL9    `SM4_BASE_ADDR + 12'h224
`define LB_SM4_INIT0_VAL10   `SM4_BASE_ADDR + 12'h228
`define LB_SM4_INIT0_VAL11   `SM4_BASE_ADDR + 12'h22c
`define LB_SM4_INIT0_VAL12   `SM4_BASE_ADDR + 12'h230
`define LB_SM4_INIT0_VAL13   `SM4_BASE_ADDR + 12'h234
`define LB_SM4_INIT0_VAL14   `SM4_BASE_ADDR + 12'h238
`define LB_SM4_INIT0_VAL15   `SM4_BASE_ADDR + 12'h23c
`define LB_SM4_INIT0_VAL16   `SM4_BASE_ADDR + 12'h240
`define LB_SM4_INIT0_VAL17   `SM4_BASE_ADDR + 12'h244
`define LB_SM4_INIT0_VAL18   `SM4_BASE_ADDR + 12'h248
`define LB_SM4_INIT0_VAL19   `SM4_BASE_ADDR + 12'h24c
`define LB_SM4_INIT0_VAL20   `SM4_BASE_ADDR + 12'h250
`define LB_SM4_INIT0_VAL21   `SM4_BASE_ADDR + 12'h254
`define LB_SM4_INIT0_VAL22   `SM4_BASE_ADDR + 12'h258
`define LB_SM4_INIT0_VAL23   `SM4_BASE_ADDR + 12'h25c
`define LB_SM4_INIT0_VAL24   `SM4_BASE_ADDR + 12'h260
`define LB_SM4_INIT0_VAL25   `SM4_BASE_ADDR + 12'h264
`define LB_SM4_INIT0_VAL26   `SM4_BASE_ADDR + 12'h268
`define LB_SM4_INIT0_VAL27   `SM4_BASE_ADDR + 12'h26c
`define LB_SM4_INIT0_VAL28   `SM4_BASE_ADDR + 12'h270
`define LB_SM4_INIT0_VAL29   `SM4_BASE_ADDR + 12'h274
`define LB_SM4_INIT0_VAL30   `SM4_BASE_ADDR + 12'h278
`define LB_SM4_INIT0_VAL31   `SM4_BASE_ADDR + 12'h27c
`define LB_SM4_INIT0_VAL32   `SM4_BASE_ADDR + 12'h280
`define LB_SM4_INIT0_VAL33   `SM4_BASE_ADDR + 12'h284
`define LB_SM4_INIT0_VAL34   `SM4_BASE_ADDR + 12'h288
`define LB_SM4_INIT0_VAL35   `SM4_BASE_ADDR + 12'h28c
`define LB_SM4_INIT0_VAL36   `SM4_BASE_ADDR + 12'h290
`define LB_SM4_INIT0_VAL37   `SM4_BASE_ADDR + 12'h294
`define LB_SM4_INIT0_VAL38   `SM4_BASE_ADDR + 12'h298
`define LB_SM4_INIT0_VAL39   `SM4_BASE_ADDR + 12'h29c
`define LB_SM4_INIT0_VAL40   `SM4_BASE_ADDR + 12'h2a0
`define LB_SM4_INIT0_VAL41   `SM4_BASE_ADDR + 12'h2a4
`define LB_SM4_INIT0_VAL42   `SM4_BASE_ADDR + 12'h2a8
`define LB_SM4_INIT0_VAL43   `SM4_BASE_ADDR + 12'h2ac
`define LB_SM4_INIT0_VAL44   `SM4_BASE_ADDR + 12'h2b0
`define LB_SM4_INIT0_VAL45   `SM4_BASE_ADDR + 12'h2b4
`define LB_SM4_INIT0_VAL46   `SM4_BASE_ADDR + 12'h2b8
`define LB_SM4_INIT0_VAL47   `SM4_BASE_ADDR + 12'h2bc
`define LB_SM4_INIT0_VAL48   `SM4_BASE_ADDR + 12'h2c0
`define LB_SM4_INIT0_VAL49   `SM4_BASE_ADDR + 12'h2c4
`define LB_SM4_INIT0_VAL50   `SM4_BASE_ADDR + 12'h2c8
`define LB_SM4_INIT0_VAL51   `SM4_BASE_ADDR + 12'h2cc
`define LB_SM4_INIT0_VAL52   `SM4_BASE_ADDR + 12'h2d0
`define LB_SM4_INIT0_VAL53   `SM4_BASE_ADDR + 12'h2d4
`define LB_SM4_INIT0_VAL54   `SM4_BASE_ADDR + 12'h2d8
`define LB_SM4_INIT0_VAL55   `SM4_BASE_ADDR + 12'h2dc
`define LB_SM4_INIT0_VAL56   `SM4_BASE_ADDR + 12'h2e0
`define LB_SM4_INIT0_VAL57   `SM4_BASE_ADDR + 12'h2e4
`define LB_SM4_INIT0_VAL58   `SM4_BASE_ADDR + 12'h2e8
`define LB_SM4_INIT0_VAL59   `SM4_BASE_ADDR + 12'h2ec
`define LB_SM4_INIT0_VAL60   `SM4_BASE_ADDR + 12'h2f0
`define LB_SM4_INIT0_VAL61   `SM4_BASE_ADDR + 12'h2f4
`define LB_SM4_INIT0_VAL62   `SM4_BASE_ADDR + 12'h2f8
`define LB_SM4_INIT0_VAL63   `SM4_BASE_ADDR + 12'h2fc

`define LB_SM4_IS_KEY_MASK  `SM4_BASE_ADDR + 12'hf00

`endif

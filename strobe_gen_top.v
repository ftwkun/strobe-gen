module strobe_gen_top (
    wdata,
    awaddr,
    araddr,
    rready,
    arvalid,
    bready,
    resetn,
    clock,
    wvalid,
    awvalid,
    awready,
    wready,
    bresp,
    bvalid,
    arready,
    rdata,
    rresp,
    rvalid,
    enable,
    en_s2,
    en_s3,
    period2,
    repeat_n,
    s2_start,
    s2_end,
    s3_start,
    s3_end,
    strobe1,
    strobe2,
    strobe3
);

    input [31:0] wdata;
    input [4:0] awaddr;
    input [4:0] araddr;
    input rready;
    input arvalid;
    input bready;
    input resetn;
    input clock;
    input wvalid;
    input awvalid;
    output awready;
    output wready;
    output [1:0] bresp;
    output bvalid;
    output arready;
    output [31:0] rdata;
    output [1:0] rresp;
    output rvalid;
    output enable;
    output en_s2;
    output en_s3;
    output [31:0] period2;
    output [31:0] repeat_n;
    output [31:0] s2_start;
    output [31:0] s2_end;
    output [31:0] s3_start;
    output [31:0] s3_end;
    output strobe1;
    output strobe2;
    output strobe3;

    wire _128;
    wire [31:0] _98;
    wire [31:0] _104;
    wire [31:0] _1;
    reg [31:0] _99;
    wire _124;
    wire _125;
    wire [31:0] _111;
    wire [31:0] _2;
    reg [31:0] _107;
    wire _121;
    wire _122;
    wire _119;
    wire _3;
    reg _114;
    wire _120;
    wire _123;
    wire _126;
    reg _129;
    wire [31:0] _136;
    wire [31:0] _5;
    reg [31:0] _132;
    wire _153;
    wire _154;
    wire [31:0] _143;
    wire [31:0] _6;
    reg [31:0] _139;
    wire _150;
    wire _151;
    wire _148;
    wire _7;
    reg _146;
    wire _149;
    wire _152;
    wire _155;
    reg _158;
    wire _95;
    wire [31:0] _87;
    wire _163;
    wire [31:0] _165;
    wire [31:0] _166;
    wire [31:0] _9;
    reg [31:0] _86;
    wire [31:0] _88;
    wire [31:0] _169;
    wire [31:0] _171;
    wire [31:0] _172;
    wire [31:0] _174;
    wire [31:0] _10;
    reg [31:0] _83;
    wire _89;
    wire _90;
    wire _179;
    wire [31:0] _181;
    wire [31:0] _182;
    wire [31:0] _11;
    reg [31:0] _76;
    wire [31:0] _78;
    wire _69;
    wire [31:0] _184;
    wire [31:0] _186;
    wire _167;
    wire [31:0] _188;
    wire [31:0] _12;
    reg [31:0] _73;
    wire _79;
    wire _80;
    wire _91;
    wire _96;
    wire _190;
    wire _13;
    reg _94;
    wire _191;
    reg _194;
    wire _118;
    wire _147;
    wire _189;
    wire [1:0] _198;
    wire [31:0] _253;
    wire [2:0] _210;
    wire _211;
    wire [31:0] _215;
    wire [31:0] _216;
    wire [31:0] _26;
    reg [31:0] _103;
    wire [2:0] _217;
    wire _218;
    wire [31:0] _219;
    wire [31:0] _220;
    wire [31:0] _27;
    reg [31:0] _110;
    wire [2:0] _221;
    wire _222;
    wire [31:0] _223;
    wire [31:0] _224;
    wire [31:0] _28;
    reg [31:0] _135;
    wire [2:0] _225;
    wire _226;
    wire [31:0] _227;
    wire [31:0] _228;
    wire [31:0] _29;
    reg [31:0] _142;
    wire [2:0] _229;
    wire _230;
    wire [31:0] _231;
    wire [31:0] _232;
    wire [31:0] _30;
    reg [31:0] _161;
    wire [2:0] _233;
    wire _234;
    wire [31:0] _235;
    wire [31:0] _236;
    wire [31:0] _31;
    reg [31:0] _177;
    wire [31:0] _33;
    wire [31:0] _239;
    wire [31:0] _34;
    reg [31:0] _214;
    wire [2:0] _243;
    wire [4:0] _207;
    wire [4:0] _36;
    wire [4:0] _242;
    wire [4:0] _37;
    reg [4:0] _208;
    wire [2:0] _209;
    wire _244;
    wire [31:0] _245;
    wire [31:0] _246;
    wire [31:0] _38;
    reg [31:0] _117;
    wire [4:0] _40;
    wire [2:0] _252;
    reg [31:0] _254;
    wire [31:0] _255;
    wire [31:0] _41;
    reg [31:0] _251;
    wire _261;
    wire _44;
    wire _257;
    wire _259;
    wire _45;
    reg _197;
    wire _247;
    wire _47;
    wire _248;
    wire _262;
    wire _48;
    reg _265;
    wire _51;
    wire _270;
    wire _272;
    wire _52;
    reg _268;
    wire _276;
    wire _55;
    reg _279;
    wire _285;
    wire vdd;
    wire _58;
    wire _100;
    wire _60;
    wire _237;
    wire _62;
    wire _238;
    wire _281;
    wire _283;
    wire _63;
    reg _204;
    wire _205;
    wire _287;
    wire _64;
    reg _201;
    wire _240;
    wire _66;
    wire _241;
    wire _290;
    wire _67;
    reg _293;
    assign _128 = 1'b0;
    assign _98 = 32'b00000000000000000000000000000000;
    assign _104 = _96 ? _103 : _99;
    assign _1 = _104;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _99 <= _98;
        else
            _99 <= _1;
    end
    assign _124 = _99 < _73;
    assign _125 = ~ _124;
    assign _111 = _96 ? _110 : _107;
    assign _2 = _111;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _107 <= _98;
        else
            _107 <= _2;
    end
    assign _121 = _73 < _107;
    assign _122 = ~ _121;
    assign _119 = _96 ? _118 : _114;
    assign _3 = _119;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _114 <= _128;
        else
            _114 <= _3;
    end
    assign _120 = _94 & _114;
    assign _123 = _120 & _122;
    assign _126 = _123 & _125;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _129 <= _128;
        else
            _129 <= _126;
    end
    assign _136 = _96 ? _135 : _132;
    assign _5 = _136;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _132 <= _98;
        else
            _132 <= _5;
    end
    assign _153 = _132 < _73;
    assign _154 = ~ _153;
    assign _143 = _96 ? _142 : _139;
    assign _6 = _143;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _139 <= _98;
        else
            _139 <= _6;
    end
    assign _150 = _73 < _139;
    assign _151 = ~ _150;
    assign _148 = _96 ? _147 : _146;
    assign _7 = _148;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _146 <= _128;
        else
            _146 <= _7;
    end
    assign _149 = _94 & _146;
    assign _152 = _149 & _151;
    assign _155 = _152 & _154;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _158 <= _128;
        else
            _158 <= _155;
    end
    assign _95 = ~ _94;
    assign _87 = 32'b00000000000000000000000000000001;
    assign _163 = _161 == _98;
    assign _165 = _163 ? _87 : _161;
    assign _166 = _96 ? _165 : _86;
    assign _9 = _166;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _86 <= _98;
        else
            _86 <= _9;
    end
    assign _88 = _86 - _87;
    assign _169 = _83 + _87;
    assign _171 = _91 ? _98 : _169;
    assign _172 = _80 ? _171 : _83;
    assign _174 = _167 ? _98 : _172;
    assign _10 = _174;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _83 <= _98;
        else
            _83 <= _10;
    end
    assign _89 = _83 < _88;
    assign _90 = ~ _89;
    assign _179 = _177 == _98;
    assign _181 = _179 ? _87 : _177;
    assign _182 = _96 ? _181 : _76;
    assign _11 = _182;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _76 <= _98;
        else
            _76 <= _11;
    end
    assign _78 = _76 - _87;
    assign _69 = ~ _58;
    assign _184 = _73 + _87;
    assign _186 = _80 ? _98 : _184;
    assign _167 = ~ _94;
    assign _188 = _167 ? _98 : _186;
    assign _12 = _188;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _73 <= _98;
        else
            _73 <= _12;
    end
    assign _79 = _73 < _78;
    assign _80 = ~ _79;
    assign _91 = _80 & _90;
    assign _96 = _91 | _95;
    assign _190 = _96 ? _189 : _94;
    assign _13 = _190;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _94 <= _128;
        else
            _94 <= _13;
    end
    assign _191 = _94 & _91;
    always @(posedge _60 or posedge _69) begin
        if (_69)
            _194 <= _128;
        else
            _194 <= _191;
    end
    assign _118 = _117[2:2];
    assign _147 = _117[1:1];
    assign _189 = _117[0:0];
    assign _198 = 2'b00;
    assign _253 = 32'b11011110101011011011111011101111;
    assign _210 = 3'b110;
    assign _211 = _209 == _210;
    assign _215 = _211 ? _214 : _103;
    assign _216 = _205 ? _215 : _103;
    assign _26 = _216;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _103 <= _98;
        else
            _103 <= _26;
    end
    assign _217 = 3'b101;
    assign _218 = _209 == _217;
    assign _219 = _218 ? _214 : _110;
    assign _220 = _205 ? _219 : _110;
    assign _27 = _220;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _110 <= _98;
        else
            _110 <= _27;
    end
    assign _221 = 3'b100;
    assign _222 = _209 == _221;
    assign _223 = _222 ? _214 : _135;
    assign _224 = _205 ? _223 : _135;
    assign _28 = _224;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _135 <= _98;
        else
            _135 <= _28;
    end
    assign _225 = 3'b011;
    assign _226 = _209 == _225;
    assign _227 = _226 ? _214 : _142;
    assign _228 = _205 ? _227 : _142;
    assign _29 = _228;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _142 <= _98;
        else
            _142 <= _29;
    end
    assign _229 = 3'b010;
    assign _230 = _209 == _229;
    assign _231 = _230 ? _214 : _161;
    assign _232 = _205 ? _231 : _161;
    assign _30 = _232;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _161 <= _98;
        else
            _161 <= _30;
    end
    assign _233 = 3'b001;
    assign _234 = _209 == _233;
    assign _235 = _234 ? _214 : _177;
    assign _236 = _205 ? _235 : _177;
    assign _31 = _236;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _177 <= _98;
        else
            _177 <= _31;
    end
    assign _33 = wdata;
    assign _239 = _238 ? _33 : _214;
    assign _34 = _239;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _214 <= _98;
        else
            _214 <= _34;
    end
    assign _243 = 3'b000;
    assign _207 = 5'b00000;
    assign _36 = awaddr;
    assign _242 = _241 ? _36 : _208;
    assign _37 = _242;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _208 <= _207;
        else
            _208 <= _37;
    end
    assign _209 = _208[4:2];
    assign _244 = _209 == _243;
    assign _245 = _244 ? _214 : _117;
    assign _246 = _205 ? _245 : _117;
    assign _38 = _246;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _117 <= _98;
        else
            _117 <= _38;
    end
    assign _40 = araddr;
    assign _252 = _40[4:2];
    always @* begin
        case (_252)
        0:
            _254 <= _117;
        1:
            _254 <= _177;
        2:
            _254 <= _161;
        3:
            _254 <= _142;
        4:
            _254 <= _135;
        5:
            _254 <= _110;
        6:
            _254 <= _103;
        default:
            _254 <= _253;
        endcase
    end
    assign _255 = _248 ? _254 : _251;
    assign _41 = _255;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _251 <= _98;
        else
            _251 <= _41;
    end
    assign _261 = 1'b1;
    assign _44 = rready;
    assign _257 = _44 ? _128 : _197;
    assign _259 = _248 ? _261 : _257;
    assign _45 = _259;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _197 <= _128;
        else
            _197 <= _45;
    end
    assign _247 = ~ _197;
    assign _47 = arvalid;
    assign _248 = _47 & _247;
    assign _262 = _248 ? _261 : _128;
    assign _48 = _262;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _265 <= _128;
        else
            _265 <= _48;
    end
    assign _51 = bready;
    assign _270 = _51 ? _128 : _268;
    assign _272 = _205 ? _261 : _270;
    assign _52 = _272;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _268 <= _128;
        else
            _268 <= _52;
    end
    assign _276 = _238 ? _261 : _128;
    assign _55 = _276;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _279 <= _128;
        else
            _279 <= _55;
    end
    assign _285 = _241 ? _261 : _201;
    assign vdd = 1'b1;
    assign _58 = resetn;
    assign _100 = ~ _58;
    assign _60 = clock;
    assign _237 = ~ _204;
    assign _62 = wvalid;
    assign _238 = _62 & _237;
    assign _281 = _238 ? _261 : _204;
    assign _283 = _205 ? _128 : _281;
    assign _63 = _283;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _204 <= _128;
        else
            _204 <= _63;
    end
    assign _205 = _201 & _204;
    assign _287 = _205 ? _128 : _285;
    assign _64 = _287;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _201 <= _128;
        else
            _201 <= _64;
    end
    assign _240 = ~ _201;
    assign _66 = awvalid;
    assign _241 = _66 & _240;
    assign _290 = _241 ? _261 : _128;
    assign _67 = _290;
    always @(posedge _60 or posedge _100) begin
        if (_100)
            _293 <= _128;
        else
            _293 <= _67;
    end
    assign awready = _293;
    assign wready = _279;
    assign bresp = _198;
    assign bvalid = _268;
    assign arready = _265;
    assign rdata = _251;
    assign rresp = _198;
    assign rvalid = _197;
    assign enable = _189;
    assign en_s2 = _147;
    assign en_s3 = _118;
    assign period2 = _177;
    assign repeat_n = _161;
    assign s2_start = _142;
    assign s2_end = _135;
    assign s3_start = _110;
    assign s3_end = _103;
    assign strobe1 = _194;
    assign strobe2 = _158;
    assign strobe3 = _129;

endmodule

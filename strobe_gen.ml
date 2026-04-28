(* =============================================================================
   strobe_gen.ml — Генератор стробов РЛС на Hardcaml
   
   Для запуска:
     opam install hardcaml hardcaml_waveterm
     ocamlfind ocamlopt -package hardcaml,hardcaml_waveterm \
       -linkpkg strobe_gen.ml -o strobe_gen
   
   Для генерации Verilog:
     ./strobe_gen emit_verilog > strobe_gen_out.v
   ============================================================================= *)

open Hardcaml
open Signal

(* ---------------------------------------------------------------------------
   Интерфейс AXI-Lite регистров
   Описываем как record — Hardcaml сам разворачивает в отдельные сигналы
   --------------------------------------------------------------------------- *)
module Regs = struct
  type 'a t = {
    enable    : 'a [@bits 1];
    en_s2     : 'a [@bits 1];
    en_s3     : 'a [@bits 1];
    period2   : 'a [@bits 32];
    repeat_n  : 'a [@bits 32];
    s2_start  : 'a [@bits 32];
    s2_end    : 'a [@bits 32];
    s3_start  : 'a [@bits 32];
    s3_end    : 'a [@bits 32];
  } [@@deriving sexp_of, hardcaml]
  (* ^^^ hardcaml деривация генерирует port_names, widths автоматически *)
end

(* ---------------------------------------------------------------------------
   Входы модуля
   --------------------------------------------------------------------------- *)
module I = struct
  type 'a t = {
    clock  : 'a [@bits 1];
    resetn : 'a [@bits 1];   (* active-low, как в AXI *)
    regs   : 'a Regs.t;      (* защёлкнутые параметры снаружи *)
  } [@@deriving sexp_of, hardcaml]
end

(* ---------------------------------------------------------------------------
   Выходы модуля
   --------------------------------------------------------------------------- *)
module O = struct
  type 'a t = {
    strobe1 : 'a [@bits 1];
    strobe2 : 'a [@bits 1];
    strobe3 : 'a [@bits 1];
  } [@@deriving sexp_of, hardcaml]
end

(* ---------------------------------------------------------------------------
   Основная логика генератора стробов
   
   Ключевое отличие от Verilog:
   - Нет always @(posedge clk) — регистры описываются через reg/reg_fb
   - Нет begin/end — это просто функции над сигналами
   - Типы проверяются статически — ширина сигналов известна на этапе компиляции
   --------------------------------------------------------------------------- *)
let create (i : _ I.t) : _ O.t =
  let open Always in   (* DSL для описания регистровой логики *)

  (* Спецификация регистра: клок + сброс *)
  let spec = Reg_spec.create
    ~clock:i.clock
    ~reset:(~: (i.resetn))   (* ~: это NOT, активный высокий сброс внутри *)
    ()
  in
  let w = 32 in  (* ширина счётчиков *)

  (* ------------------------------------------------------------------
     Рабочие регистры (защёлкнутые параметры — применяются на границе)
     ------------------------------------------------------------------ *)
  let r_enable   = Variable.reg spec ~width:1 in
  let r_en_s2    = Variable.reg spec ~width:1 in
  let r_en_s3    = Variable.reg spec ~width:1 in
  let r_period2  = Variable.reg spec ~enable:vdd ~width:w in
  let r_repeat_n = Variable.reg spec ~enable:vdd ~width:w in
  let r_s2_start = Variable.reg spec ~enable:vdd ~width:w in
  let r_s2_end   = Variable.reg spec ~enable:vdd ~width:w in
  let r_s3_start = Variable.reg spec ~enable:vdd ~width:w in
  let r_s3_end   = Variable.reg spec ~enable:vdd ~width:w in

  (* ------------------------------------------------------------------
     Счётчики
     ------------------------------------------------------------------ *)
  let cnt_period = Variable.reg spec ~enable:vdd ~width:w in
  let cnt_repeat = Variable.reg spec ~enable:vdd ~width:w in

  (* ------------------------------------------------------------------
     Комбинационная логика — условия переходов
     
     В Verilog это были wire-assign.
     Здесь — просто let-связывания, это просто узлы графа сигналов.
     ------------------------------------------------------------------ *)
  let period2_safe = mux2
    (i.regs.period2 ==:. 0) (one w)   (* защита от нуля *)
    i.regs.period2
  in
  let repeat_n_safe = mux2
    (i.regs.repeat_n ==:. 0) (one w)
    i.regs.repeat_n
  in

  (* Конец периода строба2 *)
  let period2_done = cnt_period.value >=: r_period2.value -:. 1 in
  (* Конец всего цикла строба1 *)
  let cycle_done   = period2_done &: (cnt_repeat.value >=: r_repeat_n.value -:. 1) in

  (* ------------------------------------------------------------------
     Регистровая логика — описываем что происходит на каждом такте
     
     Always.compile превращает это в комбинационную сеть + регистры.
     Синтаксис: proc [ if_ cond [ ... ] ~else_:[ ... ] ]
     ------------------------------------------------------------------ *)
  compile [
    (* Защёлка параметров на границе цикла строба1 *)
    if_ (cycle_done |: (Signal.(~:) r_enable.value)) [
      r_enable   <-- i.regs.enable;
      r_en_s2    <-- i.regs.en_s2;
      r_en_s3    <-- i.regs.en_s3;
      r_period2  <-- period2_safe;
      r_repeat_n <-- repeat_n_safe;
      r_s2_start <-- i.regs.s2_start;
      r_s2_end   <-- i.regs.s2_end;
      r_s3_start <-- i.regs.s3_start;
      r_s3_end   <-- i.regs.s3_end;
    ] [];

    (* Счётчики *)
    if_ (~: (r_enable.value)) [
      cnt_period <--. 0;
      cnt_repeat <--. 0;
    ] [
      if_ period2_done [
        cnt_period <--. 0;
        if_ cycle_done [
          cnt_repeat <--. 0;
        ] [
          cnt_repeat <-- cnt_repeat.value +:. 1;
        ]
      ] [
        cnt_period <-- cnt_period.value +:. 1;
      ]
    ]
  ];

  (* ------------------------------------------------------------------
     Выходные сигналы
     
     Это чисто комбинационная логика над значениями регистров.
     В Verilog были бы reg с always @(posedge clk).
     Здесь — просто булевы выражения, регистр добавляем явно через `reg`.
     ------------------------------------------------------------------ *)
  let strobe1 = reg spec (
    r_enable.value &: cycle_done
  ) in

  let strobe2 = reg spec (
    r_enable.value &: r_en_s2.value
    &: (cnt_period.value >=: r_s2_start.value)
    &: (cnt_period.value <=: r_s2_end.value)
  ) in

  let strobe3 = reg spec (
    r_enable.value &: r_en_s3.value
    &: (cnt_period.value >=: r_s3_start.value)
    &: (cnt_period.value <=: r_s3_end.value)
  ) in

  { O.strobe1; strobe2; strobe3 }


(* =============================================================================
   AXI-Lite обёртка
   
   Отдельный модуль — чистое разделение: логика стробов не знает про AXI.
   Это важно для тестирования — логику тестируем без AXI overhead.
   ============================================================================= *)
module Axi_regs = struct

  (* AXI-Lite Slave интерфейс *)
  module I = struct
    type 'a t = {
      clock      : 'a [@bits 1];
      resetn     : 'a [@bits 1];
      (* Write address channel *)
      awaddr     : 'a [@bits 5];
      awvalid    : 'a [@bits 1];
      (* Write data channel *)
      wdata      : 'a [@bits 32];
      wvalid     : 'a [@bits 1];
      bready     : 'a [@bits 1];
      (* Read address channel *)
      araddr     : 'a [@bits 5];
      arvalid    : 'a [@bits 1];
      rready     : 'a [@bits 1];
    } [@@deriving sexp_of, hardcaml]
  end

  module O = struct
    type 'a t = {
      awready    : 'a [@bits 1];
      wready     : 'a [@bits 1];
      bresp      : 'a [@bits 2];
      bvalid     : 'a [@bits 1];
      arready    : 'a [@bits 1];
      rdata      : 'a [@bits 32];
      rresp      : 'a [@bits 2];
      rvalid     : 'a [@bits 1];
      (* Параметры наружу — к strobe_gen *)
      regs       : 'a Regs.t;
    } [@@deriving sexp_of, hardcaml]
  end

  let create (i : _ I.t) : _ O.t =
    let open Always in
    let spec = Reg_spec.create ~clock:i.clock ~reset:(~: (i.resetn)) () in

    (* Теневые регистры — пишутся CPU *)
    let reg_ctrl     = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_period2  = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_repeat_n = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_s2_start = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_s2_end   = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_s3_start = Variable.reg spec ~enable:vdd ~width:32 in
    let reg_s3_end   = Variable.reg spec ~enable:vdd ~width:32 in

    (* AXI write state *)
    let aw_addr_latch = Variable.reg spec ~enable:vdd ~width:5  in
    let aw_valid      = Variable.reg spec ~enable:vdd ~width:1  in
    let w_data_latch  = Variable.reg spec ~enable:vdd ~width:32 in
    let w_valid       = Variable.reg spec ~enable:vdd ~width:1  in
    let bvalid        = Variable.reg spec ~enable:vdd ~width:1  in
    let awready       = Variable.reg spec ~enable:vdd ~width:1  in
    let wready        = Variable.reg spec ~enable:vdd ~width:1  in

    (* AXI read state *)
    let arready = Variable.reg spec ~enable:vdd ~width:1  in
    let rvalid  = Variable.reg spec ~enable:vdd ~width:1  in
    let rdata   = Variable.reg spec ~enable:vdd ~width:32 in

    let do_write = aw_valid.value &: w_valid.value in

    compile [
      (* AW channel *)
      awready <--. 0;
      if_ (i.awvalid &: ~: (aw_valid.value)) [
        aw_addr_latch <-- i.awaddr;
        aw_valid      <--. 1;
        awready       <--. 1;
      ] [];

      (* W channel *)
      wready <--. 0;
      if_ (i.wvalid &: ~: (w_valid.value)) [
        w_data_latch <-- i.wdata;
        w_valid      <--. 1;
        wready       <--. 1;
      ] [];

      (* Запись в регистры когда оба канала готовы *)
      if_ do_write [
        aw_valid <--. 0;
        w_valid  <--. 0;
        bvalid   <--. 1;
        (* Декодер адреса — биты [4:2] = номер регистра *)
        switch (uresize (drop_bottom aw_addr_latch.value 2) 3) [
          of_int ~width:3 0, [ reg_ctrl     <-- w_data_latch.value ];
          of_int ~width:3 1, [ reg_period2  <-- w_data_latch.value ];
          of_int ~width:3 2, [ reg_repeat_n <-- w_data_latch.value ];
          of_int ~width:3 3, [ reg_s2_start <-- w_data_latch.value ];
          of_int ~width:3 4, [ reg_s2_end   <-- w_data_latch.value ];
          of_int ~width:3 5, [ reg_s3_start <-- w_data_latch.value ];
          of_int ~width:3 6, [ reg_s3_end   <-- w_data_latch.value ];
        ]
      ] [
        if_ (i.bready) [ bvalid <--. 0 ] []
      ];

      (* AR/R channels *)
      arready <--. 0;
      if_ (i.arvalid &: ~: (rvalid.value)) [
        arready <--. 1;
        rvalid  <--. 1;
        rdata   <-- (mux (drop_bottom i.araddr 2) [
          reg_ctrl.value;
          reg_period2.value;
          reg_repeat_n.value;
          reg_s2_start.value;
          reg_s2_end.value;
          reg_s3_start.value;
          reg_s3_end.value;
          of_string "32'hDEADBEEF";
        ]);
      ] [
        if_ (i.rready) [ rvalid <--. 0 ] []
      ];
    ];

    { O.
      awready = awready.value;
      wready  = wready.value;
      bresp   = zero 2;
      bvalid  = bvalid.value;
      arready = arready.value;
      rdata   = rdata.value;
      rresp   = zero 2;
      rvalid  = rvalid.value;
      regs = {
        Regs.
        enable   = bit reg_ctrl.value 0;
        en_s2    = bit reg_ctrl.value 1;
        en_s3    = bit reg_ctrl.value 2;
        period2  = reg_period2.value;
        repeat_n = reg_repeat_n.value;
        s2_start = reg_s2_start.value;
        s2_end   = reg_s2_end.value;
        s3_start = reg_s3_start.value;
        s3_end   = reg_s3_end.value;
      }
    }
end


(* =============================================================================
   Тест — вот где Hardcaml реально выигрывает у Verilog
   
   Это обычный OCaml код. Нет отдельного .vt файла, нет специального синтаксиса.
   Запускается как обычная программа, интегрируется в CI через expect_test.
   ============================================================================= *)
module Test = struct
  open Hardcaml_waveterm   (* библиотека для просмотра waveform в терминале *)

  (* Симуляция без AXI — тестируем только логику стробов *)
  let run_strobe_sim () =
    let module Sim = Cyclesim.With_interface(I)(O) in

    (* Создаём симулятор из схемы *)
    let sim = Sim.create create in
    let inputs  = Cyclesim.inputs  sim in
    let outputs = Cyclesim.outputs sim in

    (* Waveform recorder *)
    let waves, sim = Waveform.create sim in

    (* Хелпер: установить параметры *)
    let set_regs ?(enable=1) ?(en_s2=1) ?(en_s3=1)
        ~period2 ~repeat_n ~s2_start ~s2_end ~s3_start ~s3_end () =
      inputs.regs.enable   := Bits.of_int ~width:1 enable;
      inputs.regs.en_s2    := Bits.of_int ~width:1 en_s2;
      inputs.regs.en_s3    := Bits.of_int ~width:1 en_s3;
      inputs.regs.period2  := Bits.of_int ~width:32 period2;
      inputs.regs.repeat_n := Bits.of_int ~width:32 repeat_n;
      inputs.regs.s2_start := Bits.of_int ~width:32 s2_start;
      inputs.regs.s2_end   := Bits.of_int ~width:32 s2_end;
      inputs.regs.s3_start := Bits.of_int ~width:32 s3_start;
      inputs.regs.s3_end   := Bits.of_int ~width:32 s3_end;
    in

    let cycle_num = ref 0 in
    let cycle () =
      Cyclesim.cycle sim;
      incr cycle_num;
      if Bits.to_int !(outputs.strobe1) = 1 then
        Printf.printf "cycle %3d: strobe1\n" !cycle_num;
      if Bits.to_int !(outputs.strobe2) = 1 then
        Printf.printf "cycle %3d: strobe2\n" !cycle_num;
      if Bits.to_int !(outputs.strobe3) = 1 then
        Printf.printf "cycle %3d: strobe3\n" !cycle_num;
    in

    (* Сброс *)
    inputs.resetn := Bits.gnd;
    cycle (); cycle ();
    inputs.resetn := Bits.vdd;

    (* Настройка: period2=20, repeat=3, s2:[3..7], s3:[10..18] *)
    set_regs ~period2:20 ~repeat_n:3
             ~s2_start:3 ~s2_end:7
             ~s3_start:10 ~s3_end:18 ();
    cycle ();

    (* Прогоняем 3 полных цикла строба1 = 3 × 3 × 20 = 180 тактов *)
    for _ = 1 to 200 do
      cycle ()
    done;

    (* Проверки *)
    let s1 = Bits.to_int !(outputs.strobe1) in
    let s2 = Bits.to_int !(outputs.strobe2) in
    let s3 = Bits.to_int !(outputs.strobe3) in
    Printf.printf "Final state: s1=%d s2=%d s3=%d\n" s1 s2 s3;

    (* Waveform в терминал — очень удобно при отладке *)
    Waveform.print ~display_width:120 ~wave_width:1
      ~display_rules:[Display_rule.port_name_is_one_of ["strobe1"; "strobe2"; "strobe3"]]
      waves

  (* expect_test интеграция с Jane Street CI *)
  (* В реальном проекте выглядит так: *)
  (*
  let%expect_test "strobe timing" =
    run_strobe_sim ();
    [%expect {|
      ┌Signals──────────┐┌Waves──────────────────────────────────────────────────────┐
      │strobe1          ││         ‾‾‾‾                    ‾‾‾‾                      │
      │strobe2          ││   ‾‾‾‾‾      ‾‾‾‾‾      ‾‾‾‾‾       ‾‾‾‾‾      ‾‾‾‾‾     │
      │strobe3          ││         ‾‾‾‾‾‾‾‾‾  ‾‾‾‾‾‾‾‾‾  ‾‾‾‾‾‾‾‾‾  ‾‾‾‾‾‾‾‾‾       │
      └─────────────────┘└────────────────────────────────────────────────────────────┘
    |}]
  *)

  (* Тест граничных условий — period2=1, repeat=1 *)
  let test_edge_cases () =
    let module Sim = Cyclesim.With_interface(I)(O) in
    let sim = Sim.create create in
    let inputs  = Cyclesim.inputs  sim in
    let outputs = Cyclesim.outputs sim in
    let cycle () = Cyclesim.cycle sim in

    inputs.resetn := Bits.gnd;
    cycle ();
    inputs.resetn := Bits.vdd;

    (* Минимальные параметры *)
    inputs.regs.enable   := Bits.vdd;
    inputs.regs.en_s2    := Bits.vdd;
    inputs.regs.en_s3    := Bits.vdd;
    inputs.regs.period2  := Bits.of_int ~width:32 1;   (* 1 такт период *)
    inputs.regs.repeat_n := Bits.of_int ~width:32 1;
    inputs.regs.s2_start := Bits.of_int ~width:32 0;
    inputs.regs.s2_end   := Bits.of_int ~width:32 0;
    inputs.regs.s3_start := Bits.of_int ~width:32 0;
    inputs.regs.s3_end   := Bits.of_int ~width:32 0;
    cycle (); cycle (); cycle ();

    (* Не должно зависнуть, period2=0 защищён *)
    inputs.regs.period2 := Bits.of_int ~width:32 0;
    cycle (); cycle ();
    Printf.printf "Edge case: no hang, s1=%d\n"
      (Bits.to_int !(outputs.strobe1))
end


(* =============================================================================
   Генерация Verilog
   ============================================================================= *)
let emit_verilog () =
  (* Создаём топ-уровень: AXI regs + strobe gen *)
  let module Top_I = Axi_regs.I in
  let module Top_O = struct
    type 'a t = {
      axi : 'a Axi_regs.O.t;
      str : 'a O.t;
    } [@@deriving sexp_of, hardcaml]
  end in

  let create_top (i : _ Top_I.t) =
    let axi_o = Axi_regs.create i in
    let str_i = I.{
      clock  = i.clock;
      resetn = i.resetn;
      regs   = axi_o.regs;
    } in
    let str_o = create str_i in
    Top_O.{ axi = axi_o; str = str_o }
  in

  let module Circuit = Circuit.With_interface(Top_I)(Top_O) in
  let circuit = Circuit.create_exn ~name:"strobe_gen_top" create_top in
  Rtl.print Verilog circuit


let () =
  match Sys.argv with
  | [| _; "emit_verilog" |] -> emit_verilog ()
  | [| _; "test"         |] -> Test.run_strobe_sim ()
  | [| _; "edge"         |] -> Test.test_edge_cases ()
  | _ ->
    Printf.printf {|
Usage:
  ./strobe_gen emit_verilog   — генерация Verilog (подключается в Vivado)
  ./strobe_gen test           — симуляция с waveform в терминале
  ./strobe_gen edge           — граничные условия
|}

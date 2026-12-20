#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob globstar

# Keep deleted tests visible even though new benches are discovered automatically.
required=(
  core/multicycle/testbench/{alu_tb,assembly_tb,beq_tb,jal_tb,lw_tb,program_tb,sw_tb,tb_main_control_fsm}.sv
  core/singlecycle/testbench/{signal_cycle_verification,tb_control_unit}.sv
  peripheral/uart_controller/testbench/{tb_rx_controller,tb_tx_controller,tb_uart_top_level}.sv
)
for file in "${required[@]}"; do
  [[ -s "$file" ]] || { echo "Missing test: $file"; exit 1; }
done

out="$PWD/out/sanity"
failed=0
total=0
for design in core/multicycle core/singlecycle peripheral/uart_controller; do
  rtl=("$design"/rtl/**/*.sv "$design"/rtl/**/*.v)
  for file in "$design"/testbench/*.sv; do
    name=$(basename "$file" .sv)
    top=$name
    case "$name" in
      tb_main_control_fsm) top=tb_fsm ;;
      signal_cycle_verification) top=testbench ;;
      tb_control_unit|tb_rx_controller|tb_tx_controller|tb_uart_top_level) top=tb ;;
    esac

    dir="$out/$design/$name"
    mkdir -p "$dir"
    cwd=$PWD
    if [[ $design == core/singlecycle ]]; then
      cp "$design/rtl/hardware_module/riscv_test_program.txt" "$dir/"
      cwd=$dir
    fi

    ((total+=1))
    if iverilog -g2012 -I"$design/rtl" -I"$design/testbench" -s "$top" \
          -o "$dir/test.vvp" "${rtl[@]}" "$file" >"$dir/build.log" 2>&1 &&
       (cd "$cwd" && timeout -k 5s 30s vvp -N "$dir/test.vvp") >"$dir/run.log" 2>&1 &&
       ! grep -Eq '^(ERROR|FATAL):' "$dir/run.log" &&
       grep -Fq '$finish called' "$dir/run.log"; then
      echo "PASS $file"
    else
      echo "FAIL $file (compile error, simulation error, timeout or missing \$finish)"
      cat "$dir/build.log"
      if [[ -f "$dir/run.log" ]]; then tail -60 "$dir/run.log"; fi
      ((failed+=1))
    fi
  done
done
echo "$((total-failed))/$total tests passed"
(( total > 0 && failed == 0 ))

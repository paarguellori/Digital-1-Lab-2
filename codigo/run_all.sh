#!/usr/bin/env bash
# Ejecutar en Linux (Icarus Verilog 12 + Quartus Prime Lite en ~/intelFPGA_lite; probado con 25.1std).
# Uso: bash run_all.sh sim | build | all
# Si un testbench no imprime PASS o una compilacion falla, el script se detiene con error.
set -eo pipefail
cd "$(dirname "$0")"
Q=${QUARTUS_BIN:-$HOME/intelFPGA_lite/25.1std/quartus/bin}
COMUN="../src/sum1bit.v ../src/sum4bit.v ../src/addsub4.v"

sim() {
  mkdir -p sim && cd sim
  : > compilacion_iverilog.log
  iverilog -Wall -o tb_sum     ../tb/tb_sum.v     $COMUN ../src/sum1bit_prim.v                                                     2>&1 | tee -a compilacion_iverilog.log
  iverilog -Wall -o tb_caldera ../tb/tb_caldera.v $COMUN ../src/caldera.v                                                          2>&1 | tee -a compilacion_iverilog.log
  iverilog -Wall -o tb_display ../tb/tb_display.v $COMUN ../src/signo_mag.v ../src/bin2bcd.v ../src/bcd7seg.v ../src/top_display.v 2>&1 | tee -a compilacion_iverilog.log
  iverilog -Wall -o tb_tops    ../tb/tb_tops.v    $COMUN ../src/caldera.v ../src/signo_mag.v ../src/bin2bcd.v ../src/bcd7seg.v \
                                                  ../src/top_addsub.v ../src/top_caldera.v ../src/top_display.v                    2>&1 | tee -a compilacion_iverilog.log
  echo "Advertencias de iverilog -Wall: $(grep -c . compilacion_iverilog.log || true)" | tee -a compilacion_iverilog.log
  for t in tb_sum tb_caldera tb_display tb_tops; do
    vvp -n $t | tee $t.log
    grep -q '^PASS' $t.log || { echo "FALLO: $t no imprimio PASS"; exit 1; }
  done
  cd ..
}

build() {
  for top in top_addsub top_caldera top_display; do
    mkdir -p build/$top && cp quartus/$top.qsf build/$top/ && cd build/$top
    # los .qsf referencian ../src; desde build/<top> la ruta es ../../src
    sed -i 's#\.\./src/#../../src/#' $top.qsf
    printf 'PROJECT_REVISION = "%s"\n' $top > $top.qpf
    "$Q/quartus_sh" --flow compile $top -c $top > flow.log 2>&1 || { tail -n 20 flow.log; exit 1; }
    tail -n 3 flow.log
    cd ../..
  done
}

case "${1:-all}" in
  sim) sim ;;
  build) build ;;
  all) sim; build ;;
esac

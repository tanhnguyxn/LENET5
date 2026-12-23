#!/bin/bash
# Chay ca 4 testbench bang Icarus Verilog. Dat thu muc nay canh thu muc RTL/ va testbench/.
# Dung: ./run_all.sh [duong dan thu muc goc cua project]
ROOT=${1:-..}; RTL="$ROOT/RTL"; DATA="$ROOT/train_model/outputs_q88"; HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$HERE/log"
for t in tb1_pea_pipeline tb2_conv_stream tb3_fc_prefetch; do
    iverilog -g2005 -s $t -o /tmp/$t.vvp "$HERE/$t.v" "$RTL"/*.v && vvp /tmp/$t.vvp > "$HERE/log/$t.log"
    grep "KET QUA" "$HERE/log/$t.log"
done
iverilog -g2005 -s tb4_full_monitor -o /tmp/tb4.vvp "$HERE/tb4_full_monitor.v" "$ROOT/testbench/tb_lenet5_core.v" "$RTL"/*.v \
  && vvp /tmp/tb4.vvp +DATA_DIR="$DATA" > "$HERE/log/tb4_full_monitor.log"
grep "KET QUA\|logits match" "$HERE/log/tb4_full_monitor.log"

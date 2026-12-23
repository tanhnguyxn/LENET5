#!/bin/bash
# Chay toan bo testbench bang Icarus Verilog (chay ngay trong thu muc testbench/).
# Dung: bash run_all.sh
cd "$(dirname "$0")" || exit 1
RTL=../RTL; DATA=../train_model/outputs_q88; LOG=log; TMP=$(mktemp -d); mkdir -p $LOG
for t in tb1_pea_pipeline tb2_conv_stream tb3_fc_prefetch; do
    iverilog -g2005 -s $t -o $TMP/$t.vvp $t.v $RTL/*.v && vvp $TMP/$t.vvp > $LOG/$t.log
    grep "KET QUA" $LOG/$t.log
done
iverilog -g2005 -s tb4_full_monitor -o $TMP/tb4.vvp tb4_full_monitor.v tb_lenet5_core.v $RTL/*.v \
  && vvp $TMP/tb4.vvp +DATA_DIR="$DATA" > $LOG/tb4_full_monitor.log
grep "KET QUA\|logits match" $LOG/tb4_full_monitor.log
rm -rf $TMP

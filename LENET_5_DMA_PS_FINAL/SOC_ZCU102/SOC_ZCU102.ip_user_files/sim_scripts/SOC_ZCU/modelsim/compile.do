vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xilinx_vip
vlib modelsim_lib/msim/xpm
vlib modelsim_lib/msim/axi_infrastructure_v1_1_0
vlib modelsim_lib/msim/axi_vip_v1_1_13
vlib modelsim_lib/msim/zynq_ultra_ps_e_vip_v1_0_13
vlib modelsim_lib/msim/xil_defaultlib
vlib modelsim_lib/msim/xlconstant_v1_1_7
vlib modelsim_lib/msim/lib_cdc_v1_0_2
vlib modelsim_lib/msim/proc_sys_reset_v5_0_13
vlib modelsim_lib/msim/smartconnect_v1_0
vlib modelsim_lib/msim/axi_register_slice_v2_1_27

vmap xilinx_vip modelsim_lib/msim/xilinx_vip
vmap xpm modelsim_lib/msim/xpm
vmap axi_infrastructure_v1_1_0 modelsim_lib/msim/axi_infrastructure_v1_1_0
vmap axi_vip_v1_1_13 modelsim_lib/msim/axi_vip_v1_1_13
vmap zynq_ultra_ps_e_vip_v1_0_13 modelsim_lib/msim/zynq_ultra_ps_e_vip_v1_0_13
vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib
vmap xlconstant_v1_1_7 modelsim_lib/msim/xlconstant_v1_1_7
vmap lib_cdc_v1_0_2 modelsim_lib/msim/lib_cdc_v1_0_2
vmap proc_sys_reset_v5_0_13 modelsim_lib/msim/proc_sys_reset_v5_0_13
vmap smartconnect_v1_0 modelsim_lib/msim/smartconnect_v1_0
vmap axi_register_slice_v2_1_27 modelsim_lib/msim/axi_register_slice_v2_1_27

vlog -work xilinx_vip  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_axi4streampc.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_axi4pc.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/xil_common_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/clk_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/rst_vip_if.sv" \

vlog -work xpm  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"C:/Xilinx/Vivado/2022.2/data/ip/xpm/xpm_fifo/hdl/xpm_fifo.sv" \
"C:/Xilinx/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \
"C:/Xilinx/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \

vcom -work xpm  -93  \
"C:/Xilinx/Vivado/2022.2/data/ip/xpm/xpm_VCOMP.vhd" \

vlog -work axi_infrastructure_v1_1_0  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl/axi_infrastructure_v1_1_vl_rfs.v" \

vlog -work axi_vip_v1_1_13  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ffc2/hdl/axi_vip_v1_1_vl_rfs.sv" \

vlog -work zynq_ultra_ps_e_vip_v1_0_13  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl/zynq_ultra_ps_e_vip_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_zynq_ultra_ps_e_0_0/sim/SOC_ZCU_zynq_ultra_ps_e_0_0_vip_wrapper.v" \
"../../../bd/SOC_ZCU/RTL/Adder_Tree_25.v" \
"../../../bd/SOC_ZCU/RTL/Arbiter.v" \
"../../../bd/SOC_ZCU/RTL/Banked_RAM_128_16.v" \
"../../../bd/SOC_ZCU/RTL/Bias_Memory.v" \
"../../../bd/SOC_ZCU/RTL/Conv_Bank_5x5.v" \
"../../../bd/SOC_ZCU/RTL/Conv_Controller.v" \
"../../../bd/SOC_ZCU/RTL/FC_Controller.v" \
"../../../bd/SOC_ZCU/ipshared/3952/hdl/LENET5_DMA_IP_v1_0_S00_AXI.v" \
"../../../bd/SOC_ZCU/RTL/Lenet5_Core.v" \
"../../../bd/SOC_ZCU/RTL/Lenet5_Engine.v" \
"../../../bd/SOC_ZCU/RTL/Line_Buffer_5x5.v" \
"../../../bd/SOC_ZCU/RTL/Line_Buffer_Memory.v" \
"../../../bd/SOC_ZCU/RTL/MaxPool2x2_Q16.v" \
"../../../bd/SOC_ZCU/RTL/PEA_5x5.v" \
"../../../bd/SOC_ZCU/RTL/PE_5x5.v" \
"../../../bd/SOC_ZCU/RTL/Parallel_Data_Loader.v" \
"../../../bd/SOC_ZCU/RTL/Partial_Sum_Memory.v" \
"../../../bd/SOC_ZCU/RTL/Ping_Pong_Memory.v" \
"../../../bd/SOC_ZCU/RTL/Pool_Controller.v" \
"../../../bd/SOC_ZCU/RTL/Postprocess_Q16.v" \
"../../../bd/SOC_ZCU/RTL/ReLU_Q16.v" \
"../../../bd/SOC_ZCU/RTL/Sync_RAM_1R1W.v" \
"../../../bd/SOC_ZCU/RTL/Weight_Memory.v" \
"../../../bd/SOC_ZCU/ipshared/3952/hdl/LENET5_DMA_IP_v1_0.v" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_LENET5_DMA_IP_0_0/sim/SOC_ZCU_LENET5_DMA_IP_0_0.v" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/sim/bd_729c.v" \

vlog -work xlconstant_v1_1_7  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/badb/hdl/xlconstant_v1_1_vl_rfs.v" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_0/sim/bd_729c_one_0.v" \

vcom -work lib_cdc_v1_0_2  -93  \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ef1e/hdl/lib_cdc_v1_0_rfs.vhd" \

vcom -work proc_sys_reset_v5_0_13  -93  \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/8842/hdl/proc_sys_reset_v5_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93  \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_1/sim/bd_729c_psr_aclk_0.vhd" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/sc_util_v1_0_vl_rfs.sv" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/c012/hdl/sc_switchboard_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_2/sim/bd_729c_arsw_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_3/sim/bd_729c_rsw_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_4/sim/bd_729c_awsw_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_5/sim/bd_729c_wsw_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_6/sim/bd_729c_bsw_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/be1f/hdl/sc_mmu_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_7/sim/bd_729c_s00mmu_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/4fd2/hdl/sc_transaction_regulator_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_8/sim/bd_729c_s00tr_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/637d/hdl/sc_si_converter_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_9/sim/bd_729c_s00sic_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f38e/hdl/sc_axi2sc_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_10/sim/bd_729c_s00a2s_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/sc_node_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_11/sim/bd_729c_sarn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_12/sim/bd_729c_srn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_13/sim/bd_729c_sawn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_14/sim/bd_729c_swn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_15/sim/bd_729c_sbn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_16/sim/bd_729c_s01mmu_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_17/sim/bd_729c_s01tr_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_18/sim/bd_729c_s01sic_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_19/sim/bd_729c_s01a2s_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_20/sim/bd_729c_sarn_1.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_21/sim/bd_729c_srn_1.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_22/sim/bd_729c_sawn_1.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_23/sim/bd_729c_swn_1.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_24/sim/bd_729c_sbn_1.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/9cc5/hdl/sc_sc2axi_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_25/sim/bd_729c_m00s2a_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_26/sim/bd_729c_m00arn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_27/sim/bd_729c_m00rn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_28/sim/bd_729c_m00awn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_29/sim/bd_729c_m00wn_0.sv" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_30/sim/bd_729c_m00bn_0.sv" \

vlog -work smartconnect_v1_0  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/6bba/hdl/sc_exit_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L axi_vip_v1_1_13 -L smartconnect_v1_0 -L zynq_ultra_ps_e_vip_v1_0_13 -L xilinx_vip "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/bd_0/ip/ip_31/sim/bd_729c_m00e_0.sv" \

vlog -work axi_register_slice_v2_1_27  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b4/hdl/axi_register_slice_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_axi_smc_0/sim/SOC_ZCU_axi_smc_0.v" \

vcom -work xil_defaultlib  -93  \
"../../../bd/SOC_ZCU/ip/SOC_ZCU_rst_ps8_0_99M_0/sim/SOC_ZCU_rst_ps8_0_99M_0.vhd" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/ec67/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/abef/hdl" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/f0b6/hdl/verilog" "+incdir+../../../../SOC_ZCU102.gen/sources_1/bd/SOC_ZCU/ipshared/66be/hdl/verilog" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/SOC_ZCU/sim/SOC_ZCU.v" \

vlog -work xil_defaultlib \
"glbl.v"


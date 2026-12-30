vlib work

vlog -sv \
    SyncFIFO_shared_pkg.sv \
    SyncFIFO_trans_pkg.sv \
    SyncFIFO_if.sv \
    SyncFIFO_cvg_pkg.sv \
    SyncFIFO_sb_pkg.sv \
    SyncFIFO.sv \
    SyncFIFO_tb.sv \
    SyncFIFO_monitor.sv \
    SyncFIFO_top.sv \
    +cover +define+SIM

vsim -voptargs=+acc work.SyncFIFO_top -cover

add wave *
add wave -radix Ufixed -position insertpoint  \
sim:/SyncFIFO_top/f_if/rst_n \
sim:/SyncFIFO_top/f_if/data_in \
sim:/SyncFIFO_top/f_if/wr_en \
sim:/SyncFIFO_top/f_if/rd_en \
sim:/SyncFIFO_top/f_if/data_out \
sim:/SyncFIFO_top/f_if/full \
sim:/SyncFIFO_top/f_if/almostfull \
sim:/SyncFIFO_top/f_if/empty \
sim:/SyncFIFO_top/f_if/almostempty \
sim:/SyncFIFO_top/f_if/overflow \
sim:/SyncFIFO_top/f_if/underflow \
sim:/SyncFIFO_top/f_if/wr_ack
add wave -radix Ufixed -position insertpoint  \
sim:/SyncFIFO_top/dut/wr_ptr \
sim:/SyncFIFO_top/dut/rd_ptr
add wave -radix Ufixed -position insertpoint  \
sim:/SyncFIFO_top/dut/fifo
add wave -radix Ufixed -position insertpoint  \
sim:/SyncFIFO_top/mon/f_sb.q_size
add wave -radix Ufixed -position insertpoint  \
sim:/SyncFIFO_top/mon/f_sb.data_out_ref \
sim:/SyncFIFO_top/mon/f_sb.full_ref \
sim:/SyncFIFO_top/mon/f_sb.almostfull_ref \
sim:/SyncFIFO_top/mon/f_sb.empty_ref \
sim:/SyncFIFO_top/mon/f_sb.almostempty_ref \
sim:/SyncFIFO_top/mon/f_sb.overflow_ref \
sim:/SyncFIFO_top/mon/f_sb.underflow_ref \
sim:/SyncFIFO_top/mon/f_sb.wr_ack_ref 
run -all

coverage save SyncFIFO_top.ucdb -du SyncFIFO

vcover report SyncFIFO_top.ucdb -details -annotate -all -output coverage_rpt.txt

coverage report -detail -cvg -directive -comments -output fcover_report.txt
# LeNet-5 trên FPGA: bộ gia tốc nhận diện chữ số viết tay (KR260 / ZCU102)

Đồ án cuối kỳ CE433 - Thiết kế hệ thống SoC, Trường Đại học Công nghệ Thông tin, ĐHQG-HCM.

> **Bản cuối cùng (final) nằm trong thư mục [`LENET_5_DMA_PS_FINAL`](LENET_5_DMA_PS_FINAL).**
> Nhánh `main` chỉ chứa bản này. Các phiên bản cũ trong quá trình làm được giữ ở nhánh [`old-versions`](../../tree/old-versions).

**Video demo:** https://drive.google.com/drive/folders/1A4lllM2T6bCHGQ2h_Y37fq0pMC3NCcWC?usp=sharing

![Sơ đồ khối](docs/images/so_do_khoi.png)

## Kết quả chính

| Chỉ tiêu | Giá trị |
|---|---|
| Độ chính xác trên 10 000 ảnh test MNIST | 99,10 % (float32), 99,02 % (Q8.8) |
| Số phép MAC / số chu kỳ mỗi ảnh | 281 640 / 71 292 |
| Thời gian một ảnh ở 100 MHz | 0,713 ms (lõi), 0,723 ms (tính cả nạp ảnh bằng ZDMA) |
| Tài nguyên IP trên KR260 | 11 515 LUT, 11 717 FF, 44 BRAM, 113 DSP |
| Tần số tối đa ước tính từ WNS | 106,7 MHz (KR260), 137,5 MHz (ZCU102) |

- Một mảng 100 bộ nhân (PEA) dùng chung cho cả 5 lớp CONV và FC.
- Đường tích chập là pipeline 10 tầng, mỗi chu kỳ nhận một điểm ảnh.
- Dữ liệu nạp từ DDR bằng ZDMA của PS: beat 128 bit, burst INCR 16 beat = 256 byte.

![ILA: burst 16 beat](docs/images/ila_burst_16_beat.png)

## Cấu trúc thư mục

```
LENET_5_DMA_PS_FINAL/
|-- RTL/                    22 module Verilog của lõi (top: Lenet5_Core)
|-- testbench/              tb_lenet5_core.v và 4 testbench chứng minh pipeline (tb1..tb4)
|-- ip_repo/                IP đã đóng gói, bọc AXI4-Full 128 bit
|-- SOC/                    project Vivado 2022.2 cho KR260, báo cáo timing/tài nguyên/công suất
|-- SOC_ZCU102/             project Vivado 2022.2 cho ZCU102, kèm báo cáo
|-- Simulation/             project Vivado để mô phỏng
|-- train_model/            huấn luyện, lượng tử hóa Q8.8, trọng số HEX và kết quả chuẩn
|-- Embedded_Software/      bitstream, driver C dùng ZDMA và ứng dụng web cho KR260
|-- Embedded_Software_ZCU/  bitstream và chương trình C cho ZCU102
`-- paper/                  3 bài báo dùng để so sánh
docs/                       hình minh họa, script kiểm tra nét vẽ của demo web
```

## Chạy mô phỏng

Bằng Icarus Verilog (chạy đủ 4 testbench pipeline, so 10 logits với kết quả chuẩn):

```bash
cd LENET_5_DMA_PS_FINAL/testbench
bash run_all.sh
```

Bằng Vivado: mở `Simulation/Simulation.xpr`, đặt testbench cần chạy làm top. Với `tb_lenet5_core.v` và `tb4_full_monitor.v`, sửa tham số `DATA_DIR` ở đầu file thành đường dẫn tới `train_model/outputs_q88` trên máy.

## Chạy trên KR260

Chép cả thư mục `LENET_5_DMA_PS_FINAL` lên board, giữ nguyên cấu trúc.

```bash
cd LENET_5_DMA_PS_FINAL/Embedded_Software
sudo su                                   # script ghi vào /lib/firmware và /sys
sh load_bitstream.sh                      # nạp bitstream
gcc -O2 lenet5_zdma.c -o main && ./main   # chạy ảnh mẫu, so 10 logits, in PASS/FAIL
```

Cổng HPM0 phải ở chế độ 128 bit. Nếu board khởi động với độ rộng khác, áp overlay `lenet5_afi_128.dtbo`.

Có hai bitstream KR260, cùng RTL, chỉ khác khối ILA dùng để quan sát tín hiệu:

| File | ILA | Dùng cho |
|---|---|---|
| `Embedded_Software/SOC_wrapper.bit` | có | bản chạy trong video và khi đo thời gian |
| `SOC/bitstream_khong_ILA/SOC_wrapper.bit` | không | bản ứng với số liệu tài nguyên, timing, công suất |

## Ứng dụng web vẽ chữ số

![Demo web](docs/images/web_demo.png)

```bash
cd LENET_5_DMA_PS_FINAL/Embedded_Software/lenet_demo
gcc -O2 worker.c board.c -o worker
sudo -v
python3 demo.py web --mode zdma --host 0.0.0.0 --port 8080   # chạy bằng user thường, không phải root
```

Mở `http://<địa chỉ IP của board>:8080` trên máy tính cùng mạng, vẽ một chữ số rồi bấm **Nhận diện**. Đo thời gian PIO và ZDMA: `python3 demo.py bench --runs 100`.

## Mở project Vivado

Mở `SOC/SOC.xpr` hoặc `SOC_ZCU102/SOC_ZCU102.xpr` bằng Vivado 2022.2. Repo không chứa file trung gian (`.runs`, `.cache`, `.gen`), nên lần đầu cần chuột phải vào block design và chọn **Generate Output Products**, sau đó mới chạy Synthesis và Implementation.

## Nhóm thực hiện

Nguyễn Hoàng Tuấn Anh, Hồ Nhật Trường. Giảng viên hướng dẫn: TS. Đoàn Thị Điểm.

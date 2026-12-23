# Bộ gia tốc LeNet-5 trên FPGA nhận diện chữ số viết tay

Đồ án cuối kỳ môn CE433 - Thiết kế hệ thống SoC, Trường Đại học Công nghệ Thông tin, ĐHQG-HCM.

Nhóm thiết kế bằng Verilog một lõi phần cứng chạy mạng LeNet-5, tích hợp với bộ xử lý ARM trên hai board AMD Kria KR260 và ZCU102, rồi viết phần mềm C và một trang web để vẽ chữ số và nhận diện trực tiếp trên board.

- **Bản cuối cùng:** thư mục [`LENET_5_DMA_PS_FINAL`](LENET_5_DMA_PS_FINAL)
- **Video demo:** [Google Drive](https://drive.google.com/drive/folders/1A4lllM2T6bCHGQ2h_Y37fq0pMC3NCcWC?usp=sharing)
- **Các phiên bản cũ:** nhánh [`old-versions`](../../tree/old-versions)

## 1. Kiến trúc

![Sơ đồ khối của lõi LeNet-5](docs/images/so_do_khoi.png)

Một ảnh được xử lý theo 5 bước, đánh số như trong hình:

1. Phần mềm nạp trọng số và ảnh từ DDR xuống bộ nhớ của lõi bằng DMA.
2. Phần mềm ra lệnh chạy, bộ điều khiển chính cho 7 lớp của mạng chạy lần lượt.
3. Mỗi lớp đọc dữ liệu từ một RAM và ghi kết quả sang RAM còn lại.
4. Các lớp tích chập và kết nối đầy đủ dùng chung một mảng 100 bộ nhân.
5. Lõi trả về chữ số có điểm cao nhất.

## 2. Kết quả

| Chỉ tiêu | Kết quả |
|---|---|
| Độ chính xác trên 10 000 ảnh test MNIST | 99,02 % (số thực: 99,10 %) |
| Thời gian nhận diện một ảnh | 0,72 ms ở 100 MHz |
| Tài nguyên của IP trên KR260 | 11 515 LUT, 11 717 FF, 44 BRAM, 113 DSP |

## 3. Cấu trúc thư mục

```
LENET_5_DMA_PS_FINAL/
|-- RTL/                     mã Verilog của lõi, module trên cùng là Lenet5_Core
|-- testbench/               các testbench
|-- Simulation/              project Vivado để mô phỏng
|-- ip_repo/                 IP đã đóng gói
|-- SOC/                     project Vivado cho KR260
|-- SOC_ZCU102/              project Vivado cho ZCU102
|-- train_model/             huấn luyện, lượng tử hóa, trọng số và kết quả chuẩn
|-- Embedded_Software/       bitstream, chương trình C và trang web cho KR260
|   `-- lenet_demo/          trang web vẽ chữ số
|-- Embedded_Software_ZCU/   bitstream và chương trình C cho ZCU102
|-- paper/                   các bài báo tham khảo
`-- pic/                     hình FSM, block design và báo cáo của Vivado
```

## 4. Mô phỏng

1. Mở `Simulation/Simulation.xpr` bằng Vivado 2022.2.
2. Trong **Simulation Sources**, chuột phải vào testbench cần chạy, chọn **Set as Top**.
3. Với `tb_lenet5_core.v` và `tb4_full_monitor.v`, sửa `DATA_DIR` ở đầu file thành đường dẫn tới `train_model/outputs_q88` trên máy.
4. Chọn **Run Behavioral Simulation**, gõ `run all` ở Tcl Console. Kết quả PASS/FAIL in ở console.

| Testbench | Kiểm tra |
|---|---|
| `tb_lenet5_core.v` | nhận diện một ảnh, so 10 kết quả với mô hình chuẩn |
| `tb1_pea_pipeline.v` | pipeline của mảng nhân |
| `tb2_conv_stream.v` | pipeline của lớp tích chập |
| `tb3_fc_prefetch.v` | nạp trước trọng số ở lớp kết nối đầy đủ |
| `tb4_full_monitor.v` | hoạt động pipeline trên toàn lõi |

## 5. Chạy trên KR260

Chép cả thư mục `LENET_5_DMA_PS_FINAL` lên board (Ubuntu), giữ nguyên cấu trúc vì chương trình đọc trọng số trong `train_model`.

```bash
cd LENET_5_DMA_PS_FINAL/Embedded_Software
sudo su
sh load_bitstream.sh             # nạp bitstream xuống FPGA
gcc -O2 lenet5_zdma.c -o main
./main                           # nhận diện ảnh mẫu (chữ số 7)
```

Chạy đúng thì dòng cuối là `PASS`.

## 6. Bật trang web vẽ chữ số

![Trang web vẽ chữ số](docs/images/web_demo.png)

**Bước 1.** Nạp bitstream như mục 5 (làm lại sau mỗi lần board khởi động).

**Bước 2.** Vào thư mục web và biên dịch chương trình điều khiển lõi (chỉ cần một lần). Nếu đang ở quyền root thì gõ `exit` để về user thường, vì web không chạy bằng root.

```bash
cd LENET_5_DMA_PS_FINAL/Embedded_Software/lenet_demo
gcc -O2 worker.c board.c -o worker
```

**Bước 3.** Bật web:

```bash
sudo -v
python3 demo.py web --mode zdma --host 0.0.0.0 --port 8080
```

Khi hiện `Serving zdma on 0.0.0.0:8080` là web đã sẵn sàng. Giữ cửa sổ này mở.

**Bước 4.** Xem địa chỉ IP của board bằng lệnh `hostname -I` ở một terminal khác, rồi mở trình duyệt trên máy tính **cùng mạng** với board:

```
http://<địa chỉ IP của board>:8080
```

**Bước 5.** Vẽ một chữ số lớn ở giữa bảng đen và bấm **Nhận diện**. Bấm **Xóa** để vẽ số khác, **Chạy mẫu chuẩn số 7** để kiểm tra nhanh. Tắt web bằng `Ctrl + C`.

**Nếu gặp lỗi:**

| Thông báo | Cách xử lý |
|---|---|
| `Run web as ubuntu; first run sudo -v` | đang chạy bằng root, gõ `exit` rồi chạy lại từ bước 3 |
| `wrong IP or core busy` | chưa nạp bitstream, làm lại bước 1 |
| `another demo owns IP` | web đang chạy ở terminal khác, tắt nó trước |
| Trình duyệt không mở được trang | kiểm tra máy tính cùng mạng với board, đúng IP và cổng 8080 |

## 7. Nhóm thực hiện

Nguyễn Hoàng Tuấn Anh, Hồ Nhật Trường. Giảng viên hướng dẫn: TS. Đoàn Thị Điểm.

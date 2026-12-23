"""Chay 6 net ve lay tu video demo qua mo hinh Q8.8 (cung phep tinh voi RTL).

So sanh hai cach thu anh ve 28x28:
  - truc tiep : anh 28x28 trang web hien thi va gui xuong board (mini_*.png)
  - chuan hoa : dua net ve vao khung 20x20 va can theo trong tam, nhu tap MNIST
Anh duoc cat tu video nen logits co the lech nhe so voi so doc tren board.
Chay: python3 kiem_tra.py   (can numpy, pillow)
"""
from pathlib import Path
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
HEX = HERE.parents[1] / "LENET_5_DMA_PS_FINAL/train_model/outputs_q88"

def load(name, *shape):
    a = np.array([int(x, 16) for x in (HEX / f"{name}.hex").read_text().split()], dtype=np.int64)
    a[a > 32767] -= 65536
    return a.reshape(shape) if shape else a

W1, B1 = load("conv1_weight", 6, 1, 5, 5), load("conv1_bias")
W2, B2 = load("conv2_weight", 16, 6, 5, 5), load("conv2_bias")
FC = [(load("fc1_weight", 120, 256), load("fc1_bias")),
      (load("fc2_weight", 84, 120), load("fc2_bias")),
      (load("fc3_weight", 10, 84), load("fc3_bias"))]
sat = lambda x: np.clip(x, -32768, 32767)

def conv(x, w, b):
    n = x.shape[1] - 4
    y = np.zeros((w.shape[0], n, n), np.int64)
    for i in range(n):
        for j in range(n):
            y[:, i, j] = ((x[None, :, i:i+5, j:j+5] * w) >> 8).sum((1, 2, 3))
    return np.maximum(sat(y + b[:, None, None]), 0)

def pool(x):
    c, h, _ = x.shape
    return x.reshape(c, h//2, 2, h//2, 2).max((2, 4))

def lenet(q88):
    x = pool(conv(pool(conv(q88, W1, B1)), W2, B2)).ravel()
    for k, (w, b) in enumerate(FC):
        x = sat(((w * x) >> 8).sum(1) + b)
        if k < 2: x = np.maximum(x, 0)
    return x

def to_q88(gray): return ((gray.astype(np.int64) * 256 + 127) // 255)[None]

def mnist_style(im):
    a = np.array(im); ys, xs = np.where(a > 60)
    c = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    r = 20 / max(c.size)
    a = np.array(c.resize([max(1, round(v * r)) for v in c.size], Image.LANCZOS)).astype(float)
    cy = (a.sum(1) * np.arange(a.shape[0])).sum() / a.sum()
    cx = (a.sum(0) * np.arange(a.shape[1])).sum() / a.sum()
    y = min(max(round(13.5 - cy), 0), 28 - a.shape[0])
    x = min(max(round(13.5 - cx), 0), 28 - a.shape[1])
    o = np.zeros((28, 28)); o[y:y+a.shape[0], x:x+a.shape[1]] = a
    return o

assert (lenet(load("sample_input", 1, 28, 28)) == load("sample_logits")).all(), "mo hinh khong khop golden"
print("Anh mau: 10/10 logits khop golden\n")
print("Ve | truc tiep | chuan hoa")
for name in ("1", "2", "5", "6", "9", "6sai"):
    a = np.array(Image.open(HERE / f"ve_{name}.png").convert("L"))
    m = np.zeros_like(a); m[8:-8, 8:-8] = a[8:-8, 8:-8]          # bo goc bo tron cua khung
    im = Image.fromarray(np.where(m > 200, 255, np.where(m < 40, 0, m)).astype("uint8"))
    mini = np.array(Image.open(HERE / f"mini_{name}.png"))
    r = [lenet(to_q88(g)) for g in (mini, mnist_style(im))]
    print(f" {name[0]} |     {r[0].argmax()}     |     {r[1].argmax()}      logits: {np.round(r[0]/256,1).tolist()}")

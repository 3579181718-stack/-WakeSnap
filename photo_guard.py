"""
photo_guard.py
每次解锁屏幕时自动拍照，保存到 ~/Pictures/GuardPhotos/
"""
import cv2
import os
import time
import socket
import getpass
from datetime import datetime

# ── 配置 ──────────────────────────────────────────
SAVE_DIR = r"D:\GuardPhotos"
CAMERA_INDEX = 0          # 摄像头编号，一般为 0；若不对可改为 1
WARMUP_SECONDS = 1.5      # 摄像头预热时间（秒），太短会拍出全黑
# ──────────────────────────────────────────────────

def capture():
    os.makedirs(SAVE_DIR, exist_ok=True)

    cap = cv2.VideoCapture(CAMERA_INDEX, cv2.CAP_DSHOW)  # CAP_DSHOW 在 Windows 更稳定
    if not cap.isOpened():
        return  # 没有摄像头，静默退出

    # 设置分辨率
    cap.set(cv2.CAP_PROP_FRAME_WIDTH, 1280)
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 720)

    time.sleep(WARMUP_SECONDS)  # 预热，让摄像头曝光稳定

    ret, frame = cap.read()
    cap.release()

    if not ret or frame is None:
        return

    timestamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    user = getpass.getuser()
    host = socket.gethostname()
    filename = f"{timestamp}__{user}@{host}.jpg"
    filepath = os.path.join(SAVE_DIR, filename)

    cv2.imwrite(filepath, frame, [cv2.IMWRITE_JPEG_QUALITY, 90])

if __name__ == "__main__":
    capture()

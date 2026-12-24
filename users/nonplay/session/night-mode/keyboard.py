import fcntl
import pathlib
import sys
import time

HID_ID = "0003:0000258A:00000163"
REPORT = bytes.fromhex("090800000100 7a01").ljust(520, b"\0")
SET_FEATURE = (3 << 30) | (len(REPORT) << 16) | (ord("H") << 8) | 0x06
INTERVAL = 0.2


def find():
    for node in pathlib.Path("/sys/class/hidraw").iterdir():
        device = node / "device"
        if HID_ID not in (device / "uevent").read_text():
            continue
        if b"\x85\x09" in (device / "report_descriptor").read_bytes():
            return f"/dev/{node.name}"
    sys.exit("keyboard not found")


with open(find(), "rb+", buffering=0) as keyboard:
    while True:
        fcntl.ioctl(keyboard, SET_FEATURE, bytearray(REPORT), True)
        time.sleep(INTERVAL)

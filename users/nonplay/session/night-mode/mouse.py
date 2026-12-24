import ctypes
import fcntl
import os
import pathlib
import struct
import sys
import time

USB_ID = ("04d9", "a09f")
KEY = b"FB1255"
INTERFACE = 2
COLOR = 0x0C
EFFECT = 0x0D
PALETTE = 0x10
ENDPOINT = 3
DPI_COLORS = bytes.fromhex(
    "ff0000 00ff00 0000ff 8000ff 00ffff ffffff ffffff ffffff"
)
ADD = [0x25, -0x0A, -0x1C, 0x76, 0x47, 0x54, -0x1A, 0x76]
CONTROL = "@BBHHHIP"
BULK = "@IIIP"


def ioctl(direction, number, size):
    return (direction << 30) | (size << 16) | (ord("U") << 8) | number


def scramble(p):
    q = [p[5], p[4] ^ KEY[0], p[7] ^ KEY[1], p[6] ^ KEY[2],
         p[1] ^ KEY[3], p[0] ^ KEY[4], p[3] ^ KEY[5], p[2]]
    return bytes(
        ((q[i] << 3 & 0xFF | q[(i + 1) % 8] >> 5) + ADD[i]) & 0xFF
        for i in range(8)
    )


def unscramble(c):
    v = [(c[i] - ADD[i]) & 0xFF for i in range(8)]
    q = [v[i] >> 3 | v[i - 1] << 5 & 0xFF for i in range(8)]
    return bytes([q[5] ^ KEY[4], q[4] ^ KEY[3], q[7], q[6] ^ KEY[5],
                  q[1] ^ KEY[0], q[0], q[3] ^ KEY[2], q[2] ^ KEY[1]])


def packet(*data):
    body = bytes(data).ljust(7, b"\0")
    return body + bytes([(0xFF - sum(body)) & 0xFF])


def find():
    for node in pathlib.Path("/sys/bus/usb/devices").iterdir():
        try:
            ids = [(node / name).read_text().strip()
                   for name in ("idVendor", "idProduct")]
        except OSError:
            continue
        if tuple(ids) == USB_ID:
            bus, dev = (int((node / name).read_text())
                        for name in ("busnum", "devnum"))
            return f"/dev/bus/usb/{bus:03}/{dev:03}"
    sys.exit("mouse not found")


def control(fd, request_type, request, data):
    buffer = ctypes.create_string_buffer(data, 8)
    args = struct.pack(CONTROL, request_type, request, 0x0300, INTERFACE,
                       8, 1000, ctypes.addressof(buffer))
    fcntl.ioctl(fd, ioctl(3, 0, len(args)), bytearray(args), True)
    time.sleep(0.03)
    return buffer.raw


def send(fd, *data):
    control(fd, 0x21, 0x09, scramble(packet(*data)))


def read(fd, group):
    send(fd, group | 0x80)
    reply = unscramble(control(fd, 0xA1, 0x01, bytes(8)))
    if reply[0] != group | 0x80:
        sys.exit(f"unexpected reply: {reply.hex(' ')}")
    return reply[1:4]


def write_dpi_colors(fd, colors):
    send(fd, PALETTE, 1, len(colors))
    buffer = ctypes.create_string_buffer(colors, 32)
    args = struct.pack(BULK, ENDPOINT, 32, 1000, ctypes.addressof(buffer))
    fcntl.ioctl(fd, ioctl(3, 2, len(args)), bytearray(args), True)
    time.sleep(0.03)


def main():
    action, saved = sys.argv[1], pathlib.Path(sys.argv[2])
    fd = os.open(find(), os.O_RDWR)
    fcntl.ioctl(fd, ioctl(2, 15, 4), struct.pack("I", INTERFACE))
    if action == "off":
        saved.write_bytes(read(fd, COLOR) + read(fd, EFFECT))
        write_dpi_colors(fd, bytes(24))
        send(fd, EFFECT, 0, 0, 0)
    elif action == "restore":
        state = saved.read_bytes()
        if len(state) != 6:
            sys.exit("saved state is invalid")
        write_dpi_colors(fd, DPI_COLORS)
        send(fd, COLOR, *state[:3])
        send(fd, EFFECT, *state[3:])
        saved.unlink()


if __name__ == "__main__":
    main()

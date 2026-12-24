import fcntl
import pathlib
import sys

HID_ID = "0003:00001462:00007C56"
REPORT_ID = 0x52
SIZE = 185
ZONES = [1, 11, 21, 31, 42, *range(64, 184, 10)]


def ioctl(number):
    return (3 << 30) | (SIZE << 16) | (ord("H") << 8) | number


def find():
    for node in pathlib.Path("/sys/class/hidraw").iterdir():
        if HID_ID in (node / "device/uevent").read_text():
            return f"/dev/{node.name}"
    sys.exit("MSI Mystic Light controller not found")


def read(device):
    packet = bytearray(SIZE)
    packet[0] = REPORT_ID
    if fcntl.ioctl(device, ioctl(0x07), packet, True) != SIZE:
        sys.exit("unexpected report size")
    return packet


def write(device, packet):
    for data in (read(device), packet):
        data[SIZE - 1] = 0
        fcntl.ioctl(device, ioctl(0x06), data, True)


def main():
    action, saved = sys.argv[1], pathlib.Path(sys.argv[2])
    with open(find(), "rb+", buffering=0) as device:
        if action == "off":
            packet = read(device)
            saved.write_bytes(packet)
            for zone in ZONES:
                packet[zone] = 1
                packet[zone + 1:zone + 4] = bytes(3)
                packet[zone + 5:zone + 8] = bytes(3)
                packet[zone + 8] |= 0x80
            write(device, packet)
        elif action == "restore":
            packet = bytearray(saved.read_bytes())
            if len(packet) != SIZE or packet[0] != REPORT_ID:
                sys.exit("saved state is invalid")
            write(device, packet)
            saved.unlink()


main()

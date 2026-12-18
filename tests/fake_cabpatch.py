# fake_cabpatch.py -- a pretend Cabpatch for Cabsettings' tests: listens at
# the socket given, answers what a settings program asks (its screens, its
# windows), and writes each command it's sent to the log given.
#
#   python3 tests/fake_cabpatch.py SOCKET LOG
import os
import socket
import sys

SOCKET, LOG = sys.argv[1], sys.argv[2]
ANSWERS = {
    "outputs": "eDP-1 0 0 1280 800 1.5 1920x1200@60 1920x1200@60,1920x1200@48,1280x800@60 0 BOE 0x0bca\n"
    "HDMI-A-1 1280 0 2560 1440 1 2560x1440@144 2560x1440@144,2560x1440@120,2560x1440@59.951,1920x1080@60,1280x720@60 0 Dell Inc. DELL S2721DGF\n",
    "inputs": "tablet - HUION Kamvas Pro 16 Pen\n",
    "windows": "firefox 1 0 0 1280 800 focused\ncabemu 1 1280 0 1280 1440\nfirefox 2 0 0 100 100\n",
}
if os.path.exists(SOCKET):
    os.unlink(SOCKET)
server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
server.bind(SOCKET)
server.listen(8)
while True:
    conn, _ = server.accept()
    data = b""
    while not data.endswith(b"\n"):
        part = conn.recv(4096)
        if not part:
            break
        data += part
    command = data.decode().strip()
    with open(LOG, "a") as log:
        log.write(command + "\n")
    conn.sendall(ANSWERS.get(command, "").encode())
    conn.close()

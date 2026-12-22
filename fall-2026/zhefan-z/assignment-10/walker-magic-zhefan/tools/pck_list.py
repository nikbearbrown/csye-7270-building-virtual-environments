"""List a Godot 4 .pck's directory: path and size. Usage: python pck_list.py <file.pck>"""
import struct, sys
f = open(sys.argv[1], 'rb'); data = f.read()
assert data[:4] == b'GDPC', data[:4]
fmt, ma, mi, pa, flags = struct.unpack_from('<5I', data, 4)
off = 24
file_base = struct.unpack_from('<Q', data, off)[0]; off += 8
if fmt >= 3:
    dir_off = struct.unpack_from('<Q', data, off)[0]; off += 8
else:
    dir_off = None
off += 16 * 4
if dir_off: off = dir_off
n = struct.unpack_from('<I', data, off)[0]; off += 4
print(f"# pack format {fmt}, Godot {ma}.{mi}.{pa}, flags {flags}, files {n}")
total = 0
for i in range(n):
    L = struct.unpack_from('<I', data, off)[0]; off += 4
    p = data[off:off+L].rstrip(b'\0').decode('utf-8'); off += L
    o, s = struct.unpack_from('<QQ', data, off); off += 16
    off += 16
    off += 4
    total += s
    print(f"{s}\t{p}")
print(f"# total {total} bytes")

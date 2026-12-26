# Minimal WIM/WOF-style LZX verbatim block: literal 'A' then repeat-offset (R0=1) matches,
# with the last match running past the 32768-byte chunk end.
import sys


class BW:
    def __init__(s):
        s.words = []
        s.cur = 0
        s.n = 0

    def put(s, val, nbits):
        for i in range(nbits - 1, -1, -1):
            s.cur = (s.cur << 1) | ((val >> i) & 1)
            s.n += 1
            if s.n == 16:
                s.words.append(s.cur)
                s.cur = 0
                s.n = 0

    def bytes(s):
        if s.n:
            s.words.append(s.cur << (16 - s.n))
            s.cur = 0
            s.n = 0
        return b"".join(w.to_bytes(2, "little") for w in s.words)


bw = BW()
bw.put(1, 3)  # verbatim block
bw.put(1, 1)  # default block size 32768
# pretree: sym16 len2, sym17 len2, sym18 len1 ; canonical: 18='0', 16='10', 17='11'
PT = {16: (0b10, 2), 17: (0b11, 2), 18: (0b0, 1)}


def pretree():
    for i in range(20):
        bw.put({16: 2, 17: 2, 18: 1}.get(i, 0), 4)


def zeros(n):
    while n > 0:
        if n >= 20:
            k = min(n, 51)
            bw.put(*PT[18])
            bw.put(k - 20, 5)
            n -= k
        elif n >= 4:
            bw.put(*PT[17])
            bw.put(n - 4, 4)
            n = 0
        else:
            raise ValueError(f"short zero run {n}")


def one():
    bw.put(*PT[16])  # (0-16) mod 17 = 1


NMAIN = 256 + 30 * 8
# main tree part 1: lens[0..256): only 65 = 1
pretree()
zeros(65)
one()
zeros(256 - 66)
# main tree part 2: lens[256..496): only 263 = 1
pretree()
zeros(7)
one()
zeros(NMAIN - 256 - 8)
# length tree (249): sym119=1, sym248=1
pretree()
zeros(119)
one()
zeros(128)
one()
# codes: main: 65->'0', 263->'1'; length: 0->'0', 248->'1'
bw.put(0, 1)  # literal 'A' -> pos 1
pos = 1
ctrl = len(sys.argv) > 2 and sys.argv[2] == "ctrl"
while pos < 32768:
    if ctrl and 32768 - pos < 257:
        assert 32768 - pos == 128
        bw.put(1, 1)
        bw.put(0, 1)
        pos += 128  # len 128 = 9+119
    else:
        bw.put(1, 1)
        bw.put(1, 1)
        pos += 257
with open(sys.argv[1], "wb") as f:
    f.write(bw.bytes())
print("decoded length would be", pos, "overshoot", pos - 32768)

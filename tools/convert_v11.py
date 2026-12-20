#!/usr/bin/env python3
"""Convert HaoJun0823 Majesty HD Simplified patch (new core, 2026-12-09)
to Taiwan Traditional Chinese, in place where binary.

- CAM/DAT: strings are [FF FE][UTF-16LE][00 00]; convert same char count.
- ASI: UTF-8 CJK runs in .rdata; convert same byte length.
- XML/MQXML/INI: UTF-8 text; convert whole file (tags/keys are ASCII).
Font resources (fnt*/fn1*) are never touched; they already cover
U+4E00-U+9FA5, so Traditional codepoints render.
"""
import os, re, struct, json, shutil, collections
from opencc import OpenCC

cc_twp = OpenCC('s2twp')
cc_t = OpenCC('s2t')

ROOT = os.path.dirname(os.path.abspath(__file__))
ORIG = os.path.join(ROOT, 'orig')
PKG = os.path.join(ROOT, 'package')

report = collections.Counter()
fallbacks = []

# same-length manual fixes after OpenCC
MANUAL = {
    '成爲': '成為',
    '丟失併': '丟失並',
    '調試器': '除錯器',
    '打座': '打坐',
    '被看做': '被看作',
    '宣佈': '宣布',
    '官方簡中術語': '繁體中文術語',
}

def manual(s):
    for a, b in MANUAL.items():
        s = s.replace(a, b)
    return s

def convert_same_length(s, where=''):
    """OpenCC s2twp, but result must have same char count as input."""
    out = cc_twp.convert(s)
    if len(out) == len(s):
        return manual(out)
    # segment-wise: split keeping separators (non-CJK runs)
    parts = re.split(r'([\u4e00-\u9fff]+)', s)
    res = []
    for part in parts:
        if not part:
            continue
        if re.fullmatch(r'[\u4e00-\u9fff]+', part):
            c = cc_twp.convert(part)
            if len(c) != len(part):
                c = cc_t.convert(part)
            if len(c) != len(part):
                c = ''.join(cc_t.convert(ch) if len(cc_t.convert(ch)) == 1 else ch
                            for ch in part)
            res.append(c)
        else:
            res.append(part)
    out = manual(''.join(res))
    assert len(out) == len(s), (s, out)
    fallbacks.append({'where': where, 'src': s, 'dst': out})
    return out

def resources(d):
    out = []
    for off in range(0, min(200000, len(d) - 28), 4):
        name = d[off:off+4]
        if not re.fullmatch(rb'[A-Za-z0-9_]{4}', name):
            continue
        if d[off+4:off+20] != b'\x00' * 16:
            continue
        o, s = struct.unpack('<II', d[off+20:off+28])
        if 0 < o < len(d) and 0 < s <= len(d) - o:
            out.append((name.decode(), o, s))
    seen, uniq = set(), []
    for r in out:
        if r not in seen:
            seen.add(r); uniq.append(r)
    return uniq

def allowed(cp):
    return (cp in (1, 9, 10, 13) or (0x20 <= cp < 0x2500)
            or (0x3000 <= cp <= 0x303f) or (0x4e00 <= cp <= 0x9fa5)
            or (0xff00 <= cp <= 0xffef))

def convert_binary(path, rel):
    d = bytearray(open(path, 'rb').read())
    res = resources(bytes(d))
    font = [(o, o + s) for n, o, s in res if n.startswith(('fnt', 'fn1'))]
    def in_font(off):
        return any(a <= off < b for a, b in font)
    changed = 0
    for m in re.finditer(b'\xff\xfe', bytes(d)):
        b = m.start()
        if in_font(b):
            continue
        i = b + 2; chars = []
        while i + 1 < len(d):
            cp = d[i] | (d[i+1] << 8)
            if cp == 0:
                break
            if not allowed(cp):
                chars = None; break
            chars.append(chr(cp)); i += 2
            if len(chars) > 3000:
                chars = None; break
        if not chars or not any('\u4e00' <= c <= '\u9fff' for c in chars):
            continue
        s = ''.join(chars)
        out = convert_same_length(s, rel)
        if out != s:
            enc = out.encode('utf-16-le')
            assert len(enc) == len(s) * 2
            d[b+2:b+2+len(enc)] = enc
            changed += 1
        report['binary_strings'] += 1
    report['binary_changed'] += changed
    return bytes(d)

def convert_asi(path, rel):
    d = bytearray(open(path, 'rb').read())
    # locate .rdata section
    pe = struct.unpack('<I', d[0x3c:0x40])[0]
    nsec = struct.unpack('<H', d[pe+6:pe+8])[0]
    opt = struct.unpack('<H', d[pe+20:pe+22])[0]
    sec_off = pe + 24 + opt
    rdata = None
    for k in range(nsec):
        off = sec_off + k * 40
        name = d[off:off+8].rstrip(b'\x00')
        raw_size, raw_ptr = struct.unpack('<II', d[off+16:off+24])
        if name == b'.rdata':
            rdata = (raw_ptr, raw_ptr + raw_size)
    assert rdata, 'no .rdata'
    pat = re.compile(rb'(?:[\xe3-\xe9][\x80-\xbf]{2}|[\xef][\xbc-\xbd][\x80-\xbf])+')
    changed = 0
    for m in pat.finditer(bytes(d)):
        if not (rdata[0] <= m.start() < rdata[1]):
            continue
        try:
            s = m.group().decode('utf-8')
        except UnicodeDecodeError:
            continue
        if not any('\u4e00' <= c <= '\u9fff' for c in s):
            continue
        out = convert_same_length(s, rel)
        enc = out.encode('utf-8')
        assert len(enc) == len(m.group()), (s, out)
        if enc != m.group():
            d[m.start():m.end()] = enc
            changed += 1
        report['asi_strings'] += 1
    report['asi_changed'] += changed
    return bytes(d)

def main():
    if os.path.exists(PKG):
        shutil.rmtree(PKG)
    os.makedirs(PKG)
    for root, dirs, files in os.walk(ORIG):
        for f in files:
            src = os.path.join(root, f)
            rel = os.path.relpath(src, ORIG)
            # skip upstream Chinese-named txts; we ship our own readme
            if rel.endswith('.txt') and rel not in ('License.txt',):
                report['skipped_txt'] += 1
                continue
            dst = os.path.join(PKG, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            if f.endswith(('.cam', '.dat')):
                data = convert_binary(src, rel)
                assert len(data) == os.path.getsize(src)
                open(dst, 'wb').write(data)
            elif f.endswith('.asi'):
                data = convert_asi(src, rel)
                assert len(data) == os.path.getsize(src)
                open(dst, 'wb').write(data)
            elif f.endswith(('.xml', '.mqxml', '.ini')):
                text = open(src, encoding='utf-8-sig').read()
                out = manual(cc_twp.convert(text))
                # ini comments: mention Traditional where it said Simplified UI terms
                open(dst, 'w', encoding='utf-8', newline='\n').write(out)
                report['text_files'] += 1
            else:
                shutil.copy2(src, dst)
            report['files'] += 1
    with open(os.path.join(ROOT, 'report.json'), 'w', encoding='utf-8') as fh:
        json.dump({'counts': dict(report), 'fallbacks': fallbacks},
                  fh, ensure_ascii=False, indent=1)
    print(dict(report))
    print('fallbacks', len(fallbacks))
    for fb in fallbacks[:30]:
        print(fb)

if __name__ == '__main__':
    main()

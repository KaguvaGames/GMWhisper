"""Makes extensions/GMWhisper/GMWhisper.js: the WebAssembly module (deflated, base64), tools/web/bridge.js and one function per export.

    python tools/web/make_web.py <GMWhisper.wasm>   writes GMWhisper.js (tools/web/build_wasm.sh calls it)"""
import base64, gzip, pathlib, re, sys, zlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMWhisper_gml/extensions/GMWhisper'


def exports():
    text = (EXT / 'source/code_gen/native/GMWhisperInternal_exports.h').read_text(encoding='utf-8')
    for ret, name, params in re.findall(r'^GMEXPORT (double|char\*) (__EXT_NATIVE__\w+)\((.*?)\);', text, re.M):
        params = [p.strip().rsplit(' ', 1) for p in params.split(',') if p.strip()]
        yield ret, name, [(t, n) for t, n in params]


def texts(params):
    return sum(t == 'char*' and n != '__ret_buffer' for t, n in params)


def function(ret, name, params):
    if name.endswith('_queue_buffer'):
        return f'function {name}(b, n) {{ return GMWhisper_wasm.queue(b, n); }}'
    names = [n for _, n in params]
    none = "''" if ret == 'char*' else '-6' if name.endswith('_get_support') else '0'
    if names[:1] == ['__arg_buffer']:
        sig = 'b, n, r, m' if '__ret_buffer' in names else 'b, n'
        assert ret == 'double'
        return f'function {name}({sig}) {{ var e = GMWhisper_wasm.exports(); return e === null ? -6 : GMWhisper_wasm.packed(e.{name}, false, {sig}); }}'
    has_ret = '__ret_buffer' in names
    js, call = [], []
    for i, (t, n) in enumerate(params):
        v = chr(97 + i)
        js.append(v)
        call.append('GMWhisper_wasm.ret()' if n == '__ret_buffer' else f'GMWhisper_wasm.text({v}, {texts(params[:i])})' if t == 'char*' else v if n.startswith('__ret') else f'GMWhisper_wasm.num({v})')
    expr = f'GMWhisper_wasm.exports().{name}({", ".join(call)})'
    if ret == 'char*':
        expr = f'GMWhisper_wasm.string({expr})'
    if has_ret:
        body = f'var v = {expr}; GMWhisper_wasm.result({js[-2]}, {js[-1]}); return v;'
    else:
        body = f'return {expr};'
    return f'function {name}({", ".join(js)}) {{ if (!GMWhisper_wasm.ready()) return {none}; {body} }}'


def make(wasm):
    data = pathlib.Path(wasm).read_bytes()
    out = (ROOT / 'tools/web/bridge.js').read_text(encoding='utf-8')
    out += '\n'.join(function(*e) for e in exports())
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    packed = packer.compress(data) + packer.flush()
    out += "\n\nGMWhisper_wasm.load('" + base64.b64encode(packed).decode() + f"', {len(data)});\n"
    (EXT / 'GMWhisper.js').write_text(out, encoding='utf-8', newline='\n')
    print(f'GMWhisper.js: {len(out) / 1024:.0f} KB, {len(gzip.compress(out.encode(), 9)) / 1024:.0f} KB gzipped '
          f'(wasm alone {len(data) / 1024:.0f} KB, {len(gzip.compress(data, 9)) / 1024:.0f} KB gzipped)')


if __name__ == '__main__':
    make(sys.argv[1])

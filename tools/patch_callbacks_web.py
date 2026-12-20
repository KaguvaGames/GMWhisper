"""Run after every extgen run (tools/extgen.sh does): callbacks on HTML5.

1. Strings in packed calls: string_byte_length counts 4 for a letter above 65535 (emoji) and buffer_write writes 6 bytes, so everything after such a string
was read from the wrong place. __whisper_put_text (GMWhisper_Tools.gml) writes the real length; the C++ joins the halves (wh_text.cpp, joined_halves).

2. A wrapper queued a buffer and then looked at the next argument. When that was wrong and the game caught the error, the buffer stayed in the queue, and every
later call used the wrong one, or memory that was freed. Now the buffers are queued when all arguments are good.

3. GMWhisper_API.gml gives ExtensionCore the extension function __GMWhisper_invocation_handler as a value, which is undefined in a browser,
and strings that JavaScript wrote read as "" because GameMaker's used size of the buffer never moved. The same for functions that return a struct."""
import pathlib
import re

p = pathlib.Path(__file__).resolve().parents[1] / 'source/GMWhisper_gml/scripts/GMWhisper_API/GMWhisper_API.gml'
t = p.read_text(encoding='utf-8')
t, n = re.subn(r'buffer_write\((\w+), buffer_u32, string_byte_length\(([\w.\[\]]+)\)\);\s*buffer_write\(\1, buffer_string, \2\);', r'__whisper_put_text(\1, \2);', t)
if 'string_byte_length' in t or '__whisper_put_text' not in t:
    raise SystemExit('extgen changed how it writes strings')
parts, moved = re.split(r'(?m)^(?=function )', t), 0
for i, f in enumerate(parts):
    queue = re.findall(r'(?m)^    __GMWhisper_queue_buffer\(.*\);\n', f)
    if not queue:
        continue
    f = re.sub(r'(?m)^    __GMWhisper_queue_buffer\(.*\);\n', '', f)
    f, k = re.subn(r'(?m)^(?=    (?:var __return_value__ = )?__\w+\(buffer_get_address\(__args_buffer__\))', lambda m: ''.join(queue), f, count=1)
    if k != 1:
        raise SystemExit('extgen changed how it calls: ' + f[:60])
    parts[i], moved = f, moved + len(queue)
t = ''.join(parts)
t, returned = re.subn(r'(?m)^(    var __return_value__ = .*buffer_get_size\(__ret_buffer__\)\);\n)(?!    if \(os_browser)',
    r'\1    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py\n', t)
p.write_text(t, encoding='utf-8', newline='\n')
print(n, 'strings patched,', moved, 'buffers queued last,', returned, 'returned structs')
old = 'new __GMNativeFunctionDispatcher(__GMWhisper_invocation_handler, __GMWhisper_get_decoders());'
new = '''new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMWhisper_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMWhisper_get_decoders());'''
if old in t:
    p.write_text(t.replace(old, new), encoding='utf-8', newline='\n')
    print('patched: GMWhisper_API.gml')
elif 'patch_callbacks_web' not in t:
    raise SystemExit('extgen changed the code this patches')

draw_clear(#14171D);
draw_set_font(fnt_whisper);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
if (global.demo_show) { page.draw(0, 0, global.gui_w, global.gui_h); return; }
var _n = array_length(global.demo_pages), _w = (global.gui_w - 20) / _n;
for (var _i = 0; _i < _n; _i++)
    if (demo_button(10 + _i * _w + 4, 10, _w - 8, 64, global.demo_pages[_i].title, _i == global.demo_page)) global.demo_go = _i;
var _y = 92;
if (whisper_get_support() != WhisperStatus.Ok) _y = demo_text(20, _y, global.gui_w - 40, whisper_get_support_reason(), c_yellow);
else if (model_error != "") _y = demo_text(20, _y, global.gui_w - 40, "The model did not load: " + model_error, c_yellow);
else if (!whisper_model_is_ready(global.demo_model)) _y = demo_text(20, _y, global.gui_w - 40, "Loading the model...", c_yellow);
page.draw(20, _y, global.gui_w - 40, global.gui_h - _y - 12);

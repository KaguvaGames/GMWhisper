// The knight and its dungeon on the page "Game": where everything is, and the picture (the shader shd_whisper_dungeon). The page decides what
// happens; the knight only does it: go(place), hop(), strike(), magic(), open_door().

/// The widest of `_sizes` (small to large) that the graphics card draws in time: measured once, at the start. _draw(width) draws the scene on a
/// surface that wide and returns the surface; reading a point of it makes the graphics card finish
function demo_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 28) _best = _sizes[_i];
    return _best;
}

function Knight() constructor
{
    static spots = [-2.05, 0.02, 2.55];     // the torch, the middle, the door
    static slime_x = 1.35;
    x = spots[1];
    to = 1;
    face = -0.5;                            // it looks at you a little, and to the right
    look = 1;
    steps = 0;
    hop_t = 0;
    blow = 0;
    arm = 0;
    casting = 0;                            // seconds since the magic word
    ball = 0;
    torch = 0;
    burns = false;
    door = 0;
    opened = false;
    slime = 1;
    hit = false;
    hears = 0;
    nod = 0;
    clock = 0;
    camera = 0.6;
    canvas = -1;
    wide = 0;
    heard_sounds = [];                      // for the film: [name] of every sound that began in this step
    fx = {};
    var _names = ["fire", "sword", "squish", "jump", "door"];
    for (var _i = 0; _i < 5; _i++) fx[$ _names[_i]] = new DemoSound("fx_" + _names[_i]);

    static noise = function(_name)
    {
        array_push(heard_sounds, "fx_" + _name);
        var _s = fx[$ _name];
        if (_s.sound >= 0 && !global.demo_show) audio_play_sound(_s.sound, 5, false);
    };
    static go = function(_place, _look) { to = _place; look = _look; nod = 1; };
    static hop = function() { hop_t = 1; noise("jump"); nod = 1; };
    static strike = function() { blow = 1; noise("sword"); };
    static magic = function() { casting = 0.001; noise("fire"); };
    static open_door = function() { opened = true; noise("door"); };
    static still = function() { return abs(spots[to] - x) < 0.02 && hop_t == 0 && blow == 0 && casting == 0 && (!opened || door > 0.98); };

    static update = function(_t, _hears)
    {
        clock += _t;
        hears += ((_hears ? 1 : 0) - hears) * (1 - exp(-_t * 10));
        nod *= exp(-_t * 3);
        var _far = spots[to] - x, _go = clamp(_far, -2.3 * _t, 2.3 * _t);
        x += _go;
        steps = abs(_go) > 0.0005 ? steps + abs(_go) / 1.15 : (abs(frac(steps * 2 + 0.5) - 0.5) < 0.08 ? 0 : steps + _t * 0.7);
        var _want = abs(_far) > 0.05 ? -sign(_far) * 1.15 : -look * 0.62;
        if (casting > 0) _want = 1.0;
        face += (_want - face) * (1 - exp(-_t * 9));
        hop_t = max(0, hop_t - _t * 1.5);
        var _was = blow;
        blow = max(0, blow - _t * 1.7);
        if (_was > 0.52 && blow <= 0.52 && to == 1 && abs(_far) < 0.1 && slime > 0.9 && look > 0) { hit = true; noise("squish"); }
        if (hit) slime = max(0, slime - _t * 3.2);
        if (casting > 0)
        {
            casting += _t;
            if (casting > 1.5) casting = 0;
        }
        arm += ((casting > 0 && casting < 0.9 ? 1 : 0) - arm) * (1 - exp(-_t * 9));
        // the ball leaves the sword after a third of a second and needs another third to the torch
        var _fly = clamp((casting - 0.35) / 0.4, 0, 1);
        ball = casting > 0.1 && _fly < 1 ? min(1, (casting - 0.1) * 5) : 0;
        if (_fly >= 1 && to == 0 && abs(_far) < 0.1) burns = true;
        torch += ((burns ? 1 : 0) - torch) * (1 - exp(-_t * 4));
        var _a = [x + 0.42, 2.25, 0.35], _b = to == 0 ? [-3, 2.02, -1.08] : [x + 0.4, 4.4, -1];
        ball_at = [lerp(_a[0], _b[0], _fly), lerp(_a[1], _b[1], _fly) + 0.25 * sin(_fly * pi), lerp(_a[2], _b[2], _fly)];
        if (opened) door = min(1, door + _t * 0.75);
        camera += (x * 0.55 + 0.25 - camera) * (1 - exp(-_t * 1.6));
    };
    ball_at = [0, 1, 0];

    static draw_canvas = function(_pixels, _aspect = 16 / 9)
    {
        var _ph = max(8, round(_pixels / _aspect));
        if (surface_exists(canvas) && (surface_get_width(canvas) != _pixels || surface_get_height(canvas) != _ph)) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, _ph);
        var _set = function(_name, _a, _b, _c, _d) { shader_set_uniform_f(shader_get_uniform(shd_whisper_dungeon, _name), _a, _b, _c, _d); };
        surface_set_target(canvas);
        shader_set(shd_whisper_dungeon);
        // on a tall screen the camera stays with the knight
        _set("u_view", _aspect, clock, _aspect > 1.2 ? camera : x + 0.3 * look, _aspect > 1.2 ? 2.75 : 2.1);
        _set("u_who", x, 0.62 * sin(hop_t * pi), face, steps);
        _set("u_act", blow, arm, torch, door * door * (3 - 2 * door));
        _set("u_slime", slime, sin(clock * 4), slime_x, 1);
        _set("u_fire", ball_at[0], ball_at[1], ball_at[2], ball);
        _set("u_ear", hears, nod, _aspect > 1.2 ? 0.24 : 0, 0);
        gpu_set_blendenable(false);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_pixels, 0, 1, 0);
        draw_vertex_texture(0, _ph, 0, 1);
        draw_vertex_texture(_pixels, _ph, 1, 1);
        draw_primitive_end();
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        return canvas;
    };
    static draw = function(_x, _y, _w, _h)
    {
        if (wide == 0) wide = global.demo_show ? 1280 : demo_best_width([360, 480, 640, 800, 960], method(self, function(_p) { return draw_canvas(_p); }));
        draw_canvas(_w > _h ? wide : min(wide, 480), _w / _h);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_tex_filter(false);
    };
    static destroy = function() { if (surface_exists(canvas)) surface_free(canvas); };
}

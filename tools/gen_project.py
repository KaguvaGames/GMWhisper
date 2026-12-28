"""Writes the .yy files of the GMWhisper demo project from what is on disk (hand-made GameMaker resources, no gm-cli):
objects (from their event .gml files), rooms (ROOMS below), scripts, sprites (one PNG each), included files and the
.yyp. The extension's function list belongs to extgen (patch mode); this script only adds what extgen doesn't write:
the proxy files, the iOS frameworks, the iOS microphone sentence and the Android injections.

    python tools/gen_project.py
"""
import json, os, re, struct, uuid

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G = os.path.join(ROOT, "source", "GMWhisper_gml")

EV = {"Create_0": (0, 0), "Step_0": (3, 0), "Draw_0": (8, 0), "Draw_64": (8, 64), "CleanUp_0": (12, 0), "Other_3": (7, 3), "Other_72": (7, 72), "Other_73": (7, 73)}
PERSISTENT = set()
# room -> objects placed in it (the first room is the start room)
ROOMS = {"rm_whisper_demo": ["obj_whisper_app"]}
EXT_SCRIPTS = ["GMWhisper_API", "GMWhisper_Tools"]
CORE_SCRIPTS = ["ExtensionCore_api", "ExtensionCore_exports"]

# name, TargetMask (the bit's number: 6 Windows, 1 macOS, 7 Linux, 5 HTML5)
PROXIES = [("GMWhisper.dll", 6), ("libGMWhisper.dylib", 1), ("libGMWhisper.so", 7), ("GMWhisper.js", 5)]


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", newline="\n", encoding="utf-8") as f:
        f.write(text)


def loads_yy(text):
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))


def dumps_yy(obj, indent=0):
    """GameMaker's .yy style: trailing commas, small dicts on one line inside lists."""
    pad = "  " * indent
    if isinstance(obj, dict):
        if not obj:
            return "{}"
        lines = ["{"]
        for k, v in obj.items():
            lines.append('%s  "%s":%s,' % (pad, k, dumps_yy(v, indent + 1)))
        lines.append(pad + "}")
        return "\n".join(lines)
    if isinstance(obj, list):
        if not obj:
            return "[]"
        lines = ["["]
        for v in obj:
            lines.append("%s  %s," % (pad, dumps_yy(v, indent + 1)))
        lines.append(pad + "]")
        return "\n".join(lines)
    return json.dumps(obj)


def gen_objects():
    names = []
    for o in sorted(os.listdir(os.path.join(G, "objects"))):
        d = os.path.join(G, "objects", o)
        evs = []
        for f in sorted(os.listdir(d)):
            if not f.endswith(".gml"):
                continue
            t, n = EV[f[:-4]]
            evs.append('    {"$GMEvent":"v1","%%Name":"","collisionObjectId":null,"eventNum":%d,"eventType":%d,"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},' % (n, t))
        write(os.path.join(d, o + ".yy"), '''{
  "$GMObject":"",
  "%%Name":"%s",
  "eventList":[
%s
  ],
  "managed":true,
  "name":"%s",
  "overriddenProperties":[],
  "parent":{
    "name":"Objects",
    "path":"folders/Demo/Objects.yy",
  },
  "parentObjectId":null,
  "persistent":%s,
  "physicsAngularDamping":0.1,
  "physicsDensity":0.5,
  "physicsFriction":0.2,
  "physicsGroup":1,
  "physicsKinematic":false,
  "physicsLinearDamping":0.1,
  "physicsObject":false,
  "physicsRestitution":0.1,
  "physicsSensor":false,
  "physicsShape":1,
  "physicsShapePoints":[],
  "physicsStartAwake":true,
  "properties":[],
  "resourceType":"GMObject",
  "resourceVersion":"2.0",
  "solid":false,
  "spriteId":null,
  "spriteMaskId":null,
  "visible":true,
}''' % (o, "\n".join(evs), o, "true" if o in PERSISTENT else "false"))
        names.append(o)
    return names


def gen_rooms():
    view = '    {"hborder":32,"hport":720,"hspeed":-1,"hview":720,"inherit":false,"objectId":null,"vborder":32,"visible":false,"vspeed":-1,"wport":1280,"wview":1280,"xport":0,"xview":0,"yport":0,"yview":0,},'
    for r, insts in ROOMS.items():
        tag = r.upper().replace("RM_", "")
        names = ["inst_%s_%d" % (tag, i) for i in range(len(insts))]
        order = "\n".join('    {"name":"%s","path":"rooms/%s/%s.yy",},' % (n, r, r) for n in names)
        il = "\n".join('        {"$GMRInstance":"v4","%%Name":"%s","colour":4294967295,"frozen":false,"hasCreationCode":false,"ignore":false,"imageIndex":0,"imageSpeed":1.0,"inheritCode":false,"inheritedItemId":null,"inheritItemSettings":false,"isDnd":false,"name":"%s","objectId":{"name":"%s","path":"objects/%s/%s.yy",},"properties":[],"resourceType":"GMRInstance","resourceVersion":"2.0","rotation":0.0,"scaleX":1.0,"scaleY":1.0,"x":0.0,"y":0.0,},' % (n, n, o, o, o) for n, o in zip(names, insts))
        write(os.path.join(G, "rooms", r, r + ".yy"), '''{
  "$GMRoom":"v1",
  "%%Name":"%s",
  "creationCodeFile":"",
  "inheritCode":false,
  "inheritCreationOrder":false,
  "inheritLayers":false,
  "instanceCreationOrder":[
%s
  ],
  "isDnd":false,
  "layers":[
    {"$GMRInstanceLayer":"","%%Name":"Instances","depth":0,"effectEnabled":true,"effectType":null,"gridX":32,"gridY":32,"hierarchyFrozen":false,"inheritLayerDepth":false,"inheritLayerSettings":false,"inheritSubLayers":true,"inheritVisibility":true,"instances":[
%s
      ],"layers":[],"name":"Instances","properties":[],"resourceType":"GMRInstanceLayer","resourceVersion":"2.0","userdefinedDepth":false,"visible":true,},
    {"$GMRBackgroundLayer":"","%%Name":"Background","animationFPS":30.0,"animationSpeedType":0,"colour":4280295456,"depth":100,"effectEnabled":true,"effectType":null,"gridX":32,"gridY":32,"hierarchyFrozen":false,"hspeed":0.0,"htiled":false,"inheritLayerDepth":false,"inheritLayerSettings":false,"inheritSubLayers":true,"inheritVisibility":true,"layers":[],"name":"Background","properties":[],"resourceType":"GMRBackgroundLayer","resourceVersion":"2.0","spriteId":null,"stretch":false,"userdefinedAnimFPS":false,"userdefinedDepth":false,"visible":true,"vspeed":0.0,"vtiled":false,"x":0,"y":0,},
  ],
  "name":"%s",
  "parent":{
    "name":"Rooms",
    "path":"folders/Demo/Rooms.yy",
  },
  "parentRoom":null,
  "physicsSettings":{
    "inheritPhysicsSettings":false,
    "PhysicsWorld":false,
    "PhysicsWorldGravityX":0.0,
    "PhysicsWorldGravityY":10.0,
    "PhysicsWorldPixToMetres":0.1,
  },
  "resourceType":"GMRoom",
  "resourceVersion":"2.0",
  "roomSettings":{
    "Height":720,
    "inheritRoomSettings":false,
    "persistent":false,
    "Width":1280,
  },
  "sequenceId":null,
  "views":[
%s
  ],
  "viewSettings":{
    "clearDisplayBuffer":true,
    "clearViewBackground":false,
    "enableViews":false,
    "inheritViewSettings":false,
  },
  "volume":1.0,
}''' % (r, order, il, r, "\n".join([view] * 8)))
    return list(ROOMS)


def gen_scripts():
    names = []
    for s in sorted(os.listdir(os.path.join(G, "scripts"))):
        if not os.path.exists(os.path.join(G, "scripts", s, s + ".gml")):
            continue
        folder = ("ExtensionCore", "folders/ExtensionCore.yy") if s in CORE_SCRIPTS else \
                 ("GMWhisper", "folders/GMWhisper.yy") if s in EXT_SCRIPTS else ("Scripts", "folders/Demo/Scripts.yy")
        write(os.path.join(G, "scripts", s, s + ".yy"), '''{
  "$GMScript":"v1",
  "%%Name":"%s",
  "isCompatibility":false,
  "isDnD":false,
  "name":"%s",
  "parent":{"name":"%s","path":"%s",},
  "resourceType":"GMScript",
  "resourceVersion":"2.0",
}''' % (s, s, folder[0], folder[1]))
        names.append(s)
    return names


def gen_shaders():
    names = []
    for s in sorted(os.listdir(os.path.join(G, "shaders"))):
        write(os.path.join(G, "shaders", s, s + ".yy"), '''{
  "$GMShader":"",
  "%%Name":"%s",
  "name":"%s",
  "parent":{"name":"Scripts","path":"folders/Demo/Scripts.yy",},
  "resourceType":"GMShader",
  "resourceVersion":"2.0",
  "type":1,
}''' % (s, s))
        names.append(s)
    return names


def guid(*parts):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, "GMWhisper/" + "/".join(parts)))


def gen_sprites():
    """sprites/<name>/<name>.png -> a one-frame sprite (the PNG is copied to GameMaker's frame and layer files)."""
    names = []
    d0 = os.path.join(G, "sprites")
    if not os.path.isdir(d0):
        return names
    with open(os.path.join(ROOT, "tools", "templates", "sprite.yy.template"), encoding="utf-8") as f:
        template = f.read()
    for s in sorted(os.listdir(d0)):
        src = os.path.join(ROOT, "tools", "art", s + ".png")
        if not os.path.exists(src):
            continue
        data = open(src, "rb").read()
        w, h = struct.unpack(">II", data[16:24])
        frame, layer, key = guid(s, "frame"), guid(s, "layer"), guid(s, "key")
        d = os.path.join(d0, s)
        for p in (os.path.join(d, frame + ".png"), os.path.join(d, "layers", frame, layer + ".png")):
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, "wb") as f:
                f.write(data)
        t = template
        for a, b in (("@NAME@", s), ("@FRAME@", frame), ("@LAYER@", layer), ("@KEY@", key), ("@W1@", str(w - 1)), ("@H1@", str(h - 1)), ("@W@", str(w)), ("@H@", str(h))):
            t = t.replace(a, b)
        write(os.path.join(d, s + ".yy"), t)
        names.append(s)
    return names


def inject(name):
    p = os.path.join(ROOT, "tools", "templates", name)
    return open(p, encoding="utf-8").read().replace("\r", "") if os.path.exists(p) else ""


def proxies(files):
    return [{"$GMProxyFile": "", "%Name": n, "name": n, "resourceType": "GMProxyFile", "resourceVersion": "2.0", "TargetMask": m} for n, m in files]


def gen_extension():
    path = os.path.join(G, "extensions", "GMWhisper", "GMWhisper.yy")
    if not os.path.exists(path):
        path_in = os.path.join(ROOT, "tools", "templates", "GMWhisper.yy.template")
    else:
        path_in = path
    ext = loads_yy(open(path_in, encoding="utf-8").read())
    native = [f for f in ext["files"] if f["filename"] == "GMWhisper.ext"][0]
    native["final"] = "whisper_shutdown"  # when the game ends
    native["ProxyFiles"] = proxies(PROXIES)
    ext["files"] = [native]
    ext["description"] = "Turns speech into text on the player's device, offline, with whisper.cpp"
    ext["html5Props"] = True
    ext["androidcodeinjection"] = inject("android_injection.txt")
    # iOS closes an app that opens the microphone without this sentence (WhisperMicrophone): games change it to fit
    ext["ioscodeinjection"] = inject("ios_injection.txt")
    ext["hasConvertedCodeInjection"] = True
    ext["iosThirdPartyFrameworkEntries"] = frameworks("GMWhisper.xcframework")
    write(path, dumps_yy(ext) + "\n")

    return len(native["functions"])


def frameworks(name):
    """A static library in an .xcframework: linked, not embedded"""
    return [{"$GMExtensionFrameworkEntry": "", "%Name": name, "embed": 0, "name": name, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0", "weakReference": False}]


def copy_mask(folder):
    """What only browsers need goes into HTML5 exports only (bit 5)"""
    return 32 if folder.startswith("datafiles/whisper/web") else -1


def main():
    objs = gen_objects()
    rooms = gen_rooms()
    scripts = gen_scripts()
    sprites = gen_sprites()
    nfun = gen_extension()
    res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMWhisper", "extensions/GMWhisper/GMWhisper.yy")]
    res += [(s, "scripts/%s/%s.yy" % (s, s)) for s in scripts]
    res += [(s, "shaders/%s/%s.yy" % (s, s)) for s in gen_shaders()]
    res += [(s, "sprites/%s/%s.yy" % (s, s)) for s in sprites]
    res += [(f, "fonts/%s/%s.yy" % (f, f)) for f in sorted(os.listdir(os.path.join(G, "fonts")))]  # tools/make_fonts.py
    res += [(o, "objects/%s/%s.yy" % (o, o)) for o in objs]
    res += [(r, "rooms/%s/%s.yy" % (r, r)) for r in rooms]
    inc = []
    dd = os.path.join(G, "datafiles")
    for base, _dirs, files in os.walk(dd):
        for f in sorted(files):
            rel = os.path.relpath(base, G).replace("\\", "/")
            inc.append((f, rel))
    inc.sort(key=lambda x: (x[1], x[0]))
    folders = [("ExtensionCore", "folders/ExtensionCore.yy"), ("GMWhisper", "folders/GMWhisper.yy"), ("Demo", "folders/Demo.yy"),
               ("Objects", "folders/Demo/Objects.yy"), ("Rooms", "folders/Demo/Rooms.yy"), ("Scripts", "folders/Demo/Scripts.yy"),
               ("Sprites", "folders/Demo/Sprites.yy"), ("Fonts", "folders/Demo/Fonts.yy")]
    yyp = '''{
  "$GMProject":"v1",
  "%%Name":"GMWhisper",
  "AudioGroups":[
    {"$GMAudioGroup":"v1","%%Name":"audiogroup_default","exportDir":"","name":"audiogroup_default","resourceType":"GMAudioGroup","resourceVersion":"2.0","targets":-1,},
  ],
  "configs":{"children":[{"children":[],"name":"Autotest",},],"name":"Default",},
  "defaultScriptType":0,
  "Folders":[
%s
  ],
  "ForcedPrefabProjectReferences":[],
  "IncludedFiles":[
%s
  ],
  "isEcma":false,
  "LibraryEmitters":[],
  "MetaData":{
    "IDEVersion":"2024.14.4.222",
  },
  "name":"GMWhisper",
  "resources":[
%s
  ],
  "resourceType":"GMProject",
  "resourceVersion":"2.0",
  "RoomOrderNodes":[
%s
  ],
  "templateType":"game",
  "TextureGroups":[
    {"$GMTextureGroup":"","%%Name":"Default","autocrop":true,"border":2,"compressFormat":"bz2","customOptions":"","directory":"","groupParent":null,"isScaled":true,"loadType":"default","mipsToGenerate":0,"name":"Default","resourceType":"GMTextureGroup","resourceVersion":"2.0","targets":-1,},
  ],
}''' % ("\n".join('    {"$GMFolder":"","%%Name":"%s","folderPath":"%s","name":"%s","resourceType":"GMFolder","resourceVersion":"2.0",},' % (n, p, n) for n, p in folders),
        "\n".join('    {"$GMIncludedFile":"","%%Name":"%s","CopyToMask":%d,"filePath":"%s","name":"%s","resourceType":"GMIncludedFile","resourceVersion":"2.0",},' % (f, copy_mask(p), p, f) for f, p in inc),
        "\n".join('    {"id":{"name":"%s","path":"%s",},},' % (n, p) for n, p in res),
        "\n".join('    {"roomId":{"name":"%s","path":"rooms/%s/%s.yy",},},' % (r, r, r) for r in rooms))
    write(os.path.join(G, "GMWhisper.yyp"), yyp)
    print("ok: %d resources, %d included files, %d extension functions" % (len(res), len(inc), nfun))


if __name__ == "__main__":
    main()

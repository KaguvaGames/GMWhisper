"""Turns a COPY of the demo project into a build for a real phone and a person: adds whisper/phone_mic.txt, so the demo
starts with the microphone page (a person says two things) and stays silent, then runs its self-test.
    python tools/phone_mic.py <copy of source/GMWhisper_gml>
Never run it on the repository's own project folder."""
import os, sys
G = os.path.abspath(sys.argv[1])
if os.path.samefile(G, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "source", "GMWhisper_gml")):
    sys.exit("phone_mic.py: give it a copy of the project, not the project itself")
with open(os.path.join(G, "datafiles", "whisper", "phone_mic.txt"), "w", newline="\n") as f:
    f.write("A person tries the microphone before the self-test.\n")
yyp = os.path.join(G, "GMWhisper.yyp")
t = open(yyp, encoding="utf-8").read()
if "phone_mic.txt" not in t:
    a = '  "IncludedFiles":[\n'
    if a not in t: sys.exit("phone_mic.py: no IncludedFiles list in " + yyp)
    t = t.replace(a, a + '    {"$GMIncludedFile":"","%Name":"phone_mic.txt","CopyToMask":-1,"filePath":"datafiles/whisper","name":"phone_mic.txt","resourceType":"GMIncludedFile","resourceVersion":"2.0",},\n', 1)
    open(yyp, "w", encoding="utf-8", newline="\n").write(t)
print("phone_mic.py: ready,", G)

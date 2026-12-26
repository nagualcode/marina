#!/usr/bin/env python3
"""Diz ao motor o que ele não precisa trazer: as classes que o jogo não usa (menos para baixar, menos memória, começa antes).

    perfil.py projeto saida.json          escreve o perfil de compilação (build_profile) para este projeto
    perfil.py --api extension_api.json    refaz classes.json (só quando a versão do Godot muda: godot --headless --dump-extension-api)

Uma classe fica quando o nome dela aparece em qualquer script, cena, recurso ou no código em C++, quando é mãe de uma que
fica, ou quando é o que um método usado pelo jogo recebe ou devolve. Só saem nós e recursos: servidores e o resto ficam.
É refeito a cada compilação, então quem usar uma classe nova não precisa fazer nada (o motor é compilado de novo)."""
import json, os, re, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
# o que o motor procura pelo nome, ou que quebra se faltar (a mesma lista do editor do Godot, e o que as telas criam sozinhas)
SEMPRE_COM_FILHAS = ["Font", "InputEvent", "ShaderInclude", "StyleBox", "Window"]
SEMPRE = """SceneTree Node Viewport SubViewport World2D World3D Environment Sky Theme PackedScene Resource Script GDScript GDExtension
Texture Texture2D ImageTexture CompressedTexture2D PlaceholderTexture2D PortableCompressedTexture2D ViewportTexture AtlasTexture DrawableTexture2D Image
Mesh ArrayMesh PlaceholderMesh MultiMesh Material ShaderMaterial StandardMaterial3D BaseMaterial3D PlaceholderMaterial CanvasItemMaterial Shader
AudioBusLayout AudioStream AudioStreamPlayback AudioStreamWAV AudioStreamOggVorbis OggPacketSequence AudioStreamPolyphonic
Animation AnimationLibrary JSON Translation Shortcut InputEventShortcut LabelSettings Curve Gradient
CanvasLayer CanvasItem Control Label Button BaseButton Timer HTTPRequest MissingNode MissingResource InstancePlaceholder""".split()
OPCOES = {  # o que se desliga inteiro quando nenhuma destas é usada
    "disable_navigation_2d": ["NavigationAgent2D", "NavigationLink2D", "NavigationObstacle2D", "NavigationPolygon", "NavigationRegion2D"],
    "disable_navigation_3d": ["NavigationAgent3D", "NavigationLink3D", "NavigationObstacle3D", "NavigationMesh", "NavigationRegion3D"],
    "disable_physics_2d": ["CollisionObject2D", "CollisionPolygon2D", "CollisionShape2D", "Joint2D", "ShapeCast2D", "RayCast2D", "TouchScreenButton", "PhysicsServer2D", "Shape2D"],
    "disable_physics_3d": ["CollisionObject3D", "CollisionPolygon3D", "CollisionShape3D", "Joint3D", "ShapeCast3D", "RayCast3D", "SpringArm3D", "SoftBody3D", "PhysicsServer3D", "Shape3D", "VehicleBody3D"],
    "disable_xr": ["XRNode3D", "XROrigin3D", "XRInterface", "XRServer", "XRPose"],
}
PULA = {".git", ".godot", "html", "publish_assets", "builds", "screenshots", "docs", "gerado", "obj"}
TEXTOS = (".gd", ".tscn", ".tres", ".godot", ".cfg", ".cpp", ".hpp", ".h", ".gdextension")


def refaz_api(origem):
    api = json.load(open(origem, encoding="utf-8"))
    nucleo = {c["name"]: c for c in api["classes"] if c["api_type"] == "core"}
    def tipos(t):
        t = re.sub(r"^(typedarray|enum|bitfield|typeddictionary)::", "", t or "")
        return [p for p in re.split(r"[^A-Za-z0-9_]+", t) if p in nucleo]
    fora = {}
    for n, c in sorted(nucleo.items()):
        m = {}
        for f in c.get("methods", []):
            L = tipos(f.get("return_value", {}).get("type"))
            for a in f.get("arguments", []):
                L += tipos(a["type"])
            L = sorted(set(L) - {n})
            if L:
                m[f["name"]] = L
        for p in c.get("properties", []):
            L = sorted(set(tipos(p["type"])) - {n})
            if L:
                m[p["name"]] = L
        fora[n] = [c.get("inherits", ""), m]
    with open(os.path.join(AQUI, "classes.json"), "w", encoding="utf-8") as f:
        f.write("{\n" + ",\n".join('"%s":%s' % (n, json.dumps(v, separators=(",", ":"))) for n, v in fora.items()) + "\n}\n")


def palavras(projeto):
    achadas = set()
    for r, ds, fs in os.walk(projeto):
        ds[:] = [d for d in ds if d not in PULA]
        for f in fs:
            c = os.path.join(r, f)
            if f.endswith(TEXTOS):
                achadas.update(re.findall(r"[A-Za-z_][A-Za-z0-9_]*", open(c, encoding="utf-8", errors="replace").read()))
            elif f.endswith(".import"):
                achadas.update(re.findall(r'^type="(\w+)"', open(c, encoding="utf-8").read(), re.M))
            elif f.endswith((".res", ".scn")):
                b = open(c, "rb").read()
                if b[:4] == b"RSCC":
                    b = descomprime(b)
                achadas.update(p.decode() for p in re.findall(rb"[A-Za-z_][A-Za-z0-9_]{3,}", b[:200000] + b[-200000:]))
    return achadas


def descomprime(b):
    """Um recurso guardado em blocos (RSCC, zstd)."""
    import struct
    import zstandard
    modo, bloco, total = struct.unpack("<III", b[4:16])
    n = total // bloco + 1
    tamanhos = struct.unpack("<%dI" % n, b[16:16 + 4 * n])
    p = 16 + 4 * n
    fora = b""
    for t in tamanhos:
        fora += zstandard.ZstdDecompressor().decompress(b[p:p + t], max_output_size=bloco)
        p += t
    return fora


def perfil(projeto):
    classes = json.load(open(os.path.join(AQUI, "classes.json"), encoding="utf-8"))
    ditas = palavras(projeto)
    def filhas(n):
        return [c for c in classes if n in maes(c)]
    def maes(c):
        L = []
        while c:
            L.append(c)
            c = classes[c][0] if c in classes else ""
        return L
    fila = [c for c in classes if c in ditas] + [c for c in SEMPRE if c in classes]
    for c in SEMPRE_COM_FILHAS:
        fila += filhas(c)
    ficam = set()
    while fila:
        c = fila.pop()
        if c in ficam or c not in classes:
            continue
        ficam.add(c)
        fila.append(classes[c][0])
        for m, tipos in classes[c][1].items():
            if m in ditas:
                fila += tipos
    saem = [c for c in classes if c not in ficam and c not in ("Node", "Resource") and ("Node" in maes(c) or "Resource" in maes(c))]
    # quando a mãe sai, as filhas saem com ela
    saem = sorted(c for c in saem if classes[c][0] in ficam)
    opcoes = {o: True for o, L in OPCOES.items() if not any(c in ficam and c in ditas for c in L)}
    return {"type": "build_profile", "disabled_build_options": opcoes, "disabled_classes": saem}, ficam, classes


if __name__ == "__main__":
    if sys.argv[1] == "--api":
        refaz_api(sys.argv[2])
    else:
        p, ficam, classes = perfil(sys.argv[1])
        with open(sys.argv[2], "w", encoding="utf-8") as f:
            json.dump(p, f, indent=1, sort_keys=True)
        print("ficam %d de %d classes; desligado inteiro: %s" % (len(ficam), len(classes), ", ".join(sorted(p["disabled_build_options"]))))

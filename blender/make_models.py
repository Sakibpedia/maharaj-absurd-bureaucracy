"""Generate low-poly GLB models for Absurd Bureaucracy 3D.
Run: blender --background --python blender/make_models.py
"""
import bpy, math, os
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "models")
os.makedirs(OUT, exist_ok=True)


def reset():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.materials):
        bpy.data.materials.remove(m)


def material(name, color, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = 0.7
    return m


def apply(obj, mat, loc=(0, 0, 0), scale=(1, 1, 1), rot=(0, 0, 0)):
    obj.location = loc
    obj.scale = scale
    obj.rotation_euler = rot
    obj.data.materials.append(mat)
    return obj


def named(obj, name):
    obj.name = name
    return obj


def box(mat, loc, scale, name="box"):
    bpy.ops.mesh.primitive_cube_add(size=1)
    return named(apply(bpy.context.object, mat, loc, scale), name)


def cyl(mat, loc, radius, depth, name="cyl", verts=12):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth)
    return named(apply(bpy.context.object, mat, loc, (1, 1, 1)), name)


def cone(mat, loc, radius, depth, name="cone", verts=4):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=radius, radius2=0, depth=depth)
    return named(apply(bpy.context.object, mat, loc, (1, 1, 1)), name)


def sphere(mat, loc, radius, name="head"):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=radius)
    return named(apply(bpy.context.object, mat, loc, (1, 1, 1)), name)


def export(name):
    bpy.ops.object.select_all(action='SELECT')
    path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=False,
                             export_apply=True)
    print("MODEL", path, os.path.getsize(path))


def humanoid(name, body_color, accent, crown=False, prop=None, dupatta=False):
    reset()
    body = material("body", body_color)
    acc = material("accent", accent)
    skin = material("skin", (0.82, 0.62, 0.45))
    box(body, (0, 0, 0.75), (0.55, 0.3, 0.95), "torso")
    sphere(skin, (0, 0, 1.5), 0.24, "head")
    box(acc, (0, 0, 1.72), (0.5, 0.32, 0.12), "hair")
    cyl(body, (-0.16, 0, 0.22), 0.09, 0.5, "legL")
    cyl(body, (0.16, 0, 0.22), 0.09, 0.5, "legR")
    cyl(body, (-0.38, 0, 0.85), 0.075, 0.6, "armL").rotation_euler[1] = 0.25
    cyl(body, (0.38, 0, 0.85), 0.075, 0.6, "armR").rotation_euler[1] = -0.25
    if crown:
        cone(acc, (0, 0, 1.95), 0.3, 0.3, "crown")
    if prop == "ledger":
        box(acc, (0.42, -0.2, 0.8), (0.28, 0.06, 0.36), "ledger")
        cyl(material("gold", (0.9, 0.7, 0.2)), (0.42, -0.2, 1.05), 0.1, 0.03, "coin")
    if prop == "mic":
        cyl(acc, (0.42, -0.18, 1.0), 0.04, 0.35, "mic")
    if dupatta:
        box(acc, (0, 0.22, 1.0), (0.6, 0.04, 0.9), "dupatta")
    export(name)


def main():
    humanoid("king", (0.35, 0.12, 0.16), (0.95, 0.75, 0.25), crown=True, prop="sword")
    humanoid("citizen", (0.45, 0.42, 0.38), (0.3, 0.35, 0.4))
    humanoid("tax_collector", (0.12, 0.3, 0.45), (0.9, 0.75, 0.3), prop="ledger")
    humanoid("comedian", (0.3, 0.2, 0.4), (0.9, 0.5, 0.2), prop="mic")
    humanoid("bhabhi", (0.5, 0.2, 0.35), (0.95, 0.8, 0.4), dupatta=True)

    reset()
    stone = material("stone", (0.62, 0.56, 0.45))
    gold = material("gold", (0.9, 0.7, 0.25), 0.4)
    red = material("red", (0.55, 0.12, 0.12))
    box(stone, (0, 0, 0.6), (4, 3, 1.2), "base")
    for x in (-1.6, 1.6):
        for y in (-1.1, 1.1):
            cyl(gold, (x, y, 1.8), 0.16, 1.3, "column")
    box(gold, (0, 0, 2.5), (4.4, 3.4, 0.2), "roof")
    cone(red, (0, 0, 3.0), 1.5, 0.9, "dome", verts=12)
    box(red, (0, -1.52, 0.75), (0.9, 0.08, 1.5), "door")
    export("palace")

    reset()
    wall = material("wall", (0.6, 0.52, 0.42))
    roof = material("roof", (0.4, 0.18, 0.15))
    box(wall, (0, 0, 0.8), (2.2, 1.8, 1.6), "house")
    cone(roof, (0, 0, 2.0), 1.7, 0.9, "roof", verts=4).rotation_euler[2] = math.pi / 4
    box(roof, (0, -0.92, 0.6), (0.5, 0.06, 1.0), "door")
    export("house")

    reset()
    pole = material("pole", (0.5, 0.45, 0.35))
    cloth = material("cloth", (0.85, 0.2, 0.15))
    cyl(pole, (0, 0, 1.5), 0.05, 3.0, "pole")
    box(cloth, (0.5, 0, 2.6), (1.0, 0.05, 0.6), "flag")
    export("flag")

    reset()
    wood = material("wood", (0.45, 0.3, 0.15))
    steel = material("steel", (0.7, 0.72, 0.75), 0.4)
    cyl(wood, (0, 0, 0), 0.025, 1.0, "shaft").rotation_euler[1] = math.pi / 2
    cone(steel, (0.55, 0, 0), 0.07, 0.2, "tip", verts=6).rotation_euler[1] = math.pi / 2
    export("arrow")

    reset()
    road = material("road", (0.16, 0.17, 0.18))
    line = material("line", (0.9, 0.8, 0.35))
    box(road, (0, 0, 0.05), (8, 2.2, 0.1), "road")
    for x in (-3, -1, 1, 3):
        box(line, (x, 0, 0.11), (0.5, 0.06, 0.02), "mark")
    export("highway")

    reset()
    desk = material("desk", (0.4, 0.25, 0.15))
    paper = material("paper", (0.95, 0.93, 0.85))
    box(desk, (0, 0, 0.5), (1.6, 0.8, 1.0), "desk")
    box(paper, (0, 0, 1.03), (0.7, 0.5, 0.03), "constitution")
    export("desk")


if __name__ == "__main__":
    main()

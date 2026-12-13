#!/usr/bin/env python3
"""Generate an original, detailed articulated heavy truck GLB for TIGER CITY.
All geometry is procedural and authored in this repository; no third-party mesh is copied.
"""
import math, os
import numpy as np
import trimesh
from trimesh.visual.material import PBRMaterial
from trimesh.visual.texture import TextureVisuals

scene = trimesh.Scene()
def material(name, rgba, metallic=0.0, rough=0.5):
    return PBRMaterial(name=name, baseColorFactor=rgba, metallicFactor=metallic, roughnessFactor=rough)
# Restrained automotive PBR values: painted metal stays satin rather than
# mirror-like, the trailer reads as painted aluminium, and rubber remains matte.
blue=material("Satin deep-blue cab paint",[32,74,105,255],.28,.38)
silver=material("Painted aluminium trailer panels",[176,184,188,255],.22,.48)
rubber=material("Commercial tyre rubber",[22,24,26,255],.0,.96)
glass=material("Tinted laminated safety glass",[35,78,94,225],.12,.24)
chrome=material("Brushed stainless steel",[174,184,190,255],.62,.30)
black=material("Graphite chassis and trim",[34,39,43,255],.08,.72)
white=material("LED headlamps",[245,244,220,255],.15,.18)
red=material("Red rear lamps",[190,20,14,255],.15,.25)
amber=material("Amber marker lamps",[255,142,18,255],.12,.3)
def add(mesh, mat, name, pos=(0,0,0)):
    mesh.apply_translation(pos); mesh.visual=TextureVisuals(material=mat)
    scene.add_geometry(mesh,geom_name=name,node_name=name)
def box(name, size, pos, mat):
    add(trimesh.creation.box(extents=size),mat,name,pos)
def cyl(name,r,h,pos,mat,axis="x",n=40):
    m=trimesh.creation.cylinder(radius=r,height=h,sections=n)
    if axis=="x": m.apply_transform(trimesh.transformations.rotation_matrix(math.pi/2,[0,1,0]))
    elif axis=="y": m.apply_transform(trimesh.transformations.rotation_matrix(math.pi/2,[1,0,0]))
    add(m,mat,name,pos)
def beam(name,a,b,r,mat):
    add(trimesh.creation.cylinder(radius=r,segment=np.array([a,b]),sections=12),mat,name)
# Twin chassis rails and crossmembers
for x in [-.78,.78]: box("Ladder chassis rail",(.16,.34,9.4),(x,.86,.1),black)
for z in [-3.8,-2.2,-.2,1.8,3.8,4.8]: box("Chassis crossmember",(1.85,.16,.18),(0,.82,z),black)
# Cab structure, bonnet and roof
box("Cab lower body",(2.35,1.15,2.25),(0,1.55,-3.2),blue)
box("Cab roof",(2.26,.18,1.86),(0,3.08,-3.28),blue)
box("Panoramic windscreen",(2.05,.92,.055),(0,2.55,-4.345),glass)
for x in [-1.17,1.17]:
    box("Driver side glazing",(.055,.86,1.28),(x,2.55,-3.28),glass)
    box("Cab quarter window",(.055,.70,.34),(x,2.52,-2.45),glass)
    box("Pressed door lower panel",(.035,.66,1.22),(x*1.012,1.62,-3.15),blue)
    box("Door handle",(.07,.045,.22),(x*1.04,2.02,-2.98),chrome)
    beam("Mirror arm",(x,2.7,-4.05),(x*1.42,2.82,-4.18),.045,black)
    box("Wing mirror",(.17,.48,.42),(x*1.48,2.82,-4.18),black)
    box("Mirror reflective glass",(.025,.34,.30),(x*1.57,2.82,-4.18),chrome)
for x in [-1.03,1.03]: box("Windscreen pillar",(.09,1.02,.12),(x,2.55,-4.36),blue)
for x in [-.58,.58]: beam("Wiper blade",(x-.25,2.05,-4.39),(x+.25,2.09,-4.39),.025,black)
# Front fascia, grille, bumper, headlights and indicators
box("Grille surround",(1.22,.58,.12),(0,1.62,-4.42),chrome)
for y in np.linspace(1.4,1.84,7): box("Grille slat",(1.08,.025,.035),(0,y,-4.50),black)
box("Heavy front bumper",(2.5,.22,.32),(0,.92,-4.47),chrome)
for x in [-.91,.91]:
    box("LED headlamp housing",(.42,.32,.12),(x,1.83,-4.46),black)
    box("LED projector lens",(.30,.20,.055),(x,1.84,-4.53),white)
    box("Amber front indicator",(.12,.20,.06),(x+(-.24 if x>0 else .24),1.82,-4.53),amber)
box("Front maker badge",(.34,.16,.045),(0,2.02,-4.55),chrome)
# Cab steps, tanks, exhaust and roof clearance lights
for x in [-1.22,1.22]:
    box("Cab access step",(.38,.12,.65),(x,1.02,-2.35),chrome)
    box("Diesel tank",(.34,.48,1.08),(x*.83,.95,-1.65),chrome)
    cyl("Vertical exhaust stack",.09,1.45,(x*.77,2.1,-1.98),chrome,"y",32)
for x in [-.86,-.43,0,.43,.86]: cyl("Cab roof marker",.075,.10,(x,3.22,-3.85),amber,"y",20)
# Fifth wheel and semi-trailer cargo body
box("Fifth wheel coupling plate",(1.45,.14,1.25),(0,1.18,-.65),chrome)
box("Trailer insulated cargo body",(2.48,2.55,6.7),(0,2.48,2.55),silver)
box("Trailer roof skin",(2.54,.12,6.78),(0,3.77,2.55),chrome)
box("Trailer deck",(2.58,.18,6.82),(0,1.18,2.55),black)
for x in [-1.255,1.255]:
    for y in np.linspace(1.48,3.55,15): box("Trailer pressed horizontal rib",(.045,.035,6.62),(x,y,2.55),chrome)
    for z in [-.72,1.15,3.05,5.78]: box("Trailer vertical reinforcement",(.07,2.42,.09),(x,2.5,z),chrome)
# Rear double doors, locking bars, hinges, tail lights and underrun bar
for x in [-.61,.61]:
    box("Rear cargo door",(1.18,2.42,.07),(x,2.49,5.92),silver)
    for y in [1.65,2.48,3.3]: box("Rear locking bar",(.045,.06,.10),(x,y,5.99),chrome)
    box("Rear hinge",(.10,.26,.10),(x,2.1,5.99),black)
    box("Rear tail lamp",(.20,.42,.10),(x,1.43,6.0),red)
box("Rear underrun protection",(2.4,.15,.20),(0,.72,5.98),chrome)
for x in [-1.25,1.25]: box("Trailer side impact guard",(.10,.22,2.25),(x,.88,2.05),chrome)
# Five axle pairs, detailed alloy rims, hub caps, lug nuts and tread blocks
for z in [-3.0,-1.55,3.35,4.45,5.25]:
    for x in [-1.32,1.32]:
        cyl("Heavy duty tyre",.57,.42,(x,.62,z),rubber,"x",64)
        outer=x+(0.225 if x>0 else -0.225)
        cyl("Alloy wheel rim",.365,.045,(outer,.62,z),chrome,"x",48)
        inner=x+(0.255 if x>0 else -0.255)
        cyl("Hub centre cap",.15,.055,(inner,.62,z),black,"x",32)
        for k in range(10):
            a=2*math.pi*k/10
            cyl("Wheel lug",.035,.065,(inner+(0.035 if x>0 else -0.035),.62+math.sin(a)*.265,z+math.cos(a)*.265),chrome,"x",12)
        for k in range(32):
            a=2*math.pi*k/32
            box("Tyre tread block",(.40,.065,.085),(x,.62+math.sin(a)*.535,z+math.cos(a)*.535),rubber)
# Mudguards, side reflectors and suspension components
for x in [-1.33,1.33]:
    for z in [3.9,5.0]:
        box("Wheel arch crown",(.56,.12,1.55),(x,1.23,z),black)
        box("Mudflap",(.08,.65,.10),(x,.95,z+.82),rubber)
    for z in np.linspace(-.55,5.45,9): box("Amber side reflector",(.035,.12,.20),(x,1.55,z),amber)
    for z in [-.45,5.55]: box("Red clearance lamp",(.06,.14,.18),(x,3.53,z),red)
for z in [3.35,4.45,5.25]:
    for x in [-.75,.75]:
        beam("Leaf spring",(x,.72,z-.42),(x,.72,z+.42),.055,chrome)
        box("Axle casing",(.16,.16,2.45),(x,.60,z),black)
for x in [-1.25,1.25]:
    for z in [-2.55,-2.15]: box("Perforated step insert",(.22,.025,.045),(x,1.09,z),black)
# Compress trailer length to preserve a 7.2 m road footprint without flattening cab height.
scene.apply_transform(np.diag([1.0,1.0,0.68,1.0]))
# Merge the 500+ authored details into one mesh per PBR material. This keeps
# the tyre tread, hardware and panel detail while avoiding hundreds of draw calls.
material_lookup = {m.name:m for m in [blue,silver,rubber,glass,chrome,black,white,red,amber]}
groups = {}
for geometry in scene.geometry.values():
    mat_name = geometry.visual.material.name
    groups.setdefault(mat_name, []).append(geometry)
optimized = trimesh.Scene()
for mat_name, meshes in groups.items():
    merged = trimesh.util.concatenate(meshes)
    merged.visual = TextureVisuals(material=material_lookup[mat_name])
    optimized.add_geometry(merged, geom_name=mat_name.replace(" ","_"), node_name=mat_name.replace(" ","_"))
out="assets/models/vehicles_hd/vehicle.truck.high_detail.glb"
os.makedirs(os.path.dirname(out),exist_ok=True)
optimized.export(out)
check=trimesh.load(out,force="scene")
assert len(check.geometry)>=8 and len(check.geometry)<=12 and os.path.getsize(out)>100000
print("Generated",out,"bytes=",os.path.getsize(out),"material_meshes=",len(check.geometry),"source_parts=",sum(len(v) for v in groups.values()),"bounds=",check.bounds.tolist())

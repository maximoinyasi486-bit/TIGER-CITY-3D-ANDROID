import bpy, math, os
from mathutils import Vector

# Legacy batch intentionally disabled: the catalogue now has five targeted, source-attributed replacements.
# This guard also prevents already-queued legacy workflow runs from generating 30 unrelated assets.
raise SystemExit("LEGACY_30_MODEL_GENERATION_DISABLED: use unique_five/ and the 77-entry validation workflow")

OUT = os.path.join(os.getcwd(), "assets", "models", "buildings_hd", "tiger_custom")
os.makedirs(OUT, exist_ok=True)

SPECS = {
"park_playground":("Playground", "park", (0.18,0.42,0.20), "play"),
"park_botanical":("Botanical Garden", "park", (0.20,0.43,0.25), "glasshouse"),
"park_fountain":("Fountain Plaza", "civic", (0.52,0.62,0.68), "fountain"),
"museum":("City Museum", "civic", (0.68,0.58,0.43), "museum"),
"leisure_cinema":("Cinema Complex", "civic", (0.32,0.35,0.43), "cinema"),
"leisure_aquarium":("Aquarium", "civic", (0.12,0.38,0.56), "aquarium"),
"leisure_mountain_resort":("Mountain Resort", "resort", (0.48,0.31,0.20), "resort"),
"education_library":("Public Library", "civic", (0.55,0.39,0.25), "library"),
"education_research":("Research Institute", "civic", (0.34,0.48,0.56), "research"),
"transport_bus_depot":("Bus Depot", "industrial", (0.35,0.48,0.53), "bus"),
"transport_metro":("Metro Station", "transit", (0.28,0.40,0.52), "metro"),
"transport_airport":("Regional Airport", "transit", (0.52,0.58,0.62), "regional_airport"),
"harbor":("Cargo Harbor", "port", (0.36,0.45,0.52), "harbor"),
"transport_tram_depot":("Tram Depot", "industrial", (0.48,0.52,0.54), "tram"),
"public_ambulance":("Ambulance Centre", "civic", (0.78,0.78,0.72), "ambulance"),
"public_disaster":("Disaster Response Centre", "civic", (0.48,0.54,0.57), "disaster"),
"public_courthouse":("Civic Courthouse", "civic", (0.70,0.63,0.50), "court"),
"waste":("Waste Collection Depot", "industrial", (0.42,0.48,0.36), "waste"),
"utilities_recycling":("Recycling Centre", "industrial", (0.24,0.48,0.35), "recycling"),
"port_container_terminal":("Container Terminal", "port", (0.40,0.48,0.54), "containers"),
"port_passenger_terminal":("Passenger Ferry Terminal", "port", (0.48,0.62,0.68), "ferry"),
"port_shipyard":("Shipyard and Dry Dock", "port", (0.38,0.45,0.49), "shipyard"),
"port_customs":("Port Customs House", "civic", (0.62,0.55,0.42), "customs"),
"port_fish_market":("Fish Market and Cold Store", "industrial", (0.45,0.56,0.60), "fish"),
"port_coast_guard":("Coast Guard Station", "port", (0.30,0.45,0.55), "coastguard"),
"school":("Primary School", "civic", (0.72,0.62,0.38), "primary_school"),
"education_secondary":("Secondary School", "civic", (0.32,0.48,0.66), "secondary_school"),
"education_college":("Technical College", "civic", (0.55,0.42,0.30), "technical_college"),
"university":("University Campus", "civic", (0.68,0.62,0.48), "university_campus"),
"utilities_incinerator":("Waste-to-Energy Incinerator", "industrial", (0.48,0.52,0.55), "incinerator")
}

def mat(name, color, metallic=0.0, rough=0.72):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF"); p.inputs["Base Color"].default_value=(*color,1)
    p.inputs["Metallic"].default_value=metallic; p.inputs["Roughness"].default_value=rough
    return m
concrete=mat("Warm architectural concrete",(0.58,0.57,0.52))
glass=mat("Blue low-e glazing",(0.10,0.28,0.38),0.35,0.22)
darkglass=mat("Deep reflective glazing",(0.035,0.09,0.13),0.45,0.18)
metal=mat("Brushed architectural metal",(0.30,0.34,0.36),0.72,0.3)
roofmat=mat("Roof membrane",(0.12,0.15,0.17),0.18,0.62)
white=mat("Warm white plaster",(0.78,0.76,0.68))
wood=mat("Timber",(0.32,0.19,0.10))
green=mat("Landscape foliage",(0.12,0.29,0.16))
grass=mat("Turf",(0.18,0.32,0.16))
water=mat("Water",(0.015,0.24,0.38),0.28,0.18)
red=mat("Safety vermilion",(0.72,0.12,0.07))
yellow=mat("Safety ochre",(0.86,0.55,0.08))
blue=mat("Transit blue",(0.08,0.25,0.45))
brick=mat("Terracotta masonry",(0.43,0.20,0.12))
paving=mat("Paving stone",(0.37,0.38,0.36))
def assign(o,m): o.data.materials.append(m); return o
def cube(n, loc, scale, m, bevel=0.08):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o=bpy.context.object; o.name=n; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); assign(o,m)
    if bevel:
        mod=o.modifiers.new("Soft architectural edges","BEVEL"); mod.width=bevel; mod.segments=2
        o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    return o
def cyl(n,loc,r,depth,m,verts=32):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc); o=bpy.context.object;o.name=n;assign(o,m)
    mod=o.modifiers.new("Edge highlights","BEVEL");mod.width=.035;mod.segments=2
    o.modifiers.new("Weighted normals","WEIGHTED_NORMAL");return o
def sphere(n,loc,scale,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=loc);o=bpy.context.object;o.name=n;o.scale=scale;assign(o,m)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);return o
def cone(n,loc,r1,r2,depth,m):
    bpy.ops.mesh.primitive_cone_add(vertices=32, radius1=r1,radius2=r2,depth=depth,location=loc);o=bpy.context.object;o.name=n;assign(o,m);return o
def beam(n,a,b,r,m):
    mid=(Vector(a)+Vector(b))/2; d=Vector(b)-Vector(a)
    bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=r,depth=d.length,location=mid);o=bpy.context.object;o.name=n;o.rotation_mode='QUATERNION';o.rotation_quaternion=d.to_track_quat('Z','Y');assign(o,m);return o
def tree(x,y,z=0):
    cyl("Landscape tree trunk",(x,y,z+1.0),.16,2.0,wood,12)
    sphere("Tree crown",(x,y,z+2.35),(.95,.85,1.05),green)
def window_band(x,y,z,w=1.0,h=1.2):
    cube("Inset glazed window",(x,y,z),(w,.055,h),darkglass,.025)
    cube("Window sill",(x,y-.045,z-h/2),(w+.12,.12,.09),metal,.02)
    cube("Window head",(x,y-.045,z+h/2),(w+.12,.12,.07),metal,.02)
def building_shell(floors=3,w=15,d=11,style="office"):
    cube("Raised foundation",(0,0,.35),(w+1,d+1,.7),paving,.16)
    cube("Main building mass",(0,0,1.0+floors*1.55/2),(w,d,floors*1.55),white,.14)
    for f in range(floors):
        z=1.0+f*1.55+.78
        for x in [-w*.36,-w*.12,w*.12,w*.36]:
            window_band(x,-d/2-.04,z,1.15,1.0)
        for x in [-w*.36,-w*.12,w*.12,w*.36]:
            window_band(x,d/2+.04,z,1.15,1.0)
        for y in [-d*.30,0,d*.30]:
            window_band(-w/2-.04,y,z,1.1,1.0);window_band(w/2+.04,y,z,1.1,1.0)
    cube("Roof parapet front",(0,-d/2,1+floors*1.55+.28),(w,.22,.55),concrete)
    cube("Roof parapet rear",(0,d/2,1+floors*1.55+.28),(w,.22,.55),concrete)
    cube("Roof parapet left",(-w/2,0,1+floors*1.55+.28),(.22,d,.55),concrete)
    cube("Roof parapet right",(w/2,0,1+floors*1.55+.28),(.22,d,.55),concrete)
    cube("Entrance canopy",(0,-d/2-.9,2.6),(5,1.8,.22),metal)
    for x in [-2.1,2.1]: cyl("Canopy column",(x,-d/2-1.45,1.45),.13,2.3,metal,16)
    cube("Glazed entrance",(0,-d/2-.08,1.75),(2.3,.08,2.3),glass,.02)
    cube("Roof plant screen",(w*.28,0,1+floors*1.55+.75),(3,2,.8),roofmat)
def pavilion():
    cyl("Pavilion plinth",(0,0,.28),8,.55,paving,64)
    for x in [-5,0,5]:
        for y in [-3.5,3.5]: cyl("Pavilion column",(x,y,2.3),.22,4.1,white,20)
    cube("Pavilion roof",(0,0,4.5),(12,9,.5),roofmat,.2)
    for x in [-4,4]: cube("Timber bench",(x,0,.85),(2.8,.55,.45),wood)
def generate(kind):
    name,group,color,feature=SPECS[kind]
    # Keep each asset as a separately named architectural scene with a unique silhouette.
    if feature in ("play","glasshouse","fountain"):
        cube("Landscape plinth",(0,0,-.05),(22,18,.35),grass,.1)
        if feature=="play":
            for x in [-6,0,6]:
                cyl("Play structure post",(x,0,1.8),.14,3.6,metal,16)
            cube("Climbing platform",(0,0,3.2),(7,4,.45),wood)
            for x in [-7,7]: beam("Slide",(x,-1,3.0),(x,-5,.25),.18,red)
            for x in [-4,4]: beam("Swing frame",(x,4,.3),(x,4,3.8),.16,blue)
            beam("Swing top bar",(-4,4,3.8),(4,4,3.8),.14,metal)
            for x in [-2,2]:
                beam("Swing chain",(x,4,3.7),(x,4,1.4),.035,metal);cube("Swing seat",(x,4,1.35),(1.2,.35,.15),yellow)
            for x in [-8,8]:
                for y in [-6,6]: tree(x,y)
        elif feature=="glasshouse":
            cube("Botanical conservatory base",(0,0,.5),(13,9,1),paving)
            for x in [-6,6]:
                for y in [-4,4]: beam("Greenhouse frame",(x,y,.9),(x,y,6),.10,metal)
            for x in range(-5,6,2): beam("Glazed roof ribs",(x,-4,5.5),(x,0,8),.09,metal);beam("Glazed roof ribs",(x,0,8),(x,4,5.5),.09,metal)
            cube("Glasshouse glazing",(0,-4,3.3),(11,.06,4.7),glass,.01);cube("Glasshouse glazing",(0,4,3.3),(11,.06,4.7),glass,.01)
            for x in [-4,0,4]:
                for y in [-2,2]: cyl("Botanical planter",(x,y,.9),.85,.55,wood);sphere("Specimen shrub",(x,y,2),(.8,.8,1.25),green)
        else:
            cyl("Fountain basin",(0,0,.7),5.8,1.0,white,64);cyl("Water pool",(0,0,1.23),5.35,.08,water,64)
            for r,z in [(2.7,1.6),(1.5,2.1),(.65,2.7)]: cyl("Stepped fountain",(0,0,z),r,.35,concrete,48)
            cyl("Central fountain column",(0,0,3.4),.32,1.6,white,24);sphere("Fountain crown",(0,0,4.3),(.5,.5,.65),metal)
            for a in range(0,360,45):
                x,y=8*math.cos(math.radians(a)),7*math.sin(math.radians(a));tree(x,y)
    elif feature=="resort":
        cube("Resort terrace",(0,0,.2),(22,18,.4),paving)
        building_shell(3,13,9)
        for x in [-8,8]:
            for y in [-6,6]: tree(x,y)
        cube("Balcony deck",(0,-5,3),(15,2,.3),wood)
        for x in range(-6,7,2): cyl("Balcony baluster",(x,-5.8,3.55),.045,1.1,metal,12)
        cone("Pitched alpine roof",(0,0,7.2),8.8,0,3.8,roofmat)
    elif feature in ("harbor","containers","shipyard","ferry","coastguard","customs","fish"):
        cube("Harbor quay",(0,0,-.05),(24,18,.65),paving)
        cube("Quay coping",(0,-8,.4),(24,.5,.55),concrete)
        if feature=="containers":
            for row in range(3):
                for col in range(4):
                    cube("ISO freight container",( -8+col*5.2, -4+row*4.0,1.35),(4.8,3.6,2.7),[red,blue,yellow,green][(row+col)%4],.12)
                    for z in range(8): cube("Container corrugation",(-10.35+col*5.2+z*.62,-5.84+row*4,1.35),(0.045,.06,2.45),metal,.01)
            for x in [-9,9]: beam("Gantry crane leg",(x,4,.4),(x,4,12),.25,red)
            beam("Gantry crane boom",(-9,4,12),(9,4,12),.3,red);beam("Crane trolley", (0,4,12),(0,4,5),.12,metal)
        elif feature=="shipyard":
            cube("Dry dock basin",(0,0,.1),(15,10,.35),water)
            for x in [-8,8]: cube("Dry dock retaining wall",(x,0,1.2),(.7,12,2.4),concrete)
            cube("Ship keel support",(0,0,1),(2,8,1.3),yellow)
            for x in [-10,10]: beam("Shipyard crane mast",(x,2,.4),(x,2,13),.28,metal)
            beam("Shipyard crane boom",(-10,2,13),(10,2,13),.35,metal)
            cube("Workshop hall",(0,7,3),(10,5,6),white)
            for x in [-3,0,3]: cube("Workshop roller door",(x,4.45,2.1),(2.5,.08,3.4),roofmat)
        elif feature=="ferry":
            building_shell(2,16,8)
            cube("Passenger boarding bridge",(0,-8,3),(4,6,.5),metal)
            for x in [-1.7,1.7]: beam("Boarding bridge support",(x,-10,.5),(x,-10,3),.1,metal)
            cube("Floating pontoon",(0,-13,.25),(13,4,.6),wood)
        elif feature=="coastguard":
            building_shell(3,12,9)
            cube("Watch tower base",(4,2,5),(4,4,8),white)
            cube("Watch room glazing",(4,-.1,8),(3.8,.08,2.1),glass)
            cube("Watch tower roof",(4,2,9.2),(4.5,4.5,.35),red)
            cyl("Antenna mast",(4,2,11.2),.08,4,metal,16)
        elif feature=="customs":
            building_shell(2,14,9)
            for x in [-5,5]: cyl("Inspection canopy column",(x,-7,2.2),.15,4.2,metal,16)
            cube("Inspection canopy",(0,-7,4.2),(15,3,.35),metal)
            for x in [-4,0,4]: cube("Inspection lane booth",(x,-10,1.5),(2,2,3),white)
        elif feature=="fish":
            building_shell(2,14,9)
            cube("Cold store insulated hall",(0,6,2.8),(9,5,5.6),white)
            for x in [-3,0,3]: cube("Cold-room loading door",(x,3.45,2),(2.4,.08,3.2),blue)
            for x in [-5,5]: cube("Fish market awning",(x,-7,3),(4,2,.25),yellow)
        else:
            building_shell(2,13,9)
            for x in [-8,8]:
                cyl("Mooring bollard",(x,-8,.8),.28,1.2,metal,16)
            cube("Cargo handling shed",(0,7,3),(9,5,6),roofmat)
    elif feature in ("bus","tram"):
        cube("Depot apron",(0,0,.05),(24,20,.3),paving)
        cube("Maintenance hall",(0,4,4),(17,10,8),white)
        for x in [-6,-2,2,6]: cube("Vehicle service bay",(x,-1,3),(3.2,.12,5),darkglass)
        for x in [-6,-2,2,6]: cube("Roller shutter",(x,-1.15,2),(2.8,.08,3.6),metal)
        for x in [-8,8]: cube("Canopy column",(x,-8,3),(.3,.3,6),metal)
        cube("Passenger bus canopy",(0,-8,6),(18,6,.35),roofmat)
        if feature=="tram":
            cube("Track inspection pit",(0,10,.1),(17,2,.25),roofmat)
            for x in [-5,0,5]: beam("Overhead catenary mast",(x,10,.3),(x,10,9),.1,metal)
            beam("Catenary wire",(-7,10,8),(7,10,8),.035,metal)
        else:
            for x in [-7,-2,3,8]: cube("Bus wash lane",(x,10,1),(2.5,4,.25),blue)
    elif feature in ("metro","regional_airport"):
        cube("Transport forecourt",(0,0,.15),(24,18,.4),paving)
        if feature=="metro":
            cube("Station concourse",(0,1,2.4),(18,8,4.8),white)
            for x in range(-7,8,2): cube("Platform screen glazing",(x,-4,1.8),(1.65,.12,3.6),glass,.02)
            cube("Canopy roof",(0,-4,4),(20,4,.35),metal)
            for x in [-8,8]: cube("Entrance portal",(x,-6,2),(3,2,4),blue)
            for x in [-5,5]: cube("Escalator side",(x,-8,1.4),(1.2,4,2.8),metal)
        else:
            building_shell(2,20,10)
            cube("Curved terminal roof",(0,0,6.8),(22,12,.55),metal)
            for x in [-7,-3,1,5,9]: cube("Airside curtain wall",(x,-5.1,3.3),(3.5,.12,4.8),glass)
            cube("Control tower shaft",(8,6,8),(2.4,2.4,10),white)
            cube("Air traffic control cab",(8,6,13.4),(4,4,2.2),glass)
            cube("Tower roof",(8,6,14.6),(4.4,4.4,.3),roofmat)
            cube("Apron service apron",(0,-11,.05),(25,5,.12),paving)
    elif feature=="ambulance":
        building_shell(2,13,9)
        for x in [-4,0,4]:
            cube("Ambulance vehicle bay",(x,-7,2.1),(3.4,.12,3.8),white)
            cube("Bay red header",(x,-7.12,4.3),(3.4,.12,.35),red)
        cube("Medical cross",(0,-5.1,5.2),(1.1,.12,1.1),red)
    elif feature=="disaster":
        building_shell(3,14,10)
        cube("Emergency operations wing",(0,7,3),(10,5,6),concrete)
        cube("Radio mast base",(5,4,7),(1.2,1.2,3),metal)
        for z in [8,9,10]: beam("Radio mast",(5,4,z),(5,4,z+1),.035,metal)
        for x in [-6,6]: cube("Response vehicle bay",(x,-7,2.2),(3.8,.12,4),red)
        cube("Operations display wall",(0,-5.12,4),(5,.08,1.8),darkglass)
    elif feature in ("museum","library","research","court","cinema","aquarium"):
        floors=3 if feature in ("library","research","cinema") else 2
        building_shell(floors,16 if feature in ("museum","court") else 14,10)
        if feature=="museum":
            for x in [-5,0,5]: cyl("Museum colonnade",(x,-6,3.0),.32,5.6,white,24)
            cone("Museum dome",(0,0,7.5),4.0,.15,2.4,metal)
            for x in [-6,6]: cube("Sculpture plinth",(x,-9,.6),(2,2,1.2),concrete)
        elif feature=="library":
            cube("Library reading atrium",(0,-5.4,4),(8,.2,5),glass)
            for x in [-5,5]:
                for z in [2.3,4.1,5.9]: cube("Bookcase bay",(x,-5.65,z),(2.4,.25,1.4),wood)
            cube("Library roof lantern",(0,0,7),(7,5,.65),glass)
        elif feature=="research":
            cube("Laboratory clean wing",(0,7,3.4),(9,4,6.8),glass)
            for x in [-5,5]: cyl("Research exhaust stack",(x,5,8),.38,5,metal,24)
            cube("Solar canopy",(0,-8,6),(13,3,.25),blue)
        elif feature=="court":
            for x in [-5,-2.5,0,2.5,5]: cyl("Courthouse monumental column",(x,-6,3.6),.42,6.8,white,24)
            cone("Courthouse dome",(0,0,8),4.2,.15,2.6,white)
            cube("Pediment",(0,-6,7),(13,1,1.2),concrete)
        elif feature=="cinema":
            cube("Auditorium volume",(0,6,3.5),(13,6,7),roofmat)
            for x in [-5,-2.5,0,2.5,5]: cube("Marquee lightbox",(x,-5.4,5.1),(2.2,.22,1.1),red)
            cube("Cinema marquee canopy",(0,-6,4.2),(15,2,.35),metal)
            for x in [-5,5]: cube("Poster lightbox",(x,-5.5,2.8),(2,.16,2.6),yellow)
        else:
            cube("Aquarium ocean gallery",(0,-5.2,3.3),(10,.35,4.6),water)
            cube("Aquarium curved roof",(0,0,7),(14,10,.5),glass)
            for x in [-5,5]: cyl("Aquarium curved support",(x,0,4),.22,7,metal,20)
            for x in [-4,4]:
                sphere("Marine sculpture",(x,-8,1.5),(1.2,.5,.7),blue)
    elif feature=="primary_school":
        cube("Primary school campus apron",(0,0,.08),(23,19,.3),paving)
        building_shell(2,14,10)
        cube("Primary school entrance portico",(0,-7,3.0),(6,2.2,.35),red)
        for x in [-2,2]:
            cyl("School portico column",(x,-8,1.8),.18,3.5,white,20)
        cube("Covered classroom wing",(8,2,2.5),(5,10,5),white)
        cube("Outdoor assembly court",(0,8,.28),(10,5,.18),grass)
        for x in [-8,8]:
            tree(x,-7)
    elif feature=="secondary_school":
        cube("Secondary school campus base",(0,0,.08),(24,20,.3),paving)
        building_shell(3,16,11)
        cube("Science laboratory wing",(9,3,3),(5,9,6),glass)
        cube("Sports hall",(0,9,3),(12,5,6),white)
        for x in [-5,5]:
            cyl("School clock tower",(x,-6,7),.7,5,concrete,24)
            cone("Clock tower roof",(x,-6,10),1.0,.15,1.5,roofmat)
        cube("Sports court",(0,-10,.25),(12,5,.15),blue)
    elif feature=="technical_college":
        cube("College industrial campus",(0,0,.08),(24,20,.3),paving)
        building_shell(2,13,10)
        cube("Engineering workshop",(8,3,3.5),(8,11,7),roofmat)
        for x in [5,8,11]:
            cube("Workshop roller door",(x,-2.58,2.1),(2.3,.1,3.8),metal)
        cube("Mechanical training gantry",(8,3,8),(7,.25,.25),red)
        for x in [5,11]:
            beam("Gantry support",(x,3,4),(x,3,8),.12,metal)
        cube("Technical demonstration yard",(-7,4,.25),(7,9,.15),grass)
    elif feature=="university_campus":
        cube("University landscaped campus",(0,0,.08),(27,23,.3),grass)
        building_shell(3,13,10)
        cube("University east academic wing",(9,1,4),(6,13,8),white)
        cube("University west academic wing",(-9,1,4),(6,13,8),concrete)
        cube("University glass atrium",(0,-6,4),(7,2,7),glass)
        for x in [-3,3]:
            cyl("University entrance column",(x,-8,3),.28,5.8,white,24)
        cone("University central dome",(0,2,9),3.2,.35,2.2,metal)
        cube("University library annex",(0,10,2.5),(10,5,5),roofmat)
        for x in [-10,10]:
            tree(x,-8)
    elif feature=="incinerator":
        cube("Incinerator industrial hardstand",(0,0,.08),(25,21,.35),paving)
        cube("Waste reception hall",(0,-4,4),(15,9,8),concrete)
        for x in [-5,0,5]:
            cube("Waste intake shutter",(x,-8.58,2.8),(3.5,.12,5),metal)
        cube("Combustion furnace block",(0,5,4),(10,8,8),roofmat)
        for x in [-5,5]:
            cyl("Incinerator exhaust stack",(x,7,12),.85,12,metal,32)
            cyl("Stack emission collar",(x,7,17),1.05,.5,red,32)
            cone("Stack rain cap",(x,7,18),1.25,.25,1.0,metal)
        cube("Flue gas treatment building",(9,5,3.5),(6,8,7),white)
        for x in [7,9,11]:
            cyl("Gas scrubber vessel",(x,8,7),.7,5,metal,24)
        beam("Waste feed conveyor",(-9,-3,1),(0,1,6),.65,metal)
        cube("Control room glazing",(0,-8.7,6),(5,.12,1.8),glass)
    elif feature=="waste":
        cube("Waste depot hardstand",(0,0,.05),(22,18,.3),paving)
        cube("Sorting transfer hall",(0,4,4),(15,9,8),white)
        for x in [-5,0,5]: cube("Waste receiving shutter",(x,-.55,2.3),(4,.12,4.2),green)
        cube("Covered skip bay",(0,-7,2),(18,4,3.5),roofmat)
        for x in [-6,0,6]: cube("Waste container",(x,-7,1.0),(4,2.6,1.8),yellow)
    elif feature=="recycling":
        cube("Recycling plant apron",(0,0,.05),(22,18,.3),paving)
        cube("Material recovery building",(0,3,4),(15,9,8),white)
        for x in [-5,0,5]: cube("Sorting bay glazing",(x,-1.6,3.2),(4,.1,4.5),glass)
        for x in [-6,6]: cyl("Process silo",(x,8,4),1.7,8,metal,32)
        beam("Conveyor belt",(-8,-5,1),(8,-5,4),.8,roofmat)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,kind+".glb"),export_format='GLB',use_selection=False,export_apply=True)

def render_preview(kind):
    preview_dir = os.path.join(os.getcwd(), "reports", "building_catalog", "previews")
    os.makedirs(preview_dir, exist_ok=True)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("No mesh geometry available for preview: " + kind)
    corners = [o.matrix_world @ Vector(corner) for o in meshes for corner in o.bound_box]
    lo = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
    hi = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
    center = (lo + hi) * 0.5
    span = max(hi.x-lo.x, hi.y-lo.y, hi.z-lo.z, 1.0)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 640
    scene.render.resolution_y = 480
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    scene.world.color = (0.055, 0.065, 0.075)
    camera_data = bpy.data.cameras.new("PreviewCamera")
    camera = bpy.data.objects.new("PreviewCamera", camera_data)
    scene.collection.objects.link(camera)
    camera.location = center + Vector((1.35, -1.65, 1.15)) * span
    camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = span * 1.9
    scene.camera = camera
    light_data = bpy.data.lights.new("PreviewKey", "AREA")
    light = bpy.data.objects.new("PreviewKey", light_data)
    scene.collection.objects.link(light)
    light.location = center + Vector((0, -span, span * 1.8))
    light_data.energy = 2200
    light_data.shape = "DISK"
    light_data.size = span * 1.4
    scene.render.filepath = os.path.join(preview_dir, kind + ".png")
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(camera, do_unlink=True)
    bpy.data.objects.remove(light, do_unlink=True)
    scene.camera = None

generated_count = 0
preview_count = 0

for kind in SPECS:
    target = os.path.join(OUT, kind + ".glb")

    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)

    if os.path.isfile(target):
        print("EXISTING_MODEL_PRESERVED=" + kind)
        bpy.ops.import_scene.gltf(filepath=target)
    else:
        generate(kind)
        print("GENERATED_UNIQUE_BUILDING_MODEL=" + kind)
        generated_count += 1

    render_preview(kind)
    preview_count += 1

    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)

print("GENERATED_UNIQUE_BUILDING_MODELS=" + str(generated_count))
print("BUILDING_PREVIEWS_GENERATED=" + str(preview_count))

if len(SPECS) != 30:
    raise RuntimeError(f"Expected 30 model specifications, found {len(SPECS)}")
missing_outputs = [
    kind for kind in SPECS
    if not os.path.isfile(os.path.join(OUT, kind + ".glb"))
]
if missing_outputs:
    raise RuntimeError("Missing generated GLB outputs: " + ", ".join(missing_outputs))
if preview_count != len(SPECS):
    raise RuntimeError(
        f"Expected {len(SPECS)} previews, generated {preview_count}"
    )

# Idempotent by design: reruns preserve existing GLBs and generate only missing files.

# CI retrigger checkpoint: execute the resumable Blender generation and preview pass.

# Blender generation trigger checkpoint.

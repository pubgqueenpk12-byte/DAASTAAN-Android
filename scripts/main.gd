extends Node3D
var car: CharacterBody3D
var camera: Camera3D
var speed_label: Label
var touch := {"left":false,"right":false,"accelerate":false,"brake":false}
var speed := 0.0
var heading := 0.0

func _ready():
    build_world()
    build_car()
    build_hud()

func build_world():
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72,0.78,0.86)
    env.ambient_light_energy = 0.7
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48,-28,0)
    sun.shadow_enabled = true
    add_child(sun)
    make_box("Valley ground",Vector3(0,-1,0),Vector3(180,2,180),Color(0.31,0.39,0.25))
    for i in range(18):
        var a := TAU*float(i)/18.0
        var h := 22.0+float((i*7)%19)
        var peak := MeshInstance3D.new()
        var m := CylinderMesh.new()
        m.top_radius=0.6
        m.bottom_radius=19.0+float(i%4)*2.5
        m.height=h
        m.radial_segments=5
        peak.mesh=m
        peak.position=Vector3(cos(a)*76,h*0.5-1,sin(a)*76)
        var mat:=StandardMaterial3D.new()
        mat.albedo_color=[Color(0.34,0.39,0.36),Color(0.43,0.45,0.39),Color(0.52,0.53,0.48)][i%3]
        mat.roughness=1.0
        peak.material_override=mat
        add_child(peak)
    for i in range(40):
        var z:=35.0-float(i)*1.65
        var x:=sin(float(i)*0.12)*9.0
        var road:=MeshInstance3D.new()
        var rm:=BoxMesh.new()
        rm.size=Vector3(7,0.12,2.1)
        road.mesh=rm
        road.position=Vector3(x,0.08,z)
        road.rotation.y=cos(float(i)*0.12)*0.14
        var mat:=StandardMaterial3D.new()
        mat.albedo_color=Color(0.36,0.29,0.21)
        road.material_override=mat
        add_child(road)
    for i in range(6):
        var x:=-24.0+float(i%3)*8.0
        var z:=-12.0-float(i/3)*9.0
        make_box("Village home",Vector3(x,1.1,z),Vector3(5,2.2,4),Color(0.68,0.57,0.42))
        make_box("Flat roof",Vector3(x,2.35,z),Vector3(5.4,0.4,4.4),Color(0.34,0.22,0.16))

func make_box(n:String,p:Vector3,s:Vector3,c:Color):
    var b:=StaticBody3D.new()
    b.name=n
    b.position=p
    var mesh:=BoxMesh.new()
    mesh.size=s
    var visual:=MeshInstance3D.new()
    visual.mesh=mesh
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=c
    mat.roughness=1.0
    visual.material_override=mat
    b.add_child(visual)
    var col:=CollisionShape3D.new()
    var shape:=BoxShape3D.new()
    shape.size=s
    col.shape=shape
    b.add_child(col)
    add_child(b)

func build_car():
    car=CharacterBody3D.new()
    car.position=Vector3(0,1.1,24)
    var body:=MeshInstance3D.new()
    var mesh:=BoxMesh.new()
    mesh.size=Vector3(2.1,0.85,4)
    body.mesh=mesh
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color(0.12,0.25,0.22)
    mat.metallic=0.2
    body.material_override=mat
    body.position.y=0.35
    car.add_child(body)
    var cabin:=MeshInstance3D.new()
    var cab:=BoxMesh.new()
    cab.size=Vector3(1.65,0.75,1.8)
    cabin.mesh=cab
    var glass:=StandardMaterial3D.new()
    glass.albedo_color=Color(0.16,0.23,0.28)
    cabin.material_override=glass
    cabin.position=Vector3(0,1.05,-0.25)
    car.add_child(cabin)
    var collision:=CollisionShape3D.new()
    var cs:=BoxShape3D.new()
    cs.size=Vector3(2,1.5,3.8)
    collision.shape=cs
    collision.position.y=0.55
    car.add_child(collision)
    add_child(car)
    camera=Camera3D.new()
    camera.position=Vector3(0,5,10)
    camera.rotation_degrees=Vector3(-18,0,0)
    camera.current=true
    car.add_child(camera)

func build_hud():
    var layer:=CanvasLayer.new()
    add_child(layer)
    var bg:=ColorRect.new()
    bg.color=Color(0.02,0.04,0.05,0.72)
    bg.position=Vector2(16,16)
    bg.size=Vector2(310,70)
    layer.add_child(bg)
    var label:=Label.new()
    label.text="DAASTAAN  |  NORTHERN VALLEY"
    label.position=Vector2(28,24)
    label.add_theme_font_size_override("font_size",17)
    layer.add_child(label)
    speed_label=Label.new()
    speed_label.text="SPEED  0 km/h"
    speed_label.position=Vector2(28,49)
    layer.add_child(speed_label)
    add_touch_button(layer,"◀",Vector2(24,590),"left")
    add_touch_button(layer,"▶",Vector2(108,590),"right")
    add_touch_button(layer,"BRAKE",Vector2(875,590),"brake")
    add_touch_button(layer,"DRIVE",Vector2(1020,590),"accelerate")

func add_touch_button(layer:CanvasLayer,caption:String,pos:Vector2,key:String):
    var b:=Button.new()
    b.text=caption
    b.position=pos
    b.size=Vector2(78,76)
    b.button_down.connect(func(): touch[key]=true)
    b.button_up.connect(func(): touch[key]=false)
    layer.add_child(b)

func _physics_process(delta):
    var steer:=0.0
    if touch.left or Input.is_action_pressed("ui_left"): steer-=1.0
    if touch.right or Input.is_action_pressed("ui_right"): steer+=1.0
    if touch.accelerate or Input.is_action_pressed("ui_up"):
        speed=move_toward(speed,23.0,10.0*delta)
    elif touch.brake or Input.is_action_pressed("ui_down"):
        speed=move_toward(speed,0.0,18.0*delta)
    else:
        speed=move_toward(speed,0.0,3.5*delta)
    heading-=steer*delta*(0.8+abs(speed)*0.03)
    car.rotation.y=heading
    var forward:Vector3=-car.global_transform.basis.z
    car.velocity.x=forward.x*speed
    car.velocity.z=forward.z*speed
    car.velocity.y-=9.8*delta
    car.move_and_slide()
    speed_label.text="SPEED  %d km/h" % int(abs(speed)*3.6)
    camera.global_position=camera.global_position.lerp(car.global_position+car.global_transform.basis*Vector3(0,5,10),delta*3.0)
    camera.look_at(car.global_position+Vector3(0,1,0),Vector3.UP)

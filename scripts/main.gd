extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D
var hud: CanvasLayer
var message_label: Label
var mission_label: Label
var cutscene_panel: ColorRect
var mission_step := 0
var mission_active := false
var in_cutscene := false
var buildings: Array[Node3D] = []
var cars: Array[Node3D] = []

func _ready() -> void:
    _make_world()
    _make_player()
    _make_hud()
    _show_message("WELCOME TO HARBOR CITY  •  Walk around and find the gold mission marker.")
    _start_intro()

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.7, 0.76, 0.86)
    e.ambient_light_energy = 0.8
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)
    _box("Ground", Vector3(0,-0.5,0), Vector3(180,1,180), Color(0.19,0.28,0.22))
    # Road grid and sidewalks
    for z in [-60,-30,0,30,60]:
        _box("Road", Vector3(0,0.02,z), Vector3(180,0.08,9), Color(0.12,0.13,0.15))
        for x in range(-85,86,12):
            _box("LaneMark", Vector3(x,0.08,z), Vector3(5,0.025,0.18), Color(0.88,0.82,0.56))
    for x in [-60,-30,0,30,60]:
        _box("Road", Vector3(x,0.025,0), Vector3(9,0.08,180), Color(0.12,0.13,0.15))
        for z in range(-85,86,12):
            _box("LaneMark", Vector3(x,0.08,z), Vector3(0.18,0.025,5), Color(0.88,0.82,0.56))
    # Procedural low-poly city blocks
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var palette = [Color(0.72,0.42,0.28),Color(0.64,0.68,0.7),Color(0.78,0.69,0.48),Color(0.35,0.52,0.57),Color(0.72,0.73,0.65)]
    for x in range(-75,76,15):
        for z in range(-75,76,15):
            if abs(x) % 30 < 8 or abs(z) % 30 < 8:
                continue
            var h := rng.randf_range(5,22)
            var w := rng.randf_range(7,11)
            var d := rng.randf_range(7,11)
            var b := _box("Building", Vector3(x,h/2,z), Vector3(w,h,d), palette[rng.randi_range(0,palette.size()-1)])
            buildings.append(b)
            for floor in range(1, int(h/3.5)):
                for side in [-1,1]:
                    var win := _box("Window", Vector3(x+side*(w/2+0.015), floor*3.1+1,z), Vector3(0.04,0.8,1.15), Color(0.25,0.65,0.78))
                    win.get_node("MeshInstance3D").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _box("MissionPlaza", Vector3(9,0.12,8), Vector3(8,0.18,8), Color(0.42,0.43,0.38))
    _make_marker(Vector3(9,1.4,8))
    _make_car(Vector3(4,0.8,3), Color(0.75,0.12,0.1))
    _make_car(Vector3(-33,0.8,-3), Color(0.1,0.3,0.78))
    _make_car(Vector3(35,0.8,32), Color(0.9,0.67,0.08))
    # Street lights
    for x in [-45,-15,15,45]:
        for z in [-45,-15,15,45]:
            _box("LampPost",Vector3(x,2.5,z),Vector3(0.18,5,0.18),Color(0.18,0.19,0.2))
            _box("LampHead",Vector3(x+0.7,5,z),Vector3(1.4,0.16,0.25),Color(0.95,0.82,0.48))

func _box(n: String, pos: Vector3, size: Vector3, color: Color) -> Node3D:
    var body := StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.88
    mesh.material_override = mat
    body.add_child(mesh)
    var shape := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = size
    shape.shape = bs
    body.add_child(shape)
    add_child(body)
    return body

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0,1.2,14)
    player.set_script(PLAYER_SCRIPT)
    add_child(player)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.42,0.82)
    mesh.material_override = mat
    mesh.position.y = 0.0
    player.add_child(mesh)
    var shape := CollisionShape3D.new()
    var cs := CapsuleShape3D.new()
    cs.radius = 0.42
    cs.height = 1.8
    shape.shape = cs
    player.add_child(shape)
    var cam := Camera3D.new()
    cam.position = Vector3(0,4.2,7.5)
    cam.rotation_degrees = Vector3(-18,0,0)
    cam.current = true
    player.add_child(cam)

func _make_car(pos: Vector3, color: Color) -> void:
    var car := Node3D.new()
    car.name = "DriveableCar"
    car.position = pos
    var base := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = Vector3(2.2,0.8,4.1)
    base.mesh = bm
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    base.material_override = m
    base.position.y = 0.15
    car.add_child(base)
    var top := MeshInstance3D.new()
    var tm := BoxMesh.new()
    tm.size = Vector3(1.65,0.65,1.9)
    top.mesh = tm
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.12,0.23,0.28)
    top.material_override = glass
    top.position = Vector3(0,0.85,-0.15)
    car.add_child(top)
    add_child(car)
    cars.append(car)

func _make_marker(pos: Vector3) -> void:
    var marker := Node3D.new()
    marker.name = "MissionMarker"
    marker.position = pos
    var mesh := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.65
    torus.outer_radius = 0.9
    mesh.mesh = torus
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(1,0.72,0.06)
    mat.emission_enabled = true
    mat.emission = Color(0.9,0.45,0.02)
    mesh.material_override = mat
    mesh.rotation_degrees.x = 90
    marker.add_child(mesh)
    add_child(marker)

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var bg := ColorRect.new()
    bg.color = Color(0.02,0.03,0.05,0.72)
    bg.position = Vector2(18,18)
    bg.size = Vector2(450,95)
    hud.add_child(bg)
    mission_label = Label.new()
    mission_label.position = Vector2(34,28)
    mission_label.size = Vector2(420,30)
    mission_label.add_theme_font_size_override("font_size",22)
    mission_label.text = "HARBOR CITY  |  STORY 01"
    hud.add_child(mission_label)
    message_label = Label.new()
    message_label.position = Vector2(34,63)
    message_label.size = Vector2(700,60)
    message_label.add_theme_font_size_override("font_size",17)
    hud.add_child(message_label)
    var help := Label.new()
    help.text = "WASD / left joystick: Move     E / ACTION: Interact"
    help.position = Vector2(18, get_viewport().get_visible_rect().size.y - 42)
    help.add_theme_font_size_override("font_size",16)
    hud.add_child(help)
    # Touch controls for Android
    _touch_button("▲", Vector2(90,-155), "up")
    _touch_button("▼", Vector2(90,-65), "down")
    _touch_button("◀", Vector2(10,-110), "left")
    _touch_button("▶", Vector2(170,-110), "right")
    var action := Button.new()
    action.text = "ACTION"
    action.position = Vector2(-150,-115)
    action.size = Vector2(130,70)
    action.anchor_left = 1
    action.anchor_right = 1
    action.anchor_top = 1
    action.anchor_bottom = 1
    action.pressed.connect(_interact)
    hud.add_child(action)

func _touch_button(txt: String, offset: Vector2, action: String) -> void:
    var b := TouchScreenButton.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(64,64)
    b.shape = shape
    b.position = Vector2(115, get_viewport().get_visible_rect().size.y - 80) + offset
    var action_map := {"up":"move_forward", "down":"move_back", "left":"move_left", "right":"move_right"}
    b.action = action_map.get(action, "move_forward")
    b.set_script(load("res://scripts/touch_button.gd"))
    b.set("action_name", action)
    b.set("label_text", txt)
    hud.add_child(b)

func _show_message(t: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = t

func _start_intro() -> void:
    in_cutscene = true
    _show_message("CHAPTER 1: A NEW START\nA stranger arrives in Harbor City looking for a fresh start...")
    await get_tree().create_timer(3.5).timeout
    in_cutscene = false
    _show_message("Find the gold marker near the plaza and press E / ACTION to begin your first job.")

func _process(delta: float) -> void:
    for c in cars:
        c.rotate_y(delta * 0.08)
    if player and not in_cutscene and not mission_active and player.global_position.distance_to(Vector3(9,1,8)) < 5.0:
        _show_message("MISSION AVAILABLE: The First Delivery\nWalk to the gold marker and press E / ACTION.")
    if player and mission_active:
        if mission_step == 1 and player.global_position.distance_to(Vector3(-28,1, -28)) < 5.0:
            mission_step = 2
            _show_message("Package collected! Return to the plaza.")
        elif mission_step == 2 and player.global_position.distance_to(Vector3(9,1,8)) < 5.0:
            mission_step = 3
            mission_active = false
            mission_label.text = "MISSION COMPLETE  |  +$500"
            _show_message("Delivery complete. You earned $500.\nChapter 2 unlocked: The City Is Yours (prototype).")
    if mission_active and mission_step == 1:
        pass

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("interact"):
        _interact()

func _interact() -> void:
    if in_cutscene:
        return
    if not mission_active and mission_step == 0 and player.global_position.distance_to(Vector3(9,1,8)) < 7.0:
        mission_active = true
        mission_step = 1
        _show_message("MISSION START: The First Delivery\nGo to the blue-roof district marker at (-28, -28).")
        _make_marker(Vector3(-28,1.4,-28))

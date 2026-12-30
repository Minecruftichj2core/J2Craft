extends CanvasLayer

var player
var world
var joystick_center = Vector2(120, 380)
var joystick_radius = 60
var joystick_touch = -1
var joystick_vec = Vector2.ZERO
var jump_pressed = false
var action_pressed = false
var place_pressed = false

func set_player(p):
    player = p

func set_world(w):
    world = w

func _input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.distance_to(joystick_center) < joystick_radius:
                joystick_touch = event.index
                joystick_vec = Vector2.ZERO
            elif event.position.distance_to(Vector2(380, 400)) < 40:
                jump_pressed = true
            elif event.position.distance_to(Vector2(300, 400)) < 40:
                action_pressed = true
            elif event.position.distance_to(Vector2(380, 300)) < 35:
                place_pressed = true
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vec = Vector2.ZERO
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var d = event.position - joystick_center
            if d.length() > joystick_radius:
                d = d.normalized() * joystick_radius
            joystick_vec = d / joystick_radius
            if player:
                player.move_input = joystick_vec
        if event.position.x > 240 and joystick_touch == -1:
            if player:
                player.yaw -= event.relative.x * 0.01
                player.pitch = clamp(player.pitch - event.relative.y * 0.01, -1.5, 1.5)
    if player:
        if jump_pressed:
            player.jump_pressed = true
            jump_pressed = false
        if action_pressed:
            _break_block()
            action_pressed = false
        if place_pressed:
            _place_block()
            place_pressed = false

func _break_block():
    if player == null or world == null:
        return
    var origin = player.translation + Vector3(0, 1.6, 0)
    var dir = -player.camera.global_transform.basis.z
    var hit = world.raycast(origin, dir, 5.0)
    if hit != null:
        world.set_block(hit["block"], 0)

func _place_block():
    if player == null or world == null:
        return
    var origin = player.translation + Vector3(0, 1.6, 0)
    var dir = -player.camera.global_transform.basis.z
    var hit = world.raycast(origin, dir, 5.0)
    if hit != null and hit["place"] != null:
        world.set_block(hit["place"], 1)

func _draw():
    draw_circle(joystick_center, joystick_radius, Color(1,1,1,0.15))
    draw_circle(joystick_center + joystick_vec * joystick_radius, 25, Color(1,1,1,0.4))
    draw_circle(Vector2(380, 400), 40, Color(1,1,1,0.2))
    draw_string(ThemeDB.fallback_font, Vector2(365, 405), "JUMP", Color(1,1,1,0.8))
    draw_circle(Vector2(300, 400), 40, Color(1,1,1,0.2))
    draw_string(ThemeDB.fallback_font, Vector2(290, 405), "BREAK", Color(1,1,1,0.8))
    draw_circle(Vector2(380, 300), 35, Color(1,1,1,0.2))
    draw_string(ThemeDB.fallback_font, Vector2(365, 305), "PLACE", Color(1,1,1,0.8))

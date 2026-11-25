extends Node

const DEFAULT_PORT := 7777
const DEFAULT_ADDRESS := "127.0.0.1"

@onready var screen_sampler: ScreenSampler = $ScreenSampler
@onready var paint_canvas: PaintCanvas = $PaintCanvas

@export var paint_target: Node3D
@export var pan_center: Node3D
@export var pan_camera: Camera3D

@export var orbit_sensitivity := 0.005
@export var min_pitch_deg := -85.0
@export var max_pitch_deg := 85.0

var _orbit_last_mouse := Vector2.ZERO
var _was_orbiting := false


# Networking must be set up BEFORE any child's _ready runs, because
# PaintCanvas._ready() calls is_multiplayer_authority() to decide whether it
# creates the real paint viewport (host) or an empty ImageTexture (client).
# _enter_tree() on the root runs top-down before any child is ready.
func _enter_tree() -> void:
    var args := _parse_args()
    var peer := ENetMultiplayerPeer.new()
    var err: Error

    if args.has("join"):
        var address: String = args.get("join", DEFAULT_ADDRESS)
        if address == "" or address == "true":
            address = DEFAULT_ADDRESS
        err = peer.create_client(address, int(args.get("port", DEFAULT_PORT)))
        print("Joining ", address, ":", args.get("port", DEFAULT_PORT))
    else:
        err = peer.create_server(int(args.get("port", DEFAULT_PORT)))
        print("Hosting on port ", args.get("port", DEFAULT_PORT))

    if err != OK:
        push_error("Failed to start multiplayer peer: %s" % error_string(err))
        return

    multiplayer.multiplayer_peer = peer
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.connected_to_server.connect(func(): print("Connected to host"))
    multiplayer.connection_failed.connect(func(): push_error("Connection failed"))
    multiplayer.server_disconnected.connect(func(): print("Host disconnected"))


func _ready() -> void:
    if is_multiplayer_authority():
        # Only the host renders the paint pipeline (screen sampling, stamping).
        screen_sampler.add_visible(paint_target)
        get_window().title = "Paint Test - HOST"
    else:
        get_window().title = "Paint Test - CLIENT"


# Late joiners have an empty texture, so push the current state to them.
func _on_peer_connected(id: int) -> void:
    print("Peer connected: ", id)
    if is_multiplayer_authority():
        # Small delay so the client's scene (and PaintCanvas node) exists
        # before the RPC arrives.
        await get_tree().create_timer(0.5).timeout
        paint_canvas._broadcast()


func _process(_delta: float) -> void:
    _process_painting()
    _process_orbit()


func _process_painting() -> void:
    # Only the authority has a paint viewport; clients just receive textures.
    if not is_multiplayer_authority():
        return
    paint_canvas.painting = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _process_orbit() -> void:
    # Camera is local, so every peer orbits independently.
    var orbiting := Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)
    var mouse := get_viewport().get_mouse_position()

    if orbiting and _was_orbiting:
        var delta := mouse - _orbit_last_mouse
        var center := pan_center.global_position
        var t := pan_camera.global_transform

        var rot := Basis.IDENTITY
        rot = rot.rotated(t.basis.y, -delta.x * orbit_sensitivity)  # yaw about camera up
        rot = rot.rotated(t.basis.x, -delta.y * orbit_sensitivity)  # pitch about camera right

        t.basis = (rot * t.basis).orthonormalized()
        t.origin = center + rot * (t.origin - center)
        pan_camera.global_transform = t

    _orbit_last_mouse = mouse
    _was_orbiting = orbiting


# Usage: pass user args after "--" (Godot editor: Debug > Customize Run Instances)
#   host:   (no args)  or  --host
#   client: --join                (localhost)
#           --join=192.168.1.20   (specific address)
#           --port=9000           (optional, both)
func _parse_args() -> Dictionary:
    var result := {}
    for arg in OS.get_cmdline_user_args():
        var stripped := arg.trim_prefix("--")
        if "=" in stripped:
            var parts := stripped.split("=", true, 1)
            result[parts[0]] = parts[1]
        else:
            result[stripped] = "true"
    return result

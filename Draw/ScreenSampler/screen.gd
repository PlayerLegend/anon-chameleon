class_name ScreenSampler
extends Node

@onready var position_viewport: SubViewport = $PositionViewport
@onready var unshaded_viewport: SubViewport = $UnshadedViewport
@onready var unshaded_camera: SyncCamera = $UnshadedViewport/UnshadedCamera
@onready var position_camera: SyncCamera = $PositionViewport/PositionCamera

func _deferred_set_cameras():
    unshaded_camera.copy = camera
    position_camera.copy = camera

@export var camera: Camera3D:
    set(value):
        assert(value)
        camera = value
        _deferred_set_cameras.call_deferred()

var unshaded_texture: ViewportTexture:
    get():
        return unshaded_viewport.get_texture()

var position_texture: ViewportTexture:
    get():
        return position_viewport.get_texture()
        
func add_visible(node: Node):
    if node is MeshInstance3D:
        unshaded_viewport.add_meshinstance(node)
        position_viewport.add_meshinstance(node)
    for child in node.get_children():
        add_visible(child)
        
func _ready():
    assert(camera)

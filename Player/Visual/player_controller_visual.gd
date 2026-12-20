class_name PlayerControllerVisual
extends Node3D

@export_file("*.glb", "*.gltf") var model_path: String:
    set(value):
        model_path = value
        _deferred_set_model.call_deferred()

var _animation_tree_root: AnimationRootNode = preload("res://Player/AnimationRootNode.tres")
var _animation_tree: PlayerWalkControllerAnimTree
var _state_machine: AnimationNodeStateMachinePlayback

func _load_gltf(path: String) -> Node:
    if ResourceLoader.exists(path):
        var res := load(path)
        if res is PackedScene:
            return res.instantiate()

    var state := GLTFState.new()
    var doc := GLTFDocument.new()
    if doc.append_from_file(path, state) != OK:
        push_error("Failed to load glTF: %s" % path)
        return null
    return doc.generate_scene(state)
    
func _add_paint_canvases(node: Node):
    if node is MeshInstance3D:
        var canvas = PaintCanvas.new()
        canvas.paint_mesh = node
        node.add_child(canvas, false, Node.INTERNAL_MODE_BACK)
    for child in node.get_children():
        _add_paint_canvases(child)
    
func _deferred_set_model():
    var gltf_root = _load_gltf(model_path)
    
    if not gltf_root:
        return
    
    for child in get_children():
        child.queue_free()
    
    add_child(gltf_root)
    
    _animation_tree.set_view_model(gltf_root)
    _add_paint_canvases(gltf_root)

func animate_walk(direction: Vector3):
    _state_machine.travel("walk")
    direction.y = 0
    global_basis = Basis.looking_at(direction)

func _child_entered_tree(new_child: Node):
    for child in get_children():
        if child != new_child:
            child.queue_free()

func _ready():
    _animation_tree = PlayerWalkControllerAnimTree.new()
    add_child(_animation_tree, false, Node.INTERNAL_MODE_BACK)
    _animation_tree.tree_root = _animation_tree_root
    _state_machine = _animation_tree.get("parameters/playback")
    
    var root_motion_view := RootMotionView.new()
    add_child(root_motion_view, false, Node.INTERNAL_MODE_BACK)
    root_motion_view.animation_path = _animation_tree.get_path()

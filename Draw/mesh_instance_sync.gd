class_name MeshInstanceSync
extends MeshInstance3D

@export var copy: MeshInstance3D
        
func _set_mesh():
    assert(copy)
    mesh = copy.mesh
    skin = copy.skin
    top_level = true
    skeleton = get_path_to(copy.get_node(copy.skeleton))
    copy.tree_exited.connect(_on_copy_tree_exited)
    process_priority = copy.process_priority + 1

func _ready():
    _set_mesh.call_deferred()
    
func _on_copy_tree_exited():
    queue_free()

func _process(_delta: float) -> void:
    if copy:
        global_transform = copy.global_transform
    else:
        push_warning("Sync mesh has no copy target")
        queue_free()

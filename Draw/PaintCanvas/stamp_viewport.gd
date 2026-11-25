class_name DrawStampViewport
extends SubViewport

var mesh_instance: MeshInstance3D
var _unwrap_material: ShaderMaterial = preload("res://Draw/PaintCanvas/UnwrapMaterial.tres")

func _ready():
    
    transparent_bg = true
    own_world_3d = true
    render_target_update_mode = SubViewport.UPDATE_DISABLED
    
    add_child(Camera3D.new())
    
    var unwrap_mesh = MeshInstanceSync.new()
    unwrap_mesh.material_override = _unwrap_material
    unwrap_mesh.copy = mesh_instance
    add_child(unwrap_mesh)

class_name DrawPaintViewport
extends SubViewport

var _grow_material: ShaderMaterial = preload("res://Draw/PaintCanvas/StampRectGrow.tres")
var mesh_instance: MeshInstance3D
var _stamp_viewport: DrawStampViewport

var painting: bool:
    set(value):
        if painting == value:
            return
            
        painting = value
            
        if painting:
            render_target_update_mode = SubViewport.UPDATE_ALWAYS
        else:
            render_target_update_mode = SubViewport.UPDATE_DISABLED
            
        _stamp_viewport.render_target_update_mode = render_target_update_mode
            
func _ready():
    transparent_bg = true
    own_world_3d = true
    render_target_update_mode = SubViewport.UPDATE_DISABLED
    
    render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
    disable_3d = true
    
    _stamp_viewport = DrawStampViewport.new()
    _stamp_viewport.mesh_instance = mesh_instance
    _stamp_viewport.size = size
    add_child(_stamp_viewport)
    
    var stamp_rect := TextureRect.new()
    stamp_rect.texture = _stamp_viewport.get_texture()
    stamp_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    stamp_rect.material = _grow_material
    add_child(stamp_rect)

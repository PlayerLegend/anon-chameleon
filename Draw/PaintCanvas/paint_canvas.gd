class_name PaintCanvas
extends Node

@export var resolution: int = 512
var _base_material: ShaderMaterial = preload("res://Draw/PaintedMeshBase.tres")
var _outline_material: ShaderMaterial = preload("res://Draw/PaintedMeshOutline.tres")

var _image_texture: ImageTexture
var _paint_viewport: DrawPaintViewport
@export var paint_mesh: MeshInstance3D

func _broadcast() -> void:
    if _paint_viewport:
        _receive_broadcast.rpc(_paint_viewport.get_texture().get_image().save_webp_to_buffer(true, 0.8))
    else:
        if is_multiplayer_authority():
            push_error("Accumulate viewport should be set but isn't")
        else:
            push_error("Called broadcast() on a remote canvas")

@rpc("authority", "call_remote", "reliable")
func _receive_broadcast(bytes: PackedByteArray) -> void:
    if is_multiplayer_authority():
        push_error("Tried to receive a texture on the authority")
        return
    
    var image := Image.new()
    image.load_webp_from_buffer(bytes)
    
    if _image_texture:
        _image_texture.update(image)
    else:
        push_error("Client is missing its texture")

func _create_texture() -> Texture:
    if is_multiplayer_authority():
        assert(!_paint_viewport)
        _paint_viewport = DrawPaintViewport.new()
        _paint_viewport.mesh_instance = paint_mesh
        _paint_viewport.size = Vector2i.ONE * resolution
        add_child(_paint_viewport)
        return _paint_viewport.get_texture()
    else:
        var empty_image := Image.create_empty(resolution, resolution, false, Image.FORMAT_RGBA8)
        _image_texture = ImageTexture.create_from_image(empty_image)
        return _image_texture

func _assign_paint_materials():
    var paint_texture := _create_texture()
    
    for i in paint_mesh.mesh.get_surface_count():
        var old_mat := paint_mesh.mesh.surface_get_material(i)

        var new_material: ShaderMaterial
        
        var surface_name = paint_mesh.mesh.surface_get_name(i)
        
        if surface_name.to_lower().contains("outline"):
            new_material = _outline_material.duplicate()
        else:
            new_material = _base_material.duplicate()
            
        new_material.set_shader_parameter("paint_albedo", paint_texture)
        
        if old_mat is BaseMaterial3D:
            new_material.set_shader_parameter("base_albedo", old_mat.albedo_texture)

        paint_mesh.set_surface_override_material(i, new_material)

func _ready():
    _assign_paint_materials()

var painting: bool:
    set(value):
        if painting == value:
            return
        painting = value
        if _paint_viewport:
            print("Painting ", value)
            _paint_viewport.painting = value
        else:
            push_warning("No paint viewport")
        if not painting:
            _broadcast.call_deferred()

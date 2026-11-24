class_name SyncCameraCursorFoveated
extends SyncCamera

func _process(_delta: float):
    super(_delta)
    
    if not copy:
        return

    var pixel_count: int = get_viewport().size.x
    var screen_size: Vector2 = copy.get_viewport().get_visible_rect().size
    var mouse_pos: Vector2 = copy.get_viewport().get_mouse_position()

    # Odd counts center on a pixel, even counts center on a pixel corner
    var snap_offset := Vector2.ONE * (0.5 if pixel_count % 2 == 1 else 1.0)
    var frustum_center: Vector2 = mouse_pos.floor() + snap_offset
    var ndc := Vector2(frustum_center.x / screen_size.x, 1.0 - frustum_center.y / screen_size.y) * 2.0 - Vector2.ONE

    var half_height: float = copy.near * tan(deg_to_rad(copy.fov) * 0.5)
    var half_width: float = half_height * screen_size.x / screen_size.y
    var pixel_size: float = 2.0 * half_height / screen_size.y
    var offset := Vector2(ndc.x * half_width, ndc.y * half_height)

    set_frustum(pixel_size * pixel_count, offset, copy.near, copy.far)

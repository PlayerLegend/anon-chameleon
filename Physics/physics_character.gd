extends AnimatableBody3D

class_name PhysicsCharacter

@export var velocity: Vector3
@export var ground_normal: Vector3 = Vector3.UP
@export var ground_angle_degrees: float = 10.0:
    set(value):
        ground_angle_degrees = value
        _ground_fac = cos(deg_to_rad(value))

var _ground_fac: float = cos(deg_to_rad(ground_angle_degrees))

func check_onground():
    var collision = move_and_collide(-ground_normal * 0.05)
    if not collision:
        return false
        
    var normal = collision.get_normal()
    
    if normal.dot(ground_normal) > _ground_fac:
        print("On ground")
        return true
    
    print("On slope")
    return false
    
func slide_to_position(target: Vector3) -> PhysicsCollision:
    var start_pos = global_position
    var motion: Vector3 = target - global_position
    
    var collisions: Array[KinematicCollision3D]
    
    for i in range(8):
        var collision = move_and_collide(motion, true)
        
        if not collision:
            break
            
        var normal = collision.get_normal()
        
        if normal.dot(ground_normal) > _ground_fac:
            motion = motion.slide(ground_normal)
            if velocity.dot(ground_normal) < 0.0:
                velocity = velocity.slide(ground_normal)

            
        motion = motion.slide(normal)
        velocity = velocity.slide(normal)
        
        collisions.append(collision)
    
    var result := PhysicsCollision.new()
    
    if collisions.is_empty():
        return null
    
    var normal_sum := Vector3(0,0,0)

    var best_ground_normal = ground_normal
    var best_ground_fac: float = _ground_fac

    for collision in collisions:
        var normal = collision.get_normal()
        result.normals.append(normal)
        normal_sum += normal
        var collider = collision.get_collider()
        if collider is Node3D:
            result.others.append(collider)
        
        var fac = normal.dot(ground_normal)
        if fac > best_ground_fac:
            best_ground_fac = fac
            best_ground_normal = normal
    
    result.normal_total = normal_sum / collisions.size()
    result.ground_normal = best_ground_normal
    result.motion = global_position - start_pos
    
    return result

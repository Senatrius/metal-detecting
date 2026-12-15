extends CharacterBody3D

@export var terrain: VoxelLodTerrain
@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var raycast_range: float = 12.0
@export var shovel_radius: float = 6

@onready var pivot: Node3D = %CameraPivot
@onready var camera: Camera3D = %Camera
@onready var raycast: RayCast3D = %RayCast3D
@onready var voxel_mesh: VoxelModifierMesh = $"../VoxelLodTerrain/VoxelModifierMesh"


var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var voxel_tool: VoxelTool

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	raycast.target_position = Vector3(0, 0, -raycast_range)

	voxel_tool = terrain.get_voxel_tool()
	voxel_tool.channel = VoxelBuffer.CHANNEL_SDF
	voxel_tool.mode = VoxelTool.MODE_REMOVE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_y(-event.relative.x * mouse_sensitivity)

			pivot.rotate_x(-event.relative.y * mouse_sensitivity)
			pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-85), deg_to_rad(85))

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				_interact()

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	move_and_slide()

func _interact() -> void:
	raycast.force_raycast_update()

	if not raycast.is_colliding():
		return

	var hit_position = raycast.get_collision_point()
	var local_position = terrain.to_local(hit_position)

	voxel_tool.do_sphere(local_position, shovel_radius)

	voxel_tool.smooth_sphere(local_position, shovel_radius * 1.5, 1)

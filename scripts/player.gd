extends CharacterBody3D

@onready var neck: Node3D = $neck
@onready var camera: Camera3D = $neck/Camera3D

@export var mouse_sensitivity: float = 0.002

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _ready() -> void:
	# Locks and hides the mouse cursor in the center of the screen
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	# Press Escape to free the cursor, click back into the game to recapture it
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Handle mouse movement
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Rotate the entire CharacterBody3D left and right (so WASD follows where you look)
		rotate_y(-event.relative.x * mouse_sensitivity)
		
		# Tilt the neck up and down
		neck.rotate_x(-event.relative.y * mouse_sensitivity)
		
		neck.rotation.x = clamp(neck.rotation.x, deg_to_rad(-50), deg_to_rad(50))

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("a", "d", "w", "s")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

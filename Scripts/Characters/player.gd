# ALL OF THIS IS SUBJECT TO CHANGE !!!!!

extends CharacterBody3D
signal damaged(by, damage)
signal killed(by)

# Handle character and player related things, exporting to alow for ease of use for modders 
@export var character: Node3D
@export var walkAnimation = ""
@export var jumpAnimation = ""
@export var idleAnimation = ""

@onready var hud = $"../The Hud"
@onready var hitbox := $"Player Hitbox"
@onready var animator := character.get_node("AnimationPlayer")

var isJumping = false
var speed = 9.0
var jumpVelocity = 11.0

var health = 100.0
var maxHealth = 100.0
var damage = 2.0 

func _ready() -> void:
	pass

func statusBar():
	if not hud:
		return

	var healthStatusFace: AnimatedSprite2D = hud.get_node("The status o meter")
	var healthBar: TextureProgressBar = healthStatusFace.get_node("bar")
	var hpDisplay: Label = healthStatusFace.get_node("hp display")
	healthBar.max_value = 100.0
	
	var percentage = (health / maxHealth) * 100
	var hsfProgress = healthStatusFace.get_frame_progress()
	
	# the original math didnt FUCKING work, this will have to do
	# this sucks, but it works :D (Code reviewers pls dont absolutely decimate me, im gonna find a better solution)
	if percentage == 100 or percentage > 75:
		healthStatusFace.set_frame_and_progress(0, hsfProgress)
	elif percentage == 75 or percentage > 50:
		healthStatusFace.set_frame_and_progress(1, hsfProgress)
	elif percentage == 50 or percentage > 25:
		healthStatusFace.set_frame_and_progress(2, hsfProgress)
	elif percentage == 25 or percentage > 0:
		healthStatusFace.set_frame_and_progress(3, hsfProgress)
	else:
		healthStatusFace.set_frame_and_progress(4, hsfProgress)
	
	hpDisplay.text = "Health: " + str(health)
	healthBar.value = percentage


func _physics_process(delta: float) -> void:
	statusBar()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jumpVelocity
		isJumping = true
		animator.play(jumpAnimation)
	
	var input_dir := Input.get_vector("Move Left", "Move Right", "Move Up", "Move Down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		# You would be suprized how FUCKING annnoying the jump was to make look right
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		
		if is_on_floor() and not isJumping:
			animator.play(walkAnimation)
			character.look_at(transform.origin + velocity, Vector3.UP)
		
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		
		if is_on_floor() and not isJumping:
			animator.play(idleAnimation)
		
	if is_on_floor() and isJumping:
		isJumping = false

	move_and_slide()


func _on_damaged(by: Variant, damage: float):
	health -= damage
	
	if by and by.has_method("onPlayerDamaged"):
		by.onPlayerDamaged()
		return by.name
	elif by:
		return by.name
	else:
		return

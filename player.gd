extends CharacterBody2D

# --- PROPERTI KARAKTER ---
const SPEED = 100.0 # Kecepatan pergerakan karakter
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D # Akses ke node AnimatedSprite2D

var last_dir: Vector2 = Vector2.DOWN # Menyimpan arah terakhir untuk animasi diam (default menghadap ke bawah)

# --- FUNGSI BAWAAN GODOT ---

func _physics_process(delta: float) -> void:
	# 1. MENDAPATKAN INPUT
	var input_vector = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)

	# 2. NORMALISASI DAN SIMPAN ARAH
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
		# Simpan arah hanya jika karakter sedang bergerak
		last_dir = input_vector
	
	# 3. PERGERAKAN
	velocity = input_vector * SPEED
	move_and_slide()

	# 4. PEMBARUAN ANIMASI
	_update_animation(input_vector)

# --- FUNGSI KUSTOM ---
func _update_animation(dir: Vector2) -> void:
	# --- KETIKA DIAM (dir == Vector2.ZERO) ---
	if dir == Vector2.ZERO:
		# Tentukan arah diam berdasarkan 'last_dir'
		var animation_name = ""
		var flip_h_state = false

		if abs(last_dir.x) > abs(last_dir.y):
			# Samping
			animation_name = "diam_samping"
			flip_h_state = last_dir.x < 0
		elif last_dir.y < 0:
			# Belakang
			animation_name = "diam_belakang"
		else: 
			# Depan atau default
			animation_name = "diam_depan"
		
		# Putar animasi diam jika belum dalam mode diam yang benar
		if anim.animation != animation_name:
			anim.play(animation_name)
		
		anim.flip_h = flip_h_state
		return

	# --- KETIKA BERGERAK (dir != Vector2.ZERO) ---
	
	# Tentukan arah horizontal atau vertikal yang dominan
	if abs(dir.x) > abs(dir.y):
		# Samping (Kanan atau Kiri)
		anim.play("jalan_samping")
		
		# Flip jika ke kiri
		anim.flip_h = dir.x < 0
	
	else:
		# Vertikal (Atas atau Bawah)
		if dir.y < 0:
			anim.play("jalan_belakang")
		else:
			anim.play("jalan_depan")
			
		# Pastikan tidak ada flip horizontal saat bergerak vertikal
		anim.flip_h = false

# Fungsi player() tidak melakukan apa-apa dan bisa dihapus jika tidak digunakan
# func player():
# 	pass

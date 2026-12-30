extends Node3D

@export_category("Nodes")
@export var hud : HUD
@export_category("PackedScene")
@export var game_over_scene : PackedScene
@export var jumpscare_scene : PackedScene
@export var bad_ending_scene : PackedScene
@export var you_win_scene : PackedScene
@export_category("Resource")
@export var night_environment = Environment
@export var day_environment = Environment
@export_category("Jester Teleport")
@export_range(0.0, 1.0, 0.05) var jester_teleport_chance : float = 0.7
@export var min_enemy_distance_for_teleport : float = 25.0

@export_category("Debug")
@export var debug_ending : bool = false
@export var god_mode : bool = false
@export var no_jumpscare: bool = false
@export var faster_player: bool = false
@export var nightmare_mode : bool = false
@export var spawn_enemy_at_ready : bool = false
@export var spawn_decoy_at_ready : bool = false

@onready var music_player: MusicController = $Music
@onready var shaders_screen : CanvasLayer = $Shaders
@onready var enemy_spawner : EnemySpawner = $EnemySpawnHandler
@onready var final_cutcene_spawn : Marker3D = $FinalCutcene

@onready var world_environment = $WorldEnvironment
@onready var animation_player = $FinalCutcene/AnimationPlayer
@onready var player : Player = $Player

@onready var marker1: Marker3D = $MapOuterWalls/Marker3D
@onready var marker2: Marker3D = $MapOuterWalls/Marker3D2
@onready var tree_teleport_areas: Node3D = $TreeTeleportAreas
@onready var terrain: Terrain3D = $NavigationRegion3D/Terrain3D

var page_counter : int = 0
var num_pages : int = 0

func _ready() -> void:
	music_player.play_night_ambience()
	
	if spawn_decoy_at_ready:
		enemy_spawner.decoy_active = true
		enemy_spawner.max_decoys = 1
		
	if spawn_enemy_at_ready:
		enemy_spawner.active = true
		enemy_spawner.max_enemies = 1
	
	if debug_ending:
		page_counter = 7
		player_got_all_pages()
		
	if faster_player:
		player.walking_speed = 15
	
	var paper_spawners = get_tree().get_nodes_in_group(PaperSpawner.GROUP_NAME)
	
	var paper_to_remove_1 = paper_spawners.pick_random()
	
	paper_to_remove_1.remove_all_papers()
	
	num_pages = get_tree().get_node_count_in_group(Paper.GROUP_NAME)
	
func is_point_in_boundary(point: Vector3) -> bool:
	var min_bounds = marker1.global_transform.origin.min(marker2.global_transform.origin)
	var max_bounds = marker1.global_transform.origin.max(marker2.global_transform.origin)

	return (min_bounds.x <= point.x and point.x <= max_bounds.x and
			min_bounds.y <= point.y and point.y <= max_bounds.y and
			min_bounds.z <= point.z and point.z <= max_bounds.z)
	
func change_to_day_time() -> void:
	world_environment.environment = day_environment
	
func change_to_night_time() -> void:
	world_environment.environment = night_environment
	
func player_grabbed_page(page: Paper) -> void:
	page_counter += 1

	if page_counter == 1:
		music_player.play_horror_ambience()
		enemy_spawner.active = true
		if nightmare_mode:
			enemy_spawner.max_enemies = 5
			enemy_spawner.enemy_difficulty = 3
		
	elif page_counter == 2:
		enemy_spawner.decoy_active = true
		enemy_spawner.max_decoys = 1
	
	elif page_counter == 4:
		enemy_spawner.enemy_difficulty = 2
		enemy_spawner.decoy_difficulty = 2
	
	elif page_counter == 5:
		enemy_spawner.max_enemies = 2

		
	elif page_counter == 6:
		enemy_spawner.max_enemies = 3
		enemy_spawner.max_decoys = 3
		enemy_spawner.enemy_difficulty = 3
		enemy_spawner.decoy_difficulty = 3
	
	if page:
		page.grab()
		hud.show_page_counter(page_counter, num_pages)

	if page_counter >= num_pages:
		player_got_all_pages()

func _jumpscare_trigger() -> void:
	get_tree().call_group(Jester.GROUP_NAME,"queue_free")
	
	if not no_jumpscare:
		$AnimationPlayer.play("Jumpscare")
		if randf() <= jester_teleport_chance:
			_teleport_player_after_jumpscare()

func _teleport_player_after_jumpscare() -> void:
	await get_tree().create_timer(1.95).timeout
	var target := _find_safe_tree_teleport_position()
	if target != Vector3.INF:
		player.global_position = target
		player.velocity = Vector3.ZERO
		player.rotation.y = randf() * TAU

func _find_safe_tree_teleport_position() -> Vector3:
	if not tree_teleport_areas:
		return Vector3.INF

	var areas: Array[Area3D] = []
	for child in tree_teleport_areas.get_children():
		if child is Area3D:
			areas.append(child)
	if areas.is_empty():
		return Vector3.INF

	var threats: Array[Node] = []
	threats.append_array(get_tree().get_nodes_in_group(Enemy.GROUP_NAME))
	threats.append_array(get_tree().get_nodes_in_group(StaticEnemy.GROUP_NAME))

	var space_state := get_world_3d().direct_space_state
	var probe_shape := SphereShape3D.new()
	probe_shape.radius = 0.8

	for _attempt in range(40):
		var area: Area3D = areas.pick_random()
		var col: CollisionShape3D = area.get_node_or_null("CollisionShape3D")
		if not col or not (col.shape is BoxShape3D):
			continue

		var half: Vector3 = (col.shape as BoxShape3D).size * 0.5
		var local_pt := Vector3(
			randf_range(-half.x, half.x),
			0.0,
			randf_range(-half.z, half.z)
		)
		var world_pt := col.global_transform * local_pt

		var ground_y := 0.0
		if terrain and terrain.data:
			var h := terrain.data.get_height(world_pt)
			if not is_nan(h):
				ground_y = h
		var candidate := Vector3(world_pt.x, ground_y + 1.2, world_pt.z)

		var too_close := false
		for threat in threats:
			if threat is Node3D and threat.global_position.distance_to(candidate) < min_enemy_distance_for_teleport:
				too_close = true
				break
		if too_close:
			continue

		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = probe_shape
		query.transform = Transform3D(Basis.IDENTITY, candidate)
		query.collision_mask = 1
		query.exclude = [player.get_rid()]
		if not space_state.intersect_shape(query, 1).is_empty():
			continue

		return candidate

	return Vector3.INF

func _fake_jumpscare_trigger() -> void:
	$AnimationPlayer.play("FakeJumpscare")

func _on_enemy_spawn_handler_spawn_enemy(enemy: Node3D, spawn: Vector3) -> void:
	
	if enemy is Jester:
		enemy.trigger_jumpscare.connect(_jumpscare_trigger, CONNECT_ONE_SHOT)
		enemy.trigger_fake.connect(_fake_jumpscare_trigger, CONNECT_ONE_SHOT)
	
	add_child(enemy)
	
	enemy.set_deferred("global_position", spawn)
	
func get_random_player() -> Player:
	var players = get_tree().get_nodes_in_group(Player.GROUP_NAME)
	
	if players.is_empty():
		return null
	
	return players.pick_random()
	
func get_random_enemy() -> Enemy:
	var enemies = get_tree().get_nodes_in_group(Enemy.GROUP_NAME)
	
	if enemies.is_empty():
		return null
	
	return enemies.pick_random()

func player_got_all_pages() -> void:
	
	enemy_spawner.deactivate()
	music_player.stop()
	await get_tree().create_timer(5).timeout
	player.set_process(false)
	hud.activate_black_screen()
	await get_tree().create_timer(4).timeout
	music_player.play()
	animation_player.play("FinalCutcene")
	music_player.play_static_sound()
	hud.deactivate_black_screen()
	player.set_process(true)
	
func get_good_ending() -> void:
	music_player.stop()
	player.set_process(false)
	hud.activate_black_screen()
	player.disable_flashlight()
	await get_tree().create_timer(5).timeout
	change_to_day_time()
	hud.deactivate_black_screen()
	music_player.play_daytime_ambience()
	player.set_process(true)
	
func enemy_got_player() -> void:
	
	if god_mode:
		return
	
	await instantiate_jumpscare()
	
	get_tree().change_scene_to_packed.call_deferred(game_over_scene)
	
func instantiate_jumpscare() -> void:
	
	music_player.stop()
	hud.visible = false
	shaders_screen.visible = false
	
	var scene : Control = jumpscare_scene.instantiate()
	
	scene.z_index = 1
	add_child.call_deferred(scene)
	
	await scene.jumpscare_finished
	
func player_got_bad_ending() -> void:
	
	await instantiate_jumpscare()
	
	get_tree().change_scene_to_packed.call_deferred(bad_ending_scene)

func _on_you_win_trigger_body_entered(_body: Node3D) -> void:
	music_player.stop()
	hud.activate_black_screen()
	await get_tree().create_timer(5).timeout
	
	if page_counter == 0:
		get_tree().change_scene_to_file.call_deferred("res://UI/ThirdEnding/ThirdEnding.tscn")
	elif page_counter >= num_pages:
		get_tree().change_scene_to_packed.call_deferred(you_win_scene)
	elif page_counter > 0:
		get_tree().change_scene_to_file.call_deferred("res://UI/FourthEnding/FourthEnding.tscn")
		

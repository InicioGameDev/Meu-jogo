extends Node

# Sistema de Progressão - Gerencia fases, chefões e loot automático
signal stage_completed(stage: int)
signal boss_defeated(boss: Enemy)
signal loot_gained(loot: Dictionary)

# Configurações de progressão
var current_stage: int = 1
var current_wave: int = 1
var max_waves_per_stage: int = 10
var boss_stages: Array[int] = [10, 20, 30, 40, 50] # Estágios com chefões

# Sistema de loot automático
var idle_timer: Timer
var last_play_time: float = 0.0
var idle_rewards_multiplier: float = 1.0

# Configurações de loot
var base_gold_per_minute: int = 10
var base_exp_per_minute: int = 5
var loot_tables: Dictionary = {}

func _ready():
	# Configurar timer de loot automático
	idle_timer = Timer.new()
	idle_timer.wait_time = 60.0 # 1 minuto
	idle_timer.timeout.connect(_on_idle_timer_timeout)
	add_child(idle_timer)
	idle_timer.start()
	
	# Inicializar tabelas de loot
	_initialize_loot_tables()
	
	# Carregar progresso salvo
	_load_progression()

func _initialize_loot_tables():
	# Tabela de loot por estágio
	loot_tables = {
		1: {
			"gold": {"min": 5, "max": 15},
			"exp": {"min": 2, "max": 8},
			"items": ["Health Potion", "Basic Sword"]
		},
		5: {
			"gold": {"min": 10, "max": 25},
			"exp": {"min": 5, "max": 12},
			"items": ["Mana Potion", "Iron Sword", "Leather Armor"]
		},
		10: {
			"gold": {"min": 20, "max": 40},
			"exp": {"min": 10, "max": 20},
			"items": ["Magic Potion", "Steel Sword", "Chain Mail"]
		}
	}

func get_current_stage_info() -> Dictionary:
	return {
		"stage": current_stage,
		"wave": current_wave,
		"is_boss_stage": is_boss_stage(),
		"next_boss_stage": get_next_boss_stage()
	}

func is_boss_stage() -> bool:
	return current_stage in boss_stages

func get_next_boss_stage() -> int:
	for boss_stage in boss_stages:
		if boss_stage > current_stage:
			return boss_stage
	return -1

func advance_stage():
	current_wave += 1
	
	if current_wave > max_waves_per_stage:
		current_stage += 1
		current_wave = 1
		stage_completed.emit(current_stage - 1)
		
		# Dar recompensas por completar estágio
		_give_stage_completion_rewards()

func _give_stage_completion_rewards():
	var gold_reward = current_stage * 50
	var exp_reward = current_stage * 20
	
	GameManager.add_gold(gold_reward)
	
	# Dar experiência para todos os heróis
	for hero in GameManager.heroes:
		hero.add_experience(exp_reward)

func create_enemy_for_stage() -> Enemy:
	var enemy_level = current_stage + randi_range(-1, 2)
	enemy_level = max(1, enemy_level)
	
	if is_boss_stage():
		return Enemy.create_boss_enemy(enemy_level)
	else:
		return Enemy.create_random_enemy(enemy_level)

func get_stage_loot() -> Dictionary:
	# Encontrar tabela de loot apropriada
	var loot_table = null
	for stage in loot_tables.keys():
		if stage <= current_stage:
			loot_table = loot_tables[stage]
	
	if not loot_table:
		loot_table = loot_tables[1] # Fallback
	
	var loot = {
		"gold": randi_range(loot_table.gold.min, loot_table.gold.max),
		"exp": randi_range(loot_table.exp.min, loot_table.exp.max),
		"items": []
	}
	
	# Chance de item (30%)
	if randf() < 0.3:
		var random_item = loot_table.items[randi() % loot_table.items.size()]
		loot.items.append(random_item)
	
	return loot

func _on_idle_timer_timeout():
	# Calcular tempo offline
	var current_time = Time.get_ticks_msec() / 1000.0
	var time_offline = current_time - last_play_time
	
	# Dar recompensas offline (máximo 8 horas)
	var max_offline_hours = 8.0
	var offline_hours = min(time_offline / 3600.0, max_offline_hours)
	
	if offline_hours > 0.1: # Pelo menos 6 minutos offline
		_give_idle_rewards(offline_hours)
	
	last_play_time = current_time

func _give_idle_rewards(hours_offline: float):
	var gold_reward = int(base_gold_per_minute * hours_offline * 60 * idle_rewards_multiplier)
	var exp_reward = int(base_exp_per_minute * hours_offline * 60 * idle_rewards_multiplier)
	
	GameManager.add_gold(gold_reward)
	
	# Dar experiência para todos os heróis
	for hero in GameManager.heroes:
		hero.add_experience(exp_reward)
	
	# Mostrar notificação
	_show_idle_rewards_notification(gold_reward, exp_reward, hours_offline)

func _show_idle_rewards_notification(gold: int, experience: int, hours: float):
	var notification_ui = Label.new()
	notification_ui.text = "Offline Rewards!\n" + str(int(hours * 60)) + " minutes offline\n" + str(gold) + " Gold, " + str(experience) + " XP"
	notification_ui.add_theme_color_override("font_color", Color.GOLD)
	notification_ui.add_theme_font_size_override("font_size", 20)
	get_viewport().add_child(notification_ui)
	
	# Posicionar no centro
	notification_ui.position = Vector2(300, 200)
	
	# Animar e remover
	var tween = create_tween()
	tween.tween_property(notification_ui, "modulate:a", 0.0, 3.0)
	tween.tween_callback(notification_ui.queue_free)

func update_play_time():
	last_play_time = Time.get_ticks_msec() / 1000.0

func save_progression():
	var save_data = {
		"current_stage": current_stage,
		"current_wave": current_wave,
		"last_play_time": last_play_time,
		"idle_rewards_multiplier": idle_rewards_multiplier
	}
	
	var save_file = FileAccess.open("user://progression.save", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(save_data))
		save_file.close()

func _load_progression():
	var save_file = FileAccess.open("user://progression.save", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		save_file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.data
			current_stage = save_data.get("current_stage", 1)
			current_wave = save_data.get("current_wave", 1)
			last_play_time = save_data.get("last_play_time", Time.get_ticks_msec() / 1000.0)
			idle_rewards_multiplier = save_data.get("idle_rewards_multiplier", 1.0)

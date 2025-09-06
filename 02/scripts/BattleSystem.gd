class_name BattleSystem
extends Node2D

# Sistema de Batalha Automática
signal battle_started()
signal battle_ended(victory: bool)
signal enemy_defeated(enemy: Enemy)
signal hero_damaged(hero: Hero, damage: int)

# Configurações de batalha
var battle_active: bool = false
var battle_timer: Timer
var auto_attack_timer: Timer
var battle_duration: float = 0.0

# Heróis e inimigos
var player_heroes: Array[Hero] = []
var enemies: Array[Enemy] = []
var current_enemy: Enemy

# Sistema de turnos
var turn_order: Array = []
var current_turn: int = 0

# Configurações de batalha
var auto_attack_interval: float = 2.0
var battle_timeout: float = 60.0

func _ready():
	# Configurar timers
	battle_timer = Timer.new()
	battle_timer.wait_time = battle_timeout
	battle_timer.timeout.connect(_on_battle_timeout)
	add_child(battle_timer)
	
	auto_attack_timer = Timer.new()
	auto_attack_timer.wait_time = auto_attack_interval
	auto_attack_timer.timeout.connect(_on_auto_attack)
	add_child(auto_attack_timer)

func start_battle(heroes: Array[Hero], enemy: Enemy):
	if battle_active:
		return
	
	player_heroes = heroes.duplicate()
	enemies = [enemy]
	current_enemy = enemy
	
	battle_active = true
	battle_duration = 0.0
	
	# Iniciar timers
	battle_timer.start()
	auto_attack_timer.start()
	
	# Configurar ordem de turnos
	_setup_turn_order()
	
	battle_started.emit()

func _setup_turn_order():
	turn_order.clear()
	
	# Adicionar heróis
	for hero in player_heroes:
		turn_order.append({"type": "hero", "entity": hero, "speed": hero.attack})
	
	# Adicionar inimigos
	for enemy in enemies:
		turn_order.append({"type": "enemy", "entity": enemy, "speed": enemy.attack})
	
	# Ordenar por velocidade (mais rápido primeiro)
	turn_order.sort_custom(func(a, b): return a.speed > b.speed)
	
	current_turn = 0

func _on_auto_attack():
	if not battle_active:
		return
	
	# Executar turno automático
	_execute_turn()

func _execute_turn():
	if turn_order.is_empty():
		return
	
	var current_entity = turn_order[current_turn]
	
	if current_entity.type == "hero":
		_hero_attack(current_entity.entity)
	elif current_entity.type == "enemy":
		_enemy_attack(current_entity.entity)
	
	# Próximo turno
	current_turn = (current_turn + 1) % turn_order.size()
	
	# Verificar condições de vitória/derrota
	_check_battle_end()

func _hero_attack(hero: Hero):
	if not current_enemy or current_enemy.health <= 0:
		return
	
	var damage = _calculate_damage(hero.attack, current_enemy.defense)
	current_enemy.take_damage(damage)
	
	# Verificar se inimigo foi derrotado
	if current_enemy.health <= 0:
		enemy_defeated.emit(current_enemy)
		_remove_dead_enemies()

func _enemy_attack(enemy: Enemy):
	if player_heroes.is_empty():
		return
	
	# Atacar herói com menos vida
	var target_hero = _get_weakest_hero()
	if target_hero:
		var damage = _calculate_damage(enemy.attack, target_hero.defense)
		target_hero.take_damage(damage)
		hero_damaged.emit(target_hero, damage)

func _calculate_damage(attack: int, defense: int) -> int:
	var base_damage = max(1, attack - defense)
	var variance = randi_range(-2, 2)
	return max(1, base_damage + variance)

func _get_weakest_hero() -> Hero:
	if player_heroes.is_empty():
		return null
	
	var weakest = player_heroes[0]
	for hero in player_heroes:
		if hero.health < weakest.health:
			weakest = hero
	return weakest

func _remove_dead_enemies():
	enemies = enemies.filter(func(enemy): return enemy.health > 0)
	if not enemies.is_empty():
		current_enemy = enemies[0]
	else:
		current_enemy = null

func _check_battle_end():
	# Verificar se todos os inimigos foram derrotados
	var all_enemies_dead = enemies.all(func(enemy): return enemy.health <= 0)
	
	# Verificar se todos os heróis foram derrotados
	var all_heroes_dead = player_heroes.all(func(hero): return hero.health <= 0)
	
	if all_enemies_dead:
		end_battle(true)
	elif all_heroes_dead:
		end_battle(false)

func _on_battle_timeout():
	end_battle(false)

func end_battle(victory: bool):
	if not battle_active:
		return
	
	battle_active = false
	battle_timer.stop()
	auto_attack_timer.stop()
	
	# Dar recompensas se vitória
	if victory:
		_give_battle_rewards()
	
	battle_ended.emit(victory)

func _give_battle_rewards():
	var gold_reward = current_enemy.level * 10
	var exp_reward = current_enemy.level * 5
	
	GameManager.add_gold(gold_reward)
	
	# Dar experiência para heróis sobreviventes
	for hero in player_heroes:
		if hero.health > 0:
			hero.add_experience(exp_reward)

func pause_battle():
	if battle_active:
		battle_timer.paused = true
		auto_attack_timer.paused = true

func resume_battle():
	if battle_active:
		battle_timer.paused = false
		auto_attack_timer.paused = false

func get_battle_status() -> Dictionary:
	return {
		"active": battle_active,
		"duration": battle_duration,
		"heroes_alive": player_heroes.filter(func(h): return h.health > 0).size(),
		"enemies_alive": enemies.filter(func(e): return e.health > 0).size(),
		"current_enemy": current_enemy
	}

# Sistema de habilidades especiais
func use_hero_ability(hero: Hero, ability_name: String) -> bool:
	if not battle_active or not hero.can_use_ability(ability_name):
		return false
	
	match ability_name:
		"Double Strike":
			_hero_attack(hero)
			_hero_attack(hero)
		"Shield":
			hero.defense *= 2
			# Remover buff após 3 turnos
			await get_tree().create_timer(6.0).timeout
			hero.defense /= 2
		"Heal":
			hero.health = min(hero.max_health, hero.health + hero.max_health / 2.0)
	
	hero.use_ability(ability_name)
	return true

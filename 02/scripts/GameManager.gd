extends Node

# GameManager - Controla o estado global do jogo
signal resources_changed(gold: int, gems: int, energy: int)
signal hero_updated(hero: Hero)
signal level_completed(level: int)

# A classe Hero está disponível globalmente

# Recursos do jogador
var gold: int = 1000
var gems: int = 100
var energy: int = 120
var max_energy: int = 120
var current_level: int = 1
var experience: int = 0

# Sistema de energia
var energy_timer: Timer
var energy_regen_rate: int = 1 # energia por minuto

# Heróis do jogador
var heroes: Array[Hero] = []
var max_heroes: int = 20

# Configurações de batalha
var battle_in_progress: bool = false
var current_stage: int = 1

func _ready():
	# Inicializar timer de energia
	energy_timer = Timer.new()
	energy_timer.wait_time = 60.0 # 1 minuto
	energy_timer.timeout.connect(_on_energy_timer_timeout)
	add_child(energy_timer)
	energy_timer.start()
	
	# Criar heróis iniciais
	_create_initial_heroes()
	
	# Emitir sinal inicial
	resources_changed.emit(gold, gems, energy)

func _create_initial_heroes():
	# Criar 3 heróis iniciais
	for i in range(3):
		var hero = Hero.new()
		hero.initialize("Knight", "Common", 1)
		heroes.append(hero)

func _on_energy_timer_timeout():
	if energy < max_energy:
		energy += energy_regen_rate
		energy = min(energy, max_energy)
		resources_changed.emit(gold, gems, energy)

func add_gold(amount: int):
	gold += amount
	resources_changed.emit(gold, gems, energy)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		resources_changed.emit(gold, gems, energy)
		return true
	return false

func add_gems(amount: int):
	gems += amount
	resources_changed.emit(gold, gems, energy)

func spend_gems(amount: int) -> bool:
	if gems >= amount:
		gems -= amount
		resources_changed.emit(gold, gems, energy)
		return true
	return false

func spend_energy(amount: int) -> bool:
	if energy >= amount:
		energy -= amount
		resources_changed.emit(gold, gems, energy)
		return true
	return false

func add_hero(hero: Hero) -> bool:
	if heroes.size() < max_heroes:
		heroes.append(hero)
		hero_updated.emit(hero)
		return true
	return false

func remove_hero(hero: Hero):
	var index = heroes.find(hero)
	if index != -1:
		heroes.remove_at(index)

func get_heroes_by_rarity(rarity: String) -> Array[Hero]:
	var result: Array[Hero] = []
	for hero in heroes:
		if hero.rarity == rarity:
			result.append(hero)
	return result

func get_heroes_by_level(level: int) -> Array[Hero]:
	var result: Array[Hero] = []
	for hero in heroes:
		if hero.level == level:
			result.append(hero)
	return result

func complete_level():
	current_level += 1
	# Recompensas por completar nível
	add_gold(current_level * 50)
	add_gems(current_level * 2)
	level_completed.emit(current_level)

func save_game():
	var save_data = {
		"gold": gold,
		"gems": gems,
		"energy": energy,
		"current_level": current_level,
		"experience": experience,
		"heroes": []
	}
	
	for hero in heroes:
		if hero and hero.has_method("to_dict"):
			var hero_data = hero.to_dict()
			save_data.heroes.append({
				"name": hero_data.get("name", "Knight"),
				"rarity": hero_data.get("rarity", "Common"),
				"level": hero_data.get("level", 1),
				"attack": hero_data.get("attack", 10),
				"defense": hero_data.get("defense", 5),
				"experience": hero_data.get("experience", 0)
			})
	
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(save_data))
		save_file.close()

func load_game():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		save_file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.data
			gold = save_data.get("gold", 1000)
			gems = save_data.get("gems", 100)
			energy = save_data.get("energy", 120)
			current_level = save_data.get("current_level", 1)
			experience = save_data.get("experience", 0)
			
			heroes.clear()
			for hero_data in save_data.get("heroes", []):
				var hero = Hero.new()
				hero.from_dict(hero_data)
				heroes.append(hero)
			
			resources_changed.emit(gold, gems, energy)

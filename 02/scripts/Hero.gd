class_name Hero
extends Node2D

# Sistema de Heróis - Core do jogo
signal hero_updated(hero: Hero)
signal hero_merged(hero: Hero)

# Propriedades básicas
var hero_name: String = "Knight"
var rarity: String = "Common" # Common, Rare, Epic, Legendary
var level: int = 1
var attack: int = 10
var defense: int = 5
var health: int = 100
var max_health: int = 100
var experience: int = 0
var experience_to_next: int = 100

# Propriedades visuais
var color: Color = Color.WHITE
var size: float = 1.0

# Sistema de habilidades
var abilities: Array[String] = []
var cooldowns: Dictionary = {}

# Configurações por raridade
var rarity_config = {
	"Common": {"color": Color.WHITE, "multiplier": 1.0, "abilities": []},
	"Rare": {"color": Color.BLUE, "multiplier": 1.5, "abilities": ["Double Strike"]},
	"Epic": {"color": Color.PURPLE, "multiplier": 2.0, "abilities": ["Double Strike", "Shield"]},
	"Legendary": {"color": Color.GOLD, "multiplier": 3.0, "abilities": ["Double Strike", "Shield", "Heal"]}
}

func _ready():
	update_visuals()

func initialize(hero_name: String, hero_rarity: String, hero_level: int):
	self.hero_name = hero_name
	rarity = hero_rarity
	level = hero_level
	_update_stats()
	update_visuals()

func _update_stats():
	var config = rarity_config[rarity]
	var base_attack = 10 + (level - 1) * 5
	var base_defense = 5 + (level - 1) * 3
	var base_health = 100 + (level - 1) * 20
	
	attack = int(base_attack * config.multiplier)
	defense = int(base_defense * config.multiplier)
	health = int(base_health * config.multiplier)
	max_health = health
	
	# Experiência necessária para próximo nível
	experience_to_next = level * 100
	
	# Habilidades baseadas na raridade
	abilities = config.abilities.duplicate()

func update_visuals():
	var config = rarity_config[rarity]
	color = config.color
	size = 1.0 + (level - 1) * 0.1
	
	# Atualizar sprite se existir
	if has_node("Sprite2D"):
		var sprite = $Sprite2D
		sprite.modulate = color
		sprite.scale = Vector2(size, size)

func merge_with(other: Hero) -> Hero:
	if can_merge_with(other):
		var new_hero = Hero.new()
		new_hero.hero_name = hero_name
		new_hero.rarity = rarity
		new_hero.level = level + 1
		new_hero._update_stats()
		new_hero.update_visuals()
		
		# Adicionar experiência baseada no merge
		new_hero.experience = (experience + other.experience) / 2.0
		
		hero_merged.emit(new_hero)
		return new_hero
	return null

func can_merge_with(other: Hero) -> bool:
	return (other.hero_name == hero_name and 
			other.rarity == rarity and 
			other.level == level and
			level < 50) # Limite máximo de nível

func add_experience(amount: int):
	experience += amount
	while experience >= experience_to_next:
		experience -= experience_to_next
		level_up()

func level_up():
	level += 1
	_update_stats()
	update_visuals()
	hero_updated.emit(self)

func get_power() -> int:
	return attack + defense + health

func get_rarity_value() -> int:
	match rarity:
		"Common": return 1
		"Rare": return 2
		"Epic": return 3
		"Legendary": return 4
		_: return 1

func can_use_ability(ability_name: String) -> bool:
	if not abilities.has(ability_name):
		return false
	
	var current_time = Time.get_ticks_msec() / 1000.0
	var last_used = cooldowns.get(ability_name, 0)
	var cooldown_time = get_ability_cooldown(ability_name)
	
	return (current_time - last_used) >= cooldown_time

func use_ability(ability_name: String) -> bool:
	if can_use_ability(ability_name):
		var current_time = Time.get_ticks_msec() / 1000.0
		cooldowns[ability_name] = current_time
		return true
	return false

func get_ability_cooldown(ability_name: String) -> float:
	match ability_name:
		"Double Strike": return 5.0
		"Shield": return 10.0
		"Heal": return 15.0
		_: return 0.0

func get_merge_cost() -> int:
	return level * 10

func get_upgrade_cost() -> int:
	return level * 50

func upgrade():
	var cost = get_upgrade_cost()
	if GameManager.spend_gold(cost):
		add_experience(int(experience_to_next / 2.0))
		return true
	return false

func to_dict() -> Dictionary:
	return {
		"name": hero_name,
		"rarity": rarity,
		"level": level,
		"attack": attack,
		"defense": defense,
		"health": health,
		"max_health": max_health,
		"experience": experience,
		"experience_to_next": experience_to_next,
		"abilities": abilities
	}

func from_dict(data: Dictionary):
	hero_name = data.get("name", "Knight")
	rarity = data.get("rarity", "Common")
	level = data.get("level", 1)
	attack = data.get("attack", 10)
	defense = data.get("defense", 5)
	health = data.get("health", 100)
	max_health = data.get("max_health", 100)
	experience = data.get("experience", 0)
	experience_to_next = data.get("experience_to_next", 100)
	abilities = data.get("abilities", [])
	
	_update_stats()
	update_visuals()

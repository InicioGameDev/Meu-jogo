class_name Enemy
extends Node2D

# Sistema de Inimigos
signal enemy_defeated(enemy: Enemy)
signal enemy_attacked(enemy: Enemy, damage: int)

# Propriedades básicas
var enemy_name: String = "Goblin"
var level: int = 1
var attack: int = 8
var defense: int = 3
var health: int = 50
var max_health: int = 50
var experience_reward: int = 10
var gold_reward: int = 5

# Propriedades visuais
var color: Color = Color.RED
var size: float = 1.0

# Tipos de inimigos
static var enemy_types = {
	"Goblin": {"color": Color.GREEN, "base_attack": 8, "base_defense": 3, "base_health": 50},
	"Orc": {"color": Color.BROWN, "base_attack": 12, "base_defense": 5, "base_health": 80},
	"Troll": {"color": Color.PURPLE, "base_attack": 15, "base_defense": 8, "base_health": 120},
	"Dragon": {"color": Color.RED, "base_attack": 25, "base_defense": 15, "base_health": 200}
}

func _ready():
	update_visuals()

func initialize(enemy_name: String, enemy_level: int):
	self.enemy_name = enemy_name
	self.level = enemy_level
	_update_stats()
	update_visuals()

func _update_stats():
	var config = enemy_types.get(enemy_name, enemy_types["Goblin"])
	
	attack = config.base_attack + (level - 1) * 3
	defense = config.base_defense + (level - 1) * 2
	health = config.base_health + (level - 1) * 15
	max_health = health
	
	# Recompensas baseadas no nível
	experience_reward = level * 5
	gold_reward = level * 3

func update_visuals():
	var config = enemy_types.get(enemy_name, enemy_types["Goblin"])
	color = config.color
	size = 1.0 + (level - 1) * 0.1
	
	# Atualizar sprite se existir
	if has_node("Sprite2D"):
		var sprite = $Sprite2D
		sprite.modulate = color
		sprite.scale = Vector2(size, size)

func take_damage(damage: int):
	health -= damage
	health = max(0, health)
	
	enemy_attacked.emit(self, damage)
	
	if health <= 0:
		enemy_defeated.emit(self)

func get_power() -> int:
	return attack + defense + health

func is_alive() -> bool:
	return health > 0

func get_health_percentage() -> float:
	return float(health) / float(max_health)

# Sistema de chefões
func is_boss() -> bool:
	return level % 10 == 0

func get_boss_multiplier() -> float:
	if is_boss():
		return 2.0
	return 1.0

func get_scaled_stats() -> Dictionary:
	var multiplier = get_boss_multiplier()
	return {
		"attack": int(attack * multiplier),
		"defense": int(defense * multiplier),
		"health": int(health * multiplier),
		"max_health": int(max_health * multiplier)
	}

# Geração de inimigos
static func create_random_enemy(enemy_level: int) -> Enemy:
	var enemy_names = enemy_types.keys()
	var random_name = enemy_names[randi() % enemy_names.size()]
	
	var enemy = Enemy.new()
	enemy.initialize(random_name, enemy_level)
	return enemy

static func create_boss_enemy(boss_level: int) -> Enemy:
	var enemy = Enemy.new()
	enemy.initialize("Dragon", boss_level)
	return enemy

func to_dict() -> Dictionary:
	return {
		"name": enemy_name,
		"level": level,
		"attack": attack,
		"defense": defense,
		"health": health,
		"max_health": max_health,
		"experience_reward": experience_reward,
		"gold_reward": gold_reward
	}

func from_dict(data: Dictionary):
	enemy_name = data.get("name", "Goblin")
	level = data.get("level", 1)
	attack = data.get("attack", 8)
	defense = data.get("defense", 3)
	health = data.get("health", 50)
	max_health = data.get("max_health", 50)
	experience_reward = data.get("experience_reward", 10)
	gold_reward = data.get("gold_reward", 5)
	
	_update_stats()
	update_visuals()

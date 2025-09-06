class_name TalentUI
extends Control

# Interface de Talentos
signal talent_closed()
signal talent_purchased(talent_name: String)

# Referências da UI
@onready var back_button: Button = $TopBar/BackButton
@onready var talent_title: Label = $TopBar/TalentTitle
@onready var player_level: Label = $TopBar/PlayerInfo/PlayerLevel
@onready var talent_points: Label = $TopBar/PlayerInfo/TalentPoints
@onready var talent_tree: VBoxContainer = $MainArea/TalentTree

# Talentos
@onready var defense_talent: Button = $MainArea/TalentTree/Row1/DefenseTalent
@onready var health_talent: Button = $MainArea/TalentTree/Row1/HealthTalent
@onready var strength_talent: Button = $MainArea/TalentTree/Row1/StrengthTalent
@onready var chicken_talent: Button = $MainArea/TalentTree/Row2/ChickenTalent
@onready var legion_talent: Button = $MainArea/TalentTree/Row2/LegionTalent
@onready var speed_talent: Button = $MainArea/TalentTree/Row3/SpeedTalent
@onready var luck_talent: Button = $MainArea/TalentTree/Row3/LuckTalent
@onready var magic_talent: Button = $MainArea/TalentTree/Row3/MagicTalent

# Estado dos talentos
var talent_data: Dictionary = {}
var available_talent_points: int = 0
var talent_buttons: Array[Button] = []

func _ready():
	# Conectar sinais
	back_button.pressed.connect(_on_back_button_pressed)
	
	# Coletar botões de talento
	talent_buttons = [
		defense_talent, health_talent, strength_talent,
		chicken_talent, legion_talent, speed_talent,
		luck_talent, magic_talent
	]
	
	# Conectar sinais dos talentos
	for button in talent_buttons:
		button.pressed.connect(_on_talent_button_pressed.bind(button))
	
	# Inicializar sistema de talentos
	_initialize_talents()
	_update_ui()

func _initialize_talents():
	# Configurações dos talentos
	talent_data = {
		"defense": {
			"name": "Defense",
			"description": "Increases all heroes' defense by 5",
			"cost": 1,
			"max_level": 10,
			"current_level": 0,
			"icon": "🛡",
			"bonus_per_level": 5
		},
		"health": {
			"name": "Health",
			"description": "Increases all heroes' health by 20",
			"cost": 1,
			"max_level": 10,
			"current_level": 0,
			"icon": "❤",
			"bonus_per_level": 20
		},
		"strength": {
			"name": "Strength",
			"description": "Increases all heroes' attack by 10",
			"cost": 1,
			"max_level": 10,
			"current_level": 0,
			"bonus_per_level": 10
		},
		"chicken": {
			"name": "Chicken",
			"description": "Increases chicken hero effectiveness",
			"cost": 2,
			"max_level": 5,
			"current_level": 0,
			"icon": "🐔",
			"bonus_per_level": 1
		},
		"legion": {
			"name": "Legion",
			"description": "Increases maximum hero capacity",
			"cost": 3,
			"max_level": 5,
			"current_level": 0,
			"icon": "👥",
			"bonus_per_level": 3
		},
		"speed": {
			"name": "Speed",
			"description": "Increases battle speed",
			"cost": 2,
			"max_level": 5,
			"current_level": 0,
			"icon": "⚡",
			"bonus_per_level": 2
		},
		"luck": {
			"name": "Luck",
			"description": "Increases drop rates and critical hit chance",
			"cost": 2,
			"max_level": 5,
			"current_level": 0,
			"icon": "🍀",
			"bonus_per_level": 1
		},
		"magic": {
			"name": "Magic",
			"description": "Increases magical hero effectiveness",
			"cost": 2,
			"max_level": 5,
			"current_level": 0,
			"icon": "✨",
			"bonus_per_level": 3
		}
	}

func _update_ui():
	# Atualizar informações do jogador
	player_level.text = "Lv." + str(GameManager.current_level)
	available_talent_points = _calculate_talent_points()
	talent_points.text = "Points: " + str(available_talent_points)
	
	# Atualizar botões de talento
	_update_talent_buttons()

func _calculate_talent_points() -> int:
	# Calcular pontos de talento baseados no nível do jogador
	return max(0, GameManager.current_level - 1)

func _update_talent_buttons():
	var talent_names = ["defense", "health", "strength", "chicken", "legion", "speed", "luck", "magic"]
	
	for i in range(talent_buttons.size()):
		var button = talent_buttons[i]
		var talent_name = talent_names[i]
		var talent = talent_data[talent_name]
		
		# Atualizar texto do botão
		var level_text = " (" + str(talent.current_level) + "/" + str(talent.max_level) + ")"
		button.text = talent.icon + "\n" + talent.name + level_text
		
		# Verificar se pode ser comprado
		var can_purchase = (available_talent_points >= talent.cost and 
						   talent.current_level < talent.max_level)
		
		# Atualizar aparência
		if talent.current_level >= talent.max_level:
			button.modulate = Color(0.5, 0.5, 0.5) # Cinza para max level
			button.disabled = true
		elif can_purchase:
			button.modulate = Color.WHITE
			button.disabled = false
		else:
			button.modulate = Color(0.7, 0.7, 0.7) # Cinza claro para não disponível
			button.disabled = true

func _on_back_button_pressed():
	talent_closed.emit()

func _on_talent_button_pressed(button: Button):
	var talent_names = ["defense", "health", "strength", "chicken", "legion", "speed", "luck", "magic"]
	var button_index = talent_buttons.find(button)
	
	if button_index != -1:
		var talent_name = talent_names[button_index]
		_purchase_talent(talent_name)

func _purchase_talent(talent_name: String):
	var talent = talent_data[talent_name]
	
	# Verificar se pode comprar
	if available_talent_points < talent.cost:
		_show_notification("Not enough talent points!")
		return
	
	if talent.current_level >= talent.max_level:
		_show_notification("Talent is already at maximum level!")
		return
	
	# Comprar talento
	talent.current_level += 1
	available_talent_points -= talent.cost
	
	# Aplicar efeito do talento
	_apply_talent_effect(talent_name)
	
	# Atualizar UI
	_update_ui()
	
	# Mostrar notificação
	_show_notification(talent.name + " upgraded to level " + str(talent.current_level) + "!")
	
	talent_purchased.emit(talent_name)

func _apply_talent_effect(talent_name: String):
	var talent = talent_data[talent_name]
	var bonus = talent.bonus_per_level
	
	match talent_name:
		"defense":
			# Aplicar bônus de defesa a todos os heróis
			for hero in GameManager.heroes:
				hero.defense += bonus
		"health":
			# Aplicar bônus de vida a todos os heróis
			for hero in GameManager.heroes:
				hero.max_health += bonus
				hero.health += bonus
		"strength":
			# Aplicar bônus de ataque a todos os heróis
			for hero in GameManager.heroes:
				hero.attack += bonus
		"legion":
			# Aumentar capacidade máxima de heróis
			GameManager.max_heroes += bonus
		"chicken", "magic", "speed", "luck":
			# Efeitos especiais (implementar depois)
			pass

func _show_notification(message: String):
	# Criar notificação simples
	var notification = Label.new()
	notification.text = message
	notification.add_theme_color_override("font_color", Color.YELLOW)
	notification.add_theme_font_size_override("font_size", 18)
	get_viewport().add_child(notification)
	
	# Posicionar no centro
	notification.position = Vector2(400, 300)
	
	# Animar e remover
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 2.0)
	tween.tween_callback(notification.queue_free)

# Sistema de save/load para talentos
func save_talents():
	var save_data = {
		"talents": talent_data,
		"available_points": available_talent_points
	}
	
	var save_file = FileAccess.open("user://talents.save", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(save_data))
		save_file.close()

func load_talents():
	var save_file = FileAccess.open("user://talents.save", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		save_file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.data
			talent_data = save_data.get("talents", talent_data)
			available_talent_points = save_data.get("available_points", 0)
			_update_ui()

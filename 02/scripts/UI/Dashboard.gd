class_name Dashboard
extends Control

# Dashboard Principal - Interface principal do jogo
signal battle_requested()
signal shop_requested()
signal inventory_requested()
signal upgrade_requested()
signal talent_requested()

# Referências da UI
@onready var player_name_label: Label = $TopBar/PlayerInfo/PlayerName
@onready var player_level_label: Label = $TopBar/PlayerInfo/PlayerLevel
@onready var xp_bar: ProgressBar = $TopBar/PlayerInfo/XPBar
@onready var energy_label: Label = $TopBar/Resources/Energy/EnergyLabel
@onready var energy_timer: Label = $TopBar/Resources/Energy/EnergyTimer
@onready var gems_label: Label = $TopBar/Resources/Gems/GemsLabel
@onready var gold_label: Label = $TopBar/Resources/Gold/GoldLabel
@onready var stage_label: Label = $MainArea/BattleArea/StageInfo/StageLabel
@onready var battle_button: Button = $MainArea/BattleArea/BattleButton
@onready var heroes_grid: GridContainer = $MainArea/HeroesArea/HeroesGrid

# Botões de navegação
@onready var shop_button: Button = $BottomBar/ShopButton
@onready var inventory_button: Button = $BottomBar/InventoryButton
@onready var upgrade_button: Button = $BottomBar/UpgradeButton
@onready var home_button: Button = $BottomBar/HomeButton
@onready var talent_button: Button = $BottomBar/TalentButton

# Sistema de heróis
var hero_cards: Array[HeroCard] = []
var selected_heroes: Array[Hero] = []

func _ready():
	# Conectar sinais
	GameManager.resources_changed.connect(_on_resources_changed)
	GameManager.hero_updated.connect(_on_hero_updated)
	GameManager.level_completed.connect(_on_level_completed)
	
	# Conectar botões
	battle_button.pressed.connect(_on_battle_button_pressed)
	shop_button.pressed.connect(_on_shop_button_pressed)
	inventory_button.pressed.connect(_on_inventory_button_pressed)
	upgrade_button.pressed.connect(_on_upgrade_button_pressed)
	talent_button.pressed.connect(_on_talent_button_pressed)
	
	# Inicializar interface
	_update_ui()
	_create_hero_cards()

func _update_ui():
	# Atualizar informações do jogador
	player_name_label.text = "Unusual"
	player_level_label.text = "LV." + str(GameManager.current_level)
	
	# Atualizar recursos
	energy_label.text = str(GameManager.energy) + "/" + str(GameManager.max_energy)
	gems_label.text = str(GameManager.gems)
	gold_label.text = str(GameManager.gold)
	
	# Atualizar estágio
	stage_label.text = "Stage: " + str(GameManager.current_level) + "-1"
	
	# Atualizar timer de energia
	_update_energy_timer()

func _update_energy_timer():
	var remaining_energy = GameManager.max_energy - GameManager.energy
	var minutes = remaining_energy / GameManager.energy_regen_rate
	var seconds = (minutes - int(minutes)) * 60
	energy_timer.text = "%02d:%02d" % [int(minutes), int(seconds)]

func _create_hero_cards():
	# Limpar cards existentes
	for card in hero_cards:
		card.queue_free()
	hero_cards.clear()
	
	# Criar cards para cada herói
	for hero in GameManager.heroes:
		var card = _create_hero_card(hero)
		heroes_grid.add_child(card)
		hero_cards.append(card)

func _create_hero_card(hero: Hero) -> HeroCard:
	var card_scene = preload("res://scenes/UI/HeroCard.tscn")
	var card = card_scene.instantiate()
	card.setup_hero(hero)
	card.hero_selected.connect(_on_hero_selected)
	card.hero_deselected.connect(_on_hero_deselected)
	return card

func _on_hero_selected(hero: Hero):
	if selected_heroes.size() < 5: # Máximo 5 heróis por batalha
		selected_heroes.append(hero)
		_update_battle_button()

func _on_hero_deselected(hero: Hero):
	selected_heroes.erase(hero)
	_update_battle_button()

func _update_battle_button():
	battle_button.disabled = selected_heroes.is_empty() or GameManager.energy < 10
	battle_button.text = "Start Battle (" + str(selected_heroes.size()) + "/5)"

func _on_battle_button_pressed():
	if selected_heroes.size() > 0 and GameManager.energy >= 10:
		GameManager.spend_energy(10)
		battle_requested.emit()

func _on_shop_button_pressed():
	shop_requested.emit()

func _on_inventory_button_pressed():
	inventory_requested.emit()

func _on_upgrade_button_pressed():
	upgrade_requested.emit()

func _on_talent_button_pressed():
	talent_requested.emit()

func _on_resources_changed(gold: int, gems: int, energy: int):
	_update_ui()

func _on_hero_updated(hero: Hero):
	# Atualizar card específico
	for card in hero_cards:
		if card.hero == hero:
			card.update_display()
			break

func _on_level_completed(level: int):
	# Mostrar notificação de nível completado
	_show_notification("Level " + str(level) + " completed!")

func _show_notification(message: String):
	# Criar notificação simples
	var notification = Label.new()
	notification.text = message
	notification.add_theme_color_override("font_color", Color.YELLOW)
	notification.add_theme_font_size_override("font_size", 24)
	add_child(notification)
	
	# Posicionar no centro
	notification.position = Vector2(size.x / 2 - notification.size.x / 2, 200)
	
	# Animar e remover
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 2.0)
	tween.tween_callback(notification.queue_free)

# Sistema de merge visual
func show_merge_opportunity(hero1: Hero, hero2: Hero):
	# Destacar heróis que podem ser mergeados
	for card in hero_cards:
		if card.hero == hero1 or card.hero == hero2:
			card.highlight_for_merge()

func hide_merge_opportunities():
	for card in hero_cards:
		card.stop_highlight()

# Sistema de notificações
func show_energy_full_notification():
	_show_notification("Energy is full!")

func show_hero_acquired_notification(hero: Hero):
	_show_notification("New hero acquired: " + hero.hero_name)

func show_level_up_notification(hero: Hero):
	_show_notification(hero.hero_name + " leveled up!")

# Atualização periódica
func _process(delta):
	_update_energy_timer()

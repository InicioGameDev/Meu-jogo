class_name ShopUI
extends Control

# Interface da Loja
signal shop_closed()
signal item_purchased(item: Dictionary)

# Referências da UI
@onready var back_button: Button = $TopBar/BackButton
@onready var shop_title: Label = $TopBar/ShopTitle
@onready var gold_label: Label = $TopBar/Resources/GoldLabel
@onready var gems_label: Label = $TopBar/Resources/GemsLabel
@onready var heroes_tab: Button = $MainArea/ShopTabs/HeroesTab
@onready var items_tab: Button = $MainArea/ShopTabs/ItemsTab
@onready var gems_tab: Button = $MainArea/ShopTabs/GemsTab
@onready var shop_grid: GridContainer = $MainArea/ShopContent/ShopGrid
@onready var refresh_button: Button = $BottomBar/RefreshButton
@onready var daily_deals_button: Button = $BottomBar/DailyDeals

# Estado da loja
var current_tab: String = "heroes"
var shop_items: Array[Dictionary] = []
var daily_deals: Array[Dictionary] = []

# Configurações da loja
var refresh_cost: int = 10
var last_refresh_time: float = 0.0
var refresh_cooldown: float = 3600.0 # 1 hora

func _ready():
	# Conectar sinais
	back_button.pressed.connect(_on_back_button_pressed)
	heroes_tab.pressed.connect(_on_heroes_tab_pressed)
	items_tab.pressed.connect(_on_items_tab_pressed)
	gems_tab.pressed.connect(_on_gems_tab_pressed)
	refresh_button.pressed.connect(_on_refresh_button_pressed)
	daily_deals_button.pressed.connect(_on_daily_deals_button_pressed)
	
	# Conectar sinais do GameManager
	GameManager.resources_changed.connect(_on_resources_changed)
	
	# Inicializar loja
	_generate_shop_items()
	_update_ui()

func _generate_shop_items():
	shop_items.clear()
	
	# Gerar heróis aleatórios
	for i in range(6):
		var hero_data = _generate_random_hero()
		shop_items.append(hero_data)
	
	# Gerar itens
	for i in range(4):
		var item_data = _generate_random_item()
		shop_items.append(item_data)

func _generate_random_hero() -> Dictionary:
	var hero_names = ["Knight", "Mage", "Archer", "Warrior", "Priest", "Rogue"]
	var rarities = ["Common", "Rare", "Epic", "Legendary"]
	var rarity_weights = [50, 30, 15, 5] # Probabilidades
	
	var name = hero_names[randi() % hero_names.size()]
	var rarity = _weighted_random_choice(rarities, rarity_weights)
	var level = randi_range(1, 5)
	
	var cost = _calculate_hero_cost(rarity, level)
	
	return {
		"type": "hero",
		"name": name,
		"rarity": rarity,
		"level": level,
		"cost": cost,
		"currency": "gold" if rarity == "Common" else "gems"
	}

func _generate_random_item() -> Dictionary:
	var item_types = ["weapon", "armor", "potion", "scroll"]
	var item_names = {
		"weapon": ["Sword", "Bow", "Staff", "Dagger"],
		"armor": ["Helmet", "Chestplate", "Boots", "Shield"],
		"potion": ["Health Potion", "Mana Potion", "Strength Potion"],
		"scroll": ["Upgrade Scroll", "Merge Scroll", "Experience Scroll"]
	}
	
	var type = item_types[randi() % item_types.size()]
	var name = item_names[type][randi() % item_names[type].size()]
	var cost = randi_range(50, 500)
	
	return {
		"type": "item",
		"item_type": type,
		"name": name,
		"cost": cost,
		"currency": "gold"
	}

func _weighted_random_choice(choices: Array, weights: Array) -> String:
	var total_weight = 0
	for weight in weights:
		total_weight += weight
	
	var random_value = randi() % total_weight
	var current_weight = 0
	
	for i in range(choices.size()):
		current_weight += weights[i]
		if random_value < current_weight:
			return choices[i]
	
	return choices[0]

func _calculate_hero_cost(rarity: String, level: int) -> int:
	var base_cost = 100
	match rarity:
		"Common": base_cost = 100
		"Rare": base_cost = 300
		"Epic": base_cost = 800
		"Legendary": base_cost = 2000
	
	return base_cost + (level - 1) * 50

func _update_ui():
	# Atualizar recursos
	gold_label.text = "💰 " + str(GameManager.gold)
	gems_label.text = "💎 " + str(GameManager.gems)
	
	# Atualizar conteúdo da loja
	_update_shop_content()

func _update_shop_content():
	# Limpar grid
	for child in shop_grid.get_children():
		child.queue_free()
	
	# Adicionar itens baseado na aba atual
	match current_tab:
		"heroes":
			_show_heroes()
		"items":
			_show_items()
		"gems":
			_show_gems()

func _show_heroes():
	for item in shop_items:
		if item.type == "hero":
			var card = _create_shop_item_card(item)
			shop_grid.add_child(card)

func _show_items():
	for item in shop_items:
		if item.type == "item":
			var card = _create_shop_item_card(item)
			shop_grid.add_child(card)

func _show_gems():
	# Pacotes de gemas
	var gem_packages = [
		{"gems": 100, "cost": 0.99, "bonus": 0},
		{"gems": 550, "cost": 4.99, "bonus": 50},
		{"gems": 1200, "cost": 9.99, "bonus": 200},
		{"gems": 2500, "cost": 19.99, "bonus": 500},
		{"gems": 6500, "cost": 49.99, "bonus": 1500},
		{"gems": 14000, "cost": 99.99, "bonus": 4000}
	]
	
	for package in gem_packages:
		var card = _create_gem_package_card(package)
		shop_grid.add_child(card)

func _create_shop_item_card(item: Dictionary) -> ShopItemCard:
	var card_scene = preload("res://scenes/UI/ShopItemCard.tscn")
	var card = card_scene.instantiate()
	card.setup_item(item)
	card.item_purchased.connect(_on_item_purchased)
	return card

func _create_gem_package_card(package: Dictionary) -> ShopItemCard:
	var card_scene = preload("res://scenes/UI/ShopItemCard.tscn")
	var card = card_scene.instantiate()
	card.setup_gem_package(package)
	card.item_purchased.connect(_on_item_purchased)
	return card

func _on_back_button_pressed():
	shop_closed.emit()

func _on_heroes_tab_pressed():
	current_tab = "heroes"
	_update_tab_buttons()
	_update_shop_content()

func _on_items_tab_pressed():
	current_tab = "items"
	_update_tab_buttons()
	_update_shop_content()

func _on_gems_tab_pressed():
	current_tab = "gems"
	_update_tab_buttons()
	_update_shop_content()

func _update_tab_buttons():
	heroes_tab.button_pressed = (current_tab == "heroes")
	items_tab.button_pressed = (current_tab == "items")
	gems_tab.button_pressed = (current_tab == "gems")

func _on_refresh_button_pressed():
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_refresh_time < refresh_cooldown:
		_show_notification("Shop refresh is on cooldown!")
		return
	
	if GameManager.spend_gems(refresh_cost):
		_generate_shop_items()
		_update_shop_content()
		last_refresh_time = current_time
		_show_notification("Shop refreshed!")
	else:
		_show_notification("Not enough gems!")

func _on_daily_deals_button_pressed():
	_show_daily_deals()

func _show_daily_deals():
	# Implementar ofertas diárias
	_show_notification("Daily deals coming soon!")

func _on_item_purchased(item: Dictionary):
	item_purchased.emit(item)
	_update_ui()

func _on_resources_changed(gold: int, gems: int, energy: int):
	_update_ui()

func _show_notification(message: String):
	# Criar notificação simples
	var notification = Label.new()
	notification.text = message
	notification.add_theme_color_override("font_color", Color.YELLOW)
	notification.add_theme_font_size_override("font_size", 20)
	add_child(notification)
	
	# Posicionar no centro
	notification.position = Vector2(size.x / 2 - 100, 200)
	
	# Animar e remover
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 2.0)
	tween.tween_callback(notification.queue_free)

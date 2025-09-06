extends Node

# Sistema Principal - Gerencia todas as telas e transições
signal screen_changed(screen_name: String)

# Referências das telas
var current_screen: Control
var dashboard: Dashboard
var battle_scene: Control
var shop_ui: ShopUI
var inventory_ui: InventoryUI
var talent_ui: TalentUI

# Estado do jogo
var game_initialized: bool = false

func _ready():
	# Inicializar GameManager
	GameManager = self
	
	# Carregar jogo salvo
	GameManager.load_game()
	
	# Configurar dashboard
	dashboard = $Dashboard
	_connect_dashboard_signals()
	
	# Carregar outras telas
	_load_scenes()
	
	# Inicializar jogo
	_initialize_game()
	
	game_initialized = true

func _load_scenes():
	# Carregar cenas
	var battle_scene_path = "res://scenes/Battle.tscn"
	var shop_scene_path = "res://scenes/Shop.tscn"
	var inventory_scene_path = "res://scenes/Inventory.tscn"
	var talent_scene_path = "res://scenes/Talent.tscn"
	
	# Instanciar cenas (mas não adicionar ainda)
	battle_scene = load(battle_scene_path).instantiate()
	shop_ui = load(shop_scene_path).instantiate()
	inventory_ui = load(inventory_scene_path).instantiate()
	talent_ui = load(talent_scene_path).instantiate()

func _initialize_game():
	# Mostrar dashboard inicialmente
	_show_dashboard()
	
	# Conectar sinais do GameManager
	GameManager.resources_changed.connect(_on_resources_changed)
	GameManager.hero_updated.connect(_on_hero_updated)
	GameManager.level_completed.connect(_on_level_completed)

func _connect_dashboard_signals():
	dashboard.battle_requested.connect(_on_battle_requested)
	dashboard.shop_requested.connect(_on_shop_requested)
	dashboard.inventory_requested.connect(_on_inventory_requested)
	dashboard.upgrade_requested.connect(_on_upgrade_requested)
	dashboard.talent_requested.connect(_on_talent_requested)

func _show_dashboard():
	_hide_all_screens()
	dashboard.visible = true
	current_screen = dashboard
	screen_changed.emit("dashboard")

func _show_battle():
	_hide_all_screens()
	add_child(battle_scene)
	battle_scene.visible = true
	current_screen = battle_scene
	
	# Conectar sinais da batalha
	var battle_ui = battle_scene.get_node("BattleUI")
	battle_ui.battle_ended.connect(_on_battle_ended)
	
	# Iniciar batalha com heróis selecionados
	var selected_heroes = dashboard.selected_heroes
	if selected_heroes.size() > 0:
		var enemy = Enemy.create_random_enemy(GameManager.current_level)
		battle_ui.start_battle(selected_heroes, enemy)
	
	screen_changed.emit("battle")

func _show_shop():
	_hide_all_screens()
	add_child(shop_ui)
	shop_ui.visible = true
	current_screen = shop_ui
	
	# Conectar sinais da loja
	shop_ui.shop_closed.connect(_on_shop_closed)
	shop_ui.item_purchased.connect(_on_item_purchased)
	
	screen_changed.emit("shop")

func _show_inventory():
	_hide_all_screens()
	add_child(inventory_ui)
	inventory_ui.visible = true
	current_screen = inventory_ui
	
	# Conectar sinais do inventário
	inventory_ui.inventory_closed.connect(_on_inventory_closed)
	inventory_ui.hero_merged.connect(_on_hero_merged)
	inventory_ui.hero_upgraded.connect(_on_hero_upgraded)
	
	screen_changed.emit("inventory")

func _show_talent():
	_hide_all_screens()
	add_child(talent_ui)
	talent_ui.visible = true
	current_screen = talent_ui
	
	# Conectar sinais dos talentos
	talent_ui.talent_closed.connect(_on_talent_closed)
	talent_ui.talent_purchased.connect(_on_talent_purchased)
	
	screen_changed.emit("talent")

func _hide_all_screens():
	dashboard.visible = false
	
	if battle_scene and battle_scene.get_parent():
		battle_scene.queue_free()
		battle_scene = load("res://scenes/Battle.tscn").instantiate()
	
	if shop_ui and shop_ui.get_parent():
		shop_ui.queue_free()
		shop_ui = load("res://scenes/Shop.tscn").instantiate()
	
	if inventory_ui and inventory_ui.get_parent():
		inventory_ui.queue_free()
		inventory_ui = load("res://scenes/Inventory.tscn").instantiate()
	
	if talent_ui and talent_ui.get_parent():
		talent_ui.queue_free()
		talent_ui = load("res://scenes/Talent.tscn").instantiate()

# Handlers de eventos do Dashboard
func _on_battle_requested():
	_show_battle()

func _on_shop_requested():
	_show_shop()

func _on_inventory_requested():
	_show_inventory()

func _on_upgrade_requested():
	_show_inventory() # Upgrade é parte do inventário

func _on_talent_requested():
	_show_talent()

# Handlers de eventos das telas
func _on_battle_ended():
	_show_dashboard()
	# Dar recompensas se vitória
	GameManager.complete_level()

func _on_shop_closed():
	_show_dashboard()

func _on_item_purchased(item: Dictionary):
	# Item já foi processado na ShopUI
	pass

func _on_inventory_closed():
	_show_dashboard()

func _on_hero_merged(hero1: Hero, hero2: Hero):
	# Merge já foi processado na InventoryUI
	pass

func _on_hero_upgraded(hero: Hero):
	# Upgrade já foi processado na InventoryUI
	pass

func _on_talent_closed():
	_show_dashboard()

func _on_talent_purchased(talent_name: String):
	# Talento já foi processado na TalentUI
	pass

# Handlers de eventos do GameManager
func _on_resources_changed(gold: int, gems: int, energy: int):
	# Atualizar UI se necessário
	pass

func _on_hero_updated(hero: Hero):
	# Atualizar UI se necessário
	pass

func _on_level_completed(level: int):
	# Mostrar notificação de nível completado
	_show_level_completion_notification(level)

func _show_level_completion_notification(level: int):
	var notification = Label.new()
	notification.text = "Level " + str(level) + " completed!"
	notification.add_theme_color_override("font_color", Color.GOLD)
	notification.add_theme_font_size_override("font_size", 32)
	add_child(notification)
	
	# Posicionar no centro
	notification.position = Vector2(size.x / 2 - 150, 200)
	
	# Animar
	var tween = create_tween()
	tween.tween_property(notification, "scale", Vector2(1.2, 1.2), 0.5)
	tween.tween_property(notification, "scale", Vector2(1.0, 1.0), 0.5)
	tween.tween_property(notification, "modulate:a", 0.0, 2.0)
	tween.tween_callback(notification.queue_free)

# Sistema de save automático
func _on_save_timer_timeout():
	if game_initialized:
		GameManager.save_game()

# Input handling
func _input(event):
	if event.is_action_pressed("ui_cancel"):
		# Voltar para dashboard se não estiver nele
		if current_screen != dashboard:
			_show_dashboard()

# Cleanup
func _exit_tree():
	# Salvar jogo ao sair
	if game_initialized:
		GameManager.save_game()

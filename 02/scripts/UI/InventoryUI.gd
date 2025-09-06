class_name InventoryUI
extends Control

# Interface do Inventário
signal inventory_closed()
signal hero_merged(hero1: Hero, hero2: Hero)
signal hero_upgraded(hero: Hero)

# Referências da UI
@onready var back_button: Button = $TopBar/BackButton
@onready var inventory_title: Label = $TopBar/InventoryTitle
@onready var sort_button: Button = $TopBar/SortButton
@onready var all_tab: Button = $MainArea/FilterTabs/AllTab
@onready var common_tab: Button = $MainArea/FilterTabs/CommonTab
@onready var rare_tab: Button = $MainArea/FilterTabs/RareTab
@onready var epic_tab: Button = $MainArea/FilterTabs/EpicTab
@onready var legendary_tab: Button = $MainArea/FilterTabs/LegendaryTab
@onready var heroes_grid: GridContainer = $MainArea/HeroesGrid/GridContainer
@onready var merge_button: Button = $BottomBar/MergeButton
@onready var upgrade_button: Button = $BottomBar/UpgradeButton
@onready var selected_count: Label = $BottomBar/SelectedCount

# Estado do inventário
var current_filter: String = "all"
var selected_heroes: Array[Hero] = []
var hero_cards: Array[HeroCard] = []
var sort_mode: String = "level" # level, rarity, power, name

func _ready():
	# Conectar sinais
	back_button.pressed.connect(_on_back_button_pressed)
	sort_button.pressed.connect(_on_sort_button_pressed)
	all_tab.pressed.connect(_on_all_tab_pressed)
	common_tab.pressed.connect(_on_common_tab_pressed)
	rare_tab.pressed.connect(_on_rare_tab_pressed)
	epic_tab.pressed.connect(_on_epic_tab_pressed)
	legendary_tab.pressed.connect(_on_legendary_tab_pressed)
	merge_button.pressed.connect(_on_merge_button_pressed)
	upgrade_button.pressed.connect(_on_upgrade_button_pressed)
	
	# Conectar sinais do GameManager
	GameManager.hero_updated.connect(_on_hero_updated)
	
	# Inicializar
	_update_heroes_display()

func _update_heroes_display():
	# Limpar cards existentes
	for card in hero_cards:
		card.queue_free()
	hero_cards.clear()
	
	# Filtrar heróis
	var filtered_heroes = _get_filtered_heroes()
	
	# Ordenar heróis
	_sort_heroes(filtered_heroes)
	
	# Criar cards
	for hero in filtered_heroes:
		var card = _create_inventory_hero_card(hero)
		heroes_grid.add_child(card)
		hero_cards.append(card)
	
	_update_bottom_buttons()

func _get_filtered_heroes() -> Array[Hero]:
	if current_filter == "all":
		return GameManager.heroes.duplicate()
	
	return GameManager.get_heroes_by_rarity(current_filter.capitalize())

func _sort_heroes(heroes: Array[Hero]):
	match sort_mode:
		"level":
			heroes.sort_custom(func(a, b): return a.level > b.level)
		"rarity":
			heroes.sort_custom(func(a, b): return a.get_rarity_value() > b.get_rarity_value())
		"power":
			heroes.sort_custom(func(a, b): return a.get_power() > b.get_power())
		"name":
			heroes.sort_custom(func(a, b): return a.hero_name < b.hero_name)

func _create_inventory_hero_card(hero: Hero) -> HeroCard:
	var card_scene = preload("res://scenes/UI/HeroCard.tscn")
	var card = card_scene.instantiate()
	card.setup_hero(hero)
	card.hero_selected.connect(_on_hero_selected)
	card.hero_deselected.connect(_on_hero_deselected)
	card.hero_merge_requested.connect(_on_hero_merge_requested)
	return card

func _on_back_button_pressed():
	inventory_closed.emit()

func _on_sort_button_pressed():
	# Alternar modo de ordenação
	match sort_mode:
		"level":
			sort_mode = "rarity"
			sort_button.text = "Sort: Rarity"
		"rarity":
			sort_mode = "power"
			sort_button.text = "Sort: Power"
		"power":
			sort_mode = "name"
			sort_button.text = "Sort: Name"
		"name":
			sort_mode = "level"
			sort_button.text = "Sort: Level"
	
	_update_heroes_display()

func _on_all_tab_pressed():
	current_filter = "all"
	_update_filter_tabs()
	_update_heroes_display()

func _on_common_tab_pressed():
	current_filter = "common"
	_update_filter_tabs()
	_update_heroes_display()

func _on_rare_tab_pressed():
	current_filter = "rare"
	_update_filter_tabs()
	_update_heroes_display()

func _on_epic_tab_pressed():
	current_filter = "epic"
	_update_filter_tabs()
	_update_heroes_display()

func _on_legendary_tab_pressed():
	current_filter = "legendary"
	_update_filter_tabs()
	_update_heroes_display()

func _update_filter_tabs():
	all_tab.button_pressed = (current_filter == "all")
	common_tab.button_pressed = (current_filter == "common")
	rare_tab.button_pressed = (current_filter == "rare")
	epic_tab.button_pressed = (current_filter == "epic")
	legendary_tab.button_pressed = (current_filter == "legendary")

func _on_hero_selected(hero: Hero):
	if not selected_heroes.has(hero):
		selected_heroes.append(hero)
	_update_bottom_buttons()

func _on_hero_deselected(hero: Hero):
	selected_heroes.erase(hero)
	_update_bottom_buttons()

func _on_hero_merge_requested(hero1: Hero, hero2: Hero):
	# Verificar se podem ser mergeados
	if hero1.can_merge_with(hero2):
		_show_merge_confirmation(hero1, hero2)
	else:
		_show_notification("These heroes cannot be merged!")

func _show_merge_confirmation(hero1: Hero, hero2: Hero):
	var popup = AcceptDialog.new()
	popup.title = "Confirm Merge"
	
	var vbox = VBoxContainer.new()
	popup.add_child(vbox)
	
	# Informações do merge
	var info_label = Label.new()
	info_label.text = "Merge %s (Lv.%d) + %s (Lv.%d) = %s (Lv.%d)" % [
		hero1.hero_name, hero1.level,
		hero2.hero_name, hero2.level,
		hero1.hero_name, hero1.level + 1
	]
	vbox.add_child(info_label)
	
	# Custo
	var cost_label = Label.new()
	cost_label.text = "Cost: %d gold" % hero1.get_merge_cost()
	vbox.add_child(cost_label)
	
	# Botões
	var button_container = HBoxContainer.new()
	vbox.add_child(button_container)
	
	var confirm_button = Button.new()
	confirm_button.text = "Confirm"
	confirm_button.pressed.connect(_on_merge_confirmed.bind(hero1, hero2, popup))
	button_container.add_child(confirm_button)
	
	var cancel_button = Button.new()
	cancel_button.text = "Cancel"
	cancel_button.pressed.connect(popup.queue_free)
	button_container.add_child(cancel_button)
	
	get_viewport().add_child(popup)
	popup.popup_centered()

func _on_merge_confirmed(hero1: Hero, hero2: Hero, popup: AcceptDialog):
	var cost = hero1.get_merge_cost()
	if GameManager.spend_gold(cost):
		var new_hero = hero1.merge_with(hero2)
		if new_hero:
			# Remover heróis antigos
			GameManager.remove_hero(hero1)
			GameManager.remove_hero(hero2)
			
			# Adicionar novo herói
			GameManager.add_hero(new_hero)
			
			# Limpar seleção
			selected_heroes.clear()
			
			# Atualizar display
			_update_heroes_display()
			
			_show_notification("Hero merged successfully!")
			hero_merged.emit(hero1, hero2)
		else:
			# Reembolsar
			GameManager.add_gold(cost)
			_show_notification("Merge failed!")
	else:
		_show_notification("Not enough gold!")
	
	popup.queue_free()

func _on_merge_button_pressed():
	if selected_heroes.size() >= 2:
		# Encontrar heróis que podem ser mergeados
		var mergeable_pairs = _find_mergeable_pairs()
		if not mergeable_pairs.is_empty():
			var pair = mergeable_pairs[0]
			_show_merge_confirmation(pair[0], pair[1])
		else:
			_show_notification("No mergeable heroes selected!")
	else:
		_show_notification("Select at least 2 heroes to merge!")

func _find_mergeable_pairs() -> Array:
	var pairs = []
	for i in range(selected_heroes.size()):
		for j in range(i + 1, selected_heroes.size()):
			if selected_heroes[i].can_merge_with(selected_heroes[j]):
				pairs.append([selected_heroes[i], selected_heroes[j]])
	return pairs

func _on_upgrade_button_pressed():
	if selected_heroes.size() == 1:
		var hero = selected_heroes[0]
		var cost = hero.get_upgrade_cost()
		
		if GameManager.spend_gold(cost):
			if hero.upgrade():
				_show_notification(hero.hero_name + " upgraded!")
				hero_upgraded.emit(hero)
				selected_heroes.clear()
				_update_heroes_display()
			else:
				# Reembolsar
				GameManager.add_gold(cost)
				_show_notification("Upgrade failed!")
		else:
			_show_notification("Not enough gold!")
	else:
		_show_notification("Select exactly 1 hero to upgrade!")

func _update_bottom_buttons():
	selected_count.text = "Selected: " + str(selected_heroes.size())
	
	# Verificar se pode fazer merge
	var can_merge = selected_heroes.size() >= 2 and not _find_mergeable_pairs().is_empty()
	merge_button.disabled = not can_merge
	
	# Verificar se pode fazer upgrade
	var can_upgrade = selected_heroes.size() == 1
	upgrade_button.disabled = not can_upgrade

func _on_hero_updated(hero: Hero):
	# Atualizar card específico
	for card in hero_cards:
		if card.hero == hero:
			card.update_display()
			break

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

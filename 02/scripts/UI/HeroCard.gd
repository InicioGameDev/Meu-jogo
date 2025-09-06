class_name HeroCard
extends Button

# Card de Herói - Representa um herói na interface
signal hero_selected(hero: Hero)
signal hero_deselected(hero: Hero)
signal hero_merge_requested(hero1: Hero, hero2: Hero)

# Referências da UI
@onready var hero_sprite: ColorRect = $VBoxContainer/HeroSprite
@onready var hero_name: Label = $VBoxContainer/HeroName
@onready var hero_level: Label = $VBoxContainer/HeroLevel
@onready var attack_label: Label = $VBoxContainer/HeroStats/AttackLabel
@onready var defense_label: Label = $VBoxContainer/HeroStats/DefenseLabel
@onready var selection_indicator: ColorRect = $SelectionIndicator
@onready var merge_indicator: ColorRect = $MergeIndicator

# Estado do card
var hero: Hero
var is_selected: bool = false
var is_merge_candidate: bool = false
var highlight_tween: Tween

func _ready():
	# Conectar sinais
	pressed.connect(_on_card_pressed)
	
	# Configurar tooltip
	update_tooltip()

func setup_hero(hero_data: Hero):
	hero = hero_data
	update_display()
	
	# Conectar sinais do herói
	hero.hero_updated.connect(_on_hero_updated)

func update_display():
	if not hero:
		return
	
	# Atualizar informações visuais
	hero_name.text = hero.hero_name
	hero_level.text = "Lv." + str(hero.level)
	attack_label.text = "⚔" + str(hero.attack)
	defense_label.text = "🛡" + str(hero.defense)
	
	# Atualizar cor baseada na raridade
	hero_sprite.color = hero.color
	
	# Atualizar tooltip
	update_tooltip()

func update_tooltip():
	if not hero:
		return
	
	var tooltip_text = "%s (Level %d)\n" % [hero.hero_name, hero.level]
	tooltip_text += "Rarity: %s\n" % hero.rarity
	tooltip_text += "Attack: %d\n" % hero.attack
	tooltip_text += "Defense: %d\n" % hero.defense
	tooltip_text += "Health: %d/%d\n" % [hero.health, hero.max_health]
	tooltip_text += "Power: %d\n" % hero.get_power()
	
	if not hero.abilities.is_empty():
		tooltip_text += "Abilities: " + ", ".join(hero.abilities)
	
	tooltip_text = tooltip_text

func _on_card_pressed():
	if is_selected:
		deselect()
	else:
		select()

func select():
	if is_selected:
		return
	
	is_selected = true
	selection_indicator.visible = true
	hero_selected.emit(hero)
	
	# Animação de seleção
	_animate_selection()

func deselect():
	if not is_selected:
		return
	
	is_selected = false
	selection_indicator.visible = false
	hero_deselected.emit(hero)

func highlight_for_merge():
	is_merge_candidate = true
	merge_indicator.visible = true
	_start_merge_highlight()

func stop_highlight():
	is_merge_candidate = false
	merge_indicator.visible = false
	_stop_merge_highlight()

func _start_merge_highlight():
	if highlight_tween:
		highlight_tween.kill()
	
	highlight_tween = create_tween()
	highlight_tween.set_loops()
	highlight_tween.tween_property(merge_indicator, "modulate:a", 0.3, 0.5)
	highlight_tween.tween_property(merge_indicator, "modulate:a", 0.8, 0.5)

func _stop_merge_highlight():
	if highlight_tween:
		highlight_tween.kill()
		highlight_tween = null
	
	merge_indicator.modulate.a = 1.0

func _animate_selection():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

func _on_hero_updated(updated_hero: Hero):
	if updated_hero == hero:
		update_display()

# Sistema de drag and drop para merge
func _can_drop_data(position: Vector2, data) -> bool:
	if data is HeroCard and data != self:
		return data.hero.can_merge_with(hero)
	return false

func _drop_data(position: Vector2, data):
	if data is HeroCard and data != self:
		hero_merge_requested.emit(data.hero, hero)

# Sistema de long press para upgrade
var long_press_timer: Timer
var long_press_threshold: float = 1.0

func _ready():
	long_press_timer = Timer.new()
	long_press_timer.wait_time = long_press_threshold
	long_press_timer.one_shot = true
	long_press_timer.timeout.connect(_on_long_press)
	add_child(long_press_timer)

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				long_press_timer.start()
			else:
				long_press_timer.stop()

func _on_long_press():
	# Mostrar menu de upgrade
	_show_upgrade_menu()

func _show_upgrade_menu():
	# Criar popup de upgrade
	var popup = _create_upgrade_popup()
	get_viewport().add_child(popup)
	popup.popup_centered()

func _create_upgrade_popup() -> AcceptDialog:
	var popup = AcceptDialog.new()
	popup.title = "Upgrade " + hero.hero_name
	
	var vbox = VBoxContainer.new()
	popup.add_child(vbox)
	
	# Informações do herói
	var info_label = Label.new()
	info_label.text = "Level: %d\nAttack: %d\nDefense: %d\nHealth: %d" % [
		hero.level, hero.attack, hero.defense, hero.health
	]
	vbox.add_child(info_label)
	
	# Custo de upgrade
	var cost_label = Label.new()
	cost_label.text = "Upgrade Cost: %d gold" % hero.get_upgrade_cost()
	vbox.add_child(cost_label)
	
	# Botão de upgrade
	var upgrade_button = Button.new()
	upgrade_button.text = "Upgrade"
	upgrade_button.disabled = not GameManager.spend_gold(hero.get_upgrade_cost())
	upgrade_button.pressed.connect(_on_upgrade_pressed.bind(popup))
	vbox.add_child(upgrade_button)
	
	return popup

func _on_upgrade_pressed(popup: AcceptDialog):
	if hero.upgrade():
		update_display()
		popup.queue_free()

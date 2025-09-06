class_name BattleUI
extends Control

# Interface de Batalha
signal battle_ended()
signal ability_used(ability_name: String)

# Referências da UI
@onready var back_button: Button = $TopBar/BackButton
@onready var stage_label: Label = $TopBar/BattleInfo/StageLabel
@onready var timer_label: Label = $TopBar/BattleInfo/TimerLabel
@onready var pause_button: Button = $TopBar/PauseButton
@onready var enemy_sprite: ColorRect = $BattleArea/EnemyArea/EnemyContainer/EnemySprite
@onready var enemy_name: Label = $BattleArea/EnemyArea/EnemyContainer/EnemyInfo/EnemyName
@onready var enemy_level: Label = $BattleArea/EnemyArea/EnemyContainer/EnemyInfo/EnemyLevel
@onready var enemy_health_bar: ProgressBar = $BattleArea/EnemyArea/EnemyContainer/EnemyInfo/EnemyHealthBar
@onready var enemy_attack: Label = $BattleArea/EnemyArea/EnemyContainer/EnemyInfo/EnemyStats/EnemyAttack
@onready var enemy_defense: Label = $BattleArea/EnemyArea/EnemyContainer/EnemyInfo/EnemyStats/EnemyDefense
@onready var heroes_container: HBoxContainer = $BattleArea/HeroesArea/HeroesContainer
@onready var auto_button: Button = $BottomBar/BattleControls/AutoButton
@onready var speed_button: Button = $BottomBar/BattleControls/SpeedButton
@onready var ability1_button: Button = $BottomBar/AbilityButtons/Ability1
@onready var ability2_button: Button = $BottomBar/AbilityButtons/Ability2
@onready var ability3_button: Button = $BottomBar/AbilityButtons/Ability3
@onready var battle_log: ScrollContainer = $BattleLog
@onready var log_text: RichTextLabel = $BattleLog/LogText
@onready var victory_screen: VBoxContainer = $VictoryScreen
@onready var victory_label: Label = $VictoryScreen/VictoryLabel
@onready var rewards_label: Label = $VictoryScreen/RewardsLabel
@onready var continue_button: Button = $VictoryScreen/ContinueButton

# Estado da batalha
var battle_system: BattleSystem
var current_enemy: Enemy
var battle_heroes: Array[Hero] = []
var battle_start_time: float = 0.0
var is_paused: bool = false
var battle_speed: float = 1.0

# Hero cards na batalha
var battle_hero_cards: Array[HeroCard] = []

func _ready():
	# Conectar sinais
	back_button.pressed.connect(_on_back_button_pressed)
	pause_button.pressed.connect(_on_pause_button_pressed)
	auto_button.toggled.connect(_on_auto_button_toggled)
	speed_button.pressed.connect(_on_speed_button_pressed)
	ability1_button.pressed.connect(_on_ability1_pressed)
	ability2_button.pressed.connect(_on_ability2_pressed)
	ability3_button.pressed.connect(_on_ability3_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)
	
	# Configurar inicial
	_setup_initial_state()

func _setup_initial_state():
	# Esconder elementos de vitória
	victory_screen.visible = false
	battle_log.visible = false
	
	# Configurar botões de habilidade
	ability1_button.disabled = true
	ability2_button.disabled = true
	ability3_button.disabled = true

func start_battle(heroes: Array[Hero], enemy: Enemy):
	battle_heroes = heroes.duplicate()
	current_enemy = enemy
	battle_start_time = Time.get_ticks_msec() / 1000.0
	
	# Configurar interface
	_setup_enemy_display()
	_setup_heroes_display()
	_update_battle_info()
	
	# Iniciar batalha no sistema
	battle_system = get_parent()
	battle_system.start_battle(heroes, enemy)
	
	# Conectar sinais do sistema de batalha
	battle_system.battle_ended.connect(_on_battle_ended)
	battle_system.enemy_defeated.connect(_on_enemy_defeated)
	battle_system.hero_damaged.connect(_on_hero_damaged)
	
	# Adicionar log inicial
	_add_battle_log("Battle started against " + enemy.enemy_name + "!")

func _setup_enemy_display():
	if not current_enemy:
		return
	
	enemy_name.text = current_enemy.enemy_name
	enemy_level.text = "Lv." + str(current_enemy.level)
	enemy_attack.text = "⚔" + str(current_enemy.attack)
	enemy_defense.text = "🛡" + str(current_enemy.defense)
	enemy_health_bar.value = 100.0
	enemy_sprite.color = current_enemy.color

func _setup_heroes_display():
	# Limpar heróis existentes
	for card in battle_hero_cards:
		card.queue_free()
	battle_hero_cards.clear()
	
	# Criar cards de heróis para batalha
	for hero in battle_heroes:
		var card = _create_battle_hero_card(hero)
		heroes_container.add_child(card)
		battle_hero_cards.append(card)

func _create_battle_hero_card(hero: Hero) -> HeroCard:
	var card_scene = preload("res://scenes/UI/HeroCard.tscn")
	var card = card_scene.instantiate()
	card.setup_hero(hero)
	card.disabled = true # Não permitir seleção durante batalha
	return card

func _update_battle_info():
	stage_label.text = "Stage: " + str(GameManager.current_level) + "-1"
	
	# Atualizar timer
	var elapsed = (Time.get_ticks_msec() / 1000.0) - battle_start_time
	timer_label.text = "Time: " + _format_time(elapsed)
	
	# Atualizar barra de vida do inimigo
	if current_enemy:
		var health_percentage = (float(current_enemy.health) / float(current_enemy.max_health)) * 100.0
		enemy_health_bar.value = health_percentage

func _format_time(seconds: float) -> String:
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]

func _add_battle_log(message: String):
	log_text.append_text(message + "\n")
	
	# Scroll para o final
	await get_tree().process_frame
	var scroll_bar = battle_log.get_v_scroll_bar()
	scroll_bar.value = scroll_bar.max_value

func _on_back_button_pressed():
	# Pausar batalha e voltar
	if battle_system:
		battle_system.pause_battle()
	battle_ended.emit()

func _on_pause_button_pressed():
	is_paused = !is_paused
	if battle_system:
		if is_paused:
			battle_system.pause_battle()
		else:
			battle_system.resume_battle()
	
	pause_button.text = "▶" if is_paused else "⏸"

func _on_auto_button_toggled(button_pressed: bool):
	# Auto battle já está implementado no BattleSystem
	pass

func _on_speed_button_pressed():
	# Alternar velocidade de batalha
	match battle_speed:
		1.0:
			battle_speed = 2.0
			speed_button.text = "2x"
		2.0:
			battle_speed = 0.5
			speed_button.text = "0.5x"
		0.5:
			battle_speed = 1.0
			speed_button.text = "1x"
	
	# Aplicar velocidade (se implementado no BattleSystem)
	if battle_system:
		# battle_system.set_speed(battle_speed)
		pass

func _on_ability1_pressed():
	_use_ability("Double Strike")

func _on_ability2_pressed():
	_use_ability("Shield")

func _on_ability3_pressed():
	_use_ability("Heal")

func _use_ability(ability_name: String):
	# Encontrar herói que pode usar a habilidade
	for hero in battle_heroes:
		if hero.can_use_ability(ability_name):
			if battle_system.use_hero_ability(hero, ability_name):
				_add_battle_log(hero.hero_name + " used " + ability_name + "!")
				ability_used.emit(ability_name)
				_update_ability_buttons()
				break

func _update_ability_buttons():
	# Verificar quais habilidades estão disponíveis
	var abilities = ["Double Strike", "Shield", "Heal"]
	var buttons = [ability1_button, ability2_button, ability3_button]
	
	for i in range(abilities.size()):
		var can_use = false
		for hero in battle_heroes:
			if hero.can_use_ability(abilities[i]):
				can_use = true
				break
		buttons[i].disabled = not can_use

func _on_battle_ended(victory: bool):
	if victory:
		_show_victory_screen()
	else:
		_show_defeat_screen()

func _show_victory_screen():
	victory_screen.visible = true
	victory_label.text = "VICTORY!"
	
	# Calcular recompensas
	var gold_reward = current_enemy.gold_reward
	var exp_reward = current_enemy.experience_reward
	rewards_label.text = "Rewards: %d Gold, %d XP" % [gold_reward, exp_reward]
	
	_add_battle_log("Victory! Earned " + str(gold_reward) + " gold and " + str(exp_reward) + " XP!")

func _show_defeat_screen():
	victory_screen.visible = true
	victory_label.text = "DEFEAT!"
	rewards_label.text = "Better luck next time!"
	
	_add_battle_log("Defeat! Your heroes need to be stronger!")

func _on_continue_button_pressed():
	battle_ended.emit()

func _on_enemy_defeated(enemy: Enemy):
	_add_battle_log(enemy.enemy_name + " was defeated!")

func _on_hero_damaged(hero: Hero, damage: int):
	_add_battle_log(hero.hero_name + " took " + str(damage) + " damage!")
	
	# Atualizar card do herói
	for card in battle_hero_cards:
		if card.hero == hero:
			card.update_display()
			break

# Atualização contínua
func _process(delta):
	if battle_system and battle_system.battle_active:
		_update_battle_info()
		_update_ability_buttons()

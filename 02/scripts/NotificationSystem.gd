extends Node

# Sistema de Notificações - Gerencia todas as notificações do jogo
signal notification_shown(message: String)
signal notification_hidden(message: String)

# Configurações
var max_notifications: int = 3
var notification_duration: float = 3.0
var notification_spacing: float = 60.0

# Estado
var active_notifications: Array[Control] = []
var notification_queue: Array[Dictionary] = []

func _ready():
	# Configurar como singleton
	pass

func show_notification(message: String, type: String = "info", duration: float = -1):
	if duration == -1:
		duration = notification_duration
	
	var notification_data = {
		"message": message,
		"type": type,
		"duration": duration
	}
	
	notification_queue.append(notification_data)
	_process_notification_queue()

func _process_notification_queue():
	if notification_queue.is_empty() or active_notifications.size() >= max_notifications:
		return
	
	var notification_data = notification_queue.pop_front()
	_create_notification(notification_data)

func _create_notification(data: Dictionary):
	var notification_ui = _create_notification_ui(data)
	get_viewport().add_child(notification_ui)
	
	# Posicionar notificação
	_position_notification(notification_ui)
	
	# Adicionar à lista ativa
	active_notifications.append(notification_ui)
	
	# Animar entrada
	_animate_notification_enter(notification_ui)
	
	# Configurar timer para remoção
	var timer = Timer.new()
	timer.wait_time = data.duration
	timer.one_shot = true
	timer.timeout.connect(_remove_notification.bind(notification_ui))
	notification_ui.add_child(timer)
	timer.start()
	
	notification_shown.emit(data.message)

func _create_notification_ui(data: Dictionary) -> Control:
	var container = PanelContainer.new()
	container.custom_minimum_size = Vector2(300, 80)
	
	var vbox = VBoxContainer.new()
	container.add_child(vbox)
	
	# Configurar cor baseada no tipo
	var color = _get_notification_color(data.type)
	container.add_theme_color_override("panel", color)
	
	# Título
	var title = Label.new()
	title.text = _get_notification_title(data.type)
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(title)
	
	# Mensagem
	var message = Label.new()
	message.text = data.message
	message.add_theme_font_size_override("font_size", 14)
	message.add_theme_color_override("font_color", Color.WHITE)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(message)
	
	return container

func _get_notification_color(type: String) -> Color:
	match type:
		"success":
			return Color(0.2, 0.8, 0.2, 0.9)
		"error":
			return Color(0.8, 0.2, 0.2, 0.9)
		"warning":
			return Color(0.8, 0.8, 0.2, 0.9)
		"info":
			return Color(0.2, 0.6, 0.8, 0.9)
		"reward":
			return Color(0.8, 0.6, 0.2, 0.9)
		_:
			return Color(0.3, 0.3, 0.3, 0.9)

func _get_notification_title(type: String) -> String:
	match type:
		"success":
			return "✅ Success"
		"error":
			return "❌ Error"
		"warning":
			return "⚠️ Warning"
		"info":
			return "ℹ️ Info"
		"reward":
			return "🎁 Reward"
		_:
			return "📢 Notification"

func _position_notification(notification_ui: Control):
	var viewport_size = get_viewport().size
	var y_position = 50 + (active_notifications.size() - 1) * notification_spacing
	
	notification_ui.position = Vector2(viewport_size.x - notification_ui.size.x - 20, y_position)

func _animate_notification_enter(notification_ui: Control):
	# Começar fora da tela
	notification_ui.position.x = get_viewport().size.x
	
	# Animar entrada
	var tween = create_tween()
	tween.tween_property(notification_ui, "position:x", get_viewport().size.x - notification_ui.size.x - 20, 0.3)
	tween.tween_callback(_process_notification_queue)

func _remove_notification(notification_ui: Control):
	# Animar saída
	var tween = create_tween()
	tween.tween_property(notification_ui, "position:x", get_viewport().size.x, 0.3)
	tween.tween_callback(notification_ui.queue_free)
	
	# Remover da lista ativa
	active_notifications.erase(notification_ui)
	
	# Reposicionar notificações restantes
	_reposition_notifications()
	
	notification_hidden.emit(notification_ui.get_node("VBoxContainer/Label").text)

func _reposition_notifications():
	for i in range(active_notifications.size()):
		var notification_ui = active_notifications[i]
		var y_position = 50 + i * notification_spacing
		var tween = create_tween()
		tween.tween_property(notification_ui, "position:y", y_position, 0.2)

# Métodos de conveniência
func show_success(message: String):
	show_notification(message, "success")

func show_error(message: String):
	show_notification(message, "error")

func show_warning(message: String):
	show_notification(message, "warning")

func show_info(message: String):
	show_notification(message, "info")

func show_reward(message: String):
	show_notification(message, "reward", 5.0) # Recompensas ficam mais tempo

# Notificações específicas do jogo
func show_hero_acquired(hero: Hero):
	show_reward("New hero acquired: " + hero.hero_name + " (Level " + str(hero.level) + ")")

func show_hero_leveled_up(hero: Hero):
	show_success(hero.hero_name + " leveled up to " + str(hero.level) + "!")

func show_stage_completed(stage: int):
	show_success("Stage " + str(stage) + " completed!")

func show_boss_defeated(boss: Enemy):
	show_reward("Boss " + boss.enemy_name + " defeated!")

func show_merge_successful(hero1: Hero, hero2: Hero, new_hero: Hero):
	show_success("Merged " + hero1.hero_name + " + " + hero2.hero_name + " = " + new_hero.hero_name + " (Level " + str(new_hero.level) + ")")

func show_insufficient_resources(resource: String):
	show_error("Not enough " + resource + "!")

func show_energy_full():
	show_info("Energy is full! You can battle again.")

func show_idle_rewards(gold: int, exp: int, minutes: int):
	show_reward("Offline rewards: " + str(gold) + " Gold, " + str(exp) + " XP (" + str(minutes) + " minutes)")

func show_talent_purchased(talent_name: String, level: int):
	show_success("Talent " + talent_name + " upgraded to level " + str(level) + "!")

func show_item_purchased(item_name: String):
	show_success("Item " + item_name + " purchased!")

func show_shop_refreshed():
	show_info("Shop refreshed!")

func show_daily_deals_available():
	show_info("New daily deals available!")

func show_achievement_unlocked(achievement_name: String):
	show_reward("Achievement unlocked: " + achievement_name + "!")

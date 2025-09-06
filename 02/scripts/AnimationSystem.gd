class_name AnimationSystem
extends Node

# Sistema de Animações - Gerencia todas as animações do jogo
signal animation_completed(animation_name: String)

# Configurações de animação
var animation_speed: float = 1.0
var enable_particles: bool = true
var enable_screen_shake: bool = true

# Efeitos visuais
var screen_shake_intensity: float = 5.0
var screen_shake_duration: float = 0.3

func _ready():
	# Configurar como singleton
	pass

# Animações de UI
func animate_button_press(button: Button):
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(0.95, 0.95), 0.1)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

func animate_panel_slide_in(panel: Control, direction: String = "right"):
	var start_pos = panel.position
	var target_pos = panel.position
	
	match direction:
		"right":
			start_pos.x = get_viewport().size.x
		"left":
			start_pos.x = -panel.size.x
		"up":
			start_pos.y = -panel.size.y
		"down":
			start_pos.y = get_viewport().size.y
	
	panel.position = start_pos
	
	var tween = create_tween()
	tween.tween_property(panel, "position", target_pos, UI_ANIMATION_DURATION)
	tween.tween_callback(animation_completed.emit.bind("panel_slide_in"))

func animate_panel_slide_out(panel: Control, direction: String = "right"):
	var target_pos = panel.position
	
	match direction:
		"right":
			target_pos.x = get_viewport().size.x
		"left":
			target_pos.x = -panel.size.x
		"up":
			target_pos.y = -panel.size.y
		"down":
			target_pos.y = get_viewport().size.y
	
	var tween = create_tween()
	tween.tween_property(panel, "position", target_pos, UI_ANIMATION_DURATION)
	tween.tween_callback(panel.queue_free)

func animate_fade_in(node: Node, duration: float = UI_ANIMATION_DURATION):
	node.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(node, "modulate:a", 1.0, duration)

func animate_fade_out(node: Node, duration: float = UI_ANIMATION_DURATION):
	var tween = create_tween()
	tween.tween_property(node, "modulate:a", 0.0, duration)
	tween.tween_callback(node.queue_free)

# Animações de heróis
func animate_hero_level_up(hero_card: HeroCard):
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Escala
	tween.tween_property(hero_card, "scale", Vector2(1.2, 1.2), 0.3)
	tween.tween_property(hero_card, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.3)
	
	# Brilho
	tween.tween_property(hero_card, "modulate", Color.GOLD, 0.3)
	tween.tween_property(hero_card, "modulate", Color.WHITE, 0.3).set_delay(0.3)
	
	# Partículas de nível
	if enable_particles:
		_create_level_up_particles(hero_card.global_position)

func animate_hero_merge(hero1_card: HeroCard, hero2_card: HeroCard, new_hero_card: HeroCard):
	# Animar heróis se movendo para o centro
	var center_pos = (hero1_card.global_position + hero2_card.global_position) / 2
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Mover heróis para o centro
	tween.tween_property(hero1_card, "global_position", center_pos, 0.5)
	tween.tween_property(hero2_card, "global_position", center_pos, 0.5)
	
	# Fazer heróis desaparecerem
	tween.tween_property(hero1_card, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tween.tween_property(hero2_card, "modulate:a", 0.0, 0.5).set_delay(0.3)
	
	# Fazer novo herói aparecer
	new_hero_card.modulate.a = 0.0
	new_hero_card.global_position = center_pos
	tween.tween_property(new_hero_card, "modulate:a", 1.0, 0.5).set_delay(0.5)
	tween.tween_property(new_hero_card, "scale", Vector2(1.2, 1.2), 0.3).set_delay(0.5)
	tween.tween_property(new_hero_card, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.8)
	
	# Partículas de merge
	if enable_particles:
		_create_merge_particles(center_pos)
	
	tween.tween_callback(animation_completed.emit.bind("hero_merge"))

# Animações de batalha
func animate_hero_attack(hero_card: HeroCard, target_pos: Vector2):
	var original_pos = hero_card.global_position
	
	var tween = create_tween()
	tween.tween_property(hero_card, "global_position", target_pos, 0.2)
	tween.tween_property(hero_card, "global_position", original_pos, 0.2)
	
	# Efeito de ataque
	_create_attack_effect(target_pos)

func animate_enemy_take_damage(enemy_sprite: Node, damage: int):
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Balançar
	tween.tween_property(enemy_sprite, "rotation", 0.1, 0.1)
	tween.tween_property(enemy_sprite, "rotation", -0.1, 0.1).set_delay(0.1)
	tween.tween_property(enemy_sprite, "rotation", 0.0, 0.1).set_delay(0.2)
	
	# Piscar vermelho
	tween.tween_property(enemy_sprite, "modulate", Color.RED, 0.1)
	tween.tween_property(enemy_sprite, "modulate", Color.WHITE, 0.1).set_delay(0.1)
	
	# Mostrar dano
	_show_damage_number(enemy_sprite.global_position, damage)
	
	# Screen shake
	if enable_screen_shake:
		_screen_shake()

func animate_hero_take_damage(hero_card: HeroCard, damage: int):
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Piscar vermelho
	tween.tween_property(hero_card, "modulate", Color.RED, 0.1)
	tween.tween_property(hero_card, "modulate", Color.WHITE, 0.1).set_delay(0.1)
	
	# Mostrar dano
	_show_damage_number(hero_card.global_position, damage)

# Efeitos visuais
func _create_level_up_particles(pos: Vector2):
	# Implementar partículas de nível (usar CPUParticles2D ou GPUParticles2D)
	pass

func _create_merge_particles(pos: Vector2):
	# Implementar partículas de merge
	pass

func _create_attack_effect(pos: Vector2):
	# Implementar efeito de ataque
	pass

func _show_damage_number(pos: Vector2, damage: int):
	var damage_label = Label.new()
	damage_label.text = "-" + str(damage)
	damage_label.add_theme_font_size_override("font_size", 24)
	damage_label.add_theme_color_override("font_color", Color.RED)
	get_viewport().add_child(damage_label)
	
	damage_label.global_position = pos
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(damage_label, "global_position:y", pos.y - 50, 1.0)
	tween.tween_property(damage_label, "modulate:a", 0.0, 1.0)
	tween.tween_callback(damage_label.queue_free)

func _screen_shake():
	if not enable_screen_shake:
		return
	
	var camera = get_viewport().get_camera_2d()
	if not camera:
		return
	
	var original_pos = camera.global_position
	var shake_tween = create_tween()
	
	for i in range(int(screen_shake_duration * 10)):
		var offset = Vector2(
			randf_range(-screen_shake_intensity, screen_shake_intensity),
			randf_range(-screen_shake_intensity, screen_shake_intensity)
		)
		shake_tween.tween_property(camera, "global_position", original_pos + offset, 0.1)
	
	shake_tween.tween_property(camera, "global_position", original_pos, 0.1)

# Animações de recursos
func animate_resource_gain(resource_type: String, amount: int, start_pos: Vector2, end_pos: Vector2):
	var resource_icon = Label.new()
	resource_icon.text = _get_resource_icon(resource_type) + "+" + str(amount)
	resource_icon.add_theme_font_size_override("font_size", 20)
	resource_icon.add_theme_color_override("font_color", _get_resource_color(resource_type))
	get_viewport().add_child(resource_icon)
	
	resource_icon.global_position = start_pos
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(resource_icon, "global_position", end_pos, 1.0)
	tween.tween_property(resource_icon, "modulate:a", 0.0, 1.0)
	tween.tween_callback(resource_icon.queue_free)

func _get_resource_icon(resource_type: String) -> String:
	match resource_type:
		"gold":
			return "💰"
		"gems":
			return "💎"
		"energy":
			return "⚡"
		"exp":
			return "⭐"
		_:
			return "📦"

func _get_resource_color(resource_type: String) -> Color:
	match resource_type:
		"gold":
			return Color.GOLD
		"gems":
			return Color.CYAN
		"energy":
			return Color.YELLOW
		"exp":
			return Color.PURPLE
		_:
			return Color.WHITE

# Animações de transição de tela
func animate_screen_transition(from_screen: Control, to_screen: Control, transition_type: String = "fade"):
	match transition_type:
		"fade":
			_animate_fade_transition(from_screen, to_screen)
		"slide":
			_animate_slide_transition(from_screen, to_screen)
		"scale":
			_animate_scale_transition(from_screen, to_screen)

func _animate_fade_transition(from_screen: Control, to_screen: Control):
	to_screen.modulate.a = 0.0
	to_screen.visible = true
	
	var tween = create_tween()
	tween.tween_property(from_screen, "modulate:a", 0.0, 0.3)
	tween.tween_property(to_screen, "modulate:a", 1.0, 0.3)
	tween.tween_callback(from_screen.hide)

func _animate_slide_transition(from_screen: Control, to_screen: Control):
	to_screen.position.x = get_viewport().size.x
	to_screen.visible = true
	
	var tween = create_tween()
	tween.tween_property(from_screen, "position:x", -get_viewport().size.x, 0.3)
	tween.tween_property(to_screen, "position:x", 0, 0.3)
	tween.tween_callback(from_screen.hide)

func _animate_scale_transition(from_screen: Control, to_screen: Control):
	to_screen.scale = Vector2.ZERO
	to_screen.visible = true
	
	var tween = create_tween()
	tween.tween_property(from_screen, "scale", Vector2.ZERO, 0.3)
	tween.tween_property(to_screen, "scale", Vector2.ONE, 0.3)
	tween.tween_callback(from_screen.hide)

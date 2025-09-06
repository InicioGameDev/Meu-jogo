class_name ShopItemCard
extends Button

# Card de Item da Loja
signal item_purchased(item: Dictionary)

# Referências da UI
@onready var item_sprite: ColorRect = $VBoxContainer/ItemSprite
@onready var item_name: Label = $VBoxContainer/ItemName
@onready var item_description: Label = $VBoxContainer/ItemDescription
@onready var item_stats: VBoxContainer = $VBoxContainer/ItemStats
@onready var purchase_button: Button = $VBoxContainer/PurchaseButton
@onready var discount_label: Label = $DiscountLabel
@onready var discount_background: ColorRect = $DiscountBackground

# Estado do item
var item_data: Dictionary = {}
var is_purchased: bool = false

func _ready():
	# Conectar sinais
	pressed.connect(_on_card_pressed)
	purchase_button.pressed.connect(_on_purchase_button_pressed)

func setup_item(item: Dictionary):
	item_data = item
	_update_display()

func setup_gem_package(package: Dictionary):
	item_data = {
		"type": "gem_package",
		"gems": package.gems,
		"cost": package.cost,
		"bonus": package.bonus
	}
	_update_display()

func _update_display():
	if item_data.is_empty():
		return
	
	match item_data.type:
		"hero":
			_setup_hero_item()
		"item":
			_setup_regular_item()
		"gem_package":
			_setup_gem_package()

func _setup_hero_item():
	item_name.text = item_data.name
	item_description.text = "Level " + str(item_data.level) + " " + item_data.rarity + " Hero"
	
	# Configurar cor baseada na raridade
	var rarity_colors = {
		"Common": Color.WHITE,
		"Rare": Color.BLUE,
		"Epic": Color.PURPLE,
		"Legendary": Color.GOLD
	}
	item_sprite.color = rarity_colors.get(item_data.rarity, Color.WHITE)
	
	# Configurar botão de compra
	var currency_icon = "💰" if item_data.currency == "gold" else "💎"
	purchase_button.text = "Buy for " + str(item_data.cost) + " " + currency_icon
	
	# Verificar se pode comprar
	_update_purchase_button()

func _setup_regular_item():
	item_name.text = item_data.name
	item_description.text = "Useful item for your heroes"
	item_sprite.color = Color(0.5, 0.8, 0.5)
	
	purchase_button.text = "Buy for " + str(item_data.cost) + " 💰"
	_update_purchase_button()

func _setup_gem_package():
	item_name.text = "Gem Package"
	item_description.text = str(item_data.gems) + " Gems"
	if item_data.bonus > 0:
		item_description.text += " + " + str(item_data.bonus) + " Bonus"
	
	item_sprite.color = Color(0.3, 0.6, 1.0)
	
	purchase_button.text = "Buy for $" + str(item_data.cost)
	purchase_button.disabled = true # Implementar compra real depois

func _update_purchase_button():
	if item_data.type == "gem_package":
		return
	
	var can_purchase = false
	match item_data.currency:
		"gold":
			can_purchase = GameManager.gold >= item_data.cost
		"gems":
			can_purchase = GameManager.gems >= item_data.cost
	
	purchase_button.disabled = not can_purchase or is_purchased
	
	if is_purchased:
		purchase_button.text = "SOLD"
		purchase_button.disabled = true

func _on_card_pressed():
	# Mostrar detalhes do item
	_show_item_details()

func _on_purchase_button_pressed():
	if is_purchased:
		return
	
	# Verificar se pode comprar
	var success = false
	match item_data.currency:
		"gold":
			success = GameManager.spend_gold(item_data.cost)
		"gems":
			success = GameManager.spend_gems(item_data.cost)
	
	if success:
		_handle_purchase()
	else:
		_show_notification("Not enough " + item_data.currency + "!")

func _handle_purchase():
	is_purchased = true
	_update_purchase_button()
	
	# Processar compra baseada no tipo
	match item_data.type:
		"hero":
			_handle_hero_purchase()
		"item":
			_handle_item_purchase()
		"gem_package":
			_handle_gem_purchase()
	
	item_purchased.emit(item_data)

func _handle_hero_purchase():
	# Criar novo herói
	var hero = Hero.new()
	hero.initialize(item_data.name, item_data.rarity, item_data.level)
	
	if GameManager.add_hero(hero):
		_show_notification("Hero " + hero.hero_name + " acquired!")
	else:
		_show_notification("Hero inventory is full!")
		# Reembolsar
		if item_data.currency == "gold":
			GameManager.add_gold(item_data.cost)
		else:
			GameManager.add_gems(item_data.cost)

func _handle_item_purchase():
	# Adicionar item ao inventário (implementar depois)
	_show_notification("Item " + item_data.name + " acquired!")

func _handle_gem_purchase():
	# Comprar gemas (implementar sistema de compra real depois)
	_show_notification("Gem purchase not implemented yet!")

func _show_item_details():
	# Criar popup com detalhes
	var popup = AcceptDialog.new()
	popup.title = item_data.name
	
	var vbox = VBoxContainer.new()
	popup.add_child(vbox)
	
	# Descrição detalhada
	var details = Label.new()
	details.text = _get_item_details()
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(details)
	
	# Botão de fechar
	var close_button = Button.new()
	close_button.text = "Close"
	close_button.pressed.connect(popup.queue_free)
	vbox.add_child(close_button)
	
	get_viewport().add_child(popup)
	popup.popup_centered()

func _get_item_details() -> String:
	match item_data.type:
		"hero":
			return "Hero: %s\nRarity: %s\nLevel: %d\n\nThis hero will be added to your collection." % [
				item_data.name, item_data.rarity, item_data.level
			]
		"item":
			return "Item: %s\nType: %s\n\nThis item can be used to enhance your heroes." % [
				item_data.name, item_data.item_type
			]
		"gem_package":
			return "Gem Package\nGems: %d\nBonus: %d\n\nPremium currency for special purchases." % [
				item_data.gems, item_data.bonus
			]
		_:
			return "Unknown item type"

func _show_notification(message: String):
	# Criar notificação simples
	var notification = Label.new()
	notification.text = message
	notification.add_theme_color_override("font_color", Color.YELLOW)
	notification.add_theme_font_size_override("font_size", 16)
	get_viewport().add_child(notification)
	
	# Posicionar no centro
	notification.position = Vector2(400, 300)
	
	# Animar e remover
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 2.0)
	tween.tween_callback(notification.queue_free)

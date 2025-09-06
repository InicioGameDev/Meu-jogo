# Autoload - Configurações globais e singletons

# Configurações do jogo
const GAME_VERSION = "1.0.0"
const SAVE_VERSION = "1.0"

# Configurações de UI
const UI_ANIMATION_DURATION = 0.3
const NOTIFICATION_DURATION = 3.0

# Configurações de batalha
const BATTLE_SPEED_NORMAL = 1.0
const BATTLE_SPEED_FAST = 2.0
const BATTLE_SPEED_SLOW = 0.5

# Configurações de heróis
const MAX_HERO_LEVEL = 50
const MAX_HERO_CAPACITY = 50

# Configurações de recursos
const MAX_GOLD = 999999
const MAX_GEMS = 99999
const MAX_ENERGY = 120

# Configurações de progressão
const MAX_STAGE = 1000
const WAVES_PER_STAGE = 10

# Configurações de monetização
const GEM_PACKAGES = [
	{"gems": 100, "price": 0.99, "bonus": 0},
	{"gems": 550, "price": 4.99, "bonus": 50},
	{"gems": 1200, "price": 9.99, "bonus": 200},
	{"gems": 2500, "price": 19.99, "bonus": 500},
	{"gems": 6500, "price": 49.99, "bonus": 1500},
	{"gems": 14000, "price": 99.99, "bonus": 4000}
]

# Configurações de eventos
const DAILY_REWARDS = [
	{"day": 1, "gold": 100, "gems": 10},
	{"day": 2, "gold": 200, "gems": 15},
	{"day": 3, "gold": 300, "gems": 20},
	{"day": 4, "gold": 400, "gems": 25},
	{"day": 5, "gold": 500, "gems": 30},
	{"day": 6, "gold": 600, "gems": 35},
	{"day": 7, "gold": 1000, "gems": 100}
]

# Configurações de raridade
const RARITY_COLORS = {
	"Common": Color.WHITE,
	"Rare": Color.BLUE,
	"Epic": Color.PURPLE,
	"Legendary": Color.GOLD
}

const RARITY_MULTIPLIERS = {
	"Common": 1.0,
	"Rare": 1.5,
	"Epic": 2.0,
	"Legendary": 3.0
}

# Configurações de som (para implementar depois)
const SOUND_VOLUME = 0.7
const MUSIC_VOLUME = 0.5

# Configurações de gráficos
const PARTICLE_QUALITY = "high"
const SHADOW_QUALITY = "medium"

# Configurações de debug
const DEBUG_MODE = false
const SHOW_FPS = false
const SHOW_DEBUG_INFO = false

# Funções utilitárias
static func format_number(number: int) -> String:
	if number >= 1000000:
		return "%.1fM" % (number / 1000000.0)
	elif number >= 1000:
		return "%.1fK" % (number / 1000.0)
	else:
		return str(number)

static func format_time(seconds: float) -> String:
	var hours = int(seconds) / 3600
	var minutes = (int(seconds) % 3600) / 60
	var secs = int(seconds) % 60
	
	if hours > 0:
		return "%02d:%02d:%02d" % [hours, minutes, secs]
	else:
		return "%02d:%02d" % [minutes, secs]

static func get_rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, Color.WHITE)

static func get_rarity_multiplier(rarity: String) -> float:
	return RARITY_MULTIPLIERS.get(rarity, 1.0)

static func clamp_value(value: int, min_val: int, max_val: int) -> int:
	return max(min_val, min(value, max_val))

static func lerp_color(from: Color, to: Color, weight: float) -> Color:
	return Color(
		lerp(from.r, to.r, weight),
		lerp(from.g, to.g, weight),
		lerp(from.b, to.b, weight),
		lerp(from.a, to.a, weight)
	)

# Configurações de localização (para implementar depois)
const LANGUAGE = "pt_BR"
const CURRENCY_SYMBOL = "R$"

# Configurações de rede (para implementar depois)
const API_BASE_URL = "https://api.example.com"
const API_TIMEOUT = 30.0

# Configurações de analytics (para implementar depois)
const ANALYTICS_ENABLED = true
const CRASH_REPORTING_ENABLED = true

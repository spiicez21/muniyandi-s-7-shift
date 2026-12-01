class_name Balance
## All tunable numbers (mirrors docs/06_BALANCING_DATA.md).

const DEBT_TOTAL: int = 10000
const DAYS: int = 7
const START_HEARTS: int = 3

# Prices (Rs)
const DRINK_PRICES: Dictionary = {"cutting": 12, "chai": 20, "kaapi": 25, "double": 35}
const SNACK_PRICES: Dictionary = {"vadai": 10, "bonda": 12, "bun": 10}

# Pour meter
const GREEN_WIDTH: float = 0.20
const YELLOW_WIDTH: float = 0.40
const Q_GREEN: float = 0.8
const Q_YELLOW: float = 0.3
const MARKER_SPEED_BASE: float = 1.0
const MARKER_SPEED_PER_DAY: float = 0.05
const POUR_HOLD_THRESHOLD: float = 0.18  # a shorter press counts as a tap
const SWEETNESS_PENALTY: float = 0.35
const MISSING_SNACK_PENALTY: float = 0.25
const MAX_SUGAR: int = 3

# Combo / scoring
const COMBO_STEP: float = 0.25
const COMBO_MAX_MULT: float = 4.0
const TIP_CHANCE_GREEN: float = 0.30
const TIP_FRACTION: float = 0.30
const YELLOW_PAY: float = 0.75
const STREAK_BONUS_COMBO: int = 10
const STREAK_BONUS: int = 50
const COMBO_MILESTONES: Array[int] = [3, 5, 10]

# Patience (seconds)
const PATIENCE: Dictionary = {
	"normal": 20.0, "auto": 10.0, "auntie": 25.0, "college": 18.0,
	"hero": 12.0, "ghost": 20.0, "velu": 30.0, "kumar": 14.0,
}
const RADIO_PATIENCE_MULT: float = 1.25
const PATIENCE_DAY_SCALE: float = 0.03
const KUMAR_STEAL_TIME: float = 8.0
const KUMAR_CHASE_COOLDOWN: float = 30.0
const KUMAR_TELL_TIME: float = 2.0
const KUMAR_TELL_TIME_BELL: float = 4.0
const COLLEGE_CHANGE_DELAY: float = 4.0

# Day timeline
const SERVICE_TIME: float = 180.0
const GRACE_TIME: float = 20.0
const SPAWN_INTERVAL_DAY1: float = 7.0
const SPAWN_INTERVAL_STEP: float = 0.5
const SPAWN_INTERVAL_MIN: float = 3.0
const KUMAR_CHANCE_BASE: float = 0.10
const KUMAR_CHANCE_PER_DAY: float = 0.03
const QUEUE_MAX: int = 5
const SNACK_FROM_DAY: int = 2
const SNACK_CHANCE: float = 0.4
const DAY_TARGETS: Array[int] = [450, 700, 800, 900, 1000, 1050, 1300]  # Day 1 eased after bot playtest

# Customer type weights: [type, weight, from_day]
const CUSTOMER_TABLE: Array = [
	["normal", 6, 1], ["auto", 3, 1], ["auntie", 3, 1],
	["college", 2, 2], ["hero", 1, 3],
]
const HERO_TIP_MULT: float = 3.0

# Upgrades
const UPGRADES: Dictionary = {
	"kettle": {"name": "Bigger Kettle", "cost": 600, "desc": "Green zone +25%"},
	"radio": {"name": "Radio", "cost": 400, "desc": "Patience +25%"},
	"stirrer": {"name": "Auto Stirrer", "cost": 500, "desc": "Sugar is always right"},
	"dog": {"name": "Street Dog Guard", "cost": 300, "desc": "Blame targets more believable"},
	"banner": {"name": "Flex Banner", "cost": 700, "desc": "Customers come 15% faster"},
	"bell": {"name": "Brass Bell", "cost": 350, "desc": "Kumar's tell shows 4s"},
}
const KETTLE_GREEN_MULT: float = 1.25
const BANNER_SPAWN_MULT: float = 0.85
const DOG_BELIEVE_BONUS: float = 10.0
const REPAY_STEPS: Array[int] = [100, 500]

# Stars / grades
const STAR_ACCURACY: float = 0.80
const GRADE_S: int = 16
const GRADE_A: int = 12
const GRADE_B: int = 8

# Endings
const KIND_ENVELOPE: int = 1000
const FOOLED_FREE_TEAS: int = 3
const FOOLED_FRIENDS: int = 5

# Mutators
const WORK_ENERGY_START: float = 100.0
const WORK_ENERGY_END: float = 30.0
const WORK_GREEN_MIN: float = 0.6
const WORK_BOOST: float = 40.0
const WORK_BOOST_COOLDOWN: float = 20.0
const WORK_NIGHT_PATIENCE: float = 0.8
const WORK_NIGHT_TIP: float = 1.5
const BIT_MAX: int = 15
const SIREN_TIMES: Array[float] = [40.0, 100.0, 150.0]
const SIREN_WINDOW: float = 5.0
const SIREN_HIDE: float = 3.0
const SIREN_FINE: float = 0.10
const SIREN_FAILS_TO_LOSE: int = 2
const FOG_FILL_TIME: float = 12.0
const FOG_STUN: float = 3.0
const FOG_PAY_MULT: float = 2.0
const FOG_ICE_SPEED: float = 1.35
const GHOST_TIP_MULT: float = 3.0
const GHOST_CHANCE: float = 0.5
const BLAME_COST_MIN: float = 25.0
const BLAME_COST_MAX: float = 40.0
const BLAME_RECOVERY: float = 5.0
const BLAME_WINDOW: float = 3.0
const GEAR_GREEN: Array[float] = [0.30, 0.20, 0.10]
const GEAR_MONEY: Array[float] = [1.0, 1.0, 2.0]
const GEAR_SPAWN: Array[float] = [0.8, 1.0, 1.4]
const SHAPE_WARNING: float = 1.0
const SHAPE_CHANCE: float = 0.25
const SHAPE_DELAY: float = 3.0
const SHAPE_BONUS: int = 20
const HERO_POWER_TIME: float = 5.0
const HERO_POWER_COMBO: int = 5
const VELU_ARRIVAL: float = 150.0

# Endless
const ENDLESS_WAVE_TIME: float = 90.0
const ENDLESS_MUTATORS: int = 2

# Juice
const SHAKE_GREEN: float = 0.05
const SHAKE_GREEN_TIME: float = 0.15
const SHAKE_MILESTONE: float = 0.15
const SHAKE_MILESTONE_TIME: float = 0.3
const HIT_STOP: float = 0.05


static func target_for_day(day: int) -> int:
	return DAY_TARGETS[clampi(day - 1, 0, DAY_TARGETS.size() - 1)]


static func spawn_interval(day: int) -> float:
	return maxf(SPAWN_INTERVAL_MIN, SPAWN_INTERVAL_DAY1 - SPAWN_INTERVAL_STEP * (day - 1))


static func kumar_chance(day: int) -> float:
	return KUMAR_CHANCE_BASE + KUMAR_CHANCE_PER_DAY * day


static func marker_speed(day: int) -> float:
	return MARKER_SPEED_BASE + MARKER_SPEED_PER_DAY * (day - 1)


static func combo_mult(combo: int) -> float:
	return minf(1.0 + COMBO_STEP * floorf(combo / 2.0), COMBO_MAX_MULT)

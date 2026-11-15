class_name TextBank
## Every player-facing string (mirrors docs/09_TEXT_BANK.md).

const GREEN: Array[String] = ["Semma!", "Vera level!", "Mass!", "Super Anna!"]
const YELLOW: Array[String] = ["Okay okay", "Paravala", "Thevaiyilla, pass"]
const RED: Array[String] = ["Ayyayo!", "Aiyo kadavule!", "Enna idhu?"]
const COMBO: Dictionary = {3: "Hat-trick!", 5: "Thala kaal puriyala!", 10: "Legend Anna!"}

const ANNA_MUMBLES: Array[String] = [
	"Ayyo, enna panren...", "Kettle, nee than romba perusu.",
	"Rendu nimisham, machan!", "Kadan kuduthidanum...",
]

const CUSTOMER_LINES: Dictionary = {
	"normal": ["Anna, oru tea!", "Strong-a podunga!", "Sakkarai kammi."],
	"auto": ["Cutting podunga, avasaram!"],
	"auntie": ["Naan kaapi dhaan kettein!", "Idhu enna paal?"],
	"college": ["Dalgona irukka?", "Wait, no, kaapi!", "Illa illa, tea!"],
	"hero": ["Tea... on the rocks."],
	"ghost": ["Ooooo... oru tea..."],
	"velu": ["Muniyandi! Oru tea. Perfect-a."],
}
const ANGRY: Array[String] = ["Pochu!", "Inga tea kidaikadhu!", "Time waste!"]

const KUMAR_ARRIVE: Array[String] = [
	"Anna, FOC-la oru tea?", "Pocket-la panam illa, heart-la iruku!", "Naan officer, free-aa kudu.",
]
const KUMAR_CHASED: Array[String] = [
	"Ayyo, ithu tea-va? Kashayam-a?", "Naan innoru tea kadai poren!",
	"Rendu naal-ku varamaten!", "Ennai mattum kalaaikkireenga!",
]
const KUMAR_FREE: String = "Thanks Anna! Pay later!"
const KUMAR_STEAL: String = "Cup en-kitta! Bye!"
const FLAG_WRONG: String = "Enna? Naan customer!"
const KUMAR_FLAGGED: String = "Caught! FOC Kumar!"

const ENDING_TITLES: Dictionary = {
	"strict": "Strict Anna", "kind": "Kind Anna", "fooled": "Fooled Anna", "failed": "Debt Failed",
}
const REVEAL: Dictionary = {
	"strict": "\"Anna, ungaluku onnum solla theva illa. Vatti Velu-ku nee thaan best!\"",
	"kind": "\"Oru anbu tea-kku, oru anbu panam.\"",
	"fooled": "\"Anna, nalla tea. Naanga innum 5 per irukkom.\"",
	"failed": "Parotta kadai coming soon...",
}
const ENDING_SCENES: Dictionary = {
	"strict": "Vatti Velu is impressed. Kumar's disguise falls off: he was Velu's undercover collector all along! The kettle whistles proudly.",
	"kind": "An anonymous envelope with Rs 1,000 sits on the counter. Far away, someone in a costume waves.",
	"fooled": "Kumar and five friends sit and drink. Anna sighs. But the debt is paid!",
	"failed": "The parotta sign goes up. The kettle whistles sadly.",
}
const SEQUEL_HOOK: String = "Later that night, the kettle whispers: it was Kumar's grandmother's too..."

const BIT: Dictionary = {"left": "Double!", "right": "Cutting!", "overflow": "Ayyo, overflow!", "tap": "+1"}
const SIREN: Dictionary = {
	"warn": "Corporation van varuthu! SHIFT, SHIFT!", "ok": "Thappichitten!", "fail": "Kadai pochu!",
}
const BLAME: Dictionary = {
	"Dog": "Naai dhaan panniduchu!", "Auto Anna": "Auto-karar thaan sir!",
	"Kumar": "Antha costume-karan thaan!", "Kalyani": "Naan illa, Kalyani!",
}
const BLAME_PROMPT: String = "Blame! Press SHIFT"
const BLAME_FAIL: String = "Yaarum nambala!"
const KALYANI_SCOLD: String = "Kalyani (phone): \"Enna Anna, again?!\""
const SHAPE: Dictionary = {
	"caught": "Machan, I knew it!", "hero": "Anna's Shape Shift!", "flicker": "?!", "used": "Hero power used today",
}
const WORK: Dictionary = {"boost": "Strong chai! Energy up!", "night": "Iravu shift begins!", "cooldown": "Wait, kettle hot!"}
const FOG: Dictionary = {"fog": "FOG!", "clear": "CLEAR", "stun": "Too much fog! Stunned!"}
const GEAR: Array[String] = ["Gear 1: Slow", "Gear 2: Normal", "Gear 3: Rush!"]
const STATIONS: Array[String] = ["Sugar", "Kettle", "Snacks"]
const SWEET_NAMES: Array[String] = ["low", "normal", "high"]
const FOG_LABEL_SWAP: Dictionary = {"chai": "salt", "kaapi": "ink", "cutting": "soup", "double": "mud"}

const DAY_TITLES: Array[String] = [
	"Work Shift", "Bit Shift", "Position Shift", "Reality Shift", "Blame Shift", "Gear Shift", "Shape Shift",
]
const DAY_INTRO: Array[String] = [
	"Day 1: Kaalai to Iravu. Don't fall asleep!",
	"Day 2: Cutting is half. Double is double. Overflow is trouble.",
	"Day 3: Corporation van varuthu.",
	"Day 4: Is that tea... or ice?",
	"Day 5: Yaaru thappu? Not me.",
	"Day 6: Rush hour. Gear up.",
	"Day 7: Everyone is someone else.",
]
const DAY_HELP: Array[String] = [
	"Energy drains all day and shrinks the green zone. Press SHIFT for a strong chai boost (20s cooldown).",
	"Fill the glass to the order's number. Tap SPACE at the kettle for +1, Left SHIFT doubles, Right SHIFT halves. Then hold SPACE to pour.",
	"When the siren rings, press SHIFT within 5 seconds to hide the cart!",
	"SHIFT toggles FOG. Ghosts tip x3 and fog orders pay x2, but labels lie: trust the colours. Stay too long and you get stunned.",
	"Mistakes make a blame bubble. Press SHIFT quickly to blame someone else!",
	"Left SHIFT gears down, Right SHIFT gears up. Gear 3: tiny green zone, double money.",
	"Orders change mid-serve (watch the flicker). Press SHIFT once to become the Hero! Vatti Velu visits near the end: serve him Green.",
]
const HOW_TO: String = "Walk to Sugar (tap SPACE per sugar dot) and Snacks (tap SPACE) if the order needs them, then hold SPACE at the Kettle and release in the green."

const UI: Dictionary = {
	"title": "Muniyandi's 7 Shifts",
	"subtitle": "Repay Rs 10,000 in 7 days. SHIFT changes everything.",
	"start": "Start Run", "endless": "Endless Night", "endless_locked": "Endless Night (finish a run)",
	"credits": "Credits", "quit": "Quit", "back": "Back",
	"continue": "Continue", "retry_day": "Retry This Day", "restart": "Restart Run",
	"menu": "Main Menu", "resume": "Resume", "volume": "Volume", "paused": "Paused",
	"controls": "A/D move   Hold SPACE pour   SHIFT: day power   E: flag Kumar   Esc: pause",
	"no_customer": "No customer!",
	"pour_blocked": "Can't pour now!",
	"day_pass": "Stall stays open!", "day_fail": "Not enough today...",
	"kettle_whistle": "Midnight. Paati Kettle whistles...\nthe world SHIFTS.",
	"game_over": "Game Over",
	"endless_over": "The night is over.",
	"shop": "Upgrade Shop", "repay": "Repay", "repay_all": "Repay All",
	"bought": "Bought", "too_poor": "Not enough money",
	"sugar": "Sugar", "snack": "Snack",
}
const LOSS_REASONS: Dictionary = {
	"hearts": "Out of hearts. The customers have spoken.",
	"siren": "The corporation van caught the cart twice!",
	"target": "Didn't earn enough to keep the stall open.",
	"velu": "Vatti Velu didn't get his perfect tea.",
}
const CREDITS: Array[String] = [
	"Muniyandi's 7 Shifts", "A Game Off 2026 entry (theme: SHIFT)", "",
	"Built with Godot 4", "Code written with AI assistance (Claude Code)",
	"Models and textures: made in Blender", "Music and ambience (CC0, OpenGameArt):",
	"obscure music, tozan, TinyWorlds, ignasd, isaiah658, starninjas,", "haeldb, AntumDeluge", "",
	"Pedestrian rig, animations and banyan tree: Quaternius (CC0, itch.io)", "UI sprites: Kenney (CC0)", "Font: Baloo Thambi 2 by Ek Type (OFL)", "",
	"Thanks for playing! Kettle-ku oru salute.",
]


static func pick(list: Array) -> String:
	if list.is_empty():
		return ""
	return str(list[randi() % list.size()])

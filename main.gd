extends Node2D
# 流放肉鸽 — 横屏像素肉鸽 × 流放之路核心（自研标杆版）
# 玩法: 幸存者式单局刷怪/升级三选一/结算带回战利品; 内容: 宝石六连/词缀通货/天赋盘/异界词缀/升华/药剂

const W := 1280.0
const H := 720.0
const SAVE_PATH := "user://save.json"

const HEROES := [
	{"id": "wizzard_m", "name": "女巫", "desc": "法术伤害 +20%", "dmg": 1.2, "life": 0.0, "speed": 0.0},
	{"id": "knight_m", "name": "决斗者", "desc": "生命 +60, 护甲 +30", "dmg": 1.0, "life": 60.0, "speed": 0.0},
	{"id": "elf_f", "name": "游侠", "desc": "移速 +12%, 暴击 +8%", "dmg": 1.0, "life": 0.0, "speed": 0.12},
]
const ACTIVES := [
	{"id": "fireball", "name": "火球术", "icon": "gem_red", "base": 42.0, "cd": 0.85, "desc": "发射爆炸火球"},
	{"id": "arc", "name": "电弧", "icon": "gem_blue", "base": 34.0, "cd": 0.7, "desc": "闪电链打击敌人"},
	{"id": "cyclone", "name": "旋风斩", "icon": "gem_green", "base": 26.0, "cd": 0.45, "desc": "挥砍周围敌人"},
]
const SUPPORTS := [
	{"id": "multi", "name": "多重投射", "icon": "gem_green", "more": 0.82, "desc": "投射物 +2 / 连锁 +2, 伤害 x0.82"},
	{"id": "chain", "name": "连锁", "icon": "gem_blue", "more": 0.9, "desc": "连锁 +3, 爆炸范围 +25%, 伤害 x0.90"},
	{"id": "aoe", "name": "增大范围", "icon": "gem_blue", "more": 1.12, "desc": "范围 +45%, 伤害 x1.12"},
	{"id": "conc", "name": "集中效应", "icon": "gem_red", "more": 1.55, "desc": "范围 -25%, 伤害 x1.55"},
	{"id": "fast", "name": "快速施法", "icon": "gem_blue", "more": 0.96, "desc": "施放速度 +40%, 伤害 x0.96"},
	{"id": "addedfire", "name": "附加火焰", "icon": "gem_red", "more": 1.28, "desc": "附加火焰伤害, 总伤 x1.28"},
	{"id": "critsup", "name": "暴击几率", "icon": "gem_green", "more": 1.05, "desc": "暴击率 +18%, 伤害 x1.05"},
	{"id": "leech", "name": "生命偷取", "icon": "gem_red", "more": 0.94, "desc": "伤害 2% 回复生命, 伤害 x0.94"},
]
const AFFIX_POOL := [
	{"key": "dmg", "name": "伤害提高", "min": 8.0, "max": 32.0, "fmt": "%d%%"},
	{"key": "life", "name": "最大生命", "min": 15.0, "max": 70.0, "fmt": "+%d"},
	{"key": "speed", "name": "移动速度", "min": 3.0, "max": 10.0, "fmt": "%d%%"},
	{"key": "crit", "name": "暴击率", "min": 3.0, "max": 12.0, "fmt": "%d%%"},
	{"key": "armor", "name": "护甲", "min": 20.0, "max": 90.0, "fmt": "+%d"},
	{"key": "area", "name": "范围效果", "min": 6.0, "max": 20.0, "fmt": "%d%%"},
	{"key": "cast", "name": "施放速度", "min": 5.0, "max": 16.0, "fmt": "%d%%"},
	{"key": "flask", "name": "药剂充能获取", "min": 10.0, "max": 35.0, "fmt": "%d%%"},
]
const BASES := [
	{"slot": "weapon", "name": "符文长剑", "icon": "weapon_knight_sword"},
	{"slot": "weapon", "name": "烈焰法杖", "icon": "weapon_red_magic_staff"},
	{"slot": "weapon", "name": "猎手长弓", "icon": "weapon_bow"},
	{"slot": "armor", "name": "锁子甲", "icon": "gear_armor"},
	{"slot": "helm", "name": "角盔", "icon": "gear_helm"},
	{"slot": "boots", "name": "疾行之靴", "icon": "gear_boots"},
	{"slot": "ring", "name": "蓝玉戒指", "icon": "gear_ring"},
	{"slot": "amulet", "name": "紫晶项链", "icon": "gear_amulet"},
]
const SLOT_NAMES := {"weapon": "武器", "armor": "胸甲", "helm": "头盔", "boots": "鞋子", "ring": "戒指", "amulet": "项链"}
const RARITY := ["普通", "魔法", "稀有", "传奇"]
const RARITY_COLORS := [Color(0.85, 0.85, 0.85), Color(0.45, 0.65, 1.0), Color(1.0, 0.85, 0.25), Color(1.0, 0.5, 0.15)]
const CURRENCIES := [
	{"id": "trans", "name": "蜕变石", "icon": "cur_trans", "desc": "普通 -> 魔法(1-2词缀)"},
	{"id": "aug", "name": "增幅石", "icon": "cur_aug", "desc": "魔法装备 +1 词缀"},
	{"id": "alch", "name": "点金石", "icon": "cur_alch", "desc": "普通 -> 稀有(4-6词缀)"},
	{"id": "chaos", "name": "混沌石", "icon": "cur_chaos", "desc": "稀有装备词缀全部重铸"},
	{"id": "exalt", "name": "崇高石", "icon": "cur_exalt", "desc": "稀有装备 +1 词缀"},
]
const MAPS := [
	{"name": "幽暗地穴", "tier": 1, "mods": [], "desc": "无词缀, 练手图"},
	{"name": "骸骨回廊", "tier": 3, "mods": [{"k": "ehp", "v": 0.4, "t": "怪物生命 +40%"}], "desc": "掉落 +20%"},
	{"name": "熔火深渊", "tier": 5, "mods": [{"k": "edmg", "v": 0.35, "t": "怪物伤害 +35%"}, {"k": "ehp", "v": 0.3, "t": "怪物生命 +30%"}], "desc": "掉落 +45%"},
	{"name": "亡者墓园", "tier": 8, "mods": [{"k": "speed", "v": 0.25, "t": "怪物速度 +25%"}, {"k": "ehp", "v": 0.6, "t": "怪物生命 +60%"}], "desc": "掉落 +70%"},
	{"name": "恶魔王座", "tier": 12, "mods": [{"k": "edmg", "v": 0.6, "t": "怪物伤害 +60%"}, {"k": "ehp", "v": 0.9, "t": "怪物生命 +90%"}, {"k": "speed", "v": 0.2, "t": "怪物速度 +20%"}], "desc": "掉落 +110%"},
	{"name": "终焉虚空", "tier": 16, "mods": [{"k": "edmg", "v": 1.0, "t": "怪物伤害 +100%"}, {"k": "ehp", "v": 1.5, "t": "怪物生命 +150%"}, {"k": "speed", "v": 0.35, "t": "怪物速度 +35%"}], "desc": "掉落 +160%"},
]
const ASCENDS := [
	{"id": "elem", "name": "元素使", "desc": "元素伤害 x1.35, 范围 +20%"},
	{"id": "zerk", "name": "狂战士", "desc": "伤害 x1.25, 移速 +15%, 击杀回血"},
	{"id": "necro", "name": "死灵法师", "desc": "生命 +80, 暴击 +10%, 偷取 +1%"},
]
const MONSTERS := [
	{"id": "skelet", "name": "骷髅兵", "hp": 30.0, "dmg": 8.0, "spd": 62.0, "xp": 1},
	{"id": "goblin", "name": "哥布林", "hp": 22.0, "dmg": 6.0, "spd": 95.0, "xp": 1},
	{"id": "imp", "name": "小恶魔", "hp": 18.0, "dmg": 7.0, "spd": 118.0, "xp": 1},
	{"id": "chort", "name": "魔童", "hp": 55.0, "dmg": 12.0, "spd": 70.0, "xp": 2},
	{"id": "orc_shaman", "name": "兽人萨满", "hp": 70.0, "dmg": 14.0, "spd": 55.0, "xp": 3},
	{"id": "necromancer", "name": "亡灵法师", "hp": 60.0, "dmg": 16.0, "spd": 52.0, "xp": 3, "ranged": true},
]

var font: Font
var texs := {}
var screen := "home"
var buttons: Array = []
var rng := RandomNumberGenerator.new()
var time := 0.0
var shot_mode := ""
var no_save := false
var shot_frames := 0
var toast := ""
var toast_t := 0.0

# 存档状态
var hero_idx := 0
var active_id := "fireball"
var support_ids: Array = ["multi", "aoe", "addedfire"]
var ascend_id := "elem"
var currency := {"trans": 6, "aug": 4, "alch": 3, "chaos": 5, "exalt": 2}
var inventory: Array = []
var equipped := {}
var tree_alloc: Array = [0]
var tree_points := 6
var atlas_cleared: Array = []
var map_idx := 0
var total_runs := 0
var total_kills := 0
var sel_item := -1

# 战斗状态
var player := {}
var enemies: Array = []
var projs: Array = []
var eprojs: Array = []
var vfxs: Array = []
var floaters: Array = []
var drops: Array = []
var xp_gems: Array = []
var battle_t := 0.0
var spawn_t := 0.0
var kills := 0
var boss_spawned := false
var boss_ref = null
var level_choices: Array = []
var run_loot: Array = []
var run_currency := {}
var auto_cast := true
var joy_active := false
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var cam := Vector2.ZERO
var props: Array = []
var result_win := false
var flask_cd := [0.0, 0.0, 0.0]
var flask_charges := [30.0, 30.0, 30.0]
var flask_buff_t := [0.0, 0.0]

func _ready() -> void:
	rng.randomize()
	if ResourceLoader.exists("res://assets/font.ttf"):
		font = load("res://assets/font.ttf")
	else:
		font = ThemeDB.fallback_font
	_load_textures()
	_load_save()
	if inventory.is_empty():
		inventory.append(_roll_item(2))
		inventory.append(_roll_item(1))
		inventory.append(_roll_item(0))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			shot_mode = arg.trim_prefix("--shot=")
			no_save = true
		if arg == "--selftest":
			no_save = true
			_selftest()
			return
	if shot_mode != "":
		_setup_shot(shot_mode)

func _load_textures() -> void:
	var dirs = ["res://assets/sprites", "res://assets/icons", "res://assets/vfx"]
	for d in dirs:
		var dir = DirAccess.open(d)
		if dir == null:
			continue
		for f in dir.get_files():
			if f.ends_with(".png"):
				texs[f.trim_suffix(".png")] = load(d + "/" + f)

func T(n: String) -> Texture2D:
	return texs.get(n, null)

func _save() -> void:
	if no_save:
		return
	var data = {
		"hero_idx": hero_idx, "active_id": active_id, "support_ids": support_ids,
		"ascend_id": ascend_id, "currency": currency, "inventory": inventory,
		"equipped": equipped, "tree_alloc": tree_alloc, "tree_points": tree_points,
		"atlas_cleared": atlas_cleared, "map_idx": map_idx,
		"total_runs": total_runs, "total_kills": total_kills,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	hero_idx = int(data.get("hero_idx", 0))
	active_id = str(data.get("active_id", "fireball"))
	support_ids = data.get("support_ids", support_ids)
	ascend_id = str(data.get("ascend_id", "elem"))
	currency = data.get("currency", currency)
	inventory = data.get("inventory", [])
	equipped = data.get("equipped", {})
	tree_alloc = data.get("tree_alloc", [0])
	tree_points = int(data.get("tree_points", 6))
	atlas_cleared = data.get("atlas_cleared", [])
	map_idx = int(data.get("map_idx", 0))
	total_runs = int(data.get("total_runs", 0))
	total_kills = int(data.get("total_kills", 0))

# ---------- 装备 / 词缀 ----------
func _roll_affix(exclude: Array) -> Dictionary:
	var pool: Array = []
	for a in AFFIX_POOL:
		if not exclude.has(a.key):
			pool.append(a)
	var a: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var v: float = rng.randf_range(a.min, a.max)
	return {"key": a.key, "name": a.name, "val": snappedf(v, 1.0), "fmt": a.fmt}

func _roll_item(rarity: int) -> Dictionary:
	var base: Dictionary = BASES[rng.randi_range(0, BASES.size() - 1)]
	var n = 0
	if rarity == 1:
		n = rng.randi_range(1, 2)
	elif rarity == 2:
		n = rng.randi_range(4, 6)
	elif rarity == 3:
		n = 5
	var affixes: Array = []
	var keys: Array = []
	for i in n:
		var af = _roll_affix(keys)
		keys.append(af.key)
		affixes.append(af)
	var prefixes = ["幽暗", "熔火", "寒霜", "雷霆", "虚空", "血月", "骸骨", "风暴"]
	var item_name: String = base.name
	if rarity >= 2:
		item_name = prefixes[rng.randi_range(0, prefixes.size() - 1)] + "之" + base.name
	if rarity == 3:
		item_name = "【传奇】" + item_name
	return {"slot": base.slot, "name": item_name, "icon": base.icon, "rarity": rarity, "affixes": affixes, "ilvl": 1 + map_idx * 3 + rng.randi_range(0, 5)}

func _affix_text(af: Dictionary) -> String:
	return af.name + " " + (af.fmt % int(af.val))

func _apply_currency(item: Dictionary, cur_id: String) -> bool:
	if int(currency.get(cur_id, 0)) <= 0:
		_toast("通货不足")
		return false
	var r = int(item.rarity)
	match cur_id:
		"trans":
			if r != 0: _toast("只能用于普通装备"); return false
			item.rarity = 1
			item.affixes = [_roll_affix([])]
			if rng.randf() < 0.5:
				item.affixes.append(_roll_affix([item.affixes[0].key]))
		"aug":
			if r != 1 or item.affixes.size() >= 2: _toast("只能用于未满词缀的魔法装备"); return false
			var keys: Array = []
			for a in item.affixes: keys.append(a.key)
			item.affixes.append(_roll_affix(keys))
		"alch":
			if r != 0: _toast("只能用于普通装备"); return false
			var fresh = _roll_item(2)
			item.rarity = 2
			item.affixes = fresh.affixes
			item.name = fresh.name
		"chaos":
			if r != 2: _toast("只能用于稀有装备"); return false
			var fresh2 = _roll_item(2)
			item.affixes = fresh2.affixes
		"exalt":
			if r != 2 or item.affixes.size() >= 6: _toast("只能用于未满词缀的稀有装备"); return false
			var keys2: Array = []
			for a in item.affixes: keys2.append(a.key)
			item.affixes.append(_roll_affix(keys2))
	currency[cur_id] = int(currency[cur_id]) - 1
	_save()
	return true

# ---------- 天赋盘 ----------
func _tree_nodes() -> Array:
	# 中心 + 三环, 每环12节点, 关键节点在外环
	var nodes: Array = [{"pos": Vector2(430, 380), "name": "流放者之心", "desc": "伤害 +10%, 生命 +20", "stat": {"dmg": 10.0, "life": 20.0}, "big": true}]
	var ring_stats = [
		[{"dmg": 8.0}, {"life": 25.0}, {"speed": 4.0}, {"crit": 4.0}],
		[{"dmg": 12.0}, {"area": 10.0}, {"cast": 8.0}, {"armor": 40.0}],
		[{"dmg": 18.0}, {"crit": 8.0}, {"life": 45.0}, {"flask": 20.0}],
	]
	var ring_names = ["力量", "生命", "敏捷", "精准", "毁灭", "扩散", "急速", "坚韧", "湮灭", "致命", "不朽", "炼金"]
	for ring in 3:
		var radius = 95.0 + ring * 82.0
		for i in 12:
			var ang = TAU * i / 12.0 + ring * 0.26
			var st: Dictionary = ring_stats[ring][i % 4]
			var nm: String = ring_names[ring * 4 + i % 4]
			var desc = ""
			for k in st:
				desc += _stat_name(k) + " +" + str(int(st[k])) + " "
			nodes.append({"pos": Vector2(430, 380) + Vector2(cos(ang), sin(ang)) * radius,
				"name": nm, "desc": desc.strip_edges(), "stat": st, "big": ring == 2 and i % 3 == 0})
	return nodes

func _stat_name(k: String) -> String:
	return {"dmg": "伤害%", "life": "生命", "speed": "移速%", "crit": "暴击%", "armor": "护甲",
		"area": "范围%", "cast": "施速%", "flask": "药剂充能%"}.get(k, k)

func _tree_links() -> Array:
	var links: Array = []
	for ring in 3:
		var base = 1 + ring * 12
		for i in 12:
			links.append([base + i, base + (i + 1) % 12])
			if ring == 0:
				links.append([0, base + i])
			else:
				links.append([base - 12 + i, base + i])
	return links

func _can_alloc(idx: int) -> bool:
	if tree_alloc.has(idx) or tree_points <= 0:
		return false
	for l in _tree_links():
		if (l[0] == idx and tree_alloc.has(l[1])) or (l[1] == idx and tree_alloc.has(l[0])):
			return true
	return false

# ---------- 属性结算 ----------
func _stats() -> Dictionary:
	var s = {"dmg": 0.0, "life": 0.0, "speed": 0.0, "crit": 5.0, "armor": 0.0, "area": 0.0, "cast": 0.0, "flask": 0.0, "leech": 0.0}
	var hero: Dictionary = HEROES[hero_idx]
	s.life += hero.life
	s.speed += hero.speed * 100.0
	if hero_idx == 2:
		s.crit += 8.0
	for slot in equipped:
		var item: Dictionary = equipped[slot]
		for af in item.affixes:
			s[af.key] = float(s.get(af.key, 0.0)) + float(af.val)
	var nodes = _tree_nodes()
	for idx in tree_alloc:
		if int(idx) < nodes.size():
			for k in nodes[int(idx)].stat:
				s[k] = float(s.get(k, 0.0)) + float(nodes[int(idx)].stat[k])
	match ascend_id:
		"elem":
			s.area += 20.0
		"zerk":
			s.speed += 15.0
		"necro":
			s.life += 80.0
			s.crit += 10.0
			s.leech += 1.0
	if screen == "battle" and not player.is_empty():
		for k in player.get("buffs", {}):
			s[k] = float(s.get(k, 0.0)) + float(player.buffs[k])
	return s

func _active() -> Dictionary:
	for a in ACTIVES:
		if a.id == active_id:
			return a
	return ACTIVES[0]

func _support(id: String) -> Dictionary:
	for s in SUPPORTS:
		if s.id == id:
			return s
	return {}

func _skill_calc() -> Dictionary:
	# 真结算: 基础 x (1+伤害%) x 辅助more连乘 x 职业 x 升华
	var s = _stats()
	var hero: Dictionary = HEROES[hero_idx]
	var more = 1.0
	var proj = 1
	var chain = 2 if active_id == "arc" else 0
	var area_mul = 1.0 + s.area / 100.0
	var cast_mul = 1.0 + s.cast / 100.0
	var crit = s.crit
	var leech = s.leech
	for id in support_ids:
		var sup = _support(id)
		if sup.is_empty():
			continue
		more *= float(sup.more)
		match id:
			"multi":
				proj += 2
				chain += 2
			"chain":
				chain += 3
				area_mul *= 1.25
			"aoe":
				area_mul *= 1.45
			"conc":
				area_mul *= 0.75
			"fast":
				cast_mul *= 1.4
			"critsup":
				crit += 18.0
			"leech":
				leech += 2.0
	var ascend_mul = 1.0
	if ascend_id == "elem":
		ascend_mul = 1.35
	elif ascend_id == "zerk":
		ascend_mul = 1.25
	var dmg: float = _active().base * (1.0 + s.dmg / 100.0) * more * float(hero.dmg) * ascend_mul
	var cd: float = _active().cd / cast_mul
	return {"dmg": dmg, "cd": cd, "proj": proj, "chain": chain, "area": area_mul,
		"crit": crit, "leech": leech, "more": more, "dps": dmg / cd * (1.0 + crit / 100.0 * 0.5)}

func _map_mod(k: String) -> float:
	var v = 0.0
	for m in MAPS[map_idx].mods:
		if m.k == k:
			v += float(m.v)
	return v

func _toast(msg: String) -> void:
	toast = msg
	toast_t = 2.2

# ---------- 战斗 ----------
func _start_battle() -> void:
	screen = "battle"
	var s = _stats()
	player = {
		"pos": Vector2.ZERO, "hp": 220.0 + s.life, "maxhp": 220.0 + s.life,
		"level": 1, "xp": 0, "xp_next": 6, "cast_t": 0.0, "dash_t": 0.0, "dash_cd": 0.0,
		"face": 1, "anim_t": 0.0, "moving": false, "hurt_t": 0.0, "buffs": {},
	}
	enemies.clear(); projs.clear(); eprojs.clear(); vfxs.clear()
	floaters.clear(); drops.clear(); xp_gems.clear()
	battle_t = 0.0; spawn_t = 0.0; kills = 0
	boss_spawned = false; boss_ref = null
	level_choices.clear(); run_loot.clear(); run_currency.clear()
	flask_charges = [30.0, 30.0, 30.0]
	flask_buff_t = [0.0, 0.0]
	cam = Vector2.ZERO
	props.clear()
	var prop_names = ["column", "crate", "skull", "wall_hole_1", "wall_hole_2", "chest_full_open_anim_f0"]
	for i in 90:
		var p = Vector2(rng.randf_range(-1500, 1500), rng.randf_range(-1100, 1100))
		if p.length() < 160:
			continue
		props.append({"pos": p, "tex": prop_names[rng.randi_range(0, prop_names.size() - 1)]})
	_toast(MAPS[map_idx].name + " T" + str(MAPS[map_idx].tier) + " — 击杀 40 只召唤 Boss")

func _spawn_enemy(boss: bool = false) -> void:
	var ang = rng.randf() * TAU
	var pos: Vector2 = player.pos + Vector2(cos(ang), sin(ang)) * rng.randf_range(620, 760)
	if boss:
		var hp = 2600.0 * (1.0 + _map_mod("ehp")) * (1.0 + MAPS[map_idx].tier * 0.22)
		var e = {"id": "big_demon", "name": "恶魔领主", "pos": pos, "hp": hp, "maxhp": hp,
			"dmg": 26.0 * (1.0 + _map_mod("edmg")), "spd": 58.0, "xp": 30, "boss": true,
			"anim_t": 0.0, "flash": 0.0, "elite": false, "ranged": false, "shoot_t": 2.0}
		enemies.append(e)
		boss_ref = e
		_toast("恶魔领主 降临!")
		return
	var tier_pool = mini(2 + int(battle_t / 18.0) + int(MAPS[map_idx].tier / 4), MONSTERS.size())
	var m: Dictionary = MONSTERS[rng.randi_range(0, tier_pool - 1)]
	var scale = (1.0 + battle_t / 55.0) * (1.0 + MAPS[map_idx].tier * 0.16)
	var elite = rng.randf() < 0.06
	var hp2: float = m.hp * scale * (1.0 + _map_mod("ehp")) * (6.0 if elite else 1.0)
	enemies.append({"id": m.id, "name": ("精英·" if elite else "") + m.name, "pos": pos,
		"hp": hp2, "maxhp": hp2, "dmg": m.dmg * (1.0 + _map_mod("edmg")) * (1.8 if elite else 1.0),
		"spd": m.spd * (1.0 + _map_mod("speed")) * rng.randf_range(0.85, 1.15),
		"xp": int(m.xp) * (8 if elite else 1), "boss": false, "anim_t": rng.randf() * 2.0,
		"flash": 0.0, "elite": elite, "ranged": m.get("ranged", false), "shoot_t": rng.randf_range(1.5, 3.0)})

func _nearest_enemy(from: Vector2, max_dist: float) -> Dictionary:
	var best = {}
	var bd = max_dist
	for e in enemies:
		var d: float = from.distance_to(e.pos)
		if d < bd:
			bd = d
			best = e
	return best

func _cast_skill() -> void:
	var calc = _skill_calc()
	var target = _nearest_enemy(player.pos, 560.0)
	if target.is_empty() and active_id != "cyclone":
		return
	player.cast_t = calc.cd
	match active_id:
		"fireball":
			var base_ang: float = (target.pos - player.pos).angle()
			var n: int = calc.proj
			for i in n:
				var off = (float(i) - float(n - 1) / 2.0) * 0.16
				projs.append({"pos": player.pos + Vector2(0, -30), "vel": Vector2(cos(base_ang + off), sin(base_ang + off)) * 520.0,
					"dmg": calc.dmg, "area": calc.area, "life": 1.4, "chain": calc.chain})
		"arc":
			_arc_hit(target, calc, calc.chain, [target])
		"cyclone":
			_add_vfx("flame_slash", player.pos + Vector2(0, -20), 2.6 * calc.area, rng.randf() * TAU)
			var radius = 150.0 * calc.area
			for e in enemies.duplicate():
				if player.pos.distance_to(e.pos) < radius:
					_damage_enemy(e, calc.dmg, calc)

func _arc_hit(e: Dictionary, calc: Dictionary, chain_left: int, hit: Array) -> void:
	if e.is_empty() or not enemies.has(e):
		return
	_add_vfx("thunder", e.pos + Vector2(0, -24), 1.9 * calc.area, 0.0)
	_damage_enemy(e, calc.dmg, calc)
	if chain_left > 0:
		var best = {}
		var bd = 260.0
		for o in enemies:
			if hit.has(o):
				continue
			var d: float = e.pos.distance_to(o.pos)
			if d < bd:
				bd = d
				best = o
		if not best.is_empty():
			hit.append(best)
			_arc_hit(best, calc, chain_left - 1, hit)

func _damage_enemy(e: Dictionary, base_dmg: float, calc: Dictionary) -> void:
	if not enemies.has(e):
		return
	var crit = rng.randf() * 100.0 < float(calc.crit)
	var dmg = base_dmg * rng.randf_range(0.9, 1.1) * (1.5 if crit else 1.0)
	if flask_buff_t[1] > 0:
		dmg *= 1.3
	e.hp -= dmg
	e.flash = 0.12
	floaters.append({"pos": e.pos + Vector2(rng.randf_range(-14, 14), -64), "text": str(int(dmg)),
		"color": Color(1, 0.85, 0.3) if crit else Color(1, 1, 1), "t": 0.7, "size": 26 if crit else 19})
	if float(calc.leech) > 0:
		player.hp = minf(player.maxhp, player.hp + dmg * float(calc.leech) / 100.0)
	if e.hp <= 0:
		_kill_enemy(e)

func _kill_enemy(e: Dictionary) -> void:
	enemies.erase(e)
	kills += 1
	total_kills += 1
	var s = _stats()
	for i in 3:
		flask_charges[i] = minf(30.0, flask_charges[i] + (2.2 if e.boss else 0.55) * (1.0 + s.flask / 100.0))
	if ascend_id == "zerk":
		player.hp = minf(player.maxhp, player.hp + 1.2)
	for i in int(e.xp):
		xp_gems.append({"pos": e.pos + Vector2(rng.randf_range(-26, 26), rng.randf_range(-18, 18))})
	var drop_mul = 1.0 + MAPS[map_idx].tier * 0.1
	if e.boss:
		_drop_item(e.pos, 3)
		_drop_item(e.pos + Vector2(50, 20), 2)
		_drop_currency(e.pos + Vector2(-50, 20), "exalt")
		_end_battle(true)
		return
	if e.elite:
		_drop_item(e.pos, 2)
		_drop_currency(e.pos + Vector2(36, 10), ["chaos", "alch", "exalt"][rng.randi_range(0, 2)])
	elif rng.randf() < 0.045 * drop_mul:
		_drop_item(e.pos, 2 if rng.randf() < 0.3 else 1)
	elif rng.randf() < 0.05 * drop_mul:
		_drop_currency(e.pos, ["trans", "aug", "alch", "chaos"][rng.randi_range(0, 3)])
	elif rng.randf() < 0.02:
		_drop_item(e.pos, 0)

func _drop_item(pos: Vector2, rarity: int) -> void:
	drops.append({"pos": pos, "kind": "item", "item": _roll_item(rarity)})

func _drop_currency(pos: Vector2, cur_id: String) -> void:
	drops.append({"pos": pos, "kind": "currency", "cur": cur_id})

func _add_vfx(tex_name: String, pos: Vector2, scale: float, rot: float) -> void:
	vfxs.append({"tex": tex_name, "pos": pos, "t": 0.0, "scale": scale, "rot": rot})

func _end_battle(win: bool) -> void:
	result_win = win
	total_runs += 1
	if win and not atlas_cleared.has(map_idx):
		atlas_cleared.append(map_idx)
		tree_points += 2
	# 战利品带回营地 (死亡也保留已拾取)
	for it in run_loot:
		inventory.append(it)
	for c in run_currency:
		currency[c] = int(currency.get(c, 0)) + int(run_currency[c])
	_save()
	screen = "result"

func _use_flask(i: int) -> void:
	if flask_charges[i] < 10.0 or flask_cd[i] > 0:
		return
	flask_charges[i] -= 10.0
	flask_cd[i] = 0.6
	match i:
		0:
			player.hp = minf(player.maxhp, player.hp + player.maxhp * 0.38)
			floaters.append({"pos": player.pos + Vector2(0, -90), "text": "+" + str(int(player.maxhp * 0.38)), "color": Color(0.5, 1, 0.5), "t": 0.9, "size": 24})
		1:
			flask_buff_t[0] = 4.0
		2:
			flask_buff_t[1] = 4.0

func _level_up_choices() -> Array:
	var pool = [
		{"name": "伤害提高 +18%", "key": "dmg", "val": 18.0, "icon": "gem_red"},
		{"name": "最大生命 +45 并回复", "key": "life", "val": 45.0, "icon": "flask_big_red"},
		{"name": "移动速度 +10%", "key": "speed", "val": 10.0, "icon": "gear_boots"},
		{"name": "范围效果 +22%", "key": "area", "val": 22.0, "icon": "gem_blue"},
		{"name": "施放速度 +16%", "key": "cast", "val": 16.0, "icon": "gem_blue"},
		{"name": "暴击率 +10%", "key": "crit", "val": 10.0, "icon": "gem_green"},
		{"name": "护甲 +70", "key": "armor", "val": 70.0, "icon": "gear_armor"},
		{"name": "药剂充能 +30%", "key": "flask", "val": 30.0, "icon": "flask_big_green"},
	]
	pool.shuffle()
	return pool.slice(0, 3)

func _process(delta: float) -> void:
	time += delta
	if toast_t > 0:
		toast_t -= delta
	if screen == "battle" and level_choices.is_empty() and shot_mode == "":
		_update_battle(delta)
	queue_redraw()
	if shot_mode != "":
		shot_frames += 1
		if shot_frames == 55:
			var img = get_viewport().get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path("res://preview/shot-" + shot_mode + ".png"))
			print("SHOT saved ", shot_mode)
			get_tree().quit()

func _update_battle(delta: float) -> void:
	battle_t += delta
	var s = _stats()
	# 移动: 摇杆 + 键盘
	var mv = joy_vec
	var kb = Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if kb.length() > 0.1:
		mv = kb.normalized()
	player.moving = mv.length() > 0.12
	var spd = 235.0 * (1.0 + s.speed / 100.0) * (1.35 if flask_buff_t[0] > 0 else 1.0)
	if player.dash_t > 0:
		player.dash_t -= delta
		spd *= 3.1
	if player.moving:
		player.pos += mv.normalized() * spd * delta
		player.face = 1 if mv.x >= 0 else -1
		player.anim_t += delta
	player.pos.x = clampf(player.pos.x, -1550, 1550)
	player.pos.y = clampf(player.pos.y, -1150, 1150)
	cam = cam.lerp(player.pos, minf(1.0, delta * 7.0))
	if player.dash_cd > 0: player.dash_cd -= delta
	if player.hurt_t > 0: player.hurt_t -= delta
	for i in 3:
		if flask_cd[i] > 0: flask_cd[i] -= delta
	for i in 2:
		if flask_buff_t[i] > 0: flask_buff_t[i] -= delta
	# 施法
	player.cast_t -= delta
	if player.cast_t <= 0 and auto_cast:
		_cast_skill()
		if player.cast_t <= 0:
			player.cast_t = 0.12
	# 刷怪
	spawn_t -= delta
	var interval = clampf(1.15 - battle_t / 90.0, 0.32, 1.15)
	if spawn_t <= 0 and enemies.size() < 70:
		spawn_t = interval
		var batch = 1 + int(battle_t / 25.0)
		for i in batch:
			_spawn_enemy()
	if kills >= 40 and not boss_spawned:
		boss_spawned = true
		_spawn_enemy(true)
	# 敌人
	var armor_mul = 100.0 / (100.0 + s.armor)
	for e in enemies.duplicate():
		e.anim_t += delta
		if e.flash > 0: e.flash -= delta
		var to_p: Vector2 = player.pos - e.pos
		var dist = to_p.length()
		var stop = 46.0 if not e.boss else 78.0
		if e.ranged:
			if dist > 300:
				e.pos += to_p.normalized() * e.spd * delta
			e.shoot_t -= delta
			if e.shoot_t <= 0 and dist < 460:
				e.shoot_t = 2.6
				eprojs.append({"pos": e.pos + Vector2(0, -30), "vel": to_p.normalized() * 300.0, "dmg": e.dmg, "life": 2.2})
		elif dist > stop:
			e.pos += to_p.normalized() * e.spd * delta
		# 分离
		for o in enemies:
			if o == e:
				continue
			var d: float = e.pos.distance_to(o.pos)
			if d > 0.1 and d < 40:
				e.pos += (e.pos - o.pos).normalized() * (40 - d) * delta * 2.2
		if dist < stop + 14 and player.dash_t <= 0:
			player.hp -= e.dmg * armor_mul * delta * 1.6
			player.hurt_t = 0.15
	# 投射物
	var calc = _skill_calc()
	for p in projs.duplicate():
		p.pos += p.vel * delta
		p.life -= delta
		var hit = _nearest_enemy(p.pos, 44.0)
		if not hit.is_empty() or p.life <= 0:
			if not hit.is_empty():
				_add_vfx("fireball", p.pos, 1.5 * p.area, 0.0)
				var radius = 95.0 * p.area
				for e in enemies.duplicate():
					if p.pos.distance_to(e.pos) < radius:
						_damage_enemy(e, p.dmg, calc)
				if int(p.chain) > 0:
					_arc_hit(hit, calc, int(p.chain), [hit])
			projs.erase(p)
	for p in eprojs.duplicate():
		p.pos += p.vel * delta
		p.life -= delta
		if p.pos.distance_to(player.pos + Vector2(0, -30)) < 34:
			player.hp -= p.dmg * armor_mul
			player.hurt_t = 0.2
			eprojs.erase(p)
		elif p.life <= 0:
			eprojs.erase(p)
	# 经验宝石磁吸
	for g in xp_gems.duplicate():
		var d: float = g.pos.distance_to(player.pos)
		if d < 170:
			g.pos = g.pos.move_toward(player.pos, delta * (420.0 - d * 1.4))
		if d < 36:
			xp_gems.erase(g)
			player.xp += 1
			if player.xp >= player.xp_next:
				player.xp -= player.xp_next
				player.level += 1
				player.xp_next = int(player.xp_next * 1.45) + 3
				level_choices = _level_up_choices()
	# 掉落拾取
	for d in drops.duplicate():
		if d.pos.distance_to(player.pos) < 52:
			drops.erase(d)
			if d.kind == "item":
				run_loot.append(d.item)
				_toast("拾取 " + d.item.name)
			else:
				run_currency[d.cur] = int(run_currency.get(d.cur, 0)) + 1
				for c in CURRENCIES:
					if c.id == d.cur:
						_toast("拾取 " + c.name)
	# 特效/飘字
	for v in vfxs.duplicate():
		v.t += delta * 24.0
		if v.t >= 20:
			vfxs.erase(v)
	for f in floaters.duplicate():
		f.t -= delta
		f.pos.y -= delta * 46.0
		if f.t <= 0:
			floaters.erase(f)
	if player.hp <= 0:
		player.hp = 0
		_end_battle(false)

func _dash() -> void:
	if screen == "battle" and player.dash_cd <= 0:
		player.dash_t = 0.18
		player.dash_cd = 1.6

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				_dash()
			KEY_1: _use_flask(0)
			KEY_2: _use_flask(1)
			KEY_3: _use_flask(2)
			KEY_ESCAPE:
				if screen != "home" and screen != "battle":
					screen = "home"
	var pos = Vector2.ZERO
	var pressed = false
	var released = false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventScreenTouch:
		pos = event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventMouseMotion and joy_active:
		joy_vec = (event.position - joy_origin) / 70.0
		if joy_vec.length() > 1:
			joy_vec = joy_vec.normalized()
		return
	elif event is InputEventScreenDrag and joy_active:
		joy_vec = (event.position - joy_origin) / 70.0
		if joy_vec.length() > 1:
			joy_vec = joy_vec.normalized()
		return
	else:
		return
	if pressed:
		# 按钮优先
		for b in buttons:
			if (b.rect as Rect2).has_point(pos):
				_on_button(b.id)
				return
		if screen == "battle" and level_choices.is_empty() and pos.x < W * 0.62:
			joy_active = true
			joy_origin = pos
			joy_vec = Vector2.ZERO
	if released:
		joy_active = false
		joy_vec = Vector2.ZERO

func _on_button(id: String) -> void:
	if id.begins_with("nav:"):
		screen = id.trim_prefix("nav:")
	elif id.begins_with("hero:"):
		hero_idx = int(id.trim_prefix("hero:"))
		_save()
	elif id == "start":
		_start_battle()
	elif id.begins_with("map:"):
		map_idx = int(id.trim_prefix("map:"))
		_save()
		_start_battle()
	elif id.begins_with("active:"):
		active_id = id.trim_prefix("active:")
		_save()
	elif id.begins_with("support:"):
		var sid = id.trim_prefix("support:")
		if support_ids.has(sid):
			support_ids.erase(sid)
		elif support_ids.size() < 5:
			support_ids.append(sid)
		else:
			_toast("六连已满 (1主动+5辅助)")
		_save()
	elif id.begins_with("ascend:"):
		ascend_id = id.trim_prefix("ascend:")
		_save()
	elif id.begins_with("tree:"):
		var idx = int(id.trim_prefix("tree:"))
		if _can_alloc(idx):
			tree_alloc.append(idx)
			tree_points -= 1
			_save()
	elif id == "tree_reset":
		tree_points += tree_alloc.size() - 1
		tree_alloc = [0]
		_save()
	elif id.begins_with("item:"):
		sel_item = int(id.trim_prefix("item:"))
	elif id == "equip":
		if sel_item >= 0 and sel_item < inventory.size():
			var item: Dictionary = inventory[sel_item]
			var old = equipped.get(item.slot, null)
			equipped[item.slot] = item
			inventory.remove_at(sel_item)
			if old != null:
				inventory.append(old)
			sel_item = -1
			_save()
			_toast("已装备 " + item.name)
	elif id.begins_with("cur:"):
		if sel_item >= 0 and sel_item < inventory.size():
			_apply_currency(inventory[sel_item], id.trim_prefix("cur:"))
	elif id.begins_with("flask:"):
		_use_flask(int(id.trim_prefix("flask:")))
	elif id == "dash":
		_dash()
	elif id == "auto":
		auto_cast = not auto_cast
	elif id == "manual_cast":
		if player.cast_t <= 0:
			_cast_skill()
	elif id.begins_with("choice:"):
		var c: Dictionary = level_choices[int(id.trim_prefix("choice:"))]
		player.buffs[c.key] = float(player.buffs.get(c.key, 0.0)) + float(c.val)
		if c.key == "life":
			player.maxhp += float(c.val)
			player.hp = minf(player.maxhp, player.hp + float(c.val))
		level_choices.clear()
	elif id == "retreat":
		_end_battle(false)

# ---------- 绘制 helpers ----------
const C_BG := Color(0.07, 0.055, 0.09)
const C_PANEL := Color(0.13, 0.10, 0.16, 0.97)
const C_BORDER := Color(0.55, 0.42, 0.22)
const C_GOLD := Color(0.95, 0.78, 0.35)
const C_TEXT := Color(0.92, 0.89, 0.82)
const C_DIM := Color(0.62, 0.58, 0.55)

func _txt(pos: Vector2, text: String, size: int = 20, color: Color = C_TEXT) -> void:
	draw_string(font, pos + Vector2(1, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.8))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _txt_c(center: Vector2, text: String, size: int = 20, color: Color = C_TEXT) -> void:
	var w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_txt(center - Vector2(w / 2, -size * 0.36), text, size, color)

func _panel(rect: Rect2, title: String = "") -> void:
	draw_rect(rect.grow(3), Color(0, 0, 0, 0.55))
	draw_rect(rect, C_PANEL)
	draw_rect(rect, C_BORDER, false, 3)
	draw_rect(Rect2(rect.position + Vector2(5, 5), rect.size - Vector2(10, 10)), Color(0.35, 0.27, 0.15, 0.6), false, 1)
	if title != "":
		_txt_c(Vector2(rect.get_center().x, rect.position.y + 30), title, 26, C_GOLD)

func _btn(rect: Rect2, label: String, id: String, sub: String = "", accent: Color = C_BORDER, disabled: bool = false) -> void:
	buttons.append({"rect": rect, "id": id})
	var hover = rect.has_point(get_global_mouse_position())
	draw_rect(rect.grow(2), Color(0, 0, 0, 0.5))
	draw_rect(rect, Color(0.20, 0.15, 0.24) if hover and not disabled else Color(0.15, 0.11, 0.19))
	draw_rect(rect, Color(0.3, 0.3, 0.3) if disabled else accent, false, 2)
	var col = C_DIM if disabled else C_TEXT
	if sub == "":
		_txt_c(rect.get_center(), label, 21, col)
	else:
		_txt_c(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.36), label, 21, col)
		_txt_c(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.72), sub, 15, C_DIM)

func _icon_at(name: String, center: Vector2, size: float) -> void:
	var t = T(name)
	if t:
		draw_texture_rect(t, Rect2(center - Vector2(size, size) / 2, Vector2(size, size)), false)

func _sprite_at(name: String, feet: Vector2, scale: float, flip: bool = false, modulate: Color = Color.WHITE) -> void:
	var t = T(name)
	if t == null:
		return
	var sz = Vector2(t.get_width(), t.get_height()) * scale
	var rect = Rect2(feet - Vector2(sz.x / 2, sz.y), sz)
	if flip:
		draw_set_transform(feet, 0, Vector2(-1, 1))
		draw_texture_rect(t, Rect2(-Vector2(sz.x / 2, sz.y), sz), false, modulate)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	else:
		draw_texture_rect(t, rect, false, modulate)

func _draw_floor(offset: Vector2) -> void:
	# 像素地砖平铺 (48px) + 暗角
	var tile = 48.0
	var start_x = int(floor((cam.x - offset.x) / tile)) - 1
	var start_y = int(floor((cam.y - offset.y) / tile)) - 1
	for gy in range(start_y, start_y + 18):
		for gx in range(start_x, start_x + 30):
			var h = abs((gx * 73856093) ^ (gy * 19349663)) % 8
			var t = T("floor_" + str(h + 1))
			var p = Vector2(gx * tile, gy * tile) - cam + offset
			if t:
				draw_texture_rect(t, Rect2(p, Vector2(tile, tile)), false, Color(0.82, 0.78, 0.85))
			if abs((gx * 31 + gy * 17)) % 23 == 0:
				draw_rect(Rect2(p + Vector2(6, 30), Vector2(14, 4)), Color(0.2, 0.35, 0.2, 0.5))
			if abs((gx * 13 + gy * 29)) % 31 == 0:
				draw_circle(p + Vector2(24, 24), 52, Color(1.0, 0.55, 0.2, 0.05))

func _draw_bg_scene() -> void:
	draw_rect(Rect2(0, 0, W, H), C_BG)
	var saved_cam = cam
	cam = Vector2.ZERO
	_draw_floor(Vector2.ZERO)
	cam = saved_cam
	# 墙面横幅与火盆氛围
	for x in [90, 330, 900, 1150]:
		_sprite_at("wall_banner_red", Vector2(x, 150), 4.0)
		_sprite_at("column", Vector2(x + 120, 190), 4.0)
	draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.02, 0.08, 0.35))
	for x in [150, 640, 1130]:
		draw_circle(Vector2(x, 120), 190, Color(1.0, 0.55, 0.2, 0.05))
		draw_circle(Vector2(x, 120), 110, Color(1.0, 0.6, 0.25, 0.06))

func _currency_bar(pos: Vector2) -> void:
	var x = pos.x
	for c in CURRENCIES:
		_icon_at(c.icon, Vector2(x + 14, pos.y), 30)
		_txt(Vector2(x + 32, pos.y + 7), str(int(currency.get(c.id, 0))), 19, C_GOLD)
		x += 84

func _draw() -> void:
	buttons.clear()
	match screen:
		"home": _draw_home()
		"battle": _draw_battle()
		"gems": _draw_gems()
		"tree": _draw_tree()
		"craft": _draw_craft()
		"atlas": _draw_atlas()
		"result": _draw_result()
	if toast_t > 0 and toast != "":
		var w = font.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 44
		var r = Rect2(Vector2(W / 2 - w / 2, 116), Vector2(w, 42))
		draw_rect(r, Color(0, 0, 0, 0.75))
		draw_rect(r, C_BORDER, false, 2)
		_txt_c(r.get_center(), toast, 21, C_GOLD)

func _draw_home() -> void:
	_draw_bg_scene()
	_txt_c(Vector2(W / 2, 92), "流 放 肉 鸽", 64, C_GOLD)
	_txt_c(Vector2(W / 2, 138), "横屏肉鸽 · 宝石六连构筑 · 打宝打造", 20, C_DIM)
	_currency_bar(Vector2(24, 34))
	_txt(Vector2(1050, 40), "出击 " + str(total_runs) + " 次 · 击杀 " + str(total_kills), 17, C_DIM)
	# 职业选择
	for i in 3:
		var hero: Dictionary = HEROES[i]
		var r = Rect2(190 + i * 310, 185, 280, 215)
		var sel = i == hero_idx
		_panel(r)
		if sel:
			draw_rect(r, C_GOLD, false, 4)
		var frame = int(time * 6) % 4
		_sprite_at(hero.id + "_idle_anim_f" + str(frame), Vector2(r.get_center().x, r.position.y + 148), 4.4)
		_txt_c(Vector2(r.get_center().x, r.position.y + 172), hero.name, 26, C_GOLD if sel else C_TEXT)
		_txt_c(Vector2(r.get_center().x, r.position.y + 198), hero.desc, 16, C_DIM)
		buttons.append({"rect": r, "id": "hero:" + str(i)})
	# 升华显示
	var asc_name = ""
	for a in ASCENDS:
		if a.id == ascend_id:
			asc_name = a.name
	_txt_c(Vector2(W / 2, 438), "升华: " + asc_name + "   ·   技能: " + _active().name + " " + str(support_ids.size() + 1) + "连   ·   天赋点: " + str(tree_points), 19, C_TEXT)
	_btn(Rect2(440, 468, 400, 74), "进入异界地图", "nav:atlas", MAPS[map_idx].name + " T" + str(MAPS[map_idx].tier), C_GOLD)
	_btn(Rect2(150, 572, 220, 66), "技能宝石", "nav:gems", "六连构筑")
	_btn(Rect2(395, 572, 220, 66), "天赋盘", "nav:tree", "升华 / 加点")
	_btn(Rect2(640, 572, 220, 66), "装备打造", "nav:craft", "词缀 / 通货")
	_btn(Rect2(885, 572, 220, 66), "异界地图", "nav:atlas", "地图词缀")
	_txt_c(Vector2(W / 2, 692), "左手摇杆移动 · 自动施法 · 冲刺躲技能 · 药剂击杀充能", 16, C_DIM)

func _w2s(p: Vector2) -> Vector2:
	return p - cam + Vector2(W / 2, H / 2)

func _draw_battle() -> void:
	draw_rect(Rect2(0, 0, W, H), C_BG)
	_draw_floor(Vector2(W / 2, H / 2))
	# 边界墙提示
	var tl = _w2s(Vector2(-1600, -1200))
	var br = _w2s(Vector2(1600, 1200))
	draw_rect(Rect2(tl, br - tl), Color(0.55, 0.42, 0.22, 0.5), false, 4)
	# 道具 (按y排序与实体一起画太复杂, 道具先画)
	for pr in props:
		var sp = _w2s(pr.pos)
		if sp.x > -80 and sp.x < W + 80 and sp.y > -80 and sp.y < H + 80:
			draw_ellipse_shadow(sp, 30)
			_sprite_at(pr.tex, sp, 3.2)
	# 经验宝石
	for g in xp_gems:
		var sp = _w2s(g.pos)
		draw_circle(sp, 5, Color(0.4, 0.9, 1.0))
		draw_circle(sp, 2.5, Color(1, 1, 1))
	# 掉落标签
	for d in drops:
		var sp = _w2s(d.pos)
		var bob = sin(time * 4 + d.pos.x) * 3.0
		if d.kind == "item":
			var col: Color = RARITY_COLORS[int(d.item.rarity)]
			draw_rect(Rect2(sp.x - 3, sp.y - 130, 6, 110), Color(col.r, col.g, col.b, 0.35))
			_icon_at(d.item.icon, sp + Vector2(0, -18 + bob), 40)
			var label: String = d.item.name
			var w = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 18
			var r = Rect2(sp.x - w / 2, sp.y - 62 + bob, w, 26)
			draw_rect(r, Color(0, 0, 0, 0.8))
			draw_rect(r, col, false, 2)
			_txt_c(r.get_center(), label, 17, col)
		else:
			var cname = ""
			var cicon = ""
			for c in CURRENCIES:
				if c.id == d.cur:
					cname = c.name
					cicon = c.icon
			draw_rect(Rect2(sp.x - 3, sp.y - 110, 6, 92), Color(1, 0.85, 0.3, 0.35))
			_icon_at(cicon, sp + Vector2(0, -16 + bob), 36)
			_txt_c(sp + Vector2(0, -48 + bob), cname, 17, C_GOLD)
	# 敌人
	var sorted = enemies.duplicate()
	sorted.sort_custom(func(a, b): return a.pos.y < b.pos.y)
	for e in sorted:
		var sp = _w2s(e.pos)
		if sp.x < -90 or sp.x > W + 90 or sp.y < -110 or sp.y > H + 90:
			continue
		var frame = int(e.anim_t * 8) % 4
		var scale = 5.0 if e.boss else (3.8 if e.elite else 3.25)
		draw_ellipse_shadow(sp, 34 if e.boss else 22)
		if e.elite:
			draw_circle(sp + Vector2(0, -34), 44, Color(1, 0.8, 0.2, 0.13))
		var mod = Color(2.2, 2.2, 2.2) if e.flash > 0 else Color.WHITE
		_sprite_at(e.id + "_run_anim_f" + str(frame), sp, scale, player.pos.x < e.pos.x, mod)
		if e.hp < e.maxhp:
			var bw = 74.0 if e.boss else 46.0
			var by = sp.y - (150 if e.boss else 92)
			draw_rect(Rect2(sp.x - bw / 2, by, bw, 6), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(sp.x - bw / 2, by, bw * clampf(e.hp / e.maxhp, 0, 1), 6), Color(0.85, 0.25, 0.2))
	# 主角
	var pp = _w2s(player.pos)
	draw_ellipse_shadow(pp, 26)
	draw_circle(pp + Vector2(0, -42), 52, Color(1, 0.75, 0.35, 0.07))
	var hero_id: String = HEROES[hero_idx].id
	var pframe = int(player.anim_t * 9) % 4
	var ptex = hero_id + ("_run_anim_f" + str(pframe) if player.moving else "_idle_anim_f" + str(int(time * 5) % 4))
	if player.hurt_t > 0:
		ptex = hero_id + "_hit_anim_f0"
	_sprite_at(ptex, pp, 3.7, player.face < 0)
	# 投射物 (火球特效帧)
	for p in projs:
		var sp = _w2s(p.pos)
		_draw_vfx_frame("fireball", sp, int(time * 24) % 12, 1.15, p.vel.angle())
	for p in eprojs:
		var sp = _w2s(p.pos)
		draw_circle(sp, 9, Color(0.7, 0.3, 1.0))
		draw_circle(sp, 4, Color(1, 1, 1))
	# 特效
	for v in vfxs:
		_draw_vfx_frame(v.tex, _w2s(v.pos), int(v.t), v.scale, v.rot)
	# 飘字
	for f in floaters:
		_txt_c(_w2s(f.pos), f.text, f.size, f.color)
	# 暗角
	draw_rect(Rect2(0, 0, W, 46), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(0, H - 40, W, 40), Color(0, 0, 0, 0.35))
	_draw_hud()
	if not level_choices.is_empty():
		_draw_levelup()

func draw_ellipse_shadow(center: Vector2, rx: float) -> void:
	draw_set_transform(center, 0, Vector2(1, 0.36))
	draw_circle(Vector2.ZERO, rx, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _draw_vfx_frame(tex_name: String, center: Vector2, frame: int, scale: float, rot: float) -> void:
	var t = T(tex_name)
	if t == null:
		return
	var fw = 128.0
	var total = int(t.get_width() / fw)
	frame = clampi(frame, 0, total - 1)
	var sz = Vector2(fw, fw) * scale
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect_region(t, Rect2(-sz / 2, sz), Rect2(frame * fw, 0, fw, fw))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _draw_hud() -> void:
	# 生命球 + 条
	var hp_frac = clampf(player.hp / player.maxhp, 0, 1)
	draw_circle(Vector2(62, 640), 46, Color(0.1, 0.05, 0.08, 0.9))
	draw_circle(Vector2(62, 640), 42, Color(0.35, 0.05, 0.08))
	if hp_frac > 0:
		draw_circle(Vector2(62, 640 + 42 - 84 * hp_frac / 2 - 0), 0, Color.TRANSPARENT)
		var clip_h = 84.0 * hp_frac
		draw_rect(Rect2(24, 640 + 42 - clip_h, 76, clip_h), Color(0.8, 0.12, 0.15, 0.0))
		draw_arc(Vector2(62, 640), 42, PI * 0.5, PI * 0.5 + TAU * hp_frac, 40, Color(0.9, 0.18, 0.2), 13)
	draw_arc(Vector2(62, 640), 46, 0, TAU, 48, C_BORDER, 3)
	_txt_c(Vector2(62, 634), str(int(player.hp)), 22, Color.WHITE)
	_txt_c(Vector2(62, 660), "/ " + str(int(player.maxhp)), 15, C_DIM)
	# 经验条
	draw_rect(Rect2(130, 692, 1020, 12), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(130, 692, 1020 * clampf(float(player.xp) / float(player.xp_next), 0, 1), 12), Color(0.45, 0.8, 1.0))
	_txt(Vector2(130, 688), "Lv." + str(player.level), 17, Color(0.7, 0.9, 1))
	# 顶部信息
	var mins = int(battle_t) / 60
	var secs = int(battle_t) % 60
	_txt_c(Vector2(W / 2, 34), MAPS[map_idx].name + " T" + str(MAPS[map_idx].tier) + "   " + str(mins) + ":" + ("%02d" % secs) + "   击杀 " + str(kills) + ("/40" if not boss_spawned else "  BOSS!"), 21, C_TEXT)
	if boss_spawned and boss_ref != null and enemies.has(boss_ref):
		draw_rect(Rect2(340, 48, 600, 16), Color(0, 0, 0, 0.75))
		draw_rect(Rect2(342, 50, 596 * clampf(boss_ref.hp / boss_ref.maxhp, 0, 1), 12), Color(0.85, 0.2, 0.15))
		_txt_c(Vector2(W / 2, 82), "恶魔领主", 17, Color(1, 0.6, 0.5))
	_btn(Rect2(1170, 14, 92, 44), "撤退", "retreat", "", Color(0.7, 0.3, 0.25))
	_btn(Rect2(1062, 14, 96, 44), "自动:" + ("开" if auto_cast else "关"), "auto")
	# 药剂
	var flask_icons = ["flask_big_red", "flask_big_green", "flask_big_yellow"]
	var flask_names = ["生命", "疾行", "狂怒"]
	for i in 3:
		var r = Rect2(1010 + i * 86, 586, 76, 92)
		buttons.append({"rect": r, "id": "flask:" + str(i)})
		draw_rect(r, Color(0.1, 0.08, 0.13, 0.85))
		var ready: bool = flask_charges[i] >= 10
		draw_rect(r, C_GOLD if ready else Color(0.35, 0.32, 0.3), false, 2)
		_icon_at(flask_icons[i], Vector2(r.get_center().x, r.position.y + 30), 44)
		# 充能格
		for c in 3:
			var filled: bool = flask_charges[i] >= (c + 1) * 10
			draw_rect(Rect2(r.position.x + 10 + c * 20, r.position.y + 56, 16, 8), Color(0.95, 0.8, 0.3) if filled else Color(0.3, 0.28, 0.3))
		_txt_c(Vector2(r.get_center().x, r.position.y + 82), flask_names[i], 15, C_TEXT if ready else C_DIM)
	# 冲刺 + 手动施法
	_btn(Rect2(884, 606, 104, 72), "冲刺", "dash", "冷却 " + ("%.1f" % maxf(0, player.dash_cd)) if player.dash_cd > 0 else "就绪")
	_btn(Rect2(884, 516, 104, 72), _active().name, "manual_cast", str(support_ids.size() + 1) + "连")
	# 摇杆
	if joy_active:
		draw_circle(joy_origin, 62, Color(1, 1, 1, 0.08))
		draw_arc(joy_origin, 62, 0, TAU, 40, Color(1, 1, 1, 0.35), 3)
		draw_circle(joy_origin + joy_vec * 46, 26, Color(1, 1, 1, 0.28))

func _draw_levelup() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.01, 0.04, 0.78))
	_txt_c(Vector2(W / 2, 170), "升级! 选择一项强化", 38, C_GOLD)
	for i in 3:
		var c: Dictionary = level_choices[i]
		var r = Rect2(190 + i * 310, 250, 280, 240)
		_panel(r)
		_icon_at(c.icon, Vector2(r.get_center().x, r.position.y + 80), 84)
		_txt_c(Vector2(r.get_center().x, r.position.y + 168), c.name, 23, C_TEXT)
		buttons.append({"rect": r, "id": "choice:" + str(i)})

func _top_bar(title: String) -> void:
	_draw_bg_scene()
	_txt_c(Vector2(W / 2, 52), title, 36, C_GOLD)
	_btn(Rect2(24, 20, 110, 48), "← 营地", "nav:home")
	_currency_bar(Vector2(845, 42))

func _draw_gems() -> void:
	_top_bar("技能宝石 · 六连")
	# 左: 主动宝石
	_panel(Rect2(36, 96, 300, 560), "主动宝石")
	for i in ACTIVES.size():
		var a: Dictionary = ACTIVES[i]
		var r = Rect2(56, 150 + i * 128, 260, 112)
		var sel: bool = a.id == active_id
		draw_rect(r, Color(0.22, 0.16, 0.26) if sel else Color(0.14, 0.11, 0.18))
		draw_rect(r, C_GOLD if sel else C_BORDER, false, 3 if sel else 2)
		_icon_at(a.icon, Vector2(r.position.x + 44, r.get_center().y), 62)
		_txt(Vector2(r.position.x + 86, r.position.y + 42), a.name, 24, C_GOLD if sel else C_TEXT)
		_txt(Vector2(r.position.x + 86, r.position.y + 72), a.desc, 16, C_DIM)
		_txt(Vector2(r.position.x + 86, r.position.y + 94), "基础 " + str(int(a.base)) + " · 冷却 " + str(a.cd) + "s", 15, C_DIM)
		buttons.append({"rect": r, "id": "active:" + a.id})
	# 中: 连线图
	_panel(Rect2(360, 96, 520, 560), "宝石连线 (1 主动 + 5 辅助)")
	var center = Vector2(620, 348)
	var slot_pos: Array = []
	for i in 5:
		var ang = -PI / 2 + TAU * i / 5.0
		slot_pos.append(center + Vector2(cos(ang), sin(ang)) * 148)
	for i in 5:
		var filled = i < support_ids.size()
		draw_line(center, slot_pos[i], C_GOLD if filled else Color(0.4, 0.36, 0.4), 5 if filled else 2)
		draw_circle(slot_pos[i], 46, Color(0.1, 0.08, 0.13))
		draw_arc(slot_pos[i], 46, 0, TAU, 40, C_GOLD if filled else Color(0.45, 0.4, 0.45), 3)
		if filled:
			var sup = _support(support_ids[i])
			_icon_at(sup.icon, slot_pos[i] + Vector2(0, -8), 52)
			_txt_c(slot_pos[i] + Vector2(0, 34), sup.name, 16, C_TEXT)
		else:
			_txt_c(slot_pos[i], "空孔", 17, C_DIM)
	draw_circle(center, 58, Color(0.12, 0.09, 0.16))
	draw_arc(center, 58, 0, TAU, 44, C_GOLD, 4)
	_icon_at(_active().icon, center + Vector2(0, -10), 66)
	_txt_c(center + Vector2(0, 42), _active().name, 19, C_GOLD)
	var calc = _skill_calc()
	_txt_c(Vector2(620, 566), "单发 " + str(int(calc.dmg)) + " · 冷却 " + ("%.2f" % calc.cd) + "s · 投射/连锁 " + str(calc.proj) + "/" + str(calc.chain), 19, C_TEXT)
	_txt_c(Vector2(620, 600), "范围 x" + ("%.2f" % calc.area) + " · 暴击 " + str(int(calc.crit)) + "% · more连乘 x" + ("%.2f" % calc.more), 19, C_TEXT)
	_txt_c(Vector2(620, 634), "预估 DPS " + str(int(calc.dps)), 24, C_GOLD)
	# 右: 辅助池
	_panel(Rect2(904, 96, 340, 560), "辅助宝石 (点击装卸)")
	for i in SUPPORTS.size():
		var sup: Dictionary = SUPPORTS[i]
		var r = Rect2(922, 138 + i * 64, 304, 56)
		var equipped_sup: bool = support_ids.has(sup.id)
		draw_rect(r, Color(0.24, 0.18, 0.14) if equipped_sup else Color(0.14, 0.11, 0.18))
		draw_rect(r, C_GOLD if equipped_sup else Color(0.4, 0.34, 0.3), false, 2)
		_icon_at(sup.icon, Vector2(r.position.x + 28, r.get_center().y), 40)
		_txt(Vector2(r.position.x + 56, r.position.y + 24), sup.name + ("  ✓" if equipped_sup else ""), 19, C_GOLD if equipped_sup else C_TEXT)
		_txt(Vector2(r.position.x + 56, r.position.y + 46), sup.desc, 13.5, C_DIM)
		buttons.append({"rect": r, "id": "support:" + sup.id})

func _draw_tree() -> void:
	_top_bar("天赋盘 · 升华")
	_panel(Rect2(36, 96, 800, 560))
	var nodes = _tree_nodes()
	for l in _tree_links():
		var a: Vector2 = nodes[l[0]].pos
		var b: Vector2 = nodes[l[1]].pos
		var active_link: bool = tree_alloc.has(l[0]) and tree_alloc.has(l[1])
		draw_line(a, b, C_GOLD if active_link else Color(0.38, 0.33, 0.38), 4 if active_link else 2)
	var mouse = get_global_mouse_position()
	var hover_desc = ""
	for i in nodes.size():
		var n: Dictionary = nodes[i]
		var alloc: bool = tree_alloc.has(i)
		var can = _can_alloc(i)
		var rad = 21.0 if n.big else 14.0
		draw_circle(n.pos, rad, Color(0.55, 0.4, 0.15) if alloc else (Color(0.2, 0.3, 0.22) if can else Color(0.16, 0.14, 0.2)))
		draw_arc(n.pos, rad, 0, TAU, 32, C_GOLD if alloc else (Color(0.5, 0.9, 0.5) if can else Color(0.45, 0.4, 0.45)), 3)
		if n.big:
			_txt_c(n.pos, "★", 18, C_GOLD if alloc else C_DIM)
		var r = Rect2(n.pos - Vector2(rad, rad), Vector2(rad, rad) * 2)
		buttons.append({"rect": r, "id": "tree:" + str(i)})
		if r.has_point(mouse):
			hover_desc = n.name + ": " + n.desc + (" (已点)" if alloc else (" (点击加点)" if can else " (需先连通)"))
	_txt(Vector2(60, 132), "可用天赋点: " + str(tree_points) + "   已点 " + str(tree_alloc.size()) + " / " + str(nodes.size()), 20, C_GOLD)
	if hover_desc != "":
		_txt(Vector2(60, 636), hover_desc, 19, C_TEXT)
	else:
		_txt(Vector2(60, 636), "绿色节点可点 · 通关异界得天赋点", 17, C_DIM)
	# 右: 升华 + 属性
	_panel(Rect2(860, 96, 384, 560), "升华职业")
	for i in ASCENDS.size():
		var a: Dictionary = ASCENDS[i]
		var r = Rect2(884, 150 + i * 104, 336, 92)
		var sel: bool = a.id == ascend_id
		draw_rect(r, Color(0.24, 0.17, 0.26) if sel else Color(0.14, 0.11, 0.18))
		draw_rect(r, C_GOLD if sel else C_BORDER, false, 3 if sel else 2)
		_icon_at(["gem_blue", "gem_red", "gem_green"][i], Vector2(r.position.x + 40, r.get_center().y), 54)
		_txt(Vector2(r.position.x + 78, r.position.y + 40), a.name, 24, C_GOLD if sel else C_TEXT)
		_txt(Vector2(r.position.x + 78, r.position.y + 68), a.desc, 15.5, C_DIM)
		buttons.append({"rect": r, "id": "ascend:" + a.id})
	var s = _stats()
	_txt(Vector2(884, 492), "伤害 +" + str(int(s.dmg)) + "% · 生命 +" + str(int(s.life)) + " · 暴击 " + str(int(s.crit)) + "%", 18, C_TEXT)
	_txt(Vector2(884, 524), "移速 +" + str(int(s.speed)) + "% · 护甲 " + str(int(s.armor)) + " · 范围 +" + str(int(s.area)) + "%", 18, C_TEXT)
	_txt(Vector2(884, 556), "施速 +" + str(int(s.cast)) + "% · 药剂充能 +" + str(int(s.flask)) + "%", 18, C_TEXT)
	_btn(Rect2(884, 588, 336, 52), "重置天赋", "tree_reset")

func _item_card(rect: Rect2, item: Dictionary) -> void:
	var col: Color = RARITY_COLORS[int(item.rarity)]
	draw_rect(rect, Color(0.1, 0.08, 0.13, 0.97))
	draw_rect(rect, col, false, 3)
	_icon_at(item.icon, Vector2(rect.position.x + 46, rect.position.y + 52), 66)
	_txt(Vector2(rect.position.x + 92, rect.position.y + 42), item.name, 24, col)
	_txt(Vector2(rect.position.x + 92, rect.position.y + 70), RARITY[int(item.rarity)] + " · " + SLOT_NAMES[item.slot] + " · 物品等级 " + str(int(item.ilvl)), 16, C_DIM)
	var y = rect.position.y + 112
	if item.affixes.is_empty():
		_txt(Vector2(rect.position.x + 28, y), "(无词缀 — 用蜕变石/点金石打造)", 17, C_DIM)
	for af in item.affixes:
		_txt(Vector2(rect.position.x + 28, y), "· " + _affix_text(af), 19, Color(0.75, 0.85, 1.0))
		y += 30

func _draw_craft() -> void:
	_top_bar("装备打造 · 通货")
	# 已装备行
	_panel(Rect2(36, 92, 1208, 104), "")
	_txt(Vector2(56, 128), "已装备", 19, C_GOLD)
	var slots = ["weapon", "armor", "helm", "boots", "ring", "amulet"]
	for i in slots.size():
		var r = Rect2(150 + i * 182, 106, 168, 76)
		draw_rect(r, Color(0.14, 0.11, 0.18))
		draw_rect(r, C_BORDER, false, 2)
		_txt(Vector2(r.position.x + 10, r.position.y + 24), SLOT_NAMES[slots[i]], 15, C_DIM)
		if equipped.has(slots[i]):
			var it: Dictionary = equipped[slots[i]]
			_icon_at(it.icon, Vector2(r.position.x + 30, r.position.y + 52), 38)
			_txt(Vector2(r.position.x + 56, r.position.y + 58), it.name, 15, RARITY_COLORS[int(it.rarity)])
		else:
			_txt(Vector2(r.position.x + 56, r.position.y + 58), "空", 16, C_DIM)
	# 左: 背包
	_panel(Rect2(36, 212, 420, 452), "背包 (" + str(inventory.size()) + ")")
	var show = mini(inventory.size(), 7)
	for i in show:
		var item: Dictionary = inventory[i]
		var r = Rect2(54, 262 + i * 56, 384, 50)
		var sel = i == sel_item
		draw_rect(r, Color(0.24, 0.18, 0.26) if sel else Color(0.14, 0.11, 0.18))
		draw_rect(r, C_GOLD if sel else Color(0.4, 0.34, 0.3), false, 2)
		_icon_at(item.icon, Vector2(r.position.x + 28, r.get_center().y), 40)
		_txt(Vector2(r.position.x + 56, r.position.y + 32), item.name, 19, RARITY_COLORS[int(item.rarity)])
		_txt(Vector2(r.position.x + 300, r.position.y + 32), RARITY[int(item.rarity)] + "·" + str(item.affixes.size()) + "词缀", 15, C_DIM)
		buttons.append({"rect": r, "id": "item:" + str(i)})
	if inventory.size() > 7:
		_txt_c(Vector2(246, 660), "… 共 " + str(inventory.size()) + " 件 (显示前 7)", 15, C_DIM)
	# 中: 选中装备
	_panel(Rect2(472, 212, 380, 452), "装备详情")
	if sel_item >= 0 and sel_item < inventory.size():
		_item_card(Rect2(492, 262, 340, 300), inventory[sel_item])
		_btn(Rect2(492, 586, 340, 58), "装备", "equip", "", C_GOLD)
	else:
		_txt_c(Vector2(662, 420), "点击左侧选择装备", 19, C_DIM)
	# 右: 通货
	_panel(Rect2(868, 212, 376, 452), "通货打造")
	for i in CURRENCIES.size():
		var c: Dictionary = CURRENCIES[i]
		var r = Rect2(888, 262 + i * 78, 336, 68)
		var cnt = int(currency.get(c.id, 0))
		draw_rect(r, Color(0.14, 0.11, 0.18))
		draw_rect(r, C_BORDER if cnt > 0 else Color(0.32, 0.3, 0.3), false, 2)
		_icon_at(c.icon, Vector2(r.position.x + 34, r.get_center().y), 48)
		_txt(Vector2(r.position.x + 68, r.position.y + 30), c.name + "  x" + str(cnt), 20, C_GOLD if cnt > 0 else C_DIM)
		_txt(Vector2(r.position.x + 68, r.position.y + 54), c.desc, 15, C_DIM)
		buttons.append({"rect": r, "id": "cur:" + c.id})

func _draw_atlas() -> void:
	_top_bar("异界地图 · 地图词缀")
	for i in MAPS.size():
		var m: Dictionary = MAPS[i]
		var col = i % 3
		var row = i / 3
		var r = Rect2(60 + col * 400, 120 + row * 268, 368, 240)
		var cleared: bool = atlas_cleared.has(i)
		_panel(r)
		if i == map_idx:
			draw_rect(r, C_GOLD, false, 3)
		_txt(Vector2(r.position.x + 24, r.position.y + 48), m.name, 28, C_GOLD)
		_txt(Vector2(r.position.x + 24, r.position.y + 80), "地图等级 T" + str(m.tier) + ("   ✓ 已通关" if cleared else ""), 17, Color(0.55, 0.95, 0.55) if cleared else C_DIM)
		var y = r.position.y + 118
		if m.mods.is_empty():
			_txt(Vector2(r.position.x + 24, y), "· 无词缀", 17, C_DIM)
			y += 28
		for mod in m.mods:
			_txt(Vector2(r.position.x + 24, y), "· " + mod.t, 17, Color(1, 0.65, 0.55))
			y += 28
		_txt(Vector2(r.position.x + 24, r.position.y + 196), m.desc + " · Boss掉传奇", 16, C_TEXT)
		buttons.append({"rect": r, "id": "map:" + str(i)})
	_txt_c(Vector2(W / 2, 692), "点击地图直接进入 · 击杀 40 只召唤 Boss · 死亡保留已拾取战利品", 17, C_DIM)

func _draw_result() -> void:
	_draw_bg_scene()
	_panel(Rect2(340, 110, 600, 480))
	_txt_c(Vector2(W / 2, 190), "异界征服!" if result_win else "你死了", 46, C_GOLD if result_win else Color(0.9, 0.3, 0.25))
	_txt_c(Vector2(W / 2, 240), MAPS[map_idx].name + " T" + str(MAPS[map_idx].tier) + " · 击杀 " + str(kills) + " · 用时 " + str(int(battle_t)) + "s", 20, C_TEXT)
	var y = 292
	_txt_c(Vector2(W / 2, y), "带回营地战利品:", 20, C_GOLD)
	y += 38
	if run_loot.is_empty() and run_currency.is_empty():
		_txt_c(Vector2(W / 2, y), "(无)", 18, C_DIM)
		y += 32
	for it in run_loot.slice(0, 5):
		_icon_at(it.icon, Vector2(520, y - 8), 34)
		_txt(Vector2(548, y), it.name, 19, RARITY_COLORS[int(it.rarity)])
		y += 36
	for c in run_currency:
		for cur in CURRENCIES:
			if cur.id == c:
				_icon_at(cur.icon, Vector2(520, y - 8), 32)
				_txt(Vector2(548, y), cur.name + " x" + str(int(run_currency[c])), 19, C_GOLD)
				y += 36
	if result_win:
		_txt_c(Vector2(W / 2, y + 6), "通关奖励: 天赋点 +2", 18, Color(0.55, 0.95, 0.55))
	_btn(Rect2(490, 606, 300, 64), "返回营地", "nav:home", "", C_GOLD)

# ---------- 截图 / 自测 ----------
func _setup_shot(mode: String) -> void:
	# 演示数据 (不写存档)
	currency = {"trans": 6, "aug": 4, "alch": 3, "chaos": 5, "exalt": 2}
	support_ids = ["multi", "aoe", "addedfire", "critsup", "leech"]
	tree_alloc = [0, 1, 2, 3, 12, 13, 14, 25]
	tree_points = 4
	if inventory.size() < 4:
		inventory.append(_roll_item(2))
		inventory.append(_roll_item(3))
	sel_item = 0
	match mode:
		"home":
			screen = "home"
		"gems":
			screen = "gems"
		"tree":
			screen = "tree"
		"craft":
			screen = "craft"
		"atlas":
			screen = "atlas"
			atlas_cleared = [0, 1]
		"battle":
			map_idx = 2
			_start_battle()
			player.pos = Vector2.ZERO
			player.level = 7
			player.xp = 14
			player.xp_next = 24
			battle_t = 68.0
			kills = 43
			boss_spawned = true
			var kinds = ["skelet", "goblin", "imp", "chort", "orc_shaman", "necromancer", "skelet", "imp", "goblin", "chort", "skelet", "orc_shaman"]
			for i in kinds.size():
				var ang = TAU * i / kinds.size() + 0.3
				var dist = 240.0 + (i % 3) * 110.0
				enemies.append({"id": kinds[i], "name": kinds[i], "pos": Vector2(cos(ang), sin(ang)) * dist,
					"hp": 60.0, "maxhp": 100.0, "dmg": 10.0, "spd": 60.0, "xp": 1, "boss": false,
					"anim_t": i * 0.37, "flash": 0.0, "elite": i == 3, "ranged": kinds[i] == "necromancer", "shoot_t": 2.0})
			var boss_e = {"id": "big_demon", "name": "恶魔领主", "pos": Vector2(430, -120),
				"hp": 1800.0, "maxhp": 2600.0, "dmg": 26.0, "spd": 58.0, "xp": 30, "boss": true,
				"anim_t": 0.4, "flash": 0.0, "elite": false, "ranged": false, "shoot_t": 2.0}
			enemies.append(boss_e)
			boss_ref = boss_e
			projs.append({"pos": Vector2(150, -70), "vel": Vector2(500, -180), "dmg": 50.0, "area": 1.2, "life": 1.0, "chain": 0})
			projs.append({"pos": Vector2(-60, -130), "vel": Vector2(-200, -460), "dmg": 50.0, "area": 1.2, "life": 1.0, "chain": 0})
			_add_vfx("thunder", Vector2(330, -150), 2.0, 0.0)
			vfxs[0].t = 6.0
			_add_vfx("flame_slash", Vector2(-190, 60), 2.4, 0.6)
			vfxs[1].t = 5.0
			_drop_item(Vector2(210, 150), 2)
			_drop_currency(Vector2(-260, -190), "chaos")
			for i in 14:
				xp_gems.append({"pos": Vector2(rng.randf_range(-420, 420), rng.randf_range(-260, 260))})
			floaters.append({"pos": Vector2(300, -210), "text": "1284", "color": Color(1, 0.85, 0.3), "t": 0.9, "size": 28})
			floaters.append({"pos": Vector2(-180, -40), "text": "562", "color": Color.WHITE, "t": 0.9, "size": 20})
			toast = ""
			toast_t = 0

func _selftest() -> void:
	var ok = true
	# 宝石 more 连乘
	support_ids = []
	var base_dps: float = _skill_calc().dps
	support_ids = ["conc", "addedfire"]
	var boosted: float = _skill_calc().dps
	if not (boosted > base_dps * 1.8):
		ok = false
		print("FAIL gem more: ", base_dps, " -> ", boosted)
	# 多重投射改变形态
	support_ids = ["multi"]
	if _skill_calc().proj != 3:
		ok = false
		print("FAIL multi proj")
	# 词缀 roll 与通货
	var item = _roll_item(0)
	currency["alch"] = 1
	if not _apply_currency(item, "alch") or int(item.rarity) != 2 or item.affixes.size() < 4:
		ok = false
		print("FAIL alch")
	currency["chaos"] = 1
	if not _apply_currency(item, "chaos"):
		ok = false
		print("FAIL chaos")
	# 天赋盘
	var nodes = _tree_nodes()
	if nodes.size() != 37:
		ok = false
		print("FAIL tree nodes ", nodes.size())
	tree_alloc = [0]
	tree_points = 3
	if not _can_alloc(1):
		ok = false
		print("FAIL tree alloc adjacency")
	# 地图词缀结算
	map_idx = 4
	if _map_mod("ehp") < 0.89:
		ok = false
		print("FAIL map mods")
	map_idx = 0
	# 战斗模拟: 刷怪+施法+击杀
	_start_battle()
	for i in 8:
		_spawn_enemy()
	if enemies.size() != 8:
		ok = false
		print("FAIL spawn")
	support_ids = ["multi", "aoe", "addedfire", "critsup", "leech"]
	_cast_skill()
	for i in 120:
		_update_battle(1.0 / 30.0)
	print("SELFTEST ", "PASS" if ok else "FAIL", " kills=", kills, " enemies=", enemies.size(), " dps=", int(_skill_calc().dps))
	get_tree().quit(0 if ok else 1)

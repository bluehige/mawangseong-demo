extends RefCounted
## Enemy special action telegraph (2-3s warning) and counter-interrupt runtime.
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v150_counter_rules.json"))

var battle
var active_casts := {}
var counter_count := 0
var events: Array[Dictionary] = []

static func localized(entry: Dictionary) -> String:
	return str(entry.get(LanguageSettings.locale, entry.get("en", "")))

func setup(controller) -> void:
	battle = controller
	active_casts.clear()
	counter_count = 0
	events.clear()
	if battle != null and is_instance_valid(battle.root):
		battle.root.set_meta("v150_counter_count", 0)

func clear() -> void:
	active_casts.clear()
	battle = null

func is_casting(enemy: Node) -> bool:
	return is_instance_valid(enemy) and active_casts.has(enemy.get_instance_id())

func start_cast(enemy: Node, kind: String, on_complete: Callable, on_cancel: Callable = Callable()) -> bool:
	if not is_instance_valid(enemy) or not enemy.is_alive() or enemy.faction != Constants.FACTION_ENEMY:
		return false
	var id := enemy.get_instance_id()
	if active_casts.has(id):
		return false
	if enemy.action_interrupt_timer > 0.0 or enemy.fear_timer > 0.0:
		return false
	var rule: Dictionary = catalog.get("casts", {}).get(kind, {})
	if rule.is_empty():
		return false
	var cd_key := "telegraph_cd_" + kind
	var now: float = float(battle.root.combat_time) if battle != null and is_instance_valid(battle.root) else 0.0
	if now < float(enemy.get_meta(cd_key, -1.0)):
		return false
	var duration := maxf(0.1, float(rule.get("cast_seconds", 2.5)))
	var label := localized(rule.get("label", {}))
	active_casts[id] = {
		"enemy": enemy,
		"kind": kind,
		"elapsed": 0.0,
		"duration": duration,
		"on_complete": on_complete,
		"on_cancel": on_cancel,
		"rule": rule,
	}
	enemy.set_meta("telegraph_active", {"kind": kind, "label": label, "ratio": 0.0})
	events.append({"event": "start", "kind": kind, "enemy": str(enemy.unit_id), "time": now})
	if battle != null and battle.view != null and is_instance_valid(battle.view.battle_ui) and battle.view.battle_ui.has_method("notify_telegraph_started"):
		battle.view.battle_ui.notify_telegraph_started(kind)
	return true

func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	var now: float = float(battle.root.combat_time) if battle != null and is_instance_valid(battle.root) else 0.0
	for id in active_casts.keys():
		var row: Dictionary = active_casts[id]
		var enemy: Node = row.enemy
		if not is_instance_valid(enemy) or not enemy.is_alive() or enemy.fear_timer > 0.0:
			if is_instance_valid(enemy):
				enemy.remove_meta("telegraph_active")
			active_casts.erase(id)
			continue
		row.elapsed = float(row.elapsed) + delta
		var ratio := clampf(float(row.elapsed) / maxf(0.01, float(row.duration)), 0.0, 1.0)
		var label := localized(row.rule.get("label", {}))
		enemy.set_meta("telegraph_active", {"kind": row.kind, "label": label, "ratio": ratio})
		if float(row.elapsed) >= float(row.duration):
			active_casts.erase(id)
			enemy.remove_meta("telegraph_active")
			enemy.set_meta("telegraph_cd_" + str(row.kind), now + float(row.rule.get("cooldown", 7.0)))
			var complete_cb: Callable = row.on_complete
			if complete_cb.is_valid():
				complete_cb.call()

func try_counter(enemy: Node, source: String = "") -> bool:
	if not is_instance_valid(enemy) or not enemy.is_alive():
		return false
	var id := enemy.get_instance_id()
	if not active_casts.has(id):
		return false
	var row: Dictionary = active_casts[id]
	active_casts.erase(id)
	enemy.remove_meta("telegraph_active")
	var rule: Dictionary = row.rule
	var now: float = float(battle.root.combat_time) if battle != null and is_instance_valid(battle.root) else 0.0
	enemy.set_meta("telegraph_cd_" + str(row.kind), now + float(rule.get("cooldown", 7.0)))
	var cancel_cb: Callable = row.on_cancel
	if cancel_cb.is_valid():
		cancel_cb.call()
	enemy.apply_interrupt(float(rule.get("stun_seconds", 2.0)))
	var bonus_mana := int(rule.get("bonus_mana", 15))
	GameState.mana += bonus_mana
	var is_boss := str(enemy.unit_id) in Presentation.BOSSES
	var ratio := float(rule.get("boss_damage_ratio", 0.05)) if is_boss else float(rule.get("bonus_damage_ratio", 0.12))
	var bonus_dmg := maxi(1, roundi(float(enemy.max_hp) * ratio))
	enemy.receive_damage(bonus_dmg)
	counter_count += 1
	events.append({
		"event": "countered",
		"kind": str(row.kind),
		"source": source,
		"enemy": str(enemy.unit_id),
		"bonus_mana": bonus_mana,
		"bonus_damage": bonus_dmg,
		"time": now,
	})
	if battle != null and is_instance_valid(battle.root):
		battle.root.set_meta("v150_counter_count", counter_count)
	if battle != null and battle.has_method("show_counter_banner"):
		battle.show_counter_banner(enemy)
	return true

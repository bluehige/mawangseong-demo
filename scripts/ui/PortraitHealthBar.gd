extends TextureProgressBar
## C artwork assembly. Animation is presentation time, independent of combat math.
const ART := "res://assets/ui/v130r/hpbar/C/"
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const MonsterCards = preload("res://scripts/map_builder/ApprovedMonsterPlacementUI.gd")
const BOUNDS := Rect2(-50,-28,100,42)
static var thumbnails := {}
var unit: Node
var ghost_ratio := 1.0
var previous_ratio := 1.0
var ghost_wait := 0.0
var heal_flash := 0.0
var recent_combat := 0.0
var portrait_path := ""
var portrait_group: Control
var portrait: TextureRect
var ribbon: NinePatchRect
var ghost_clip: Control
var fill_clip: Control
var shield_clip: Control
var fill_art: NinePatchRect
var sockets: Array[TextureRect] = []
var status_icons: Array[TextureRect] = []
var level_text: Label
var status_key := []
var facility_icons: Array[TextureRect]=[]
var telegraph_group: Control
var telegraph_fill: ColorRect
var telegraph_label: Label
var simple_overhead := true
var simple_box: Panel
var simple_track: ColorRect
var simple_ghost: ColorRect
var simple_fill: ColorRect
var simple_shield: ColorRect
var simple_width := 62.0
var simple_height := 12.0
var _simple_border_color := Color.TRANSPARENT
var _legacy_frame: NinePatchRect
var _boss_ornament: TextureRect

func art(parent: Node, path: String, rect: Rect2) -> TextureRect:
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = load(path); image.position = rect.position; image.size = rect.size
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)
	return image

func patch(parent: Node, part: String, rect: Rect2, margins: Vector2 = Vector2(49,49)) -> NinePatchRect:
	var image := NinePatchRect.new(); image.texture = load(ART+part+".png")
	image.position = rect.position
	# Source cap widths stay intact; rendered caps follow the bar height.
	image.region_rect = Rect2(Vector2.ZERO,image.texture.get_size())
	var factor := rect.size.y/image.texture.get_height()
	image.size = Vector2(rect.size.x/factor,image.texture.get_height()); image.scale = Vector2.ONE*factor
	image.patch_margin_left = roundi(margins.x); image.patch_margin_right = roundi(margins.y)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)
	return image

func layer(part: String, y: float, height: float) -> Control:
	var clip := Control.new(); clip.position = Vector2(7,y); clip.size = Vector2(50,height)
	clip.clip_contents = true; clip.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(clip)
	patch(clip,part,Rect2(0,0,50,height))
	return clip

static func portrait_source(actor: Node) -> String:
	var species: String = actor.unit_id
	if actor.faction=="monster":
		var card := "res://assets/sprites/v130r/%s/portrait_%s_card.png" % [species,species]
		if ResourceLoader.exists(card): return card
		if MonsterCards.PORTRAITS.has(species): return "res://assets/sprites/portraits/"+MonsterCards.PORTRAITS[species]+".png"
	var definition: Dictionary = DataRegistry.enemies.get(species,{})
	var direct = definition.get("portrait","")
	if direct is Dictionary: direct = direct.get("base","")
	if str(direct)!="" and ResourceLoader.exists(str(direct)): return str(direct)
	if species=="official_hero_leon": return "res://assets/sprites/portraits/campaign/CHR_HERO_LEON_OFFICIAL_portrait_final.png"
	for character_id in DataRegistry.characters:
		var character: Dictionary = DataRegistry.characters[character_id]
		var ref = character.get("unit_ref",{})
		if (ref is Dictionary and ref.get("id","")==species and ref.get("dataset","")=="enemies") or character_id==definition.get("character_id",""):
			var path: String = character.get("portrait",{}).get("base","")
			if ResourceLoader.exists(path): return path
	# Existing enemy inspector portrait: one live idle frame, never the sheet.
	return "idle_frame:"+species

static func thumbnail(actor: Node, path: String) -> Texture2D:
	if not thumbnails.has(path):
		var source: Texture2D = actor.idle_frame if path.begins_with("idle_frame:") else load(path)
		var image := source.get_image()
		var used := image.get_used_rect()
		image = image.get_region(used)
		# Square face crop from existing portrait; no generated replacement art.
		var side := mini(image.get_width(),image.get_height())
		image = image.get_region(Rect2i((image.get_width()-side)/2,0,side,side))
		image.resize(64,64,Image.INTERPOLATE_LANCZOS)
		thumbnails[path] = ImageTexture.create_from_image(image)
	return thumbnails[path]

func setup(actor: Node) -> void:
	unit = actor; position = Vector2(-24,-6); size = Vector2(64,8)
	nine_patch_stretch = true; mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var kind := "boss" if actor.unit_id in Presentation.BOSSES else "ally" if actor.faction=="monster" else "enemy"
	_legacy_frame = patch(self,"frame_"+kind,Rect2(0,0,64,8),Vector2(91,53) if kind=="boss" else Vector2(49,49))
	ghost_clip = layer("damage_orange",2,4)
	fill_clip = layer("fill_"+kind,2,4); fill_art = fill_clip.get_child(0)
	shield_clip = layer("shield",-1,3); shield_clip.hide()
	ribbon = patch(self,"name_ribbon_compact",Rect2(-4,-22,78,19),Vector2(48,48))
	actor.name_label.reparent(self,false)
	var name_pixels := UISettings.scaled_font_size(16)
	actor.name_label.add_theme_font_size_override("font_size",name_pixels)
	var name_font: Font = actor.name_label.get_theme_font("font")
	var name_copy: String = actor.name_label.text if actor.name_label.auto_translate_mode==Node.AUTO_TRANSLATE_MODE_DISABLED else LanguageSettings.ui_text(actor.name_label.text)
	var name_width := maxf(64,name_font.get_string_size(name_copy,HORIZONTAL_ALIGNMENT_LEFT,-1,name_pixels).x+8)
	var name_height := name_font.get_height(name_pixels)+4
	actor.name_label.position = Vector2(32-name_width/2,-name_height-6); actor.name_label.size = Vector2(name_width,name_height)
	actor.name_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	ribbon.position = Vector2(28-name_width/2,-name_height-8)
	ribbon.size.x = (name_width+8)/ribbon.scale.x
	ribbon.size.y = (name_height+4)/ribbon.scale.y
	actor.name_label.add_theme_constant_override("outline_size",1)
	actor.name_label.add_theme_color_override("font_color",Color("#fff3d9"))
	portrait_group = Control.new(); portrait_group.position = Vector2(-26,-8)
	portrait_group.size = Vector2(26,28); portrait_group.pivot_offset = Vector2(13,14)
	portrait_group.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(portrait_group)
	portrait_path = portrait_source(actor)
	portrait = art(portrait_group,ART+"portrait_frame.png",Rect2(4,6,18,18))
	portrait.texture = thumbnail(actor,portrait_path)
	var material := ShaderMaterial.new(); material.shader = preload("res://scripts/ui/hpbar_portrait.gdshader")
	portrait.material = material
	art(portrait_group,ART+"portrait_frame.png",Rect2(0,0,26,28))
	var level := art(portrait_group,ART+"level_badge.png",Rect2(17,17,11,11))
	level_text = Label.new(); level_text.size = Vector2(11,11)
	level_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; level_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_text.add_theme_font_override("font",preload("res://assets/fonts/NEXON_Maplestory_Light.otf"))
	level_text.add_theme_font_size_override("font_size",UISettings.scaled_font_size(7)); level_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level.add_child(level_text)
	# The tiny badge duplicated selection details. Keep level in the tooltip.
	level.hide()
	for i in range(4):
		var socket := art(self,ART+"status_socket.png",Rect2(14+i*9,10,8,8)); sockets.append(socket)
		var icon := art(socket,"res://assets/ui/kit/icons/icon_hp_64.png",Rect2(2,2,4,4)); icon.hide(); status_icons.append(icon)
	if actor.faction=="monster":
		for i in range(4):
			var facility_kind: String=["barracks","recovery_nest","watchtower","ward_core"][i]
			var icon:=TextureRect.new(); icon.name="FacilityBuff_"+facility_kind
			icon.texture=preload("res://scripts/ui/kit/UIKitIcons.gd").get_icon(["tactics","hp","watch_post_range","garrison"][i],32)
			icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; icon.position=Vector2(-4+i*20,22); icon.size=Vector2(16,16)
			icon.mouse_filter=Control.MOUSE_FILTER_STOP; icon.hide(); add_child(icon); facility_icons.append(icon)
	if kind=="boss": _boss_ornament = art(self,ART+"boss_ornament.png",Rect2(48,-22,12,14))
	if actor.faction=="enemy":
		telegraph_group = Control.new(); telegraph_group.name = "TelegraphCastBar"
		telegraph_group.position = Vector2(0, -38); telegraph_group.size = Vector2(64, 14)
		telegraph_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := ColorRect.new(); bg.position = Vector2(0, 8); bg.size = Vector2(64, 5)
		bg.color = Color(0.28, 0.05, 0.05, 0.9); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		telegraph_group.add_child(bg)
		telegraph_fill = ColorRect.new(); telegraph_fill.position = Vector2(0, 8); telegraph_fill.size = Vector2(0, 5)
		telegraph_fill.color = Color(1.0, 0.72, 0.18, 1.0); telegraph_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		telegraph_group.add_child(telegraph_fill)
		telegraph_label = Label.new(); telegraph_label.position = Vector2(-12, -8); telegraph_label.size = Vector2(88, 16)
		telegraph_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		telegraph_label.add_theme_font_override("font", preload("res://assets/fonts/NEXON_Maplestory_Bold.otf"))
		telegraph_label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(11))
		telegraph_label.add_theme_color_override("font_color", Color("#ffd66b"))
		telegraph_label.add_theme_color_override("font_outline_color", Color.BLACK)
		telegraph_label.add_theme_constant_override("outline_size", 2)
		telegraph_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		telegraph_group.add_child(telegraph_label)
		telegraph_group.hide(); add_child(telegraph_group)
	_build_simple_overhead(kind)
	_apply_overhead_mode()
	previous_ratio = clampf(float(unit.hp)/maxi(1,unit.max_hp),0,1); ghost_ratio = previous_ratio
	sync(0)

func _build_simple_overhead(kind: String) -> void:
	simple_width = 78.0 if kind == "boss" else 62.0
	simple_height = 14.0 if kind == "boss" else 12.0
	simple_box = Panel.new()
	simple_box.name = "SimpleOverheadHPBar"
	simple_box.position = Vector2(24.0 - simple_width * 0.5, 6.0 - simple_height)
	simple_box.size = Vector2(simple_width, simple_height)
	simple_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(simple_box)
	_sync_simple_border(kind == "boss", false)
	var inner_w := simple_width - 4.0
	var inner_h := simple_height - 4.0
	simple_track = ColorRect.new()
	simple_track.position = Vector2(2, 2)
	simple_track.size = Vector2(inner_w, inner_h)
	simple_track.color = Color(0.09, 0.07, 0.13, 0.96)
	simple_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simple_box.add_child(simple_track)
	simple_ghost = ColorRect.new()
	simple_ghost.size = Vector2(inner_w, inner_h)
	simple_ghost.color = Color("#ff9d47")
	simple_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simple_track.add_child(simple_ghost)
	simple_fill = ColorRect.new()
	simple_fill.size = Vector2(inner_w, inner_h)
	simple_fill.color = Color("#38d996") if kind == "ally" else (Color("#f08a24") if kind == "boss" else Color("#eb4b4b"))
	simple_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simple_track.add_child(simple_fill)
	simple_shield = ColorRect.new()
	simple_shield.size = Vector2(0, 3.0)
	simple_shield.color = Color("#7ce8ff")
	simple_shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simple_shield.hide()
	simple_track.add_child(simple_shield)

func _sync_simple_border(is_boss: bool, is_selected: bool) -> void:
	if not is_instance_valid(simple_box):
		return
	var target_border := Color("#ffe28a") if is_selected else (Color("#f0c46b") if is_boss else Color("#181322"))
	if target_border == _simple_border_color:
		return
	_simple_border_color = target_border
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.03, 0.07, 0.94)
	style.border_color = target_border
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	simple_box.add_theme_stylebox_override("panel", style)

func _apply_overhead_mode() -> void:
	var show_legacy := not simple_overhead
	if is_instance_valid(_legacy_frame): _legacy_frame.visible = show_legacy
	if is_instance_valid(ghost_clip): ghost_clip.visible = show_legacy
	if is_instance_valid(fill_clip): fill_clip.visible = show_legacy
	if is_instance_valid(ribbon): ribbon.visible = show_legacy
	if is_instance_valid(portrait_group): portrait_group.visible = show_legacy
	if is_instance_valid(_boss_ornament): _boss_ornament.visible = show_legacy
	if is_instance_valid(unit) and is_instance_valid(unit.name_label):
		unit.name_label.visible = show_legacy and unit.is_alive()
	for s in sockets:
		if is_instance_valid(s): s.visible = show_legacy
	for f in facility_icons:
		if is_instance_valid(f): f.visible = false
	if is_instance_valid(simple_box):
		simple_box.visible = simple_overhead
	if is_instance_valid(telegraph_group):
		telegraph_group.position = Vector2(24.0 - 32.0, 6.0 - simple_height - 18.0) if simple_overhead else Vector2(0, -38)

func sync(delta: float) -> void:
	var label: Label = unit.name_label
	var font: Font = label.get_theme_font("font")
	var pixels := label.get_theme_font_size("font_size")
	var width := maxf(64,font.get_string_size(LanguageSettings.ui_text(label.text),HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x+12)
	if absf(label.size.x-width)>1:
		label.size.x = width; label.position.x = 32-width/2
		ribbon.position.x = 28-width/2; ribbon.size.x = (width+8)/ribbon.scale.x
	var ratio := clampf(float(unit.hp)/maxi(1,unit.max_hp),0,1)
	if ratio<previous_ratio:
		ghost_ratio = maxf(ghost_ratio,previous_ratio); ghost_wait = .4; recent_combat = 3
	elif ratio>previous_ratio:
		heal_flash = .35; ghost_ratio = ratio; ghost_wait = 0
	else:
		var remainder := maxf(0,delta-ghost_wait)
		ghost_wait = maxf(0,ghost_wait-delta)
		if ghost_wait<=0: ghost_ratio = move_toward(ghost_ratio,ratio,remainder*1.8)
	previous_ratio = ratio; value = ratio*100
	heal_flash = maxf(0,heal_flash-delta); recent_combat = maxf(0,recent_combat-delta)
	fill_clip.size.x = 50*ratio; ghost_clip.size.x = 50*ghost_ratio
	fill_art.modulate = Color.WHITE.lerp(Color(.45,2,1),heal_flash/.35)
	var barrier: int = unit.duo_barrier+(unit.patch_plate_barrier if unit.patch_plate_barrier_timer>0 else 0)+(unit.mori_barrier if unit.mori_barrier_timer>0 else 0)
	if unit.bond_combat!=null: barrier += unit.bond_combat.barrier
	var shield_ratio := clampf(float(barrier)/maxi(1,unit.max_hp) if barrier>0 else unit.damage_reduction,0,1)
	shield_clip.visible = (not simple_overhead) and (barrier>0 or unit.shield_timer>0)
	shield_clip.size.x = 50*shield_ratio
	var is_boss: bool = unit.unit_id in Presentation.BOSSES
	if simple_overhead and is_instance_valid(simple_box):
		var inner_w := simple_width - 4.0
		var inner_h := simple_height - 4.0
		simple_fill.size = Vector2(inner_w * ratio, inner_h)
		simple_ghost.size = Vector2(inner_w * ghost_ratio, inner_h)
		var base_color := Color("#38d996") if unit.faction == "monster" else (Color("#f08a24") if is_boss else Color("#eb4b4b"))
		simple_fill.color = base_color.lerp(Color(0.65, 1.0, 0.88), heal_flash / .35)
		simple_shield.visible = barrier > 0 or unit.shield_timer > 0
		simple_shield.size = Vector2(inner_w * shield_ratio, 3.0)
		_sync_simple_border(is_boss, bool(unit.selected))
		if is_instance_valid(unit.name_label):
			unit.name_label.visible = false
	var facility_buffs: Dictionary=unit.get_meta("facility_buffs",{})
	for i in range(facility_icons.size()):
		var kind: String=["barracks","recovery_nest","watchtower","ward_core"][i]
		facility_icons[i].visible=(not simple_overhead) and facility_buffs.has(kind)
		facility_icons[i].tooltip_text=str(facility_buffs.get(kind,""))
	var level := 1
	if unit.faction=="monster": level = int(unit.battle_runtime.root.monster_roster.get(unit.unit_id,{}).get("level",1))
	else: level = int(DataRegistry.enemies.get(unit.unit_id,{}).get("level",1))
	level_text.text = str(level)
	portrait_group.tooltip_text = "Lv.%d" % level
	var statuses := [barrier>0 or unit.shield_timer>0,unit.root_timer>0 or unit.seal_move_lock_timer>0,unit.slow_timer>0,unit.armor_break_timer>0 or unit.acid_zone_timer>0 or unit.bounty_mark_timer>0]
	if statuses!=status_key:
		status_key = statuses
		if not simple_overhead:
			for i in range(4):
				status_icons[i].visible = statuses[i]
				status_icons[i].texture = load("res://assets/ui/kit/icons/icon_"+["garrison","lock","speed","warning"][i]+"_64.png")
	if is_instance_valid(telegraph_group):
		var cast: Dictionary = unit.get_meta("telegraph_active", {})
		if cast.is_empty():
			telegraph_group.hide()
		else:
			telegraph_group.show()
			telegraph_fill.size.x = 64.0 * clampf(float(cast.get("ratio", 0.0)), 0.0, 1.0)
			telegraph_label.text = str(cast.get("label", ""))
	visible = unit.is_alive()

func set_crowded(crowded: bool) -> void:
	portrait_group.scale = Vector2.ONE*(.85 if crowded else 1.0)

func readable_bounds() -> Rect2:
	if simple_overhead and is_instance_valid(simple_box):
		var bounds := Rect2(position + simple_box.position, simple_box.size)
		if is_instance_valid(telegraph_group) and telegraph_group.visible:
			bounds = bounds.merge(Rect2(position + telegraph_group.position, telegraph_group.size))
		return bounds.grow(2)
	var bounds:=BOUNDS.merge(Rect2(position+unit.name_label.position,unit.name_label.size).grow(6))
	if facility_icons.any(func(icon): return icon.visible): bounds=bounds.merge(Rect2(position+Vector2(-4,22),Vector2(76,16)))
	return bounds

func should_show() -> bool:
	var has_shield: bool = (simple_shield.visible if (simple_overhead and is_instance_valid(simple_shield)) else shield_clip.visible)
	return unit.is_alive() and (not UISettings.hide_noncombat_hp_bars or unit.selected or unit.unit_id in Presentation.BOSSES or recent_combat>0 or heal_flash>0 or has_shield or status_key.has(true) or unit.attack_anim_timer>0 or unit.skill_anim_timer>0 or (is_instance_valid(unit.target) and unit.target.is_alive()) or not unit.get_meta("telegraph_active", {}).is_empty())

extends Control
## Cosmetic only: promotion/payment is already committed before this is shown.
const View = preload("res://scripts/systems/monsters/GrowthPresentation.gd")
var packet: Dictionary
var elapsed := 0.0
var before: TextureRect
var after: TextureRect
var light: TextureRect
var stage: Node2D

static func from_rule(root: Node, monster_id: String, rule: Dictionary, before_path: String) -> Dictionary:
	var options: Dictionary=rule.get("presentation",{})
	return {"form_id":str(rule.get("id","")),"before_portrait":before_path,"after_portrait":str(rule.get("portrait","")),
		"display_name":LanguageSettings.ui_text(str(rule.get("display_name",root._monster_companion_name(monster_id)))),"seconds":float(options.get("seconds",View.catalog.promotion.seconds)),
		"sound_event":str(options.get("sound_event",View.catalog.promotion.sound_event))}

func setup(root: Node, data: Dictionary) -> void:
	packet=data.duplicate(true); name="PromotionPresentation"
	size=Vector2(1920,1080); mouse_filter=Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new(); shade.color=Color(0.025,0.015,0.04,1)
	shade.size=size; add_child(shade)
	light=TextureRect.new();light.name="PromotionRadialLight"
	var glow:=GradientTexture2D.new();glow.width=512;glow.height=512;glow.fill=GradientTexture2D.FILL_RADIAL;glow.fill_from=Vector2(.5,.5);glow.fill_to=Vector2(1,.5)
	glow.gradient=Gradient.new();glow.gradient.offsets=PackedFloat32Array([0,.35,1]);glow.gradient.colors=PackedColorArray([Color(1,.83,.47,.75),Color(.75,.44,.9,.3),Color(1,.83,.47,0)])
	light.texture=glow;light.modulate.a=0
	light.position=Vector2(570,70); light.size=Vector2(780,700); light.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(light)
	before=_portrait(root,str(packet.before_portrait)); after=_portrait(root,str(packet.after_portrait))
	after.modulate.a=0
	var kit=root.management_scene.monster_ui
	var title: Label=kit.kit_copy(self,str(packet.display_name),Rect2(160,796,1600,146),64,kit.GOLD,"PromotionName")
	title.set_meta("design_font_role","title")
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var stage_hint: Label=kit.kit_copy(self,View.text("promotion").replace(" · %s",""),Rect2(160,720,1600,52),22,kit.MUTED,"PromotionStageHint")
	stage_hint.set_meta("design_font_role","support");stage_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	kit.kit_button(self,View.text("skip"),Rect2(750,966,420,76),finish,"PromotionSkipButton")
	preload("res://scripts/ui/kit/UIKit.gd").design_screen(self,"PromotionSkipButton")
	# This sole action is intentionally quiet while the transformation is playing.
	preload("res://scripts/ui/kit/UIKit.gd").design_button(find_child("PromotionSkipButton",true,false),false)
	stage=preload("res://scripts/ui/SkillActionStage.gd").new(); stage.advance=advance; add_child(stage)
	if root.audio_director!=null: root.audio_director.play_event(str(packet.sound_event))

func _portrait(root: Node, path: String) -> TextureRect:
	var art := TextureRect.new(); art.texture=root._load_png(path)
	art.position=Vector2(670,96); art.size=Vector2(580,580); art.pivot_offset=art.size/2
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(art)
	return art

func advance(delta: float) -> void:
	elapsed+=maxf(0,delta)
	var progress:=clampf(elapsed/maxf(0.01,float(packet.seconds)),0,1)
	var transition:=smoothstep(0.2,0.7,progress)
	before.modulate.a=1-transition; after.modulate.a=transition
	before.scale=Vector2.ONE*lerpf(1,0.94,transition)
	after.scale=Vector2.ONE*(1+sin(progress*PI)*0.07)
	light.modulate.a=sin(progress*PI)*0.7
	if progress>=1: finish()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled(); finish()

func finish() -> void:
	if is_instance_valid(stage): stage.set_process(false)
	queue_free()

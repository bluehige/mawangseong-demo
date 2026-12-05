extends "res://tools/tests/V140Stage5ATest.gd"
## Inspect actual laid-out controls, including scroll ends and mobile input paths.
const Stage6Paragraph=preload("res://scripts/ui/DialogueLayout.gd")
const Stage6Promotion=preload("res://scripts/ui/PromotionPresentation.gd")
var ui_rows: Array=[]
var cases: Array=[]
var suite:="pc1080"
var take_shots:=false
var quick:=false
var current_locale:="ko"
var current_scale:=1.0
var shot_ids: Array=[]

func run() -> void:
	var languages: Array=["ko","en","zh_CN"]
	var scales: Array=[1.0,1.15,1.3]
	var requested_size:=Vector2i(1920,1080)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("size="):
			var parts:=arg.trim_prefix("size=").split("x");requested_size=Vector2i(int(parts[0]),int(parts[1]));get_window().size=requested_size
		if arg.begins_with("suite="): suite=arg.trim_prefix("suite=")
		if arg.begins_with("language="): languages=[arg.trim_prefix("language=")]
		if arg.begins_with("scale="): scales=[float(arg.trim_prefix("scale="))]
	take_shots="shots=true" in OS.get_cmdline_user_args()
	quick="quick=true" in OS.get_cmdline_user_args()
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false); game.start_flow.set_process(false)
	quiet_new_game(); await settle()
	if take_shots:
		# Synthetic milestones can enqueue unrelated achievement toasts. Keep
		# the native feature capture clear without editing any rendered pixels.
		AchievementService.toast.hide()
		ui_expect(not AchievementService.toast.visible,"capture fixture hides transient achievement layer")
		# Apply after the game's initial window-mode restoration, not before it.
		get_window().mode=Window.MODE_WINDOWED;get_window().size=requested_size
		await settle(5)
		write_json("res://tmp/stage6/ui/"+suite+"_geometry.json",{"requested":str(requested_size),"window":str(get_window().size),"viewport":str(get_viewport().get_visible_rect().size),"texture":str(get_viewport().get_texture().get_size())})
	game.start_flow.fresh=false; game.start_flow.guide_step=5; game.start_flow.command_seen=true
	GameState.onboarding_complete=true; GameState.gold=99999; GameState.mana=99999; GameState.food=999
	game.campaign_cycle_index=1
	for species in DataRegistry.monsters:
		game.monster_roster[species]={"level":10,"exp":17,"bond":100,"room":"barracks","selected_traits":[],"promotion_id":"","unlocked_memory_ids":["bond_%s_rank_4"%species],"personal_record":{"joined_day":1,"days_together":29,"kills":9999,"blocked_damage":99999,"healing":99999,"mvp_count":29,"promotion_day":12,"growth_origin":{"day":1,"level":1},"best":{"damage":{"value":99999,"day":20}}}}
	game._normalize_monster_roster_legacy_fields()
	for language in languages:
		for scale_value in scales:
			current_locale=language; current_scale=scale_value
			LanguageSettings.set_locale(language,false); UISettings.set_text_scale(scale_value,false)
			var before:=checks; var errors:=failures.size(); var start:=ui_rows.size(); var screens:=cases.size()
			if "input_only=true" in OS.get_cmdline_user_args():await inspect_design_input()
			elif "capture_extra=true" in OS.get_cmdline_user_args():await inspect_extra_capture()
			elif "facilities=true" in OS.get_cmdline_user_args():await inspect_facility_screens()
			elif "supplement=true" in OS.get_cmdline_user_args():await inspect_selected_and_chrome()
			else:await inspect_screens()
			write_json("res://tmp/stage6/ui/"+suite+"_"+language+"_"+str(scale_value)+".json",{"suite":suite,"locale":language,"scale":scale_value,"physical_size":[get_window().size.x,get_window().size.y],"logical_size":str(get_viewport().get_visible_rect().size),"mobile":UISettings.is_mobile_input(),"quick":quick,"checks":checks-before,"failures":failures.slice(errors),"cases":cases.slice(screens),"rows":ui_rows.slice(start)})
			print("STAGE6_UI ",suite," ",language," ",scale_value," checks=",checks-before," failures=",failures.size()-errors)
	await release()
	write_json("res://tmp/stage6/ui/"+suite+"_summary.json",{"checks":checks,"failures":failures,"quick":quick,"shots":shot_ids,"cases":cases.size()})
	print("V140Stage6UITest checks=",checks," failures=",failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)

func ui_expect(ok: bool, message: String) -> void:
	checks+=1
	if ok:return
	failures.append(message)
	if failures.size()<=24:print("FAIL: ",message)

func census(node: Node, screen: String) -> void:
	if node is Control and not node.is_visible_in_tree():return
	if node is Label or node is RichTextLabel or node is Button:
		var text: String=node.get_parsed_text() if node is RichTextLabel else node.text
		if not text.strip_edges().is_empty():
			var rect: Rect2=node.get_global_rect()
			var font: Font=node.get_theme_font("normal_font" if node is RichTextLabel else "font")
			var pixels: int=node.get_theme_font_size("normal_font_size" if node is RichTextLabel else "font_size")
			var scroll: ScrollContainer=null; var parent: Node=node.get_parent(); var clipped:=false
			while parent!=null:
				if parent is ScrollContainer and scroll==null:scroll=parent
				if parent is Control and scroll==null and parent.size.x>1 and parent.size.y>1 and (parent.clip_contents or not parent is Container) and not parent.get_global_rect().grow(2).encloses(rect):clipped=true
				parent=parent.get_parent()
			if scroll==null and not get_viewport().get_visible_rect().grow(2).encloses(rect):clipped=true
			if scroll!=null:
				var bounds: Rect2=scroll.get_global_rect()
				if scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED and (rect.position.x<bounds.position.x-2 or rect.end.x>bounds.end.x+2):clipped=true
			var height:=0.0; var width:=0.0; var available: Vector2=node.size
			if node is Label:
				height=node.get_line_count()*node.get_line_height()+maxi(0,node.get_line_count()-1)*node.get_theme_constant("line_spacing")
				if node.autowrap_mode==TextServer.AUTOWRAP_OFF and not node.get_meta("reading_single_line",false):width=font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
			elif node is RichTextLabel:
				height=node.get_content_height() if not node.scroll_active else 0.0
			elif node is Button:
				available-=node.get_theme_stylebox("normal").get_minimum_size()
				if node.icon!=null:
					var icon_width: float=node.icon.get_width()
					var cap: int=node.get_theme_constant("icon_max_width")
					if cap>0:icon_width=minf(icon_width,cap)
					if node.expand_icon:icon_width=minf(icon_width,maxf(0,available.y)*node.icon.get_width()/node.icon.get_height())
					available.x-=icon_width+node.get_theme_constant("h_separation")
				if node is OptionButton:available.x-=node.get_theme_icon("arrow").get_width()+node.get_theme_constant("arrow_margin")*2
				if node.autowrap_mode!=TextServer.AUTOWRAP_OFF:
					var shaped:=Stage6Paragraph.paragraph(text,font,pixels,maxf(1,available.x)); height=shaped.get_size().y; width=shaped.get_size().x
				else:
					var measured:=font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels);height=measured.y;width=measured.x
			var too_tall: bool=height>available.y+2;var too_wide: bool=width>available.x+2
			var row: Dictionary={"screen":screen,"node":str(node.get_path()).trim_prefix(str(game.get_path())),"text":text,"font":pixels,"size":[node.size.x,node.size.y],"content":[width,height],"available":[available.x,available.y],"design_role":str(node.get_meta("design_font_role","")),"in_scroll":scroll!=null,"clipped":clipped,"too_tall":too_tall,"too_wide":too_wide}
			ui_rows.append(row)
			ui_expect(not clipped and not too_tall and not too_wide,suite+" "+current_locale+" "+str(current_scale)+" "+screen+" "+row.node+" "+str([clipped,too_tall,too_wide]))
	if node is Control and not node is Container:
		var slots: Array=[]
		for child in node.get_children():
			if (child is Label or child is RichTextLabel or child is Button) and child.is_visible_in_tree() and not child.text.strip_edges().is_empty():slots.append(child)
		for i in slots.size():
			for j in range(i+1,slots.size()):
				ui_expect(not slots[i].get_rect().grow(-minf(2,minf(slots[i].size.x,slots[i].size.y)/2)).intersects(slots[j].get_rect().grow(-minf(2,minf(slots[j].size.x,slots[j].size.y)/2))),suite+" "+current_locale+" "+str(current_scale)+" "+screen+" overlapping text slots "+str(slots[i].name)+" / "+str(slots[j].name))
	for child in node.get_children():census(child,screen)

func inspect(id: String, target: Node=null, shot: bool=false) -> void:
	await settle(5)
	if id in ["difficulty_badge","difficulty_compare","difficulty_settings","difficulty_lower"]:
		ui_expect(target!=null,"named feature exists "+id)
		if target==null:return
	if target==null:target=game.ui_layer
	ui_expect(target!=null,"real UI exists "+id)
	if target==null:return
	ui_expect(not target is CanvasItem or target.is_visible_in_tree(),"real UI visible "+id)
	var before:=checks;var errors:=failures.size()
	density(target,id)
	design_density(target,id)
	if game.current_screen=="management" and (id.begins_with("difficulty_badge") or id.begins_with("facility_")):management_geometry(id)
	if game.current_screen=="monster" and not id.begins_with("promotion_scene"):selection_styles(game.ui_layer)
	if id=="defeat_retry":
		var defeat_scroll: ScrollContainer=game.ui_layer.find_child("ResultGrowthScroll",true,false)
		ui_expect(game.ui_layer.find_child("DifficultyDefeat_2",true,false).text.split("\n").size()==7,"missed enemy names retain one authored item per line")
		for label in game.ui_layer.find_children("DifficultyDefeat_*","Label",true,false):
			ui_expect(is_equal_approx(label.global_position.y,label.get_parent().global_position.y),"defeat cause columns share top baseline")
			var step: float=label.get_line_height()+label.get_theme_constant("line_spacing")
			ui_expect(fmod(defeat_scroll.size.y+label.get_theme_constant("line_spacing")-2,step)<1,"defeat viewport ends after complete line")
	census(target,id)
	ui_expect(checks>before,"real text inspected "+id)
	if take_shots and shot and is_equal_approx(current_scale,1):await screenshot(id)
	for scroll in target.find_children("*","ScrollContainer",true,false):
		if not scroll.is_visible_in_tree():continue
		if scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED:
			ui_expect(scroll.get_h_scroll_bar().max_value<=scroll.get_h_scroll_bar().page+2,id+" no horizontal clipping "+str(scroll.name))
		elif scroll.get_h_scroll_bar().max_value>scroll.get_h_scroll_bar().page+2:
			scroll.scroll_horizontal=roundi(scroll.get_h_scroll_bar().max_value);await settle(2);census(scroll,id+"_right_end");scroll.scroll_horizontal=0
		if scroll.get_v_scroll_bar().max_value>scroll.get_v_scroll_bar().page+2:
			var footer: Control=target.find_child("FacilityInfoFooter",true,false)
			var footer_bounds: Rect2=footer.get_global_rect() if footer!=null else Rect2()
			scroll.scroll_vertical=roundi(scroll.get_v_scroll_bar().max_value);await settle(2);census(scroll,id+"_end")
			if str(scroll.name)=="FacilityEffectScroll":ui_expect(footer!=null and footer.get_global_rect()==footer_bounds,"facility footer stays fixed at effect scroll end")
			scroll.scroll_vertical=0
	cases.append({"id":id,"locale":current_locale,"scale":current_scale,"checks":checks-before,"failures":failures.size()-errors})

func density(target: Node, screen: String) -> void:
	# These checks inspect actual slots and authored words, rather than reducing
	# font size or accepting a clipped caption because its node fits the panel.
	if screen.begins_with("traits_") or screen.begins_with("promotion_choice_"):
		ui_expect(target.find_child("MonsterNicknameInput",true,false)==null,"nickname editor only belongs to records")
	if screen.begins_with("care_"):
		ui_expect(target.find_child("CareProgress",true,false)==null and target.find_child("CareHint",true,false)==null,"care omits fractional progress and duplicate instructions")
		ui_expect(target.find_child("BondNextEffect",true,false)!=null,"care shows current and next bond rank")
	for node in target.find_children("*","Control",true,false):
		if not node.is_visible_in_tree():continue
		if node is Button and node.get_meta("reading_whole_words",false):
			var original: String=str(node.get_meta("authored_caption",node.text))
			ui_expect(node.text.replace("\n"," ")==original.replace("\n"," "),screen+" button wraps at spaces only "+str(node.name))
		if node is Label and node.get_meta("reading_single_line",false):
			var row: Node=node.get_parent()
			while row!=null and not row is Button:row=row.get_parent()
			ui_expect(node.get_line_count()==1,screen+" designated single line stays on one line "+str(node.name))
			if row!=null:ui_expect(row.tooltip_text.contains(node.text),screen+" roster single line retains full tooltip "+str(node.name))
			else:ui_expect(node.get_theme_font("font").get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x<=node.size.x+1,screen+" static single line retains full name "+str(node.name))
		if node is PanelContainer and node.get_meta("reading_panel",false):
			var inset: StyleBox=node.get_theme_stylebox("panel")
			for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:ui_expect(inset.get_content_margin(side)>=24,screen+" card inset >=24 "+str(node.name)+str(side))
		if node is Label and (node.get_meta("reading_whole_words",false) or str(node.name).begins_with("Difficulty")):
			if node.get_line_count()>1:ui_expect(node.get_theme_constant("line_spacing")>=floori(node.get_theme_font("font").get_height(node.get_theme_font_size("font_size"))*.3),screen+" text leading >=30% "+str(node.name))
			if str(node.name).begins_with("TraitName_") or str(node.name) in ["PromotionName","MonsterRole","DifficultyHeading"]:
				var words:=RegEx.new();words.compile("[A-Za-z][A-Za-z'-]*|[가-힣]+")
				var shaped:=TextParagraph.new();shaped.width=node.size.x
				shaped.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND
				shaped.add_string(node.text,node.get_theme_font("font"),node.get_theme_font_size("font_size"),current_locale)
				for word in words.search_all(node.text):
					ui_expect(node.get_theme_font("font").get_string_size(word.get_string(),HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x<=node.size.x+2,screen+" whole heading word fits "+str(node.name))
					for i in range(1,shaped.get_line_count()):
						var boundary: int=shaped.get_line_range(i).x
						ui_expect(boundary<=word.get_start() or boundary>=word.get_end(),screen+" no middle-word heading break "+str(node.name)+" "+word.get_string())
				if current_locale=="zh_CN":ui_expect(node.get_line_count()==node.text.split("\n").size(),screen+" Chinese heading stays on authored lines "+str(node.name))
	if screen=="difficulty_compare":
		ui_expect(target.find_children("*","ScrollContainer",true,false).is_empty(),"difficulty selection never scrolls")
		for copy in target.find_children("*","Label",true,false):ui_expect(not copy.text.contains("%"),"difficulty selection has no percentages")
		for id in Difficulty.IDS:
			var card: Control=target.find_child("DifficultyCard_"+id,true,false)
			ui_expect(card!=null,"difficulty reading card exists "+id)
			if card!=null:
				for copy in card.get_children():
					if copy is Label or copy is Button:ui_expect(Rect2(Vector2(24,24),card.size-Vector2(48,48)).encloses(copy.get_rect()),"difficulty card inset >=24 "+str(copy.name))
	for id in ["ResultTitleBanner","ResultMetricsBanner","ResultRewards"]:
		var panel: Control=target.find_child(id,true,false)
		if panel==null or not panel.is_visible_in_tree():continue
		for copy in panel.get_children():
			if copy is Label:ui_expect(Rect2(Vector2(24,24),panel.size-Vector2(48,48)).grow(.5).encloses(copy.get_rect()),"result panel inset >=24 "+str(copy.name))
	var growth_scroll: Control=target.find_child("ResultGrowthScroll",true,false)
	if growth_scroll!=null:
		var bounds:=Rect2(Vector2(24,24),growth_scroll.get_parent().size-Vector2(48,48))
		ui_expect(bounds.encloses(growth_scroll.get_rect()),"result reading scroll inset >=24")
		ui_expect(target.find_child("ResultColumn_0",true,false)==null,"detail cards omit unused table headings")
	var preview: Control=target.find_child("ResultTrainingPreview",true,false)
	if preview!=null and preview.is_visible_in_tree():
		for child in preview.get_children():
			if child is HBoxContainer:ui_expect(Rect2(Vector2(24,24),preview.size-Vector2(48,48)).encloses(child.get_rect()),"training preview inset >=24")
	if screen.begins_with("facility_"):
		var body: Control=target.find_child("FacilityInfoBody",true,false)
		var footer: Control=target.find_child("FacilityInfoFooter",true,false)
		if body!=null:
			ui_expect(body.position==Vector2(24,24) and body.size==body.get_parent().size-Vector2(48,48),"facility body inset >=24")
			ui_expect(footer!=null and footer.get_parent()==body,"facility costs and action outside effect scroll")
			if footer!=null:ui_expect(body.get_global_rect().grow(1).encloses(footer.get_global_rect()),"facility footer always visible")

func design_density(target: Node, screen: String) -> void:
	var scope: Node=target
	# Full workspaces are checked even when the requested capture is one card.
	if game.current_screen=="monster" and not screen.begins_with("promotion_scene"):scope=game.ui_layer
	var is_design: bool=game.current_screen in ["monster","result"] or screen in ["difficulty_compare","difficulty_lower"] or screen.begins_with("facility_") or screen.begins_with("promotion_scene") or screen=="memory_dialogue"
	if screen=="difficulty_settings":is_design=false
	if screen.begins_with("difficulty_badge") or screen.begins_with("facility_synergy"):
		var map_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
		if map_view!=null:scope=map_view.chrome;is_design=true
	if not is_design:return
	if screen.begins_with("facility_") and not screen.begins_with("facility_synergy"):
		var visible_primary: Array=game.ui_layer.find_children("*","BaseButton",true,false).filter(func(button):return button.is_visible_in_tree() and button.get_meta("design_primary",false))
		ui_expect(visible_primary.size()<=1,"facility modal has at most one primary across entire management chrome")
	var roles: Dictionary={};var primaries: Array=[];var groups: Dictionary={};var icons: Array=[]
	for node in scope.find_children("*","Control",true,false):
		if not node.is_visible_in_tree():continue
		if (screen.begins_with("difficulty_badge") or screen.begins_with("facility_synergy")) and not node.has_meta("design_font_role") and not node.has_meta("design_button"):continue
		if node is BaseButton:
			if node.get_meta("design_primary",false):primaries.append(node)
			if node.has_meta("design_equal_height_group"):
				var group: String=str(node.get_meta("design_equal_height_group"));var siblings: Array=groups.get(group,[]);siblings.append(node);groups[group]=siblings
			if str(node.name).begins_with("MonsterTab_") and node.icon!=null:
				ui_expect(not icons.has(node.icon.resource_path),"tab icons have one meaning "+str(node.name));icons.append(node.icon.resource_path)
		if node is Label or node is RichTextLabel or node is Button or node is LineEdit:
			var text: String=node.text if not node is RichTextLabel else node.get_parsed_text()
			if text.strip_edges().is_empty():continue
			var role: String=str(node.get_meta("design_font_role",""))
			ui_expect(preload("res://scripts/ui/kit/UIKitTokens.gd").DESIGN_FONTS.has(role),screen+" text has one of five roles "+str(node.name))
			if role!="":
				roles[role]=int(roles.get(role,0))+1
				ui_expect(node.get_theme_font_size("normal_font_size" if node is RichTextLabel else "font_size")==preload("res://scripts/ui/kit/UIKit.gd").design_pixels(role),screen+" exact scaled typography "+str(node.name))

	ui_expect(roles.size()>=(2 if screen.begins_with("difficulty_badge") else 3),screen+" type hierarchy without inflating static difficulty "+str(roles.keys()))
	# The skippable cinematic deliberately keeps its only action secondary.
	ui_expect(primaries.size()<=1,screen+" at most one primary action "+str(primaries.size()))
	if screen=="difficulty_lower":ui_expect(str(get_viewport().gui_get_focus_owner().name)=="DifficultyLowerCancel","irreversible change defaults focus to keep")
	for primary in primaries:
		var primary_id: String=str(primary.name)
		ui_expect(not ["Back","Close","Return","Cancel","Skip"].any(func(word):return word in primary_id),"exit controls are never primary "+primary_id)
		ui_expect(primary.focus_mode==Control.FOCUS_ALL,"primary supports keyboard and pad focus")
		var focus: StyleBox=primary.get_theme_stylebox("focus")
		ui_expect(focus is StyleBoxFlat and focus.border_width_left>=3,"visible focus outline "+screen+" "+str(primary.name))
	for siblings in groups.values():
		for button in siblings:ui_expect(absf(button.size.y-siblings[0].size.y)<=1,screen+" equal-height choice cards")
	var aligned: Array=[]
	if game.current_screen=="result":
		for id in ["ResultTrainingPreview","GrowthReviewButton","NextDayButton","ResultEditPlacement","ResultRetrySamePlacement"]:
			var control: Control=scope.find_child(id,true,false)
			if control!=null and control.is_visible_in_tree():aligned.append(control)
	elif screen=="difficulty_lower":
		for id in ["DifficultyLowerCancel","DifficultyLowerConfirm"]:aligned.append(scope.find_child(id,true,false))
	for control in aligned:
		ui_expect(absf(control.size.y-aligned[0].size.y)<=1,screen+" aligned footer height "+str(control.name))
		ui_expect(absf(control.get_global_rect().end.y-aligned[0].get_global_rect().end.y)<=1,screen+" aligned footer baseline "+str(control.name))
	cases.append({"id":screen+"_design","roles":roles.keys(),"role_counts":roles.duplicate(),"locale":current_locale,"scale":current_scale,"primary":primaries.size()})

func selection_styles(scope: Node) -> void:
	var groups: Dictionary={"tabs":[],"scopes":[],"roster":[]}
	for button in scope.find_children("*","Button",true,false):
		if not button.is_visible_in_tree() or not button.get_meta("design_navigation_selection",false):continue
		var group: String="tabs" if str(button.name).begins_with("MonsterTab_") else "scopes" if str(button.name).begins_with("MonsterScope_") else "roster"
		groups[group].append(button)
	for group in groups:
		var selected: Array=groups[group].filter(func(b):return b.get_meta("kit_selected",false))
		var others: Array=groups[group].filter(func(b):return not b.get_meta("kit_selected",false))
		if groups[group].is_empty():continue
		ui_expect(selected.size()==1,"one selected navigation item "+group)
		if selected.is_empty() or others.is_empty():continue
		var active: Button=selected[0];var inactive: Button=others[0]
		var gold: Color=preload("res://scripts/ui/kit/UIKitTokens.gd").DESIGN_GOLD
		ui_expect(not active.get_meta("design_primary",false),"navigation selection is not primary "+group)
		ui_expect(active.get_theme_color("font_color")==gold and active.get_theme_color("font_color")!=inactive.get_theme_color("font_color"),"selected navigation gold text "+group)
		ui_expect(active.selection_style.border_width_left==2 and active.selection_style.border_color==gold,"actual selected navigation 2px gold stroke "+group)
		ui_expect(active.surface._material.get_shader_parameter("rim_color")!=inactive.surface._material.get_shader_parameter("rim_color"),"selected navigation distinct rim "+group)
		ui_expect(active.surface._material.get_shader_parameter("top_color")!=inactive.surface._material.get_shader_parameter("top_color"),"selected navigation brighter fill "+group)
		ui_expect(active.selected_marker,"selected navigation retains diamond "+group)

func management_geometry(screen: String) -> void:
	var map_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	if map_view==null:return
	var hud: Control=map_view.chrome.get_node("ResourceHUD")
	var rail: Control=map_view.chrome.get_node("CampaignActions")
	var grid: GridContainer=rail.get_node("CampaignActionGrid")
	var regions: Dictionary={"hud":hud.get_global_rect(),"campaign":rail.get_global_rect(),"build":map_view.build_tray.get_parent().get_global_rect()}
	ui_expect(rail.get_global_rect().end.x<=hud.get_global_rect().end.x+1,"left actions stay inside HUD right edge "+screen)
	ui_expect(grid.columns==1 or (UISettings.is_mobile_input() and grid.columns==2),"vertical-first actions, mobile maximum two columns")
	var buttons: Array=[]
	for button in grid.get_children():
		if not button.is_visible_in_tree():continue
		for previous in buttons:
			ui_expect(not button.get_global_rect().grow(-.5).intersects(previous.grow(-.5)),"campaign action buttons never overlap each other "+str(button.name))
		buttons.append(button.get_global_rect())
		ui_expect(button.get_global_rect().end.x<=hud.get_global_rect().end.x+1,"campaign button stays left of HUD right edge "+str(button.name))
		if grid.get_child_count()<=4:ui_expect(rail.get_global_rect().grow(1).encloses(button.get_global_rect()),"four campaign actions fully visible "+str(button.name))
	var chip: Control=hud.get_node_or_null("DifficultyBadgeChip")
	if chip!=null:
		ui_expect(chip.size.y<=56,"difficulty chip maximum 56")
		ui_expect(hud.get_global_rect().encloses(chip.get_global_rect()),"difficulty stays inside resource HUD")
		ui_expect(chip.get_node("DifficultyBadge").get_theme_font_size("font_size")==preload("res://scripts/ui/kit/UIKit.gd").design_pixels("support"),"static difficulty uses support font")
		var copy: Label=chip.get_node("DifficultyBadge")
		ui_expect(copy.get_theme_font("font").get_string_size(copy.text,HORIZONTAL_ALIGNMENT_LEFT,-1,copy.get_theme_font_size("font_size")).x<=copy.size.x+1,"difficulty full name fits one line without ellipsis")
	if is_instance_valid(map_view.monster_ui.food_detail):
		ui_expect(map_view.monster_ui.food_detail.get_parent()==hud and hud.get_global_rect().grow(1).encloses(map_view.monster_ui.food_detail.get_global_rect()),"income is one row inside HUD")
	if map_view.info.get_child_count()>0 and map_view.info.is_visible_in_tree():
		regions["info"]=map_view.info.get_global_rect()
		ui_expect(regions.info.end.y<=regions.build.position.y-1,"facility inspector ends above construction tray")
		var footer: Control=map_view.info.find_child("FacilityInfoFooter",true,false)
		var effects: Control=map_view.info.find_child("FacilityEffectScroll",true,false)
		if footer.visible:
			ui_expect(not effects.is_ancestor_of(footer) and get_viewport().get_visible_rect().encloses(footer.get_global_rect()),"facility cost and confirmation stay outside scroll on screen")
			ui_expect(not footer.get_global_rect().intersects(effects.get_global_rect()),"facility fixed cost and effects never overlap")
			var confirm: Control=footer.find_child("FacilityConfirmAction",true,false)
			ui_expect(confirm!=null and confirm.is_visible_in_tree() and get_viewport().get_visible_rect().encloses(confirm.get_global_rect()),"facility confirmation always visible")
	if map_view.facility_preview.visible:
		regions["preview"]=map_view.facility_preview.get_global_rect()
		ui_expect(map_view.facility_preview.size.y<=144,"placement feedback maximum height 144")
		var text: Rect2=map_view.facility_preview_text.get_global_rect()
		ui_expect(regions.preview.grow(1).encloses(text),"placement guide fully inside band")
		ui_expect(text.position.x-regions.preview.position.x>=24*map_view.ui_unit,"placement guide has left inset at least 24 beyond ornamental edge")
		if map_view.facility_synergy_chip.visible:
			var link: Rect2=map_view.facility_synergy_chip.get_global_rect()
			ui_expect(regions.preview.grow(1).encloses(link) and not link.intersects(text),"content-sized synergy chip never covers guide")
			ui_expect(absf(link.position.x-text.end.x-24)<1,"synergy chip is beside guide without an expanding blank column")
		if UISettings.is_mobile_input():ui_expect(map_view.mobile_actions.visible,"actual mobile cancel rotate confirm remain visible")
	if is_instance_valid(map_view.mobile_actions) and map_view.mobile_actions.visible:regions["mobile_actions"]=map_view.mobile_actions.get_global_rect()
	var ids: Array=regions.keys()
	for i in ids.size():
		for j in range(i):ui_expect(not regions[ids[i]].grow(-.5).intersects(regions[ids[j]].grow(-.5)),"management rectangles never overlap "+str(ids[i])+" / "+str(ids[j])+" "+screen)
	if screen.begins_with("difficulty_badge"):
		# All floor cells are a conservative superset of constructible cells.
		map_view.show_default()
		var extent: Vector2i=Facilities.dimensions(map_view.placement)
		for y in extent.y:
			for x in extent.x:
				var cell:=Vector2i(x,y)
				var tile:=PackedVector2Array()
				for corner in [Vector2(x,y),Vector2(x+1,y),Vector2(x+1,y+1),Vector2(x,y+1)]:tile.append(map_view.get_global_transform()*map_view.screen_cell(corner))
				for rect in buttons:
					var box:=PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
					ui_expect(Geometry2D.intersect_polygons(tile,box).is_empty(),"default map constructible tile is not covered by campaign action "+str(cell))
	var trace: Dictionary={"regions":str(regions),"button_rects":str(buttons),"columns":grid.columns,"hud":str(hud.size),"chip":str(chip.size) if chip!=null else "none"}
	write_json("res://tmp/stage6/ui/"+suite+"_"+current_locale+"_"+str(current_scale)+"_"+screen+"_layout.json",trace)

func screenshot(id: String) -> void:
	if "management_capture=true" in OS.get_cmdline_user_args() and id not in ["difficulty_badge","facility_barracks_1","facility_synergy_hospital","facility_synergy_watch_trap","facility_synergy_decoy_spike","care_armored_beetle","personal_records","defeat_retry"]:return
	if DisplayServer.get_name()=="headless":return
	print("STAGE6_CAPTURE_BEGIN ",suite," ",id)
	# Capture the named feature, rather than the top of a long result list.
	var focus_name: String={"result_levels":"ResultLevelUpCard_slime","result_bond":"ResultBondCard_slime","growth_review_20":"ResultGrowthReport","result_trait_notice":"ResultTraitNotice_slime"}.get(id,"")
	if focus_name!="":
		var scroll: ScrollContainer=game.ui_layer.find_child("ResultGrowthScroll",true,false)
		var focus: Control=game.ui_layer.find_child(focus_name,true,false)
		ui_expect(scroll!=null and focus!=null,"capture feature exists "+id)
		if scroll!=null and focus!=null:
			scroll.scroll_vertical=roundi(scroll.scroll_vertical+focus.get_global_rect().position.y-scroll.get_global_rect().position.y)
			await settle(3)
	await RenderingServer.frame_post_draw
	var picture:=get_viewport().get_texture().get_image()
	var path: String="res://"+OS.get_environment("MAWANG_QA_OUTPUT")+"/shots/"+suite+"/"+id+".png"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	ui_expect(picture.save_png(path)==OK,"native viewport image saved "+id)
	print("STAGE6_CAPTURE_SAVED ",suite," ",id)
	shot_ids.append({"id":id,"path":path,"width":picture.get_width(),"height":picture.get_height()})
	if id=="result_levels" and not "capture_extra=true" in OS.get_cmdline_user_args():await screenshot("result_trait_notice")

func inspect_extra_capture() -> void:
	GameState.day=20
	open_monster("slime","traits");await inspect("traits_slime",null,true)
	game.last_growth_summary=result_rows(["slime","goblin"]);game.result_summary={"win":true};game._set_screen("result",false);await inspect("result_levels",null,true)
	game._set_screen("title",false);game.start_flow.open_difficulty()
	await inspect("difficulty_compare",game.ui_layer.find_child("DifficultySelection",true,false),true)
	game.start_flow.cancel_difficulty()

func push_key(key: Key) -> void:
	for pressed in [true,false]:
		var event:=InputEventKey.new();event.keycode=key;event.pressed=pressed;get_viewport().push_input(event,true)
	await settle()

func push_pad(button: JoyButton) -> void:
	for pressed in [true,false]:
		var event:=InputEventJoypadButton.new();event.button_index=button;event.pressed=pressed;Input.parse_input_event(event)
		await settle(1)
	await settle()

func inspect_design_input() -> void:
	GameState.day=20;open_monster("slime","traits");await settle()
	var selected: Array=game.monster_roster.slime.selected_traits.duplicate();var gold_before: int=GameState.gold
	var first: Button=game.ui_layer.find_child("TraitChoice_shield_endure",true,false)
	first.grab_focus();await push_key(KEY_TAB)
	ui_expect(get_viewport().gui_get_focus_owner()!=null and get_viewport().gui_get_focus_owner()!=first,"keyboard Tab moves focus")
	first.grab_focus();await push_key(KEY_ENTER)
	ui_expect(game.management_scene.monster_ui.trait_pending_id=="shield_endure","keyboard Enter previews card")
	var second: Button=game.ui_layer.find_child("TraitChoice_shield_march",true,false)
	second.grab_focus();await push_pad(JOY_BUTTON_DPAD_LEFT)
	ui_expect(get_viewport().gui_get_focus_owner()!=null and get_viewport().gui_get_focus_owner()!=second,"pad directional focus moves")
	second.grab_focus();await push_pad(JOY_BUTTON_A)
	ui_expect(game.management_scene.monster_ui.trait_pending_id=="shield_march","pad accept previews other card")
	ui_expect(game.monster_roster.slime.selected_traits==selected and GameState.gold==gold_before,"preview input never changes saved trait or gold")
	first=game.ui_layer.find_child("TraitChoice_shield_endure",true,false)
	first.grab_focus()
	var held:=InputEventJoypadButton.new();held.button_index=JOY_BUTTON_A;held.pressed=true;Input.parse_input_event(held);await settle(1)
	second=game.ui_layer.find_child("TraitChoice_shield_march",true,false);second.grab_focus();await settle(1)
	ui_expect(not first.get_meta("design_pad_down",false),"pad held appearance clears on focus exit")
	held.pressed=false;Input.parse_input_event(held);await settle(1)
	first=game.ui_layer.find_child("TraitChoice_shield_endure",true,false)
	await touch_control(first)
	ui_expect(game.management_scene.monster_ui.trait_pending_id=="shield_endure","touch hit-test previews new trait card")
	ui_expect(game.monster_roster.slime.selected_traits==selected and GameState.gold==gold_before,"touch preview preserves trait and gold")
	var tab: Button=game.ui_layer.find_child("MonsterTab_family",true,false)
	await touch_control(tab)
	ui_expect(game.management_scene.monster_ui.active_tab=="family","touch hit-test opens family tab")

func touch_control(control: Control) -> void:
	var point: Vector2=control.get_global_transform_with_canvas()*(control.size/2)
	for pressed in [true,false]:
		var touch:=InputEventScreenTouch.new();touch.position=point;touch.pressed=pressed;touch.index=0;get_viewport().push_input(touch,true)
		# Viewport injection does not run the OS mouse-from-touch adapter. Feed
		# its normal emulated mouse event through the same GUI hit-test path.
		var mouse:=InputEventMouseButton.new();mouse.position=point;mouse.global_position=point;mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=pressed;mouse.device=-1;get_viewport().push_input(mouse,true)
	await settle()

func inspect_screens() -> void:
	await inspect_design_input()
	GameState.day=20;GameState.difficulty="normal"
	game.result_growth_reviewed=true;game.result_growth_choice_applied=true
	game.last_growth_summary=result_rows(["slime","goblin","crumpled_map","river_frog","bridge_troll"])
	for row in game.last_growth_summary:
		row.merge({"bond_before":74,"bond_after":75,"bond_gain":1,"unlocked_memory_id":"bond_%s_rank_3"%row.monster_id},true)
	game.result_summary={"win":true,"growth_report":{"key":"damage","value":125.5},"metrics":{"facility_effects":{"recovery_healing":12345,"ward_damage_reduced":6789}}}
	game.growth_report_state={"day":20,"day1_damage":100}
	game._set_screen("result",false);await inspect("result_levels",null,true)
	ui_expect(game.ui_layer.find_child("ResultLevelUpCard_slime",true,false).size.y<=game.ui_layer.find_child("ResultGrowthScroll",true,false).size.y,"one level-up card fits the reading viewport")
	game.ui_layer.find_child("ResultDetailsButton",true,false).pressed.emit();await settle()
	await inspect("result_details")
	for row in game.last_growth_summary:
		var detail: Label=game.ui_layer.find_child("ResultDetail_"+str(row.monster_id),true,false)
		ui_expect(detail!=null and detail.text.contains(str(int(row.get("damage_dealt",0)))),"detailed record retains damage for "+str(row.monster_id))
	game.ui_layer.find_child("ResultDetailsClose",true,false).pressed.emit();await settle()
	game._toggle_result_level_cards();await inspect("result_levels_expanded")
	var scroll: ScrollContainer=game.ui_layer.find_child("ResultGrowthScroll",true,false)
	var bond_card: Control=game.ui_layer.find_child("ResultBondCard_slime",true,false)
	if bond_card!=null:scroll.scroll_vertical=roundi(bond_card.position.y)
	await inspect("result_bond",game.ui_layer,true)
	game._toggle_result_bond_cards();await inspect("result_bond_expanded")
	for day in [10,20,30]:
		GameState.day=day;game._set_screen("result",false);await inspect("growth_review_"+str(day),null,day==20)
	GameState.day=30
	for species in ["slime","goblin","crumpled_map"]:
		game.monster_roster[species].level=10;game.monster_roster[species].selected_traits=[]
		open_monster(species,"traits");await inspect("traits_"+species,null,species=="slime")
	var complete_roster: Dictionary=game.monster_roster.duplicate(true)
	var forms: Array=DataRegistry.evolution_rules.keys();forms.sort()
	var promoted:=0
	for form in forms:
		var rule: Dictionary=DataRegistry.evolution_rule(form)
		if not rule.has("behavior_id"):continue
		if quick and promoted>=2:break
		var species: String=rule.monster_id
		game.monster_roster=focused_roster(complete_roster,species)
		var options: Array=game._evolution_rules_for_monster(species)
		for index in options.size():
			if str(options[index].id)==form:game.management_scene.monster_ui.promotion_choice=index
		open_monster(species,"promotion")
		if promoted==0 and current_locale=="ko" and is_equal_approx(current_scale,1):
			await settle()
			var viewport_rect: Rect2=game.ui_layer.find_child("MonsterGrowthScroll",true,false).get_global_rect()
			var button_rect: Rect2=game.ui_layer.find_child("PromotionStatsToggle",true,false).get_global_rect()
			ui_expect(viewport_rect.grow(1).encloses(button_rect),"normal Korean promotion stats button is fully visible before scrolling "+str([viewport_rect,button_rect]))
		await inspect("promotion_choice_"+form,null,promoted==0)
		if promoted==0:
			game.ui_layer.find_child("PromotionStatsToggle",true,false).pressed.emit();await settle()
			ui_expect(game.ui_layer.find_child("PromotionStatChanges",true,false)!=null,"promotion stats expand through button")
			ui_expect(game.ui_layer.find_child("MonsterGrowthScroll",true,false).get_global_rect().grow(1).encloses(game.ui_layer.find_child("PromotionStatChanges",true,false).get_global_rect()),"expanded promotion stats are fully revealed")
			await inspect("promotion_stats_expanded")
			game.ui_layer.find_child("PromotionStatsToggle",true,false).pressed.emit();await settle()
		ui_expect(game.ui_layer.find_child("PromotionName",true,false).text==LanguageSettings.ui_text(str(rule.display_name)),"actual selected promotion branch "+form)
		var scene:=Stage6Promotion.new();game.ui_layer.add_child(scene)
		scene.setup(game,Stage6Promotion.from_rule(game,species,rule,game.management_scene.monster_portrait_path(species)))
		scene.stage.set_process(false);scene.advance(float(scene.packet.seconds)*.55)
		await inspect("promotion_scene_"+form,scene,promoted==0);scene.free();promoted+=1
	var ids: Array=DataRegistry.monsters.keys();ids.sort()
	for i in ids.size():
		if quick and i>=3:break
		var species: String=ids[i]
		game.monster_roster=focused_roster(complete_roster,species)
		var longest:=""
		for action in Bond.catalog.care.actions:
			var cue: String=Bond.care_response(game,species,action)
			if cue.length()>longest.length():longest=cue
		game.bond_care_state={"day":30,"used":1,"monster_id":species,"response":longest,"bond_amount":.5}
		open_monster(species,"care");await inspect("care_"+species,null,i==0)
		game.monster_roster[species].unlocked_memory_ids=["bond_%s_rank_4"%species]
		open_monster(species,"memory");await inspect("memory_"+species,null,i==0)
		if i==0:
			game.ui_layer.find_child("MemoryBondEffectsToggle",true,false).pressed.emit();await settle()
			ui_expect(game.ui_layer.find_child("MemoryBondEffects",true,false)!=null,"all bond effects expand through button")
			ui_expect(game.ui_layer.find_child("MonsterGrowthScroll",true,false).get_global_rect().grow(1).encloses(game.ui_layer.find_child("MemoryBondEffects",true,false).get_global_rect()),"expanded bond effects are fully revealed")
			await inspect("bond_effects_expanded")
			game.ui_layer.find_child("MemoryBondEffectsToggle",true,false).pressed.emit();await settle()
	game.monster_roster=complete_roster.duplicate(true)
	game.monster_roster.slime.personal_record=full_record()
	open_monster("slime","records");await inspect("personal_records",null,true)
	game.monster_roster.slime.unlocked_memory_ids=["bond_slime_rank_4"]
	game.current_screen="result";ui_expect(game._open_result_memory("slime","bond_slime_rank_4"),"memory opens actual dialogue");await settle()
	await inspect("memory_dialogue",null,true);await finish_memory()
	game.story_feature_enabled=false;game.onboarding_enabled=false;game.tutorial_gate_enabled=false
	game.onboarding_dialogue_queue.clear();game.story_director.cancel_active_scene()
	GameState.day=20
	game._set_screen("management",false)
	# This screen-only fixture owns all species, so suppress deferred recruitment.
	var prepared=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	if prepared!=null:prepared.monster_ui.unlock_all=true
	await settle()
	var map_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	ui_expect(map_view!=null,"actual management view "+game.current_screen)
	if map_view==null:return
	map_view.set_physics_process(false)
	await inspect("difficulty_badge",game.ui_layer.find_child("DifficultyBadge",true,false),true)
	await inspect_facility_levels(map_view)
	map_view.clear_context();map_view.placement=Facilities.initial(game,"F")
	map_view.state=preload("res://scripts/map_builder/ApprovedMapLayout.gd").read("F");map_view.render_map();await settle()
	await inspect_preview(map_view,"recovery_nest",Vector2i(8,0),"hospital")
	map_view.placement=Facilities.preview(map_view.placement,"recovery_nest",Vector2i(8,0))
	var watched: Vector2i=map_view.placement.influence.watchtower[0]
	for cell in map_view.placement.influence.watchtower:
		if Facilities.preview(map_view.placement,"sticky",cell).ok:watched=cell;break
	await inspect_preview(map_view,"sticky",watched,"watch_trap")
	var decoy:=Facilities.building(map_view.placement,"bait_treasure")
	var side: Vector2i=decoy.rect.position+Vector2i(-1,0)
	for candidate in map_view.placement.road_cells:
		if "decoy_spike" in Facilities.Effects.synergy_ids(map_view.placement,{},candidate,"spikes") and Facilities.preview(map_view.placement,"spikes",candidate).ok:side=candidate;break
	await inspect_preview(map_view,"spikes",side,"decoy_spike")
	game._set_screen("title",false);game.start_flow.open_difficulty()
	await inspect("difficulty_compare",game.ui_layer.find_child("DifficultySelection",true,false),true)
	game.start_flow.cancel_difficulty();GameState.difficulty="hard";game._set_screen("management",false)
	prepared=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	if prepared!=null:prepared.monster_ui.unlock_all=true
	game._open_settings_screen();await settle()
	await inspect("difficulty_settings",game.ui_layer.find_child("SettingsDifficultyLabel",true,false))
	preload("res://scripts/ui/DifficultyFeaturesUI.gd").confirm(game,"normal")
	await inspect("difficulty_lower",game.ui_layer.find_child("DifficultyLowerConfirmation",true,false),true)
	game.result_summary={"win":false,"difficulty_report":{"causes":[{"id":"selen_trainee_paladin","amount":999},{"id":"engineer","amount":888},{"id":"thief","amount":777}],"first_down":{"id":"crumpled_map","time":12.5},"missed":["explorer","shieldbearer","engineer","thief","selen_trainee_paladin","official_hero_leon"]}}
	game.last_growth_summary=[];GameState.day=20;game._set_screen("result",false)
	await inspect("defeat_retry",null,true)
	await inspect_preparation()
	for nickname in ["가나다라마바","WWWWWW"]:
		GameState.day=20;game.last_growth_summary=result_rows(["slime"])
		game.monster_roster.slime.nickname=nickname
		game.result_summary={"win":true};game._set_screen("result",false)
		await inspect("nickname_result_"+nickname)
		open_monster("slime","care");await inspect("nickname_monster_"+nickname)
	game.monster_roster.slime.nickname=""

func full_record() -> Dictionary:
	return {"joined_day":1,"days_together":29,"kills":9999,"blocked_damage":99999,"healing":99999,"mvp_count":29,"promotion_day":12,"growth_origin":{"day":1,"level":1},"best":{"damage":{"value":99999,"day":20},"kills":{"value":9999,"day":20},"healing":{"value":99999,"day":20},"blocked":{"value":99999,"day":20}}}

func inspect_facility_screens() -> void:
	GameState.day=20;GameState.difficulty="normal"
	game.story_director.cancel_active_scene();game.onboarding_dialogue_queue.clear()
	game._set_screen("management",false)
	var map_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	if map_view!=null:map_view.monster_ui.unlock_all=true
	await settle()
	ui_expect(map_view!=null,"facility management exists")
	if map_view!=null:await inspect_facility_levels(map_view)

func inspect_facility_levels(map_view: Node) -> void:
	map_view.placement=Facilities.initial(game,"D");map_view.placement.day=20
	map_view.state=preload("res://scripts/map_builder/ApprovedMapLayout.gd").read("D")
	map_view.render_map();await settle()
	for kind in ["barracks","recovery_nest","watchtower","ward_core","bait_treasure"]:
		var building: Dictionary=Facilities.building(map_view.placement,kind)
		ui_expect(not building.is_empty(),"facility coverage "+kind)
		if building.is_empty():continue
		for level in ([1] if quick else [1,2,3,4]):
			for row in map_view.placement.buildings:
				if row.id==building.id:row.level=level
			map_view.placement=Facilities.rebuild(map_view.placement)
			map_view.select_building(building.id);map_view.show_info("menu_upgrade")
			# The existing camera moves the complete facility/menu as one group.
			if map_view.context_tween!=null and map_view.context_tween.is_valid():map_view.context_tween.pause();map_view.context_tween.custom_step(1.0)
			await settle()
			ui_expect(map_view.info.is_visible_in_tree() and map_view.info.find_children("*","Label",true,false).size()>0,"visible nonempty facility upgrade "+kind+str(level))
			ui_expect(get_viewport().get_visible_rect().encloses(map_view.info.get_global_rect()),"facility panel stays on screen "+kind+str(level))
			if not map_view.info.is_visible_in_tree():write_json("res://tmp/stage6/ui/hidden_"+suite+"_"+kind+str(level)+".json",{"selected":map_view.selected_id,"scale":map_view.camera_scale,"context":map_view.context_layout,"center":str(map_view.context_center()),"radius":map_view.context_radius(),"screen":str(map_view.size),"blocked":str(map_view.ui_rects)})
			await inspect("facility_"+kind+"_"+str(level),map_view.info,kind=="barracks" and level==1)
	# The responsive panel retains the actual upgrade, inspection and close paths.
	for row in map_view.placement.buildings:
		if row.id=="barracks":row.level=1
	map_view.placement=Facilities.rebuild(map_view.placement)
	map_view.select_building("barracks");map_view.show_info("menu_upgrade");await settle()
	var confirm: Node=map_view.info.find_child("FacilityConfirmAction",true,false)
	ui_expect(confirm!=null and not confirm.disabled,"real upgrade action remains available")
	if confirm!=null and not confirm.disabled:
		confirm.pressed.emit();await settle()
		if map_view.context_tween!=null and map_view.context_tween.is_valid():map_view.context_tween.pause();map_view.context_tween.custom_step(1.0)
		ui_expect(Facilities.building(map_view.placement,"barracks").level==2,"real upgrade callback still applies level")
		await inspect("facility_info_after_upgrade",map_view.info)
	map_view.show_info("menu_dismantle_refund");await settle()
	if map_view.context_tween!=null and map_view.context_tween.is_valid():map_view.context_tween.pause();map_view.context_tween.custom_step(1.0)
	await inspect("facility_refund",map_view.info)
	var close: Node=map_view.info.find_child("CloseInfo",true,false)
	ui_expect(close!=null,"real facility close action exists")
	if close!=null:
		close.pressed.emit();await settle()
		ui_expect(map_view.info.get_child_count()==0 and map_view.panel_mode=="","facility close action clears panel")
	if "facilities=true" in OS.get_cmdline_user_args() and current_locale=="ko" and is_equal_approx(current_scale,1):
		var refund: Dictionary=Facilities.refund(Facilities.building(map_view.placement,"barracks"),map_view.placement)
		var wallet_before: Dictionary=map_view.placement.resources.duplicate()
		map_view.select_building("barracks");map_view.show_info("menu_dismantle_refund");await settle()
		var dismantle: Node=map_view.info.find_child("FacilityConfirmAction",true,false)
		ui_expect(dismantle!=null,"actual dismantle callback available")
		if dismantle!=null:
			dismantle.pressed.emit();await settle()
			ui_expect(Facilities.building(map_view.placement,"barracks").is_empty(),"actual dismantle removes selected facility")
			for key in refund:ui_expect(int(map_view.placement.resources[key])==int(wallet_before.get(key,0))+int(refund[key]),"actual UI refunds paid upgrades only "+str(key))

func focused_roster(complete: Dictionary, species: String) -> Dictionary:
	# Full-list text is checked in all trait/record/boundary screens. Rebuilding
	# that identical list for each of 32 forms adds no coverage to the form panel.
	var subset: Dictionary={}
	for id in ["slime","goblin","imp",species]:
		if complete.has(id):subset[id]=complete[id].duplicate(true)
	return subset

func inspect_preparation() -> void:
	GameState.day=29;game.last_growth_summary=[]
	game.result_summary={"win":true,"management_only":true}
	game._set_screen("result",false)
	await inspect("preparation_result")
	ui_expect(not game.ui_layer.find_child("ResultTrainingPreview",true,false).visible,"preparation-only hides redundant training guidance")
	ui_expect(game.ui_layer.find_child("ResultPreviewHeading",true,false)==null,"no overlapping duplicate preparation heading")

func inspect_selected_and_chrome() -> void:
	await inspect_preparation()
	GameState.day=30;GameState.difficulty="normal"
	open_monster("slime","care");await settle()
	game.management_scene.monster_ui.codex_id="slime"
	game.ui_layer.find_child("MonsterScope_codex",true,false).pressed.emit();await settle()
	selection_styles(game.ui_layer.find_child("MonsterRosterPanel",true,false))
	ui_expect(not game.ui_layer.find_child("MonsterBackButton",true,false).get_meta("design_primary",false),"codex exit remains secondary")
	game.ui_layer.find_child("MonsterScope_owned",true,false).pressed.emit();await settle()
	for species in ["slime","goblin","crumpled_map"]:
		game.monster_roster[species].selected_traits=[]
		open_monster(species,"traits")
		var traits=preload("res://scripts/systems/monsters/MonsterTraits.gd")
		var first: Dictionary=traits.choices(species,3)[0]
		ui_expect(game._choose_monster_trait(species,str(first.id)),"selected trait shown legally "+species)
		open_monster(species,"traits");await inspect("selected_traits_"+species)
	game.story_feature_enabled=false;game.onboarding_enabled=false;game.tutorial_gate_enabled=false
	game.onboarding_dialogue_queue.clear();game.story_director.cancel_active_scene()
	game._set_screen("management",false)
	var prepared: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	if prepared!=null:prepared.monster_ui.unlock_all=true
	await settle()
	var badge: Node=game.ui_layer.find_child("DifficultyBadge",true,false)
	ui_expect(badge!=null,"badge context exists")
	if badge!=null:await inspect("difficulty_badge_context",badge.get_parent())
	if prepared!=null:
		# Exercise only chrome visibility synchronously; no combat state advances.
		prepared.battle=Node.new();prepared._layout_campaign_buttons()
		ui_expect(not prepared.campaign_actions.visible and not prepared.ui_rects.has("campaign_actions"),"management action container and hit region hide during battle")
		prepared._process(0)
		if UISettings.is_mobile_input():ui_expect(prepared.mobile_actions.size.y<=144,"battle cancel does not retain the tall management phase panel")
		prepared.battle.free();prepared.battle=null;prepared.campaign_actions.show();prepared._layout_campaign_buttons()
	game._open_settings_screen();await settle()
	var setting: Node=game.ui_layer.find_child("SettingsDifficultyLabel",true,false)
	ui_expect(setting!=null,"settings difficulty context exists")
	if setting!=null:await inspect("difficulty_settings_context",setting.get_parent())
	var version: Node=game.ui_layer.find_child("SettingsInstalledVersionLabel",true,false)
	ui_expect(version!=null and version.text=="v"+str(ProjectSettings.get_setting("application/config/version","1.5.0")),"actual in-game installed version")
	game.monster_roster.slime.personal_record=full_record()
	open_monster("slime","records");await inspect("personal_records_populated")

	var previous_nickname: String=str(game.monster_roster.slime.get("nickname",""))
	for sample in ["말랑한방패곰","WWWWWW","中文名字六字"]:
		game.monster_roster.slime.nickname=sample
		for tab in ["care","traits","promotion","records"]:
			open_monster("slime",tab);await inspect("nickname_"+tab)
			var name_copy: Label=game.ui_layer.find_child("MonsterName",true,false)
			var hero: Control=game.ui_layer.find_child("MonsterHero",true,false)
			var bounds:=Rect2(name_copy.global_position-hero.global_position,name_copy.size)
			ui_expect(Rect2(Vector2(24,24),hero.size-Vector2(48,48)).grow(1).encloses(bounds),"maximum nickname retains 24 inset "+tab)
			ui_expect(name_copy.get_theme_font("font").get_string_size(sample,HORIZONTAL_ALIGNMENT_LEFT,-1,name_copy.get_theme_font_size("font_size")).x<=name_copy.size.x+1,"maximum nickname never splits a word "+tab)
	game.monster_roster.slime.nickname=previous_nickname

func inspect_preview(map_view: Node, kind: String, cell: Vector2i, expected: String) -> void:
	map_view.build_kind=kind;map_view.valid_build_cells.clear();map_view.hover_cell=Vector2i(-999,-999)
	map_view.update_preview(map_view.screen_cell(Vector2(cell)+Vector2(.5,.5)))
	ui_expect(map_view.preview.get("ok",false),"actual synergy preview placement "+expected)
	ui_expect(map_view.facility_preview.visible,"actual synergy preview visible "+expected)
	ui_expect(not map_view.status_text.visible,"placement warning is shown once in feedback band")
	ui_expect(expected in map_view.facility_preview.get_meta("facility_preview",{}).get("synergies",[]),"actual displayed synergy "+expected)
	await inspect("facility_synergy_"+expected,map_view.facility_preview,true)
	if UISettings.is_mobile_input():
		await touch_control(map_view.mobile_cancel)
		ui_expect(map_view.build_kind=="" and not map_view.facility_preview.visible,"mobile placement cancel responds through actual hit-test")
		ui_expect(map_view.phase_button.visible,"cancel restores existing phase action")
	else:map_view.cancel_build()
	ui_expect(map_view.status_text.visible,"placement cancellation restores normal status slot")

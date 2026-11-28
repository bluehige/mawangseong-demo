extends RefCounted
class_name UIKitTokens
## Style B. Logical pixels; UIFont remains the sole font-file/locale authority.
const BACKGROUND := Color("#0d0a14")
const PANEL := Color("#171221")
const PANEL_RAISED := Color("#1c1628")
const BORDER := Color("#635470")
const GRADIENT_TOP := Color("#8c682d")
const GRADIENT_BOTTOM := Color("#4c3413")
const PRIMARY_RIM := Color("#f2d48f")
const EMPHASIS_RIM := Color("#d8b674")
const DISABLED_BOTTOM := Color("#13101a")
const DISABLED_RIM := Color("#4c4257")
const DANGER_TOP := Color("#6d2944")
const DANGER_BOTTOM := Color("#2b1023")
const ACCENT := Color("#cfa968")
const HIGHLIGHT := Color("#ffe4a0")
const DANGER := Color("#e36b89")
const DISABLED := Color("#1f1b28")
const TEXT := Color("#fff4e8")
const TEXT_SECONDARY := Color("#d0bddc")
const TEXT_MUTED := Color("#a696b4")
const GOLD := Color("#ffd064")
const MANA := Color("#b876ff")
const FOOD := Color("#f8a46b")
const INFAMY := Color("#dfb4f7")
const HP := Color("#6ddf80")
const EXP := Color("#ac68ef")
const SHADOW := Color("#05030999")
const GLOW := Color("#d4aa5a44")
const RADIUS_SMALL := 8
const RADIUS := 12
const RADIUS_LARGE := 16
const RADIUS_COMPACT := 14
const RADIUS_TAB := 10
const RADIUS_DOCK := 14
const SPACE_UNIT := 4
const SPACE_SMALL := 12
const SPACE := 24
const SPACE_LARGE := 32
const PADDING := Vector2(18, 9)
const SHADOW_SIZE := 6
const SHADOW_OFFSET := Vector2(0, 3)
const GLOW_SIZE := 8
const TITLE_SIZE := 28
const BODY_SIZE := 18
const SUPPORT_SIZE := 15
const NUMBER_SIZE := 20
const BUTTON_SIZE := 19
const BUTTON_HEIGHT := 50
const TAB_HEIGHT := 48
const DOCK_HEIGHT := 96
const BATTLE_HEIGHT := 100
const RESOURCE_HEIGHT := 84
const BAR_HEIGHT := 14
const ICON_SIZE := 56
const ICON_SMALL := 40
const ICON_BUTTON_SIZE := 84
const PORTRAIT_SIZE := 240
const TOOLTIP_SIZE := 16
const TOOLTIP_WIDTH := 560
const TOUCH_SCALE := 1.15
const RESOURCE_COLORS := {"gold": GOLD, "mana": MANA, "food": FOOD, "infamy": INFAMY}
# Legacy palette aliases preserve existing screens until their U5 migration.
const LEGACY_INK := Color("#17121f")
const LEGACY_LINE := Color("#67546e")
const LEGACY_PAPER := Color("#f4eadc")
const LEGACY_MUTED := Color("#c0b2c6")
const LEGACY_GOLD := Color("#e8bd76")
# Scoped to the v1.4.0 revised workspaces; legacy theme sizes stay unchanged.
const DESIGN_FONTS := {"title":44,"key":28,"section":22,"body":19,"support":16}
const DESIGN_GOLD := Color("#edc981")
const DESIGN_PAPER := Color("#f4eadc")
const DESIGN_MUTED := Color("#b7a9c5")
const DESIGN_UP := Color("#85d6a0")
const DESIGN_DOWN := Color("#ed8b9e")
const DESIGN_INSET := 24
const DESIGN_GAP := 16
const DESIGN_RADIUS := 12

static func font_size(base: int, text_scale: float = 1.0, touch: bool = false) -> int:
	var minimum := 15 if base <= 16 else BODY_SIZE
	return ceili(maxi(minimum,base) * clampf(text_scale, 1.0, 1.3) * (TOUCH_SCALE if touch else 1.0))

static func geometry_scale(text_scale: float = 1.0, touch: bool = false) -> float:
	return maxf(1.0, text_scale) * (TOUCH_SCALE if touch else 1.0)

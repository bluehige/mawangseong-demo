extends RefCounted
## Capture-only helpers; the shipped game never calls these methods.
static func fit(image: Image) -> Image:
	# Permit the engine's one-pixel letterbox rounding, never a different aspect.
	if absf(image.get_width()*9.0-image.get_height()*16.0)>16.0:
		push_error("Capture requires a 16:9 viewport")
		return null
	var factor := minf(1.0,minf(960.0/image.get_width(),540.0/image.get_height()))
	image.resize(maxi(1,roundi(image.get_width()*factor)),maxi(1,roundi(image.get_height()*factor)),Image.INTERPOLATE_LANCZOS)
	return image

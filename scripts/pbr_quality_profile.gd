extends RefCounted
class_name TigerPBRQualityProfile
## Device-aware texture and rendering profile for TIGER CITY 3D.
## Cinematic is the visual target; Android selects memory-safe texture variants.

enum TextureTier { AUTO, K2, K4 }

static func resolve_texture_tier(requested: int = TextureTier.AUTO) -> int:
	if requested != TextureTier.AUTO:
		return requested
	if OS.has_feature("mobile") or OS.get_name() == "Android":
		return TextureTier.K2
	return TextureTier.K4

static func texture_variant_path(base_path: String, requested: int = TextureTier.AUTO) -> String:
	var tier := resolve_texture_tier(requested)
	var suffix := ".2k" if tier == TextureTier.K2 else ".4k"
	var extension := base_path.get_extension()
	var stem := base_path.trim_suffix("." + extension)
	var candidate := stem + suffix + "." + extension
	if ResourceLoader.exists(candidate):
		return candidate
	var alternate := stem + (".4k." if tier == TextureTier.K2 else ".2k.") + extension
	if ResourceLoader.exists(alternate):
		return alternate
	return base_path if ResourceLoader.exists(base_path) else ""

static func profile_name() -> String:
	return "Cinematic Adaptive 2K/4K"

static func recommended_shadow_atlas_size() -> int:
	return 4096 if not (OS.has_feature("mobile") or OS.get_name() == "Android") else 2048

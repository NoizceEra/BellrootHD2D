extends RefCounted
## The public browser and explicitly tagged standalone Windows export may
## play Chapters IV-V with ordinary earned progression. Untagged native/editor
## clients retain the exact legacy QA-flag gates. Never impersonate the web
## feature: storage, rendering and networking remain native.
const STANDALONE_FEATURE := "standalone_saga"

static func release_enabled(is_web:Variant=null,is_standalone:Variant=null)->bool:
	var web:bool=OS.has_feature("web") if is_web==null else bool(is_web)
	var standalone:bool=OS.has_feature(STANDALONE_FEATURE) if is_web==null and is_standalone==null else (is_standalone==true)
	return web or standalone

static func _args(args:Variant)->Array:
	return OS.get_cmdline_user_args() if args==null else args

## Charter/campaign session may exist at all (web, or native QA charter).
static func campaign_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return release_enabled(is_web) or "--qa-underroot-charter" in _args(args)

## Underroot route graph (routes.gd).
static func routes_enabled(is_web:Variant=null,args:Variant=null)->bool:
	if release_enabled(is_web):return true
	var a:=_args(args)
	return "--qa-underroot-charter" in a and "--qa-underroot-routes" in a

## Great Plains chapter (great_plains_story.gd); args-first to match its
## existing enabled(args) smoke contract.
static func plains_enabled(args:Variant=null,is_web:Variant=null)->bool:
	if release_enabled(is_web):return true
	var a:=_args(args)
	return ["--qa-underroot-charter","--qa-underroot-routes","--qa-great-plains"].all(func(v):return v in a)

## Regional creature/wardrobe/icon art sheets (enemy/look/arsenal/refuge).
static func art_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return release_enabled(is_web) or "--qa-underroot-routes" in _args(args)

## Deep-region foes + vault chamber encounter requirements.
static func deep_combat_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return release_enabled(is_web) or "--qa-underroot-deep-combat" in _args(args)

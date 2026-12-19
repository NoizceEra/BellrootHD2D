extends RefCounted
## C02 flip (owner decision 2026-12-18): the Chapters IV-V campaign
## (Underroot + Great Plains/Windgrass/exterior) is ON for the web build.
## Native builds keep the exact legacy QA-flag gates, so flagless native
## runs and smokes stay closed. This is the single policy predicate every
## campaign gate derives from; flipping web back off is the is_web term.
## is_web/args are injectable so smokes can assert the web branch without
## a web export (null = live platform/args).

static func _web(is_web:Variant)->bool:
	return OS.has_feature("web") if is_web==null else bool(is_web)

static func _args(args:Variant)->Array:
	return OS.get_cmdline_user_args() if args==null else args

## Charter/campaign session may exist at all (web, or native QA charter).
static func campaign_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return _web(is_web) or "--qa-underroot-charter" in _args(args)

## Underroot route graph (routes.gd).
static func routes_enabled(is_web:Variant=null,args:Variant=null)->bool:
	if _web(is_web):return true
	var a:=_args(args)
	return "--qa-underroot-charter" in a and "--qa-underroot-routes" in a

## Great Plains chapter (great_plains_story.gd); args-first to match its
## existing enabled(args) smoke contract.
static func plains_enabled(args:Variant=null,is_web:Variant=null)->bool:
	if _web(is_web):return true
	var a:=_args(args)
	return ["--qa-underroot-charter","--qa-underroot-routes","--qa-great-plains"].all(func(v):return v in a)

## Regional creature/wardrobe/icon art sheets (enemy/look/arsenal/refuge).
static func art_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return _web(is_web) or "--qa-underroot-routes" in _args(args)

## Deep-region foes + vault chamber encounter requirements.
static func deep_combat_enabled(is_web:Variant=null,args:Variant=null)->bool:
	return _web(is_web) or "--qa-underroot-deep-combat" in _args(args)

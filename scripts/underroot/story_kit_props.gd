extends RefCounted
## Places the Underroot story kit (#57, art/models/underroot_story,
## docs/UNDERROOT_STORY_KIT.md) and Great Plains story kit (#60,
## art/models/great_plains_story, docs/GREAT_PLAINS_STORY_KIT.md) in the
## authored local-coordinate regions (routes.gd / great_plains_region.gd /
## windgrass_region.gd). Pattern follows scripts/cloudgrove_story_props.gd:
## one MeshInstance3D per prop, vertex-colour shader material, no lights.
## Tall pieces north of the road (z < road) so they never hide it from the
## camera, low pieces south; roads, ports, NPC approaches and labels kept
## clear; colliders on landmarks only; scale 1.1-1.3. No save-format or
## gameplay authority. Glow is vertex colour, not emission.
const Env := preload("res://scripts/lebellia_environment.gd")

## Plan rows: [kit, kind, local x, local z, yaw, scale, collider half-extent
## (0 = none; arch feet collided individually via two rows' host offsets)].
## Underroot regions are 40x26 local (landing 40x22), road along z~0,
## ports at (+-16,0)/(0,+-10) per routes.gd PORTS.
const UNDERROOT_PLANS := {
	"underroot_landing": [
		["underroot_story", "chorling_warm_note_perch", -8.0, -7.8, 0.15, 1.15, 0.0],
		["underroot_story", "cream_gold_flower_planter", -8.0, 7.8, -0.2, 1.1, 0.0],
		# Underroot Brass kit (art/models/underroot_brass,
		# docs/UNDERROOT_BRASS_KIT.md) spread across its Chapter IV
		# regions below; muffled-bell post at the Landing east
		# junction (quiet junction per kit doc; Hushbell already
		# carries the story kit's same-named post). East port
		# (16,0) and roads clear.
		["underroot_brass", "hushbell_lantern_post", 16.8, -4.8, 0.0, 1.2, 0.0],
		# Underroot batch 2 kit (art/models/underroot_batch2,
		# docs/UNDERROOT_BATCH2_KIT.md): lean whisper-chain/cabal-hint
		# dressing spread <=2 per region in the remaining gaps;
		# roads, ports, authored sites/spawns and prior-kit props
		# kept clear (placement smoke asserts >=3.2 m from every
		# other placed row in-region). Colliders on landmarks only
		# (ear bench, chapter cairn; chalk gate + Chorling arch feet
		# only, walk-through open, never caged); shared vertex-colour
		# material, shadow off, 58 m cull, no new lights.
		["underroot_batch2", "frog_lumen_pond_stones", -15.0, -7.5, 0.1, 1.15, 0.0],
		["underroot_batch2", "rat_post_root_nook", 15.0, 7.5, -0.1, 1.15, 0.0],
		# Underroot batch 3 kit (art/models/underroot_batch3,
		# docs/UNDERROOT_BATCH3.md): lean lumen/brass root-cellar
		# dressing, <=2 per region in remaining gaps; roads, ports,
		# authored sites and prior-kit props kept clear (placement
		# smoke asserts >=3.2 m in-region). Colliders landmarks
		# only (arch + Chorling swing feet only, never caged);
		# shared vertex-colour material, shadow off, 58 m cull.
		["underroot_batch3", "lumen_cellar_lantern_steps", -15.0, 7.5, 0.1, 1.15, 0.9],
		["underroot_batch3", "brass_pipe_chime_rack", 8.0, -8.0, -0.1, 1.15, 0.0],
	],
	"underroot_refuge": [
		# South rest stop, clear of the glowcap row (z 8.7) and service paths.
		["underroot_story", "refuge_warm_lamp_set", 7.5, 6.6, -0.15, 1.2, 0.0],
		# Brass kit: warm-lamp table in the south rest stop west
		# (glowcap row z 8.7 clear), salamander machine bench east
		# of the archive service (10,-5), clear of the east port.
		["underroot_brass", "refuge_warm_lamp_table", -8.2, 6.8, 0.1, 1.15, 0.0],
		["underroot_brass", "salamander_machine_bench", 15.0, -6.5, -0.1, 1.15, 0.0],
		# Hollow Hand kit (art/models/hollow_hand,
		# docs/HOLLOW_HAND_KIT.md): Hob's workbench NW of the rest
		# hall (stonemender -16,-5 clear), lamp-tender's stool in
		# the gap between rest hall and provisions, salamander
		# warming stone SE of the south rest stop (glowcap row
		# z 8.7 and gardener clear). No colliders (kit doc).
		["hollow_hand", "hob_wickerby_workbench", -15.5, -9.3, 0.1, 1.15, 0.0],
		["hollow_hand", "lamp_tender_stool_lantern", -5.0, -7.5, -0.1, 1.15, 0.0],
		["hollow_hand", "salamander_warming_stone", 15.8, 7.0, 0.15, 1.15, 0.0],
		# Rootside Refuge kit (art/models/rootside_refuge,
		# docs/ROOTSIDE_REFUGE_KIT.md): Marl's furnished refuge
		# commons in its namesake region (40x26, road z +-2.1,
		# services x -10/0/10 z -5, glowcap rows z 8.7/9.5).
		# Bunk + warm-lamp sconce row on the north backdrop
		# (behind/between the service blocks, Hob's bench and
		# the lamp-tender's stool clear), Marl's tool wall +
		# mended cloak rack down the west wall (yaw pi/2,
		# stonemender -16,-5 and warden -12,4.8 clear), root
		# cellar shelves + lumen water barrel down the east
		# wall (yaw -pi/2, machine bench and warming stone
		# clear), and the lived-in south commons row against
		# the south wall: long table, soup hearth, salamander
		# rest mat (walk-over, south port (0,10) clear),
		# Preserve/Share choice table, blank notice pegboard
		# and the open Chorling warm perch. Roads, ports,
		# service points, NPC spots and existing story/brass/
		# hollow props kept clear; colliders on the south
		# landmark pieces only; shared vertex-colour material,
		# shadow off, no new lights (12 draw calls only while
		# the Refuge is streamed, C04.7/C04.8).
		["rootside_refuge", "refuge_bunk_bed", 15.5, -10.9, 0.0, 1.15, 0.0],
		["rootside_refuge", "warm_lamp_sconce_row", 5.0, -10.9, 0.0, 1.15, 0.0],
		["rootside_refuge", "marl_tool_wall", -17.8, -7.0, 1.5708, 1.15, 0.0],
		["rootside_refuge", "mended_cloak_rack", -17.8, 5.5, 1.5708, 1.15, 0.0],
		["rootside_refuge", "root_cellar_shelves", 17.8, -4.3, -1.5708, 1.15, 0.0],
		["rootside_refuge", "refuge_water_barrel_lumen", 17.8, 4.2, -1.5708, 1.15, 0.0],
		["rootside_refuge", "refuge_long_table", -12.0, 11.0, 0.0, 1.15, 0.9],
		["rootside_refuge", "refuge_soup_hearth", -6.0, 11.2, 0.0, 1.15, 0.9],
		["rootside_refuge", "salamander_rest_mat", -2.2, 11.45, 0.0, 1.15, 0.0],
		["rootside_refuge", "preserve_share_choice_table", 5.5, 11.2, 0.0, 1.15, 0.9],
		["rootside_refuge", "refuge_notice_pegboard_blank", 11.5, 11.2, 0.0, 1.15, 0.8],
		["rootside_refuge", "chorling_warm_perch_hearth", 16.8, 10.8, 0.0, 1.15, 0.0],
		["underroot_batch2", "chapter_light_root_cairn", -10.0, -9.5, 0.0, 1.2, 0.8],
		["underroot_batch3", "chorling_cellar_swing_perch", 11.0, 7.0, 0.1, 1.15, -1.0],
	],
	"underroot_hushbell": [
		# Between the north houses (x 4.6 and 13.9, z -7.2); chalk clue south
		# where a player lingers, clear of the moss verges' walking line.
		["underroot_story", "hushbell_lantern_post", 9.0, -4.2, 0.0, 1.2, 0.55],
		["underroot_story", "chalk_hand_switch", 12.0, 6.0, -0.25, 1.15, 0.6],
		# Hollow Hand kit: chalk switch post west of the first
		# house and unlit chalk lamp east of the last (the dark
		# ends of the lamp row), blank OFF notice board SW clear
		# of the memorial grove (z 7.4, x>=-15). No colliders.
		["hollow_hand", "chalk_hand_switch_post", -17.6, -6.0, 0.1, 1.2, 0.0],
		["hollow_hand", "chalk_hand_lamp_unlit", 17.7, -6.5, -0.1, 1.2, 0.0],
		["hollow_hand", "blank_off_notice_board", -17.3, 6.5, 0.1, 1.15, 0.0],
		["underroot_batch2", "moss_bell_root_chime", -8.0, -8.5, 0.1, 1.15, 0.0],
		["underroot_batch3", "moss_bell_cellar_niche", -8.0, 8.5, 0.1, 1.15, 0.0],
		["underroot_batch3", "ring_of_ears_cellar_arch", -4.5, -8.5, 0.0, 1.15, -1.0],
	],
	"underroot_accord": [
		# Silt table south-west of the authored accord table (0,5.8), clear of
		# Marl (-8,-3) / Rook (8,-3); salamander bench north-east of the houses.
		["underroot_story", "silt_accord_table", -6.5, 7.5, 0.2, 1.2, 0.0],
		["underroot_story", "salamander_workbench", 16.0, -4.5, -0.15, 1.15, 0.8],
		# Brass kit warm accents: cream-gold planter SW clear of
		# the silt table (-6.5,7.5) and trade port (-7,9), open
		# Chorling perch SE (arch feet collided, walk-through).
		["underroot_brass", "cream_gold_flower_planter", -14.5, 5.5, 0.15, 1.1, 0.0],
		["underroot_brass", "chorling_perch_brass_arch", 13.0, 7.5, 0.0, 1.15, -1.0],
		# Hollow Hand kit: OFF lever row NW of the west house,
		# chalk bucket + tools SE clear of the brass perch.
		# Collider on the lever row only (kit doc).
		["hollow_hand", "switch_lever_row", -17.0, -7.5, 0.1, 1.15, 0.9],
		["hollow_hand", "chalk_bucket_tools", 17.6, 7.0, -0.15, 1.1, 0.0],
		["underroot_batch2", "turtle_silt_rest_stones", -4.5, -8.5, -0.1, 1.15, 0.0],
		["underroot_batch2", "chalk_hand_root_gate", 5.0, 8.5, 0.0, 1.15, -1.0],
		["underroot_batch3", "chalk_hand_cellar_ladder", -11.0, -8.5, -0.1, 1.15, 0.0],
		["underroot_batch3", "lumen_bottle_cellar_crates", 11.0, -8.5, 0.1, 1.15, 0.9],
	],
	"underroot_lumenwater": [
		# North-west of the spring (0,-4); pools flank the south crossing.
		["underroot_story", "lumenwater_basin", -8.0, -6.0, 0.1, 1.2, 0.8],
		# Lumenwater Silt kit (art/models/lumenwater_silt,
		# docs/LUMENWATER_SILT_KIT.md): the Silt Accord / two-schools
		# scene in its namesake region (40x26, cross roads |x|<1.9,
		# |z|<1.85, spring (0,-4), south pools z 4..8.5). Accord
		# table + bench row + blank board NW, channel segment runs
		# west from the spring toward the basin, bucket row north
		# clear of the north port (0,-10), lectern pair east of the
		# spring facing the water, sample shelves + jar rack NE
		# work edge; south strip (clear of pools/sealed exit
		# (-7,10.7)): open Chorling perch SW, root pipe valve,
		# pool rim + small waterwheel SE. Field-note sites, enemy
		# spots, ports and roads kept clear; yaw ~0 keeps fronts
		# reading from the camera. Colliders on landmarks only
		# (board/shelves/pipe/pool/wheel); shared vertex-colour
		# shader material, shadow off, no new lights (12 draw
		# calls only while Lumenwater is streamed, C04.7/C04.8).
		["lumenwater_silt", "silt_accord_table", -14.5, -7.0, 0.1, 1.2, 0.0],
		["lumenwater_silt", "accord_bench_row", -14.5, -10.6, 0.0, 1.15, 0.0],
		["lumenwater_silt", "blank_argument_board", -9.0, -9.8, 0.0, 1.15, 0.9],
		["lumenwater_silt", "lumenwater_channel_segment", -4.5, -5.5, 0.05, 1.15, 0.0],
		["lumenwater_silt", "silt_bucket_row", 4.0, -10.0, -0.1, 1.15, 0.0],
		["lumenwater_silt", "two_schools_lectern_pair", 8.0, -4.5, 0.0, 1.2, 0.0],
		["lumenwater_silt", "silt_sample_shelves", 11.0, -9.3, 0.0, 1.15, 0.9],
		["lumenwater_silt", "lumen_jar_rack", 15.5, -9.3, 0.1, 1.15, 0.0],
		["lumenwater_silt", "chorling_open_perch_lumen", -17.0, 10.4, 0.15, 1.15, 0.0],
		["lumenwater_silt", "root_pipe_valve", -11.0, 10.4, 0.0, 1.15, 0.8],
		["lumenwater_silt", "lumen_pool_rim", 9.0, 10.4, 0.0, 1.2, 1.0],
		["lumenwater_silt", "underroot_waterwheel_small", 14.5, 10.3, 0.0, 1.15, 1.0],
		# Brass kit glow basin at Lumenwater's east edge, clear of
		# the jar rack (15.5,-9.3), root span (12,-2.5), enemy
		# spot (14,-4) and east port (16,0).
		["underroot_brass", "lumenwater_glow_basin", 16.5, -6.5, 0.0, 1.2, 0.9],
		["underroot_batch2", "glowcap_tea_cart", -16.0, 4.5, 0.1, 1.15, 0.0],
		["underroot_batch3", "salamander_warm_cellar_kettle", 17.0, 4.5, -0.1, 1.15, 0.0],
	],
	"underroot_archive": [
		# Shelf west of the machine gallery pillars (x -12..12, z -7); root lift
		# beside the sealed "Cloudgrove — uncharted root lift" exit (-7,10.7),
		# against the south wall so it stays off the road/camera line.
		["underroot_story", "brass_archive_shelf", -16.0, -6.0, 0.1, 1.2, 0.9],
		["underroot_story", "root_lift_platform", -12.5, 8.5, 0.0, 1.2, 1.0],
		# Brass kit: core cradle NE of the machine gallery
		# (pillars x -12..12, z -7; gear (0,-6.5)), chalk-hand
		# switch panel south of the gallery row west, root pipe
		# valve wheel SE clear of salvage (8,5) and east port.
		["underroot_brass", "brass_archive_core_cradle", 15.5, -5.5, 0.1, 1.2, 0.0],
		["underroot_brass", "chalk_hand_switch_panel", -9.0, -4.6, 0.0, 1.15, 0.6],
		["underroot_brass", "root_pipe_valve_wheel", 14.5, 6.0, -0.1, 1.15, 0.0],
		# Hollow Hand kit: dark switch machine NE clear of the
		# brass cradle (15.5,-5.5) and gallery pillars, hand
		# hollow panel SW clear of the west port and root lift.
		# Colliders on both landmarks (kit doc).
		["hollow_hand", "dark_switch_machine", 17.3, -9.8, -0.1, 1.15, 0.95],
		["hollow_hand", "hand_hollow_wall_panel", -17.2, 5.5, 0.1, 1.15, 0.95],
		["underroot_batch2", "salamander_warm_pipe_perch", -16.0, -10.3, 0.0, 1.15, 0.0],
		["underroot_batch2", "owl_root_letter_stand", 4.5, 8.5, -0.1, 1.15, 0.0],
		["underroot_batch3", "root_cellar_tool_peg_rack", -4.0, 8.5, 0.1, 1.15, 0.9],
	],
	"underroot_annex": [
		# West of the index shelves, clear of the western exit port (-16,0).
		["underroot_story", "brass_archive_shelf", -16.5, -4.5, -0.1, 1.15, 0.9],
		# Brass kit shelf arch in the SW index chamber, clear of
		# the west port (-16,0) and south shelf row (z 9.2).
		["underroot_brass", "brass_archive_shelf_arch", -16.0, 6.5, 0.0, 1.2, 0.9],
		# Hollow Hand kit: coiled cable spool (unplugged) SE,
		# clear of the south shelf row (z 9.2) and east port.
		["hollow_hand", "coiled_cable_spool", 17.5, 5.5, 0.15, 1.15, 0.9],
		["underroot_batch2", "ear_ring_listening_bench", 5.0, 7.5, 0.0, 1.15, 0.8],
		["underroot_batch3", "brass_lumen_cistern", -5.0, -8.5, 0.1, 1.15, 0.9],
		["underroot_batch3", "root_cellar_preserve_bins", 16.0, -8.5, -0.1, 1.15, 0.9],
	],
	"underroot_vault": [
		# Lantern arch in the north chamber between the partition walls
		# (x +-6), clear of listen (-10,-4) / relay (0,-4) sites and rest
		# shelter (-15,-6); walk-through kept open, feet collided only.
		["underroot_story", "lantern_vault_cluster", 0.0, -8.5, 0.0, 1.25, -1.0],
		["underroot_story", "refuge_warm_lamp_set", 3.0, 8.5, 0.2, 1.15, 0.0],
		["underroot_story", "chorling_warm_note_perch", 16.0, 8.0, -0.15, 1.15, 0.0],
		# Brass kit: lantern row SW chamber (arch feet collided,
		# walk-through; spawn (-12,5) clear), promise plinth NE
		# clear of custodian spawn (12,-4) and the north cluster.
		["underroot_brass", "lantern_vault_lantern_row", -12.0, 8.5, 0.0, 1.2, -1.0],
		["underroot_brass", "lantern_vault_promise_plinth", 12.0, -8.5, 0.0, 1.15, 0.0],
		# Hollow Hand kit: open chalk-dusted Chorling perch NW,
		# clear of the rest shelter (-15,-6) and listen site;
		# warm lamp lit, never caged, no collider.
		["hollow_hand", "chorling_open_perch_chalk", -17.0, -9.5, 0.1, 1.15, 0.0],
		["underroot_batch2", "chorling_root_arch_perch", -16.0, 8.5, 0.1, 1.15, -1.0],
		["underroot_batch2", "fox_root_trail_marker", 16.0, -8.5, -0.1, 1.15, 0.0],
		["underroot_batch3", "chapter_light_brass_lantern_stand", -8.0, -8.5, 0.0, 1.15, 0.9],
	],
}

## Great Plains (88x56, road winding along z~0, fox camp ~(-18,14), owl
## lookout ~(0,-15), outer watch ~(14,13), milestone ~(28,1)) and Windgrass
## Reach (100x60, eastern waystation ~(28,13), courier station ~(-22,14),
## owl tower ~(4,-16.5)). No finale bridge region exists yet, so the bridge
## segment + lantern pair stand at the Windgrass eastern-horizon road end
## (label at (45,0)) as the bridge approach, road kept clear between them.
const PLAINS_PLANS := {
	"great_plains": [
		["great_plains_story", "outer_watch_post", 21.0, -10.0, -0.1, 1.2, 0.9],
		["great_plains_story", "fox_scout_cairn", -24.0, 10.0, 0.2, 1.15, 0.0],
		["great_plains_story", "wind_ribbon_pole", -30.0, -10.0, 0.0, 1.2, 0.55],
		["great_plains_story", "horizon_tree_silhouette", 38.0, -21.0, 0.1, 1.3, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", -34.0, 8.0, 0.3, 1.15, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", -4.0, -9.0, -0.2, 1.1, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", 8.0, 9.0, 0.15, 1.2, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", 34.0, 7.0, -0.3, 1.1, 0.0],
		# Plains Outer Watch kit (art/models/plains_outerwatch,
		# docs/PLAINS_OUTERWATCH_KIT.md): the fox watch-post scene in
		# its namesake region (Windgrass already carries the eastern
		# waystation camp). Watch arch spans the road at the west
		# approach (yaw pi/2, feet collided only, walk-through open;
		# arrival (-39,0) clear), answering lanterns + fox waymarker
		# on the verges, bench shelter + fire ring + Sedge's shrine +
		# Chorling perch as the SW rest camp west of the fox tents,
		# streamer pole on the north verge, tuft cluster low south,
		# bridge segment + rail pylon at the NE bridgehead clear of
		# the bridge-defence prompt (38,-16), horizon other-tree on
		# the east skyline clear of the east gate (39,0). Road
		# polyline, NPC/prompt spots, camps, rooms and hills kept
		# clear; yaw ~0 (arch excepted) keeps streamers blowing +X.
		# Colliders on landmarks only; shared vertex-colour shader
		# material, shadow off, no new lights (12 draw calls only
		# while Great Plains is streamed, C04.7/C04.8).
		["plains_outerwatch", "outer_watch_post_arch", -35.5, 1.0, 1.5708, 1.2, -1.0],
		["plains_outerwatch", "answering_lantern_pair_posts", -33.0, -7.0, 0.0, 1.15, 0.0],
		["plains_outerwatch", "fox_scout_waymarker", -28.5, 9.5, 0.1, 1.15, 0.0],
		["plains_outerwatch", "waystation_bench_shelter", -36.0, 14.5, 0.0, 1.2, 1.2],
		["plains_outerwatch", "traveller_rest_fire_ring", -31.0, 15.5, 0.1, 1.15, 0.0],
		["plains_outerwatch", "sedges_lantern_shrine", -26.0, 15.0, 0.0, 1.2, 0.8],
		["plains_outerwatch", "chorling_perch_windgrass_arch", -22.0, 19.0, 0.0, 1.15, -1.0],
		["plains_outerwatch", "windgrass_streamer_pole", -12.0, -7.0, 0.0, 1.2, 0.55],
		["plains_outerwatch", "windgrass_reach_tuft_cluster", 4.0, 14.0, 0.2, 1.15, 0.0],
		["plains_outerwatch", "ancient_bridge_segment_arch", 33.0, -14.0, 0.0, 1.2, 1.4],
		["plains_outerwatch", "ancient_bridge_rail_pylon", 28.5, -13.5, 0.0, 1.15, 0.9],
		["plains_outerwatch", "horizon_other_tree_silhouette", 40.0, -12.0, 0.1, 1.3, 0.0],
		# Open Sky Bridge kit (art/models/open_sky_bridge,
		# docs/OPEN_SKY_BRIDGE_KIT.md): Chapter V finale bridge
		# defence dressing at the east bridgehead (prompt 38,-16
		# kept clear). Wide deck segment east along the north
		# skyline with answering-lantern pylon at its west gate,
		# rail lantern post on its south-west edge and the dawn
		# beacon at the far east end; horizon other-trees +
		# floating islet as north-edge background dressing. The
		# three ally standards (Quiet Chorus / Hollow Hand /
		# Court of Listeners) group on the south-east muster
		# green with the open Chorling perch behind them, planter
		# barricade west and bell-defence chime frame east as
		# the cozy defence line. Road, east gate (39,0),
		# milestone, Sable, lantern keeper, fox trail worker,
		# market stalls, hills and existing bridgehead props
		# kept clear; deck walk-over (no centre collider),
		# colliders on landmarks only (pylon, standards,
		# planter, chime frame, beacon); shared vertex-colour
		# shader material, shadow off, 58 m cull, no new lights
		# (12 draw calls only while Great Plains is streamed,
		# C04.7/C04.8). Yaw ~0 keeps banner emblems, lanterns
		# and beacon pennants reading from the authored camera
		# (2.5D diorama silhouettes).
		["open_sky_bridge", "ancient_bridge_deck_wide", 38.0, -22.5, 0.0, 1.2, 0.0],
		["open_sky_bridge", "bridge_pylon_answering_lantern", 30.5, -20.5, 0.1, 1.2, 0.9],
		["open_sky_bridge", "bridge_rail_lantern_post", 31.5, -17.0, -0.1, 1.15, 0.0],
		["open_sky_bridge", "ally_standard_quiet_chorus", 25.0, 10.5, 0.05, 1.15, 0.7],
		["open_sky_bridge", "ally_standard_hollow_hand", 29.0, 11.5, 0.0, 1.15, 0.7],
		["open_sky_bridge", "ally_standard_court_listeners", 33.0, 10.5, -0.05, 1.15, 0.7],
		["open_sky_bridge", "planter_barricade", 23.5, 16.0, 0.1, 1.2, 1.1],
		["open_sky_bridge", "bell_defence_chime_frame", 40.0, 14.5, -0.1, 1.2, 1.1],
		["open_sky_bridge", "horizon_other_tree_cluster", 14.0, -24.5, 0.1, 1.3, 0.0],
		["open_sky_bridge", "floating_realm_islet", 25.0, -25.0, -0.15, 1.25, 0.0],
		["open_sky_bridge", "dawn_light_beacon", 42.0, -19.0, 0.0, 1.2, 1.0],
		["open_sky_bridge", "chorling_open_perch_lights", 30.0, 18.5, 0.15, 1.15, 0.0],
		# Great Plains batch 2 kit (art/models/great_plains_batch2,
		# docs/GREAT_PLAINS_BATCH2.md), Great Plains half: chapter
		# lantern tall on the north verge east of the owl lookout
		# (route archive (12,-10), owl liaison (0,-8) clear); cabal
		# trio + bread oven + open Chorling ring along the quiet
		# south perimeter row (fox camp, SW rest camp, ally
		# standards and hills clear). Windgrass half below carries
		# the whisper chain. Road polyline, NPC/prompt spots,
		# camps, rooms and existing props kept clear; yaw ~0 keeps
		# streamers blowing +X. Colliders on landmarks only;
		# shared vertex-colour material, shadow off, 58 m cull,
		# no new lights (6 draw calls only while Great Plains is
		# streamed, C04.7/C04.8).
		["great_plains_batch2", "plains_chapter_lantern", 4.0, -11.0, 0.0, 1.2, 0.9],
		["great_plains_batch2", "moss_bell_roadside_shrine", -34.0, 22.5, 0.05, 1.15, 0.9],
		["great_plains_batch2", "chalk_hand_road_marker", -24.0, 23.0, -0.05, 1.15, 0.8],
		["great_plains_batch2", "waystation_bread_oven", -14.0, 23.5, 0.0, 1.15, 0.9],
		["great_plains_batch2", "chorling_open_wind_ring", 2.0, 23.5, 0.1, 1.15, 0.0],
		["great_plains_batch2", "ring_of_ears_milestone", 18.0, 23.5, -0.05, 1.15, 0.8],
	],
	"windgrass": [
		["great_plains_story", "waystation_lantern_shrine", 21.0, 11.0, 0.1, 1.2, 0.8],
		["great_plains_story", "waystation_supply_cache", 35.0, 11.0, -0.15, 1.15, 0.9],
		["great_plains_story", "road_home_signpost", 24.0, -5.5, 0.0, 1.2, 0.6],
		["great_plains_story", "chorling_road_friend_perch", 22.0, 18.0, 0.2, 1.15, 0.0],
		["great_plains_story", "ancient_bridge_segment", 42.0, -9.0, 0.0, 1.25, 1.6],
		["great_plains_story", "bridge_lantern_pair", 42.0, 7.5, 0.0, 1.2, 0.0],
		["great_plains_story", "wind_ribbon_pole", -40.0, -9.0, 0.1, 1.15, 0.55],
		["great_plains_story", "fox_scout_cairn", -30.0, 9.0, -0.2, 1.1, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", -36.0, -8.0, 0.25, 1.15, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", -8.0, 8.0, -0.15, 1.1, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", 12.0, 10.0, 0.2, 1.2, 0.0],
		["great_plains_story", "windgrass_tuft_cluster", 14.0, -8.0, -0.25, 1.1, 0.0],
		# Eastern Waystation kit (art/models/eastern_waystation,
		# docs/EASTERN_WAYSTATION_KIT.md): tended traveller's stop on
		# the SE terrace south of the platform (28,13), arc opening
		# north to road/platform. Sedge's shrine post + blank note
		# board are the lit focal pair west, offset clear of the
		# existing shrine interact ring (21,11, r2.2) and road-friend
		# perch (22,18); shelter/hearth/bench/trough/supplies camp
		# centre-east, clear of the supply cache (35,11); Chorling
		# arch + open perch south edge; streamer poles east edge,
		# fox totem + route cairn mark the route east on the north
		# roadside, clear of road (z~-1..2), bridge segment (42,-9),
		# lantern pair (42,7.5) and horizon label (45,0). Automaton
		# (28,5), roadwork site (25,-3) and service lantern (37,4)
		# stay clear; yaw ~0 keeps streamers blowing +X. Colliders
		# on landmarks only, arch feet only; shared vertex-colour
		# material, shadow off, no new lights (12 draw calls only
		# while Windgrass is streamed, C04.7/C04.8).
		["eastern_waystation", "sedge_lantern_shrine_post", 17.5, 14.5, 0.1, 1.2, 0.8],
		["eastern_waystation", "blank_note_board", 16.5, 19.5, -0.1, 1.15, 0.9],
		["eastern_waystation", "chorling_carry_home_arch", 20.0, 24.5, 0.0, 1.2, -1.0],
		["eastern_waystation", "chorling_open_perch_waystation", 24.5, 26.0, 0.15, 1.15, 0.0],
		["eastern_waystation", "waystation_shelter", 29.0, 22.5, -0.05, 1.25, 1.2],
		["eastern_waystation", "kettle_hearth_ring", 33.5, 20.0, 0.1, 1.15, 0.0],
		["eastern_waystation", "traveller_bench_blanket", 33.0, 24.5, -0.15, 1.15, 0.0],
		["eastern_waystation", "water_trough_bucket", 37.5, 22.0, 0.05, 1.15, 0.0],
		["eastern_waystation", "supply_crate_stack", 39.0, 17.0, -0.1, 1.2, 0.9],
		["eastern_waystation", "windgrass_streamer_poles", 45.0, 18.0, 0.0, 1.2, 0.0],
		["eastern_waystation", "fox_waymarker_totem", 39.5, -5.5, 0.1, 1.2, 0.0],
		["eastern_waystation", "route_cairn", 45.0, -5.2, -0.1, 1.2, 0.9],
		# Great Plains batch 2 kit, Windgrass half: the whole
		# chain of whispers as roadside neighbours in the quiet
		# west/central gaps — frog pond, turtle shade and owl
		# perch on the north verge (owl tower (4,-16.5), signpost
		# and roadwork clear), rat courier cart, salamander bench
		# and fox picnic on the south-west/central grass (courier
		# station (-22,14), eastern terrace and shrine ring
		# clear). Road band z~-2..2 kept clear; yaw ~0 keeps
		# streamers blowing +X. No colliders (walk-through
		# dressing); shared vertex-colour material, shadow off,
		# 58 m cull, no new lights (6 draw calls only while
		# Windgrass is streamed, C04.7/C04.8).
		["great_plains_batch2", "frog_whisper_pond_stones", -28.0, -12.5, 0.1, 1.15, 0.0],
		["great_plains_batch2", "turtle_waystation_shade", -4.0, -13.5, -0.05, 1.15, 0.0],
		["great_plains_batch2", "owl_whisper_lookout_perch", 18.0, -14.5, 0.0, 1.15, 0.0],
		["great_plains_batch2", "rat_courier_cart", -36.0, 13.0, -0.1, 1.15, 0.0],
		["great_plains_batch2", "salamander_warm_stone_bench", -12.0, 17.0, 0.05, 1.15, 0.0],
		["great_plains_batch2", "fox_roadside_picnic", 6.0, 19.5, -0.1, 1.15, 0.0],
	],
}

## Far shapes on the skyline: unseen until the story has ended.
const BEYOND := ["horizon_tree_silhouette", "horizon_other_tree_silhouette", "horizon_other_tree_cluster", "floating_realm_islet"]
static var beyond_in_sight := false

static func dress_underroot(parent: Node3D, region_id: String, _lite: bool) -> void:
	_dress(parent, UNDERROOT_PLANS.get(region_id, []), "UnderrootStoryProps")

static func dress_plains(parent: Node3D, region_id: String, _lite: bool) -> void:
	_dress(parent, PLAINS_PLANS.get(region_id, []), "GreatPlainsStoryProps")

static func _dress(parent: Node3D, plan: Array, host_name: String) -> void:
	if plan.is_empty():
		return
	var host := Node3D.new()
	host.name = host_name
	host.set_meta("story_kit_props", true)
	parent.add_child(host)
	if Env.material == null:
		Env.material = ShaderMaterial.new()
		Env.material.shader = Env.SHADER
	for row in plan:
		var path: String = "res://art/models/" + row[0] + "/" + row[1] + ".glb"
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var inst := scene.instantiate()
		var mi := _first_mesh(inst)
		if mi == null:
			inst.free()
			continue
		var node := MeshInstance3D.new()
		node.name = "Story_" + row[1]
		node.mesh = mi.mesh
		node.material_override = Env.material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Draw-call ratchet: same 58 m range cull as scenery.landmark /
		# lebellia_environment.prop; story props are local dressing and
		# must not draw from across the map.
		node.visibility_range_end = 58.0
		node.visibility_range_end_margin = 6.0
		node.position = Vector3(row[2], 0.0, row[3])
		node.rotation.y = row[4]
		node.scale = Vector3.ONE * row[5]
		node.set_meta("story_kit_kind", row[1])
		if row[1] in BEYOND:
			node.add_to_group("beyond_the_ending")
			node.visible = beyond_in_sight
		host.add_child(node)
		inst.free()
		var block: float = row[6]
		if block > 0.0:
			_collider(host, node.position, Vector3(block * 2.0, 2.0, block * 2.0))
		elif block < 0.0:
			# Arch: collide the two feet only, walk-through stays open.
			# Feet offset rotates with yaw so a road-spanning arch
			# (yaw pi/2) collides its posts, not the road centre.
			for side in [-1.0, 1.0]:
				var foot := Vector3(side * 1.35 * row[5], 0.0, 0.0) \
					.rotated(Vector3.UP, row[4])
				_collider(host, node.position + foot, Vector3(0.6, 2.0, 0.6))

static func _collider(host: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at + Vector3.UP * size.y * 0.5
	var shape := BoxShape3D.new()
	shape.size = size
	var hit := CollisionShape3D.new()
	hit.shape = shape
	body.add_child(hit)
	host.add_child(body)

static func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := _first_mesh(c)
		if m != null:
			return m
	return null

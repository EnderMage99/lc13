// The Grand Magasin's crafting and uptie materials: two basic ones and one for each region. They stack up to 10,
// and the sprite shows a single item, a few from 3, and a heap from 5.
//
// Materials come in rarities, shown by the color of their outline. Golden is the tier above Legendary, mostly for
// unlocking an outfit's potential, and only the regional materials reach it. Every material also remembers the season
// it dropped in. Stacks only merge when both are the same material, rarity and season.

#define GMS_RARITY_COMMON 1
#define GMS_RARITY_UNCOMMON 2
#define GMS_RARITY_RARE 3
#define GMS_RARITY_EPIC 4
#define GMS_RARITY_LEGENDARY 5
#define GMS_RARITY_GOLDEN 6

/obj/item/stack/gms_material
	name = "material"
	singular_name = "material"
	icon = 'icons/GMS-Temp/items/gms_materials.dmi'
	max_amount = 10
	novariants = FALSE
	w_class = WEIGHT_CLASS_TINY
	full_w_class = WEIGHT_CLASS_SMALL
	/// One of the GMS_RARITY_ defines.
	var/rarity = GMS_RARITY_COMMON
	/// The highest rarity this material comes in.
	var/max_rarity = GMS_RARITY_LEGENDARY
	/// The season it dropped in, counting from 1.
	var/season = 1

// The rarity and season have to be set before the parent runs, since that is where a new stack merges into one on its tile.
/obj/item/stack/gms_material/Initialize(mapload, new_amount, merge = TRUE, list/mat_override = null, mat_amt = 1, new_rarity, new_season)
	if(new_rarity)
		rarity = new_rarity
	rarity = clamp(rarity, GMS_RARITY_COMMON, max_rarity)
	if(new_season)
		season = new_season
	// Split off anything over the limit here, as the parent's own overflow stacks would lose the rarity and season.
	if(isnull(new_amount))
		new_amount = amount
	while(new_amount > max_amount)
		new_amount -= max_amount
		new type(loc, max_amount, FALSE, null, 1, rarity, season)
	. = ..(mapload, new_amount, merge, mat_override, mat_amt)
	UpdateRarity()

/// Puts the rarity in the stack's name and on its outline.
/obj/item/stack/gms_material/proc/UpdateRarity()
	rarity = clamp(rarity, GMS_RARITY_COMMON, max_rarity)
	name = "[RarityName()] [initial(name)]"
	AddComponent(/datum/component/gms_outline, RarityColor())

/obj/item/stack/gms_material/proc/RarityName()
	var/static/list/names = list("common", "uncommon", "rare", "epic", "legendary", "golden")
	return names[rarity]

/obj/item/stack/gms_material/proc/RarityColor()
	var/static/list/colors = list("#aeb2bf", "#5cc46e", "#3f7fe6", "#a868ea", "#ff1f3d", "#ffd24a")
	return colors[rarity]

/obj/item/stack/gms_material/examine(mob/user)
	. = ..()
	var/static/list/seasons = list("first", "second", "third", "fourth", "fifth")
	. += "Of the [(season >= 1 && season <= length(seasons)) ? seasons[season] : "[season]th"] season."
	. += "Rarity: <span style='color:[RarityColor()]'><b>[capitalize(RarityName())]</b></span>"

/obj/item/stack/gms_material/vv_edit_var(vname, vval)
	. = ..()
	if(vname == NAMEOF(src, rarity))
		UpdateRarity()

/obj/item/stack/gms_material/can_merge(obj/item/stack/check)
	if(!check || check.type != type)
		return FALSE
	var/obj/item/stack/gms_material/other = check
	if(other.rarity != rarity || other.season != season)
		return FALSE
	return ..()

// merge() checks nothing by itself, so refuse here too, whoever calls it.
/obj/item/stack/gms_material/merge(obj/item/stack/S, limit)
	if(!can_merge(S))
		return
	return ..()

// The same as the parent, but the new stack is given this one's rarity and season as it is made.
/obj/item/stack/gms_material/split_stack(mob/user, amount)
	if(!use(amount, TRUE, FALSE))
		return null
	var/obj/item/stack/gms_material/split = new type(user ? user : drop_location(), amount, FALSE, null, 1, rarity, season)
	. = split
	if(user)
		if(!user.put_in_hands(split, merge_stacks = FALSE))
			split.forceMove(user.drop_location())
	zero_amount()

/obj/item/stack/gms_material/update_icon_state()
	// Not calling the parent, which picks its sprites by thirds of max_amount.
	var/base = initial(icon_state)
	if(amount >= 5)
		icon_state = "[base]_5"
	else if(amount >= 3)
		icon_state = "[base]_3"
	else
		icon_state = base

/// Draws a colored outline round whatever it is on. Adding it again changes the color.
/datum/component/gms_outline
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/color

/datum/component/gms_outline/Initialize(new_color)
	if(!ismovable(parent))
		return COMPONENT_INCOMPATIBLE
	color = new_color

/datum/component/gms_outline/RegisterWithParent()
	Draw()

/datum/component/gms_outline/InheritComponent(datum/component/gms_outline/new_outline, i_am_original, new_color)
	color = new_color
	Draw()

/datum/component/gms_outline/UnregisterFromParent()
	var/atom/movable/outlined = parent
	outlined.remove_filter("gms_outline")

/datum/component/gms_outline/proc/Draw()
	var/atom/movable/outlined = parent
	outlined.add_filter("gms_outline", 2, list("type" = "outline", "color" = color, "size" = 1))

// Basic materials, dropped everywhere. They go up to Legendary.

/obj/item/stack/gms_material/loose_thread
	name = "loose thread"
	singular_name = "coil of loose thread"
	desc = "Thread and cloth scraps."
	icon_state = "loose_thread"

/obj/item/stack/gms_material/bent_fittings
	name = "bent fittings"
	singular_name = "bent fitting"
	desc = "Buttons, clasps, rivets and blades."
	icon_state = "bent_fittings"

// Regional materials, which also come Golden.

/obj/item/stack/gms_material/selvedge_denim
	name = "selvedge denim"
	singular_name = "strip of selvedge denim"
	desc = "Stiff, tightly woven denim."
	icon_state = "selvedge_denim"
	max_rarity = GMS_RARITY_GOLDEN

/obj/item/stack/gms_material/scrap_leather
	name = "scrap leather"
	singular_name = "scrap of leather"
	desc = "Torn offcuts of hide."
	icon_state = "scrap_leather"
	max_rarity = GMS_RARITY_GOLDEN

/obj/item/stack/gms_material/organ_felt
	name = "organ felt"
	singular_name = "pad of organ felt"
	desc = "A thick felt pad from inside the organs."
	icon_state = "organ_felt"
	max_rarity = GMS_RARITY_GOLDEN

/obj/item/stack/gms_material/butchers_twine
	name = "butcher's twine"
	singular_name = "ball of butcher's twine"
	desc = "Stained cord for trussing meat."
	icon_state = "butchers_twine"
	max_rarity = GMS_RARITY_GOLDEN

/obj/item/stack/gms_material/machine_yarn
	name = "machine yarn"
	singular_name = "spool of machine yarn"
	desc = "A tight spool wound by the thread machines."
	icon_state = "machine_yarn"
	max_rarity = GMS_RARITY_GOLDEN

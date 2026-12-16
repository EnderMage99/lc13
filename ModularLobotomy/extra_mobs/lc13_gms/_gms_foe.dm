// Base for the foes that live in the Grand Magasin Sisyphe. They share a side and leave their husk behind.
// A foe with a kill sequence plays it out over a human it kills, riding inside the body until it is over.
/mob/living/simple_animal/hostile/gms_foe
	name = "shop foe"
	desc = "Something from the shelves of the Grand Magasin that should not be moving."
	faction = list("gms_foe")
	gender = NEUTER
	stat_attack = HARD_CRIT
	robust_searching = TRUE
	// As with abnormalities, so nobody can swap places with them on help intent, or shove or drag them.
	a_intent = INTENT_HARM
	move_resist = MOVE_FORCE_STRONG
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 1, BLACK_DAMAGE = 1, PALE_DAMAGE = 1)
	/// One of these plays when it dies.
	var/list/death_sounds = list(
		'ModularLobotomy/_Lobotomysounds/gms/gms_foe_death_1.ogg',
		'ModularLobotomy/_Lobotomysounds/gms/gms_foe_death_2.ogg',
		'ModularLobotomy/_Lobotomysounds/gms/gms_foe_death_3.ogg',
		)
	/// Whether a human it kills gets its kill sequence. Only foes with a kill_sequence_type have one.
	var/plays_kill_sequence = FALSE
	var/kill_sequence_type
	/// TRUE while it plays out a kill from inside the body.
	var/killing = FALSE
	/// The warning tiles it has lit up for an attack it is winding up.
	var/list/warnings = list()
	/// TRUE during a charge or dash, when foes of the same faction let it through instead of stopping it.
	var/rushing = FALSE
	/// It drops a random number of eyeballs between these two when it dies.
	var/eyeballs_low = 8
	var/eyeballs_high = 12
	/// The eyeballs fly out up to this many tiles from where it died.
	var/eyeball_spread = 2
	/// The fewest and most piles its eyeballs fly out in, before the 30-a-pile cap adds more.
	var/eyeball_piles_min = 3
	var/eyeball_piles_max = 12

/mob/living/simple_animal/hostile/gms_foe/Destroy()
	ClearWarnings()
	return ..()

/mob/living/simple_animal/hostile/gms_foe/death(gibbed)
	if(stat != DEAD)
		DropEyeballs()
	if(length(death_sounds))
		playsound(src, pick(death_sounds), 50, TRUE)
	return ..()

/// Its eyeballs burst out of the body: split into small piles of loose coins, each flung to a random tile up to
/// eyeball_spread away.
/// About one pile per 6 coins, within the min and max, and never more than 30 coins to a pile.
/mob/living/simple_animal/hostile/gms_foe/proc/DropEyeballs()
	var/amount = rand(eyeballs_low, eyeballs_high)
	var/turf/origin = get_turf(src)
	if(amount <= 0 || !origin)
		return
	var/piles = clamp(CEILING(amount / 6, 1), min(eyeball_piles_min, amount), eyeball_piles_max)
	piles = max(piles, CEILING(amount / 30, 1))
	var/list/landing_spots = RANGE_TURFS(eyeball_spread, origin)
	// One burst of coins for the lot; the piles land without their own sounds.
	playsound(origin, initial(/obj/item/stack/gms_eyeball::burst_sound), 50, TRUE)
	for(var/i in piles to 1 step -1)
		// Share what is left evenly between the piles still to go, give or take one.
		var/pile_size = round(amount / i)
		if(i > 1 && pile_size > 1)
			pile_size = clamp(pile_size + rand(-1, 1), 1, 30)
		amount -= pile_size
		// Not merged on creation, or each pile would join the last one before it could fly.
		var/obj/item/stack/gms_eyeball/coins = new(origin, pile_size, FALSE)
		coins.Scatter()
		coins.Fling(pick(landing_spots))

// Inside a body, it holds still and leaves everyone alone until the kill is over.
/mob/living/simple_animal/hostile/gms_foe/Move()
	if(killing)
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/gms_foe/Goto(target, delay, minimum_distance)
	if(killing)
		return
	return ..()

/mob/living/simple_animal/hostile/gms_foe/AttackingTarget(atom/attacked_target)
	if(killing)
		return
	return ..()

/mob/living/simple_animal/hostile/gms_foe/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(!. && istype(mover, /mob/living/simple_animal/hostile/gms_foe))
		var/mob/living/simple_animal/hostile/gms_foe/foe = mover
		return foe.rushing && faction_check_mob(foe)

/// Starts its kill sequence over the victim, if it has one and it is turned on. Returns TRUE if it did.
/mob/living/simple_animal/hostile/gms_foe/proc/StartKill(mob/living/victim)
	if(!plays_kill_sequence || !kill_sequence_type || !ishuman(victim) || victim.stat != DEAD)
		return FALSE
	killing = TRUE
	new kill_sequence_type(src, victim)
	return TRUE

/// Called once a kill sequence is over, with the foe back on the floor. It lets go of the body and looks for someone new.
/mob/living/simple_animal/hostile/gms_foe/proc/EndKill()
	killing = FALSE
	LoseTarget()

/// Lights up each of the turfs, going from faint to full over glow_time, with red warning tiles unless told otherwise.
/mob/living/simple_animal/hostile/gms_foe/proc/ShowWarnings(list/turfs, glow_time, warning_type = /obj/effect/gms_warning)
	for(var/turf/T as anything in turfs)
		warnings += new warning_type(T, glow_time)

/mob/living/simple_animal/hostile/gms_foe/proc/ClearWarnings()
	QDEL_LIST(warnings)

/// A tile a foe is about to hit, glowing brighter until the attack lands.
/obj/effect/gms_warning
	name = "red glow"
	icon = 'icons/GMS-Temp/mobs/gms_32x32.dmi'
	icon_state = "gms_warning"
	anchored = TRUE
	layer = BELOW_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	/// How faint it is when it first appears.
	alpha = 25

/obj/effect/gms_warning/Initialize(mapload, glow_time)
	. = ..()
	animate(src, alpha = 255, time = glow_time)

/// A blue tile, for an attack that helps whoever stands in it.
/obj/effect/gms_warning/blue
	name = "blue glow"

// The red tile with its red and blue swapped.
/obj/effect/gms_warning/blue/Initialize(mapload, glow_time)
	. = ..()
	color = list(0, 0, 1, 0, 1, 0, 1, 0, 0)

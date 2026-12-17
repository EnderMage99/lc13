/mob/living/simple_animal/hostile/lantern_husk
	name = "husk"
	desc = "A burnt-out shape crawling away from the light. Something human is still inside it."
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi'
	icon_state = "lantern_husk"
	icon_living = "lantern_husk"
	icon_dead = "lantern_husk_dead"
	maxHealth = 400
	health = 400
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 1.2, BLACK_DAMAGE = 0.8, PALE_DAMAGE = 1.5)
	melee_damage_lower = 10
	melee_damage_upper = 15
	melee_damage_type = BLACK_DAMAGE
	attack_verb_continuous = "claws"
	attack_verb_simple = "claw"
	attack_sound = 'sound/weapons/slash.ogg'
	stat_attack = HARD_CRIT
	move_to_delay = 4
	del_on_death = FALSE
	see_in_dark = 7
	var/mob/living/simple_animal/hostile/distortion/advanced/lantern/owner
	var/mob/living/carbon/human/body
	var/light_threshold = 0.3
	var/light_damage = 40

/mob/living/simple_animal/hostile/lantern_husk/Initialize(mapload, mob/living/simple_animal/hostile/distortion/advanced/lantern/lantern, mob/living/carbon/human/dead)
	. = ..()
	owner = lantern
	body = dead
	if(!body)
		return
	body.forceMove(src)
	if(body.mind)
		body.mind.transfer_to(src, TRUE)
		AddSpell(new /obj/effect/proc_holder/spell/targeted/night_vision)

/mob/living/simple_animal/hostile/lantern_husk/Move(atom/newloc)
	if(owner && !owner.territory.Contains(newloc))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/Life()
	. = ..()
	if(!.)
		return
	var/turf/T = get_turf(src)
	if(T.get_lumcount() >= light_threshold)
		InLight(T)

/mob/living/simple_animal/hostile/lantern_husk/proc/InLight(turf/T)
	deal_damage(light_damage, FIRE, src, attack_type = ATTACK_TYPE_SPECIAL)

/mob/living/simple_animal/hostile/lantern_husk/proc/ReleaseBody()
	if(QDELETED(body))
		body = null
		return
	body.forceMove(get_turf(src))
	if(mind)
		mind.transfer_to(body, TRUE)
	body = null

/mob/living/simple_animal/hostile/lantern_husk/death(gibbed)
	ReleaseBody()
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/Destroy()
	ReleaseBody()
	owner = null
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/npc
	desc = "A burnt-out shape hiding from the light. It clutches a scrap of something to its chest."
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_husk_burn.dmi'
	icon_state = "lantern_husk_burn_0"
	icon_living = "lantern_husk_burn_0"
	damage_coeff = list(RED_DAMAGE = 0, WHITE_DAMAGE = 0, BLACK_DAMAGE = 0, PALE_DAMAGE = 0, BRUTE = 0, FIRE = 0)
	melee_damage_lower = 0
	melee_damage_upper = 0
	var/datum/lantern_faction/story_faction
	var/part
	var/decay = 0
	var/decay_max = 100
	var/decay_rate = 20
	var/burn_stages = 10

/mob/living/simple_animal/hostile/lantern_husk/npc/Initialize(mapload, mob/living/simple_animal/hostile/distortion/advanced/lantern/lantern, datum/lantern_faction/new_faction, new_part)
	. = ..(mapload, lantern)
	story_faction = new_faction
	part = new_part

/mob/living/simple_animal/hostile/lantern_husk/npc/CanAttack(atom/the_target)
	return FALSE

/mob/living/simple_animal/hostile/lantern_husk/npc/InLight(turf/T)
	decay += decay_rate * T.get_lumcount()
	playsound(src, 'sound/effects/burn.ogg', 50, TRUE)
	icon_living = "lantern_husk_burn_[min(burn_stages, round(decay / decay_max * burn_stages))]"
	icon_state = icon_living
	if(decay >= decay_max)
		Burst()
		return
	var/turf/darkest = T
	for(var/dir in GLOB.cardinals)
		var/turf/near = get_step(T, dir)
		if(near && near.get_lumcount() < darkest.get_lumcount())
			darkest = near
	if(darkest != T)
		Move(darkest, get_dir(T, darkest))

/mob/living/simple_animal/hostile/lantern_husk/npc/proc/Burst()
	if(story_faction)
		say(pick(story_faction.lines))
		var/obj/item/lantern_fragment/fragment = new(get_turf(src), story_faction, part)
		if(owner)
			owner.Own(fragment)
		part = null
	qdel(src)

/mob/living/simple_animal/hostile/lantern_husk/npc/Destroy()
	if(story_faction && part)
		story_faction.queue |= part
	story_faction = null
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/RaiseHusk(mob/living/carbon/human/body)
	Own(new /mob/living/simple_animal/hostile/lantern_husk(get_turf(body), src, body))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/SpawnHusks()
	if(husk_spawn_cooldown > world.time)
		return
	var/count = 0
	for(var/mob/living/simple_animal/hostile/lantern_husk/npc/husk in owned)
		count++
	if(count >= npc_husk_max)
		return
	var/list/waiting = list()
	for(var/datum/lantern_faction/story in factions)
		if(length(story.queue))
			waiting += story
	if(!length(waiting))
		return
	var/turf/T = territory.RandomTurf()
	if(T.is_blocked_turf(TRUE) || T.get_lumcount() >= awareness_dark)
		return
	var/datum/lantern_faction/chosen = pick(waiting)
	var/part = pick(chosen.queue)
	chosen.queue -= part
	Own(new /mob/living/simple_animal/hostile/lantern_husk/npc(T, src, chosen, part))
	husk_spawn_cooldown = world.time + husk_spawn_cooldown_time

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

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/RaiseHusk(mob/living/carbon/human/body)
	Own(new /mob/living/simple_animal/hostile/lantern_husk(get_turf(body), src, body))

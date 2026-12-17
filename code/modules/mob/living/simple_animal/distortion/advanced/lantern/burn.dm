/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Pulse()
	if(stat == DEAD)
		return
	UpdateAtmosphere()
	if(hidden)
		return
	for(var/mob/living/carbon/victim in view(burn_range, src))
		if(victim.stat == DEAD)
			Ignite(victim)
		else if(ishuman(victim))
			Burn(victim)
	if(!length(logos))
		GainAwareness()
		UpdateHunt()
	UpdateEyes()
	SpawnHusks()
	BurnFragments()
	TakeLogos()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/BurnFragments()
	for(var/obj/item/lantern_fragment/fragment in view(burn_range, src))
		fragment.fire_act()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Burn(mob/living/carbon/human/victim)
	var/distance = max(1, get_dist(src, victim))
	var/multiplier = 1
	if(victim.is_blind() || !is_A_facing_B(victim, src))
		multiplier = burn_look_away
	multiplier *= (1 - logo_damage_cut) ** length(logos)
	victim.deal_damage((burn_white - burn_white_falloff * (distance - 1)) * multiplier, WHITE_DAMAGE, src, attack_type = ATTACK_TYPE_SPECIAL)
	if(!length(logos))
		victim.deal_damage((burn_fire - burn_fire_falloff * (distance - 1)) * multiplier, FIRE, src, attack_type = ATTACK_TYPE_SPECIAL)
	if(victim.stat == DEAD)
		Ignite(victim)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Ignite(mob/living/carbon/victim)
	var/turf/T = get_turf(victim)
	if(locate(/obj/effect/temp_visual/lantern_burst) in T)
		return
	new /obj/effect/temp_visual/lantern_pillar(T)
	new /obj/effect/temp_visual/lantern_burst(T, victim, src)

/obj/effect/temp_visual/lantern_pillar
	name = "pillar of light"
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_pillar.dmi'
	icon_state = "lantern_pillar"
	duration = 3 SECONDS
	randomdir = FALSE
	pixel_x = -32
	layer = BELOW_MOB_LAYER
	light_range = 4
	light_power = 3
	light_color = "#ffe9a8"

/obj/effect/temp_visual/lantern_burst
	duration = 3 SECONDS
	randomdir = FALSE
	var/mob/living/carbon/body
	var/mob/living/simple_animal/hostile/distortion/advanced/lantern/owner
	var/burst_delay = 0.8 SECONDS
	var/burst_range = 10

/obj/effect/temp_visual/lantern_burst/Initialize(mapload, mob/living/carbon/dead, mob/living/simple_animal/hostile/distortion/advanced/lantern/lantern)
	. = ..()
	body = dead
	owner = lantern
	appearance = body.appearance
	transform = matrix()
	pixel_y = body.base_pixel_y
	color = "#000000"
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	setDir(body.dir)
	var/mutable_appearance/light = mutable_appearance('ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi', "lantern_burst_body")
	light.appearance_flags = RESET_COLOR
	add_overlay(light)
	body.alpha = 0
	playsound(src, 'sound/weapons/fwoosh.ogg', 75, TRUE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), get_turf(src), 'sound/abnormalities/scorchedgirl/explosion.ogg', 100, FALSE, burst_range), burst_delay)

/obj/effect/temp_visual/lantern_burst/Destroy()
	if(!QDELETED(body))
		body.alpha = initial(body.alpha)
		if(body.stat == DEAD && body.loc == loc)
			playsound(loc, 'sound/effects/explosioncreak1.ogg', 75, TRUE)
			if(!QDELETED(owner) && owner.stat != DEAD)
				owner.RaiseHusk(body)
	body = null
	owner = null
	return ..()

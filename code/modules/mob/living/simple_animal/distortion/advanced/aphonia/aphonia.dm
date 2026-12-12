/mob/living/simple_animal/hostile/distortion/advanced/aphonia
	name = "???"
	desc = "A floating drone ringed in pale purple light. The core in its chest blinks like a recording light."
	icon = 'ModularLobotomy/_Lobotomyicons/aphonia.dmi'
	icon_state = "aphonia"
	icon_living = "aphonia"
	icon_dead = "aphonia_dead"
	del_on_death = FALSE
	maxHealth = 3500
	health = 3500
	pixel_x = -8
	base_pixel_x = -8
	fear_level = HE_LEVEL
	move_to_delay = 4
	damage_coeff = list(RED_DAMAGE = 0.1, WHITE_DAMAGE = 0.1, BLACK_DAMAGE = 0.1, PALE_DAMAGE = 0.3)
	patrol_cooldown_time = 5 SECONDS
	territory_start_size = 40
	territory_cap = 500
	territory_stages = list(100, 350)
	territory_growth_interval = 30 SECONDS
	sin_reward = /obj/item/solidified_sin/envy
	var/list/muted_radios = list()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/death(gibbed)
	. = ..()
	animate(src, alpha = 0, time = 5 SECONDS)
	QDEL_IN(src, 5 SECONDS)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Teardown()
	for(var/obj/item/radio/R as anything in muted_radios)
		UnmuteRadio(R)
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Life()
	. = ..()
	if(!.)
		return
	RestoreRadios()
	MuteRadios()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/MuteRadios()
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(!territory.Contains(get_turf(H)))
			continue
		for(var/obj/item/radio/R as anything in H.get_all_contents_type(/obj/item/radio))
			if(!R.on)
				continue
			R.on = FALSE
			to_chat(H, span_warning("\The [R] crackles and goes dead."))
			if(R in muted_radios)
				continue
			muted_radios += R
			RegisterSignal(R, COMSIG_PARENT_QDELETING, PROC_REF(OnMutedRadioDeleted))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RestoreRadios()
	for(var/obj/item/radio/R as anything in muted_radios)
		if(territory.Contains(get_turf(R)))
			continue
		UnmuteRadio(R)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/UnmuteRadio(obj/item/radio/R)
	R.on = TRUE
	muted_radios -= R
	UnregisterSignal(R, COMSIG_PARENT_QDELETING)
	var/mob/holder = get(R, /mob)
	if(holder)
		to_chat(holder, span_notice("\The [R] crackles back to life."))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/OnMutedRadioDeleted(datum/source)
	SIGNAL_HANDLER
	muted_radios -= source

/**
 * Advanced Distortion: Gwyliwr Nos (Night Watcher)
 * Now that I made Papa Bongy as a showcase of advanced distortions's basic functionality,
 * I wanted to make a simple one, that follows my core rules of how to create a well designed distortion.
 * Where it contains 4 core parts:

 * 1. Growing Presence: They should not start out too inconvenient, make them a little bit passive
 so the players can start learning what they are dealing with, before they start getting inconvenienced
 or threatend by it.

 * 2. A Taboo: Some sort of rule that that prevents the players from just bombrushing the distortion and
 killing it right away. However, by dealing with it's puzzle you can weaken this Taboo, making it realistic
 to just kill it. And speaking of which...

 * 3. Investigation: The core part of the advanced distortion that players can interact with.
 Here are some things to keep in mind when designing this part, or at least the core rules I follow:
	a. A single clue should not give out the full solution, but instead you need to combine all of the clues to get the full solution.
	That way, the players can feel like detectives who are sorting out the clues, and coming to some sort of conclusion.
	b. Account for the fact that players will eventually learn how the distortion works, and will bolt directly for clues in future rounds.
	That way make it so gathering the clues has a bit of gameplay or challenge to it. So it doesn't become generic fetch quest. Make sure to tie
	the gameplay or challenge into the distortion's theme!
	c. Ideally, try to make some sort GOT IT moment with the clues. Where after testing out what to do with these clue, you then realize
	that this is what you are supposed to be looking for and start feeling smart for realizing how the system works.

* 4 Exposure and Catharsis: Once the players have solved the puzzle, it should weaken the distortion's Taboo, and make them act more or less
 like a normal foe that can be easily killed. However

 */
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos
	name = "???"
	desc = "A great dark bird, far larger than any bird should be. It watches the street below as if it still owns it."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos.dmi'
	icon_state = "gwyliwr_nos"
	icon_living = "gwyliwr_nos"
	icon_dead = "gwyliwr_nos"
	del_on_death = FALSE
	maxHealth = 3000
	health = 3000
	pixel_x = -32
	base_pixel_x = -32
	gender = MALE
	damage_coeff = list(RED_DAMAGE = 1.2, WHITE_DAMAGE = 0.8, BLACK_DAMAGE = 0.6, PALE_DAMAGE = 1)
	melee_damage_lower = 0
	melee_damage_upper = 0
	faction = list("neutral")
	pass_flags = PASSSTRUCTURE
	fear_level = HE_LEVEL
	egoist_names = list("Finist Kuznetsov")
	sin_reward = /obj/item/solidified_sin/pride
	territory_start_size = 40
	territory_stages = list(50, 200, 350)
	territory_cap = 500
	territory_growth_interval = 60 SECONDS
	var/posture = "aloft"
	var/boiler_count = 3
	var/build_stay = 18 SECONDS
	var/next_visit = 0
	var/visit_delay_min = 3 MINUTES
	var/visit_delay_max = 5 MINUTES
	var/visit_stay = 3 SECONDS
	var/visit_range = 2
	var/visits_end_stage = 3

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	GoAloft()
	INVOKE_ASYNC(src, PROC_REF(BuildBoilers))

// Handling the healing of the distortion's boilers here, just to avoid adding processing to the boilers themselves.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/Life()
	. = ..()
	if(!.)
		return
	for(var/obj/structure/gwyliwr_boiler/B in owned)
		if(B.fuel)
			B.HealAround()
	if(posture == "aloft" && next_visit && world.time >= next_visit && territory.stage < visits_end_stage)
		INVOKE_ASYNC(src, PROC_REF(Visit))

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/BuildBoilers()
	for(var/i in 1 to boiler_count)
		var/turf/T = PickBuildSite()
		if(!T)
			break
		Own(new /obj/structure/gwyliwr_boiler(T))
		posture = "building"
		Land(T, build_stay)
		if(QDELETED(src) || stat == DEAD)
			return
	next_visit = world.time + rand(visit_delay_min, visit_delay_max)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Visit()
	next_visit = world.time + rand(visit_delay_min, visit_delay_max)
	var/turf/T = PickVisitSite()
	if(!T)
		return
	posture = "visiting"
	addtimer(CALLBACK(src, PROC_REF(DropInjectors), T), 1 SECONDS)
	Land(T, visit_stay)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PickVisitSite()
	var/list/people = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.stat != DEAD && territory.Contains(get_turf(H)))
			people += H
	if(!length(people))
		return null
	var/mob/living/carbon/human/chosen = pick(people)
	var/list/sites = list()
	for(var/turf/T in range(visit_range, chosen))
		if(territory.Contains(T) && !T.is_blocked_turf(TRUE))
			sites += T
	if(!length(sites))
		return null
	return pick(sites)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/DropInjectors(turf/T)
	for(var/i in 1 to rand(1, 2))
		new /obj/item/reagent_containers/hypospray/medipen/l_mixed/gwyliwr(T)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PickBuildSite()
	var/list/sites = list()
	for(var/turf/T as anything in territory.claimed)
		if(!T.is_blocked_turf(TRUE))
			sites += T
	if(!length(sites))
		return null
	return pick(sites)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/GoAloft()
	posture = "aloft"
	icon_state = "gwyliwr_nos_shadow"
	layer = ABOVE_NORMAL_TURF_LAYER
	density = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	can_act = TRUE

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Land(turf/T, duration)
	can_act = FALSE
	patrol_reset()
	forceMove(T)
	icon_state = "gwyliwr_nos_fly"
	layer = initial(layer)
	mouse_opacity = initial(mouse_opacity)
	pixel_y = base_pixel_y + 64
	alpha = 0
	animate(src, pixel_y = base_pixel_y, alpha = 255, time = 1 SECONDS)
	SLEEP_CHECK_DEATH(1 SECONDS)
	icon_state = "gwyliwr_nos"
	density = TRUE
	SLEEP_CHECK_DEATH(duration)
	icon_state = "gwyliwr_nos_fly"
	density = FALSE
	animate(src, pixel_y = base_pixel_y + 64, alpha = 0, time = 1 SECONDS)
	SLEEP_CHECK_DEATH(1 SECONDS)
	pixel_y = base_pixel_y
	alpha = 255
	GoAloft()

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/bullet_act(obj/projectile/P)
	if(posture == "aloft")
		return BULLET_ACT_FORCE_PIERCE
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/death(gibbed)
	. = ..()
	animate(src, alpha = 0, time = 5 SECONDS)
	QDEL_IN(src, 5 SECONDS)

/obj/structure/gwyliwr_boiler
	name = "hand-built boiler"
	desc = "A squat boiler of dark blue metal, riveted together by hand and plated in overlapping scales like feathers. Its window glows the pale blue of a watching eye, and the air around it is warm."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "boiler_100"
	anchored = TRUE
	density = TRUE
	resistance_flags = INDESTRUCTIBLE
	var/fuel = 300
	var/max_fuel = 300
	var/radius = 4
	var/heal_amount = 5

/obj/structure/gwyliwr_boiler/proc/HealAround()
	for(var/mob/living/carbon/human/H in view(radius, src))
		if(H.stat == DEAD)
			continue
		H.adjustBruteLoss(-heal_amount)
		H.adjustSanityLoss(-heal_amount)
		new /obj/effect/temp_visual/heal(get_turf(H), "#E2ED4A")

/obj/structure/gwyliwr_boiler/update_icon_state()
	icon_state = "boiler_[CEILING(fuel / max_fuel * 10, 1) * 10]"
	return ..()

/obj/item/reagent_containers/hypospray/medipen/l_mixed/gwyliwr
	name = "hand-built warming injector"
	desc = "An injector put together by hand from dark blue pipe and a spring, its glass glowing the same pale blue as the boilers. It is still warm, and whatever is inside it mends both body and mind."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "warming_injector"

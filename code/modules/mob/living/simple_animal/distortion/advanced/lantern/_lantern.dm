/mob/living/simple_animal/hostile/distortion/advanced/lantern
	name = "???"
	desc = "A figure holding a lantern, his light is blinding."
	icon = 'ModularLobotomy/_Lobotomyicons/32x32.dmi'
	icon_state = "lantern"
	maxHealth = 3000
	health = 3000
	fear_level = WAW_LEVEL
	damage_coeff = list(RED_DAMAGE = 0.4, WHITE_DAMAGE = 0.6, BLACK_DAMAGE = 0.2, PALE_DAMAGE = 0.8)
	melee_damage_lower = 0
	melee_damage_upper = 0
	ego_list = list(
		/obj/item/ego_weapon/lamp,
		/obj/item/clothing/suit/armor/ego_gear/waw/lamp,
	)
	gender = MALE
	sin_reward = /obj/item/solidified_sin/wrath
	monolith_abnormality = /mob/living/simple_animal/hostile/abnormality/big_bird
	territory_growth_interval = 10 SECONDS
	territory_growth_rate = 700
	territory_stages = list(500, 1000, 1500)
	leashed = FALSE
	light_range = 7
	light_power = 2
	light_color = "#ffb84a"
	gimmick_stage = 1
	move_to_delay = 4
	var/hidden = FALSE
	var/datum/dam_coeff/base_resistances
	var/list/fixtures = list()
	var/flicker_interval = 10 SECONDS
	var/next_flicker = 0
	var/flicker_count = 3
	var/flicker_time_min = 0.5 SECONDS
	var/flicker_time_max = 1.5 SECONDS
	var/list/lamps = list()
	var/growth_max = 25
	var/pulse_interval = 2 SECONDS
	var/burn_range = 5
	var/burn_white = 30
	var/burn_white_falloff = 4.5
	var/burn_fire = 3
	var/burn_fire_falloff = 0.45
	var/burn_look_away = 0.5
	var/ignite_sound_range = 10
	var/list/awareness = list()
	var/awareness_max = 100
	var/awareness_dark = 0.1
	var/awareness_gain = 10
	var/awareness_decay = 10
	var/eye_stages = 6
	var/mob/living/carbon/human/hunted
	var/chasing = FALSE
	var/chase_windup = 3.7 SECONDS
	var/chase_duration = 68.5 SECONDS
	var/chase_timer
	var/chase_music = 'sound/distortions/lantern_chase.ogg'
	var/chase_volume = 50
	var/chase_channel
	var/fog_escape_time = 6 SECONDS
	var/follow_time = 3 SECONDS
	var/chase_speed_ratio = 1.4
	var/follow_distance = 15
	var/follow_timer
	var/obj/effect/temp_visual/lantern_follow/follow_warning
	var/list/faction_types = list(
		/datum/lantern_faction/office,
		/datum/lantern_faction/rats,
		/datum/lantern_faction/workshop,
	)
	var/list/factions = list()
	var/npc_husk_max = 12
	var/husk_spawn_cooldown = 0
	var/husk_spawn_cooldown_time = 6 SECONDS
	var/list/logos = list()
	var/take_range = 3
	var/reflect_time = 2 MINUTES
	var/reflect_timer
	var/resistance_step = 0.2
	var/weakened_range = 1
	var/weakened_light_range = 2
	var/logo_damage_cut = 0.75
	var/undistort_time = 10 SECONDS

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Initialize(mapload)
	. = ..()
	if(!territory)
		return
	base_resistances = unmodified_damage_coeff_datum
	Hide()
	UpdateFog()
	LimitGrowth()
	for(var/faction_type in faction_types)
		factions += new faction_type
	next_flicker = world.time + flicker_interval

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Life()
	. = ..()
	if(!. || !territory)
		return
	Pulse()
	FlickerFixtures()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Teardown()
	RelightLamps()
	RelightFixtures()
	ClearEyes()
	return ..()

// I don't really want him to start hunting while the territory is too small, so we are going to hide him until it is large enough
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Hide()
	hidden = TRUE
	invisibility = INVISIBILITY_OBSERVER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	density = FALSE
	fear_level = 0
	obj_damage = 0
	set_light_on(FALSE)
	update_light()
	faction += "neutral"
	ChangeResistances(list(RED_DAMAGE = 0, WHITE_DAMAGE = 0, BLACK_DAMAGE = 0, PALE_DAMAGE = 0, BRUTE = 0, FIRE = 0))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Reveal()
	hidden = FALSE
	alpha = 0
	invisibility = initial(invisibility)
	mouse_opacity = initial(mouse_opacity)
	density = initial(density)
	fear_level = initial(fear_level)
	obj_damage = initial(obj_damage)
	set_light_on(TRUE)
	update_light()
	faction -= "neutral"
	ChangeResistances(base_resistances.getList())
	animate(src, alpha = 255, time = 3 SECONDS)

// As the stages progress, lantern gets faster over time, and reveals him once gimmick stage is reached
/mob/living/simple_animal/hostile/distortion/advanced/lantern/OnStageChange(old_stage, new_stage)
	if(hidden && new_stage >= gimmick_stage)
		Reveal()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/LimitGrowth()
	territory.growth_rate = min(territory_growth_rate, growth_max * sqrt(max(1, territory.Size())))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Move(atom/newloc)
	if(length(logos))
		return FALSE
	if(territory && !territory.Contains(newloc))
		return FALSE
	return ..()

// Used for picking if lantern is able to chase someone or not.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/CanAttack(atom/the_target)
	if(hidden)
		return FALSE
	if(hunted && (the_target != hunted || !chasing))
		return FALSE
	if(territory && !territory.Contains(get_turf(the_target)))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/ListTargets(max_range = vision_range)
	. = ..()
	if(chasing && hunted)
		. |= hunted

/mob/living/simple_animal/hostile/distortion/advanced/lantern/AttackingTarget(atom/attacked_target)
	return FALSE

// Making sure that he doesn't take damage from random stray AoE attacks.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(hidden && amount > 0)
		amount = 0
	return ..()

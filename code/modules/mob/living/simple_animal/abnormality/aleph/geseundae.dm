/mob/living/simple_animal/hostile/abnormality/geseundae
	name = "Geseundae"
	desc = "A gargantuan black mass, covered in long hair and wrapped in a coat woven of dark, sharp blades of grass."
	icon = 'ModularLobotomy/_Lobotomyicons/64x64.dmi'
	icon_state = "geseundae_open"
	icon_living = "geseundae_open"
	pixel_x = -16
	base_pixel_x = -16

	maxHealth = 4000
	health = 4000
	damage_coeff = list(RED_DAMAGE = 1.4, WHITE_DAMAGE = 1.4, BLACK_DAMAGE = 1.4, PALE_DAMAGE = 1.8)

	threat_level = ALEPH_LEVEL
	can_breach = TRUE
	ranged = TRUE
	can_patrol = TRUE
	move_to_delay = 4
	melee_damage_type = PALE_DAMAGE
	melee_damage_lower = 40
	melee_damage_upper = 50
	attack_verb_continuous = "cuts"
	attack_verb_simple = "cut"
	start_qliphoth = 3
	work_damage_amount = 12
	work_damage_type = PALE_DAMAGE
	work_chances = list(
		ABNORMALITY_WORK_INSTINCT = list(20, 30, 40, 50, 50),
		ABNORMALITY_WORK_INSIGHT = list(10, 20, 30, 30, 40),
		ABNORMALITY_WORK_ATTACHMENT = list(0, 0, 10, 20, 30),
		ABNORMALITY_WORK_REPRESSION = list(30, 30, 40, 50, 60),
	)
	abnormality_origin = ABNORMALITY_ORIGIN_LIMBUS
	chem_type = /datum/reagent/abnormality/sin/pride
	portrait = "geseundae"

	ego_list = list(
		/datum/ego_datum/weapon/bladesinger,
		/datum/ego_datum/armor/bladesinger,
	)
	gift_type = /datum/ego_gifts/geseundae

	/// Agents below this Justice are beheaded when their work ends
	var/justice_requirement = 80
	/// Time between hands that appear on their own, and the timer that sends them
	var/hand_interval = 10 MINUTES
	var/hand_timer
	/// How many hands each trigger sends, picked at random
	var/hands_min = 1
	var/hands_max = 3
	/// Routes from this tile to each console a hand has gone for, planned once and kept. An empty list means no route exists
	var/list/hand_routes = list()
	/// Blade strike: it blinks to a tile near its target, waits, then dashes through the target and past it
	var/dash_cooldown
	var/dash_cooldown_time = 12 SECONDS
	var/dash_blink_range = 4
	var/dash_blink_min_range = 2
	var/dash_telegraph_time = 1 SECONDS
	var/dash_overshoot = 4
	var/dash_aoe_range = 1
	var/dash_damage = 60
	var/dash_step_delay = 0.4
	/// Tiles the dash crosses per tick. A tick is the shortest wait there is, so more tiles per wait is the only way to go faster
	var/dash_tiles_per_tick = 2
	var/dash_recovery_time = 0.5 SECONDS
	/// Circling strike: it hides, circles the target leaving afterimages, then dashes through them from a random side
	var/circle_cooldown
	var/circle_cooldown_time = 45 SECONDS
	var/circle_attacks_min = 7
	var/circle_attacks_max = 10
	var/circle_radius = 3
	/// Afterimages only go on tiles this close to the victim and in their view
	var/circle_view_range = 7
	/// Afterimages left per circling step, spread along the arc it just covered
	var/circle_afterimages_per_step = 3
	var/circle_angle = 0
	var/circle_outline_color = "#4aa8ff"
	var/circle_angle_step = 40
	var/circle_step_delay = 0.5
	var/circle_wait_min = 2 SECONDS
	var/circle_wait_max = 5 SECONDS
	/// Each attack waits this fraction of the one before, down to circle_wait_floor
	var/circle_speedup = 0.8
	var/circle_wait_floor = 0.5 SECONDS
	var/circle_telegraph_time = 1 SECONDS
	/// Each dash winds up this fraction as long as the one before, down to circle_telegraph_floor
	var/circle_telegraph_speedup = 0.9
	var/circle_telegraph_floor = 0.5 SECONDS
	var/circle_dash_step_delay = 0.2
	var/circle_overshoot = 3
	var/circle_damage = 40
	var/circle_pushback = 3
	/// How long it shows itself in front of a parrying target while it is shoved back
	var/circle_parry_show_time = 0.5 SECONDS
	var/circle_afterimage_alpha = 150
	/// Parries needed over one circling strike to leave it stunned afterwards, and for how long
	var/circle_stun_parries = 8
	var/circle_stun_time = 4 SECONDS
	/// The slash sounds its melee and dashes pick from
	var/list/slash_sounds = list('sound/weapons/purple_tear/slash1.ogg', 'sound/weapons/purple_tear/slash2.ogg', 'sound/weapons/purple_tear/slash3.ogg')

	observation_prompt = "The mass has grown since you last looked. Beneath its coat, white lights glimmer like stars, and the shadows around it creep toward your feet. In the dark, an eye like a moon turns to you. <br>\
		It is watching. Each moment you hold its gaze, you can feel the hands reaching further..."
	observation_choices = list(
		"Look away" = list(TRUE, "You lower your eyes and let the shadows be. <br>\
			The hands stop reaching, and the dark settles. When you look up again, a faint light rests in your palm."),
		"Stare back" = list(FALSE, "You hold its gaze, and the hands answer. <br>\
			They spread across the floor and the walls, and the coat opens to take you in."),
	)

/mob/living/simple_animal/hostile/abnormality/geseundae/PostWorkEffect(mob/living/carbon/human/user, work_type, pe, work_time, canceled)
	. = ..()
	if(get_attribute_level(user, JUSTICE_ATTRIBUTE) >= justice_requirement)
		return
	Behead(user)
	datum_reference.qliphoth_change(-1)

/mob/living/simple_animal/hostile/abnormality/geseundae/proc/Behead(mob/living/carbon/human/victim)
	victim.visible_message(span_danger("A blade of shadow takes [victim]'s head!"), span_userdanger("The shadows close around your neck."))
	var/obj/item/bodypart/head/head = victim.get_bodypart(BODY_ZONE_HEAD)
	if(head)
		head.dismember()
	new /obj/effect/temp_visual/slice(get_turf(victim))
	new /obj/effect/bloodspawner/silent(get_turf(victim))
	playsound(get_turf(victim), pick(slash_sounds), 75, FALSE, 4)
	playsound(get_turf(victim), 'sound/weapons/guillotine.ogg', 75, FALSE, 4)

/mob/living/simple_animal/hostile/abnormality/geseundae/OnQliphothChange(mob/living/carbon/human/user, amount = 0, pre_qlip = start_qliphoth)
	. = ..()
	if(istype(user, /mob/living/simple_animal/hostile/ordeal/crimson_clown))
		SlayClown(user, -amount)

// A drop to 0 skips OnQliphothChange, and a clown only ever lowers the counter by 1
/mob/living/simple_animal/hostile/abnormality/geseundae/ZeroQliphoth(mob/living/carbon/human/user)
	if(istype(user, /mob/living/simple_animal/hostile/ordeal/crimson_clown))
		SlayClown(user, 1)
		return
	return ..()

// Cuts the clown down, then gives back the counter it took
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/SlayClown(mob/living/simple_animal/hostile/ordeal/crimson_clown/clown, counter_to_restore)
	new /obj/effect/temp_visual/slice(get_turf(clown))
	playsound(get_turf(clown), 'sound/weapons/guillotine.ogg', 75, FALSE, 4)
	clown.visible_message(span_danger("A blade of shadow cuts down [clown]!"))
	clown.gib()
	datum_reference.qliphoth_change(counter_to_restore)

/mob/living/simple_animal/hostile/abnormality/geseundae/Initialize()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(OnMobDeath))
	hand_timer = addtimer(CALLBACK(src, PROC_REF(SpawnHand)), hand_interval, TIMER_STOPPABLE | TIMER_LOOP)

/mob/living/simple_animal/hostile/abnormality/geseundae/Destroy()
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH)
	deltimer(hand_timer)
	return ..()

/mob/living/simple_animal/hostile/abnormality/geseundae/proc/OnMobDeath(datum/source, mob/living/died, gibbed)
	SIGNAL_HANDLER
	if(!ishuman(died))
		return
	if(died.z != z)
		return
	if(!died.mind)
		return
	SpawnHand()

/mob/living/simple_animal/hostile/abnormality/geseundae/proc/SpawnHand()
	if(!IsContained())
		return
	for(var/hand_number in 1 to rand(hands_min, hands_max))
		var/obj/machinery/computer/abnormality/target = PickHandTarget()
		if(!target)
			return
		new /obj/effect/geseundae_hand(get_turf(src), src, target, hand_routes[target])

// Another abnormality's console on this level that still has a counter to lose, like the Crimson Dawn clowns look for
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/PickHandTarget()
	var/list/candidates = list()
	for(var/obj/machinery/computer/abnormality/console in GLOB.lobotomy_devices)
		if(console.datum_reference == datum_reference)
			continue
		if(!console.can_meltdown || console.meltdown || !console.datum_reference || !console.datum_reference.current || !console.datum_reference.qliphoth_meter)
			continue
		if(console.z != z)
			continue
		candidates += console
	for(var/obj/machinery/computer/abnormality/console in shuffle(candidates))
		if(length(RouteTo(console)))
			return console
	return null

/mob/living/simple_animal/hostile/abnormality/geseundae/proc/RouteTo(obj/machinery/computer/abnormality/console)
	if(!(console in hand_routes))
		hand_routes[console] = FindRoute(get_turf(src), get_turf(console))
	return hand_routes[console]

// Shortest route over open turfs in the four directions, so the trail only turns in right angles. Dense objects do not block it
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/FindRoute(turf/origin, turf/destination)
	var/list/queue = list(origin)
	var/list/came_from = list()
	came_from[origin] = origin
	var/queue_index = 1
	while(queue_index <= length(queue))
		var/turf/current = queue[queue_index]
		queue_index += 1
		if(current == destination)
			break
		for(var/step_dir in GLOB.cardinals)
			var/turf/neighbor = get_step(current, step_dir)
			if(!neighbor || came_from[neighbor] || !isopenturf(neighbor))
				continue
			came_from[neighbor] = current
			queue += neighbor
	if(!came_from[destination])
		return list()
	var/list/backwards = list()
	var/turf/cursor = destination
	while(cursor != origin)
		backwards += cursor
		cursor = came_from[cursor]
	var/list/found = list()
	for(var/index in length(backwards) to 1 step -1)
		found += backwards[index]
	return found

// A hand of shadow sent by Geseundae. It walks tile by tile toward another abnormality's console and drops its counter.
/obj/effect/geseundae_hand
	name = "shadow hand"
	desc = "A hand of shadow, reaching along the floor."
	icon = 'ModularLobotomy/_Lobotomyicons/geseundae_hands.dmi'
	icon_state = "hand"
	layer = BELOW_MOB_LAYER
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

	/// The Geseundae that sent this hand, which loses a counter when the hand succeeds
	var/mob/living/simple_animal/hostile/abnormality/geseundae/owner
	/// The console this hand is walking to
	var/obj/machinery/computer/abnormality/target
	/// Every tile walked so far, from the abnormality's tile to the hand's tile
	var/list/trail = list()
	/// The floor pieces left behind: the root first, then one line piece per tile between the root and the hand
	var/list/pieces = list()
	/// "advance" walks toward the console, "retreat" backs off after a block, "return" backs all the way home
	var/mode = "advance"
	var/retreat_left = 0
	/// The whole route to the console, planned over open floor by the abnormality. The tile after trail[n] is route[n]
	var/list/route
	var/step_timer
	var/advance_delay = 0.75 SECONDS
	var/retreat_delay = 0.1 SECONDS
	/// How many tiles it backs off when a human is in its way
	var/block_retreat_steps = 7

/obj/effect/geseundae_hand/Initialize(mapload, mob/living/simple_animal/hostile/abnormality/geseundae/sender, obj/machinery/computer/abnormality/target_console, list/planned_route)
	. = ..()
	owner = sender
	target = target_console
	route = planned_route
	trail += get_turf(src)
	pieces += new /obj/effect/geseundae_hand_piece(get_turf(src), "root", SOUTH)
	ScheduleStep(advance_delay)

/obj/effect/geseundae_hand/Destroy()
	deltimer(step_timer)
	QDEL_LIST(pieces)
	owner = null
	target = null
	return ..()

/obj/effect/geseundae_hand/proc/ScheduleStep(delay)
	step_timer = addtimer(CALLBACK(src, PROC_REF(Step)), delay, TIMER_STOPPABLE)

/obj/effect/geseundae_hand/proc/Step()
	step_timer = null
	if(mode == "advance")
		Advance()
		return
	Retreat()

/obj/effect/geseundae_hand/proc/Advance()
	if(TargetGone() || !length(route))
		StartReturn()
		return
	var/turf/head = trail[length(trail)]
	var/turf/next = route[length(trail)]
	if(HumanOn(head) || HumanOn(next))
		mode = "retreat"
		retreat_left = block_retreat_steps
		ScheduleStep(retreat_delay)
		return
	MoveForward(next)
	if(length(trail) <= length(route))
		ScheduleStep(advance_delay)
		return
	var/counter_before = target.datum_reference.qliphoth_meter
	target.datum_reference.qliphoth_change(-1)
	if(target.datum_reference.qliphoth_meter < counter_before && !QDELETED(owner))
		owner.datum_reference.qliphoth_change(-1)
	playsound(next, 'sound/effects/bleed_apply.ogg', 50, TRUE)
	StartReturn()

// True once the console is gone, its abnormality has breached, or its counter is already 0
/obj/effect/geseundae_hand/proc/TargetGone()
	if(QDELETED(target) || !target.datum_reference)
		return TRUE
	var/mob/living/simple_animal/hostile/abnormality/held = target.datum_reference.current
	if(held && !held.IsContained())
		return TRUE
	return target.datum_reference.qliphoth_meter <= 0

/obj/effect/geseundae_hand/proc/StartReturn()
	mode = "return"
	ScheduleStep(retreat_delay)

/obj/effect/geseundae_hand/proc/Retreat()
	if(length(trail) <= 1)
		qdel(src)
		return
	MoveBack()
	if(length(trail) <= 1)
		qdel(src)
		return
	if(mode == "retreat" && TargetGone())
		mode = "return"
	if(mode == "retreat")
		retreat_left -= 1
		if(retreat_left <= 0)
			mode = "advance"
			ScheduleStep(advance_delay)
			return
	ScheduleStep(retreat_delay)


/obj/effect/geseundae_hand/proc/HumanOn(turf/checked)
	for(var/mob/living/carbon/human/person in checked)
		if(person.stat != DEAD)
			return TRUE
	return FALSE

/obj/effect/geseundae_hand/proc/MoveForward(turf/next)
	var/turf/head = trail[length(trail)]
	var/move_dir = get_dir(head, next)
	if(length(trail) == 1)
		var/obj/effect/geseundae_hand_piece/root = pieces[1]
		root.setDir(move_dir)
	else
		var/turf/previous = trail[length(trail) - 1]
		pieces += new /obj/effect/geseundae_hand_piece(head, "line", LineDirection(get_dir(head, previous), move_dir))
	trail += next
	forceMove(next)
	FaceForward()

/obj/effect/geseundae_hand/proc/MoveBack()
	trail.Cut(length(trail))
	var/turf/back = trail[length(trail)]
	if(length(trail) >= 2)
		var/obj/effect/geseundae_hand_piece/piece = pieces[length(pieces)]
		pieces.Cut(length(pieces))
		qdel(piece)
	forceMove(back)
	FaceForward()

// The hand always points away from the root along its trail, even while backing up, so its wrist stays joined to the line behind it
/obj/effect/geseundae_hand/proc/FaceForward()
	if(length(trail) < 2)
		var/obj/effect/geseundae_hand_piece/root = pieces[1]
		setDir(root.dir)
		return
	setDir(get_dir(trail[length(trail) - 1], trail[length(trail)]))

// The line states name the two tile edges they join, so a straight piece uses south or east and a bend uses the diagonal
/obj/effect/geseundae_hand/proc/LineDirection(side_a, side_b)
	var/joined = side_a | side_b
	if(joined == (NORTH | SOUTH))
		return SOUTH
	if(joined == (EAST | WEST))
		return EAST
	return joined

// One piece of the trail left on a tile: the root pool or a line segment
/obj/effect/geseundae_hand_piece
	name = "shadow hand"
	desc = "A hand of shadow, reaching along the floor."
	icon = 'ModularLobotomy/_Lobotomyicons/geseundae_hands.dmi'
	layer = BELOW_MOB_LAYER
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/geseundae_hand_piece/Initialize(mapload, piece_state, piece_dir)
	. = ..()
	icon_state = piece_state
	setDir(piece_dir)

/mob/living/simple_animal/hostile/abnormality/geseundae/BreachEffect(mob/living/carbon/human/user, breach_type)
	. = ..()
	if(!.)
		return
	icon_state = "geseundae"
	icon_living = "geseundae"
	add_overlay(mutable_appearance(icon, "geseundae_blade"))

/mob/living/simple_animal/hostile/abnormality/geseundae/Move()
	if(!can_act)
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/abnormality/geseundae/AttackingTarget(atom/attacked_target)
	if(!can_act)
		return FALSE
	if(StartSpecial(attacked_target))
		return
	if(!isliving(attacked_target))
		return ..()
	var/mob/living/victim = attacked_target
	var/health_before = victim.health
	attack_sound = pick(slash_sounds)
	. = ..()
	HealFromDamage(health_before - victim.health)

/mob/living/simple_animal/hostile/abnormality/geseundae/OpenFire()
	if(!can_act)
		return
	StartSpecial(target)

/mob/living/simple_animal/hostile/abnormality/geseundae/death(gibbed)
	alpha = initial(alpha)
	density = initial(density)
	return ..()

// Picks one of the special attacks that is off cooldown. Returns TRUE if one ran
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/StartSpecial(atom/aim_at)
	var/list/ready = list()
	if(dash_cooldown <= world.time)
		ready += "blade"
	if(circle_cooldown <= world.time && isliving(aim_at))
		ready += "circle"
	if(!length(ready))
		return FALSE
	if(pick(ready) == "blade")
		BladeStrike(aim_at)
		return TRUE
	CircleStrike(aim_at)
	return TRUE

// Everything it deals heals it for the same amount, so each attack measures the health its victims lost
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/HealFromDamage(damage_dealt)
	if(damage_dealt <= 0)
		return
	adjustBruteLoss(-damage_dealt)

/mob/living/simple_animal/hostile/abnormality/geseundae/proc/HurtAndHeal(turf/area_turf, list/hit_list, damage)
	var/list/health_before = list()
	for(var/mob/living/victim in area_turf)
		if(victim in hit_list)
			continue
		health_before[victim] = victim.health
	hit_list = HurtInTurf(area_turf, hit_list, damage, PALE_DAMAGE, check_faction = TRUE, hurt_mechs = TRUE, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
	for(var/mob/living/victim in health_before)
		HealFromDamage(health_before[victim] - victim.health)
	return hit_list

// Blinks near the target through anything in the way, waits, then dashes along the locked lane
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/BladeStrike(atom/aim_at)
	dash_cooldown = world.time + dash_cooldown_time
	var/turf/blink_turf = PickBlinkTurf(aim_at)
	if(!blink_turf)
		return
	can_act = FALSE
	playsound(get_turf(src), pick(slash_sounds), 60, FALSE, 4)
	Blink(blink_turf)
	face_atom(aim_at)
	var/list/lane = DashLane(get_turf(aim_at))
	var/list/warned = list()
	for(var/turf/lane_turf in lane)
		for(var/turf/area_turf in RANGE_TURFS(dash_aoe_range, lane_turf))
			if(area_turf in warned)
				continue
			warned += area_turf
			new /obj/effect/temp_visual/cult/sparks(area_turf)
	SLEEP_CHECK_DEATH(dash_telegraph_time)
	playsound(get_turf(src), pick(slash_sounds), 75, FALSE, 6)
	var/list/hit_list = list()
	var/list/sliced = list()
	var/tiles_crossed = 0
	for(var/turf/lane_turf in lane)
		forceMove(lane_turf)
		for(var/turf/area_turf in RANGE_TURFS(dash_aoe_range, lane_turf))
			if(!(area_turf in sliced))
				sliced += area_turf
				new /obj/effect/temp_visual/slice(area_turf)
			hit_list = HurtAndHeal(area_turf, hit_list, dash_damage)
		tiles_crossed += 1
		if(tiles_crossed % dash_tiles_per_tick == 0)
			SLEEP_CHECK_DEATH(dash_step_delay)
	SLEEP_CHECK_DEATH(dash_recovery_time)
	can_act = TRUE

// A random open tile near the target, at least dash_blink_min_range away from it so there is room to dash
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/PickBlinkTurf(atom/aim_at)
	var/turf/aim_turf = get_turf(aim_at)
	var/list/candidates = list()
	for(var/turf/candidate in view(dash_blink_range, aim_turf))
		if(candidate.density)
			continue
		if(get_dist(candidate, aim_turf) < dash_blink_min_range)
			continue
		if(candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		candidates += candidate
	if(!length(candidates))
		return null
	return pick(candidates)

// Crosses every tile on the way with forceMove, so nothing in the way stops it, and leaves an afterimage on each
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/Blink(turf/destination)
	new /obj/effect/temp_visual/decoy/fading/halfsecond(get_turf(src), src)
	for(var/turf/crossed in getline(src, destination) - get_turf(src))
		setDir(get_dir(src, crossed))
		forceMove(crossed)
		new /obj/effect/temp_visual/decoy/fading/halfsecond(crossed, src)
		SLEEP_CHECK_DEATH(dash_step_delay)

// The tiles from here through the target and dash_overshoot past it, cut short by walls
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/DashLane(turf/aim_turf)
	var/turf/lane_end = get_ranged_target_turf_direct(src, aim_turf, get_dist(src, aim_turf) + dash_overshoot)
	var/list/lane = list()
	for(var/turf/lane_turf in getline(src, lane_end) - get_turf(src))
		if(lane_turf.density)
			break
		lane += lane_turf
	return lane

// Hides, circles the victim, then dashes through them from a random side again and again, faster each time
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/CircleStrike(mob/living/victim)
	circle_cooldown = world.time + circle_cooldown_time
	can_act = FALSE
	density = FALSE
	animate(src, alpha = 0, time = 3)
	var/attacks = rand(circle_attacks_min, circle_attacks_max)
	var/parried = 0
	circle_angle = rand(0, 359)
	for(var/attack_number in 1 to attacks)
		var/wait_end = world.time + max(rand(circle_wait_min, circle_wait_max) * (circle_speedup ** (attack_number - 1)), circle_wait_floor)
		while(world.time < wait_end)
			if(QDELETED(victim) || victim.stat == DEAD)
				break
			CircleStep(victim)
			SLEEP_CHECK_DEATH(circle_step_delay)
		if(QDELETED(victim) || victim.stat == DEAD)
			break
		var/telegraph = max(circle_telegraph_time * (circle_telegraph_speedup ** (attack_number - 1)), circle_telegraph_floor)
		var/dash_parried = CircleDash(victim, telegraph)
		remove_filter("geseundae_outline")
		animate(src, alpha = 0, time = 3)
		if(dash_parried)
			parried += 1
		if(QDELETED(victim) || victim.stat == DEAD)
			break
	remove_filter("geseundae_outline")
	animate(src, alpha = initial(alpha), time = 3)
	density = initial(density)
	if(parried >= circle_stun_parries)
		visible_message(span_danger("[src] reels, thrown off balance!"))
		var/mutable_appearance/stagger_overlay = mutable_appearance('ModularLobotomy/_Lobotomyicons/tegumobs.dmi', "small_stagger", layer + 0.1)
		stagger_overlay.pixel_x = 16
		stagger_overlay.pixel_y = 24
		add_overlay(stagger_overlay)
		SLEEP_CHECK_DEATH(circle_stun_time)
		cut_overlay(stagger_overlay)
	can_act = TRUE

// One step around the ring that stays circle_radius tiles from the victim, wherever the victim has moved to
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/CircleStep(mob/living/victim)
	circle_angle += circle_angle_step
	var/turf/ring_turf = locate(victim.x + round(circle_radius * cos(circle_angle)), victim.y + round(circle_radius * sin(circle_angle)), victim.z)
	if(!ring_turf || ring_turf.density || !(ring_turf in view(circle_view_range, victim)))
		return
	DecoyRing(victim)
	forceMove(ring_turf)
	setDir(get_dir(ring_turf, victim))

// Leaves the afterimages for this step along the arc it just covered
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/DecoyRing(mob/living/victim)
	for(var/image_number in 1 to circle_afterimages_per_step)
		var/image_angle = circle_angle - circle_angle_step * (image_number / circle_afterimages_per_step)
		var/turf/image_turf = locate(victim.x + round(circle_radius * cos(image_angle)), victim.y + round(circle_radius * sin(image_angle)), victim.z)
		if(image_turf)
			TrailAfterimage(image_turf, victim)

// The decoys keep circling for this long while the real one waits in the open
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/DecoyWait(mob/living/victim, duration)
	var/wait_end = world.time + duration
	while(world.time < wait_end)
		circle_angle += circle_angle_step
		DecoyRing(victim)
		SLEEP_CHECK_DEATH(circle_step_delay)

// Warns from one of the four sides, then dashes through the victim. Returns TRUE if the victim parried it
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/CircleDash(mob/living/victim, telegraph)
	var/turf/origin
	for(var/side in shuffle(GLOB.cardinals))
		var/turf/candidate = get_ranged_target_turf(victim, side, circle_radius)
		if(candidate && !candidate.density && (candidate in view(circle_view_range, victim)))
			origin = candidate
			break
	if(!origin)
		return FALSE
	TrailAfterimage(get_turf(src), victim)
	forceMove(origin)
	setDir(get_dir(origin, victim))
	alpha = initial(alpha)
	add_filter("geseundae_outline", 1, outline_filter(size = 1, color = circle_outline_color))
	DecoyWait(victim, telegraph)
	if(QDELETED(victim) || victim.stat == DEAD)
		return FALSE
	var/turf/lane_end = get_ranged_target_turf_direct(src, victim, get_dist(src, victim) + circle_overshoot)
	var/resolved = FALSE
	for(var/turf/lane_turf in getline(src, lane_end) - get_turf(src))
		if(lane_turf.density)
			break
		TrailAfterimage(get_turf(src), victim)
		circle_angle += circle_angle_step
		DecoyRing(victim)
		forceMove(lane_turf)
		if(!resolved && get_dist(src, victim) <= 1)
			resolved = TRUE
			if(CircleImpact(victim))
				return TRUE
		SLEEP_CHECK_DEATH(circle_dash_step_delay)
	return FALSE

// A standing victim facing the dash parries it and shoves it back. Anyone else is cut. Returns TRUE on a parry
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/CircleImpact(mob/living/victim)
	var/attacker_dir = get_dir(victim, src)
	var/front_dir = victim.dir & attacker_dir
	if(front_dir && victim.body_position != LYING_DOWN)
		playsound(get_turf(victim), 'sound/weapons/parry.ogg', 75, FALSE, 4)
		new /obj/effect/temp_visual/small_smoke/halfsecond(get_turf(victim))
		to_chat(victim, span_nicegreen("You parry the shadow's dash!"))
		var/turf/front = get_step(victim, front_dir)
		if(front && !front.density)
			forceMove(front)
		alpha = initial(alpha)
		var/push_delay = circle_parry_show_time / circle_pushback
		for(var/pushed in 1 to circle_pushback)
			var/turf/behind = get_step(src, front_dir)
			if(behind && !behind.density)
				forceMove(behind)
			SLEEP_CHECK_DEATH(push_delay)
		animate(src, alpha = 0, time = 3)
		return TRUE
	var/health_before = victim.health
	victim.deal_damage(circle_damage, PALE_DAMAGE, src, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
	HealFromDamage(health_before - victim.health)
	playsound(get_turf(victim), pick(slash_sounds), 75, FALSE, 4)
	new /obj/effect/temp_visual/slice(get_turf(victim))
	return FALSE

// A fading copy of itself, shown even while it is hidden, so its path can be followed but not its position
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/Afterimage(turf/where)
	var/obj/effect/temp_visual/decoy/image = new(where, src)
	image.filters = null
	image.alpha = circle_afterimage_alpha
	animate(image, alpha = 0, time = 5)
	return image

// Afterimages only go where the victim can see them
/mob/living/simple_animal/hostile/abnormality/geseundae/proc/TrailAfterimage(turf/where, mob/living/victim)
	if(!(where in view(circle_view_range, victim)))
		return
	var/obj/effect/temp_visual/decoy/image = Afterimage(where)
	image.setDir(get_dir(where, victim))

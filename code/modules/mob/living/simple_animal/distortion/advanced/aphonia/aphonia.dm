/* Aphonia is a sound based distortion, fouces around messing around with radios, and punishing people who speak within it's territory.

Part 1: Territory
	While within it's territory, all of the radios will mute themselves, which will make communicating the clues the
players find a lot harder. However, also normally speaking will also be dangerous, as it will mark the speaker as
recorded, and will save the tile they were standing on, as the next spot Aphonia will patrol. It will be aggressive
towards any recorded humans. Players can avoid getting recorded by whispering, but that will also make sharing information more hard.

Part 2: Combat
	Combat is pretty simple, it shares a lot of moves from Knight of Despair, on how it fires it's projectiles.
However, the unique thing about it's projectiles is that they have a chance for force the target to scream, adding to
their recorded stacks. Each stack also increases the amount of damage the projectiles deal by 5. Also, they are able to bounce a few times.
The only way to remove recorded stacks is by leaving the territory.

Part 3: Puzzle
	Now this one is a bit hard to connect, I would say but every few minutes (depending on the stage), it will send out a broadcast of the
next song it has within it's var/list/song_lines, going through them in order. Anyone on the same z-level with a working radio will hear it.
One of the song's lines is bleeped out, and it hides a random word. In order to find out to keyword, you need to be near Aphonia during the
broadcast, since it will also sing the same song out loud at the same time, and their song would not have the bleeped out word. So if you
cross reference those 2, you can find out which word got bleeped

Then, you just need to find the battery, check which song it is connected to, and then say the word that was bleeped out within that song.
That will turn off the battery, and weaken their resistances. Once all 3 batteries are down, a staticly room will be revealed.
That room will hold a paper report, that will have the name of the distortion, and then you can say their name to undistort them.
*/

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
	egoist_names = list("Mira Kessel", "Joon Halloway", "Esther Vane", "Lio Marchetti", "Dana Okafor")
	ranged = TRUE
	ranged_cooldown_time = 2 SECONDS
	// Radios that are currented turned off, they will be turned back on when leaving the territory.
	var/list/muted_radios = list()
	// All of the humans that are within the territory, and we are keeping track of their messages
	var/list/listening = list()
	// Which emotes will cause you to get recorded
	var/list/record_emotes = list("scream", "laugh", "screams", "laughs")
	// How much recorded status effects gained when making a record_emotes emote
	var/speech_stacks = 1
	var/list/heard_turfs = list()
	// Max amount of heard_turfs, the turfs where someone spoke and a protized to patrol
	var/max_heard_turfs = 10
	// How much recorded status effects gained when making a record_emotes emote
	var/emote_stacks = 2
	// Min chance to scream when hit by the distortion's projectile
	var/scream_min_chance = 10
	// The names of all of the humans, that the distortion has taken the tongue of.
	var/list/taken_names = list()
	var/tongue_windup = 2 SECONDS
	// Delay before firing it's projectiles
	var/disk_telegraph = 0.3 SECONDS
	// Delay before firing any of it's abilities.
	var/large_telegraph = 1.5 SECONDS
	var/shots_fired = 0
	// Feedback is the rapid fire attack, where they shoot a bunch of projectiles.
	// feedback_every is after how many normal projectiles, does it do before triggering feedback
	var/feedback_every = 5
	var/feedback_disks = 8
	var/feedback_spread = 40
	var/feedback_delay = 0.2 SECONDS
	// Ring is another attack, which has a cooldown.
	var/ring_cooldown = 0
	var/ring_cooldown_time = 4 SECONDS
	// The main list of songs it has, that the players will need to decipher, which word is beeped out.
	// Each line has a %WORD%, which is replaced by a random word, within the song_words list.
	var/list/song_lines = list(
		"Whole Again" = list(
			"Every %WORD% the City gave you,",
			"every %WORD% along the way,",
			"one green drop for those who %WORD%,",
			"K Corp %WORD% it away.",
		),
		"Like Nothing Happened" = list(
			"Back to how you were this %WORD%,",
			"no more pain and no more %WORD%,",
			"K Corp turns the %WORD% back for you,",
			"like it never %WORD% at all.",
		),
		"Precious to Us" = list(
			"Rest your %WORD%, the night is over,",
			"K Corp keeps the morning %WORD%,",
			"every life is %WORD% to us,",
			"so sleep %WORD%, sleep tonight.",
		),
	)
	// The first list of words within a song, is the random words that can be picked for the first line
	// the second list is for the second line, ect...
	var/list/song_words = list(
		"Whole Again" = list(
			list("cut", "scar", "wound", "burn", "blow"),
			list("bruise", "ache", "fall", "stumble", "tear"),
			list("pay", "borrow", "sell", "beg", "steal"),
			list("washes", "heals", "rinses", "mends", "takes"),
		),
		"Like Nothing Happened" = list(
			list("morning", "evening", "Monday", "summer", "winter"),
			list("anger", "questions", "memories", "proof", "voice"),
			list("clock", "hours", "years", "days", "time"),
			list("existed", "happened", "mattered", "hurt", "counted"),
		),
		"Precious to Us" = list(
			list("head", "eyes", "hands", "heart", "bones"),
			list("bright", "warm", "clean", "safe", "kind"),
			list("billed", "owed", "priced", "rented", "numbered"),
			list("easy", "softly", "soundly", "deeply", "gently"),
		),
	)
	var/list/song_fill = list()
	var/list/song_key_line = list()
	var/list/song_word = list()
	var/blank_marker = "%WORD%"
	var/censor_mark = "*BEEP*"
	var/line_delay = 5 SECONDS
	var/broadcasting = FALSE
	var/next_broadcast = 0
	var/broadcast_index = 0
	var/list/broadcast_intervals = list(3 MINUTES, 2.5 MINUTES, 2 MINUTES, 1.5 MINUTES)
	var/pause_mark = "..."
	var/pause_chance = 25
	var/list/barrier_resistances = list(
		list(RED_DAMAGE = 1, WHITE_DAMAGE = 1, BLACK_DAMAGE = 1, PALE_DAMAGE = 1.5),
		list(RED_DAMAGE = 0.5, WHITE_DAMAGE = 0.5, BLACK_DAMAGE = 0.5, PALE_DAMAGE = 1),
		list(RED_DAMAGE = 0.3, WHITE_DAMAGE = 0.3, BLACK_DAMAGE = 0.3, PALE_DAMAGE = 0.6),
		list(RED_DAMAGE = 0.1, WHITE_DAMAGE = 0.1, BLACK_DAMAGE = 0.1, PALE_DAMAGE = 0.3),
	)
	var/list/barrier_alpha = list(0, 85, 170, 255)
	var/batteries_left = 3
	var/mutable_appearance/barrier_overlay
	// A list of attackers, and the world time until they can be shocked again when attacking the distortion.
	var/list/next_shock = list()
	var/shock_damage = 15
	var/shock_scream_bonus = 20
	var/shock_cooldown_base = 10 SECONDS
	var/shock_cooldown_per_battery = 3 SECONDS
	var/battery_spacing = 3
	var/singer_name
	var/room_radius = 1
	var/room_floor = /turf/open/floor/plasteel/white
	var/room_wall = /turf/closed/indestructible/city/panel
	var/list/converted = list()
	var/static_fade = 2 SECONDS
	var/next_name_hint = 0
	var/name_hint_cooldown = 10 SECONDS
	var/undistorting = FALSE
	var/undistort_time = 20 SECONDS
	var/undistort_color = "#d8b8f0"

// GENERIC PROCS SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	singer_name = pick(egoist_names)
	egoist_names = list(singer_name)
	RollSongWords()
	BuildSickroom()
	SpawnBatteries()
	next_broadcast = world.time + BroadcastInterval()
	barrier_overlay = mutable_appearance(icon, "aphonia_barrier")
	UpdateBarrier()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Life()
	. = ..()
	if(!.)
		return
	if(undistorting)
		return
	RestoreRadios() // This checks every radio we have turned off, and if it's not on our territoy, we turn it back on
	TrackSpeakers() // Checks for humans within our territoy, adds them to a list
	MuteRadios() // Checks humans within the above list, to mute their radios
	SeekTongue() // Checks if there is a dead carbon body nearby, to start collecting it's voice
	CheckBroadcast() // Checks if the broadcast is off cooldown, if it is, start broadcasting to all humans
	ForgetDownedProvokers() // Checks the provked list, if the mob in it is dead, if they are they are removed from being proked list
	ClearShockCooldowns() // Checks each mob in next_shock, and if their cooldown time is smaller then world time, remove them from the list.

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Move()
	if(!can_act)
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/death(gibbed)
	. = ..()
	cut_overlay(barrier_overlay)
	animate(src, alpha = 0, time = 5 SECONDS)
	QDEL_IN(src, 5 SECONDS)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Teardown()
	for(var/obj/item/radio/R in muted_radios)
		UnmuteRadio(R)
	for(var/mob/living/carbon/human/H in listening)
		StopListening(H)
	for(var/obj/item/organ/tongue/T in contents)
		T.forceMove(get_turf(src))
	for(var/turf/T in converted)
		if(istype(T, room_floor))
			T.ChangeTurf(converted[T])
			continue
		if(istype(T, room_wall))
			T.ChangeTurf(converted[T])
	converted.Cut()
	return ..()

// Mainly, it checks if the target has provoked it (by attacking it directly), or has the aphonia_recorded status effect.
// So it will not target people who have not made a sound within it's territory.
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/CanAttack(atom/the_target)
	. = ..()
	if(!.)
		return
	if(!isliving(the_target))
		return
	if(the_target in provoked_by)
		return
	var/mob/living/L = the_target
	if(L.has_status_effect(/datum/status_effect/stacking/aphonia_recorded))
		return
	return FALSE

// Attacking it will add the target to provoked_by list, allow it to target them whenever.
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/PostDamageReaction(damage_amount, damage_type, source, attack_type)
	. = ..()
	Provoke(source)
	BarrierShock(source)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/ForgetDownedProvokers()
	for(var/mob/living/L in provoked_by)
		if(L.stat > stat_attack)
			OnProvokerDeleted(L)

// GENERIC PROCS SECTION, END

// TONGUE STEALING SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SeekTongue()
	if(client || target || returning || !can_act)
		return
	var/mob/living/carbon/corpse = FindCorpse()
	if(!corpse)
		return
	if(Adjacent(corpse))
		patrol_reset()
		INVOKE_ASYNC(src, PROC_REF(TakeTongue), corpse)
		return
	var/turf/corpse_turf = get_turf(corpse)
	if(length(patrol_path) && patrol_path[patrol_path.len] == corpse_turf)
		return
	patrol_to(corpse_turf)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/FindCorpse()
	var/mob/living/carbon/closest
	for(var/mob/living/carbon/C in oview(vision_range, src))
		if(!CanTakeTongue(C))
			continue
		if(closest && get_dist(src, C) >= get_dist(src, closest))
			continue
		closest = C
	return closest

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/CanTakeTongue(mob/living/carbon/C)
	if(C.stat != DEAD)
		return FALSE
	if(!C.getorganslot(ORGAN_SLOT_TONGUE))
		return FALSE
	return territory.Contains(get_turf(C))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/TakeTongue(mob/living/carbon/C)
	can_act = FALSE
	face_atom(C)
	visible_message(span_danger("[src] lowers itself over [C] and reaches into [C.p_their()] mouth!"))
	SLEEP_CHECK_DEATH(tongue_windup)
	can_act = TRUE
	if(QDELETED(C) || !Adjacent(C))
		return
	if(!CanTakeTongue(C))
		return
	var/obj/item/organ/tongue/T = C.getorganslot(ORGAN_SLOT_TONGUE)
	T.Remove(C)
	new /obj/effect/gibspawner/generic(get_turf(C))
	T.forceMove(src)
	taken_names += C.real_name
	playsound(src, 'sound/abnormalities/fragment/attack.ogg', 75, TRUE)
	visible_message(span_danger("[src] tears the tongue out of [C]'s mouth!"))

// TONGUE STEALING SECTION, END

// TERRITORY RADIO GIMMICK SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/MuteRadios()
	for(var/mob/living/carbon/human/H in listening)
		for(var/obj/item/radio/R in H.get_all_contents_type(/obj/item/radio))
			if(!R.on)
				continue
			R.on = FALSE
			to_chat(H, span_warning("\The [R] crackles and goes dead."))
			if(R in muted_radios)
				continue
			muted_radios += R
			RegisterSignal(R, COMSIG_PARENT_QDELETING, PROC_REF(OnMutedRadioDeleted))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RestoreRadios()
	for(var/obj/item/radio/R in muted_radios)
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

// TERRITORY RADIO GIMMICK SECTION, END

// TERRITORY SPEECH SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/TrackSpeakers()
	for(var/mob/living/carbon/human/H in GLOB.human_list)
		if(H in listening)
			continue
		if(!territory.Contains(get_turf(H)))
			continue
		RegisterSignal(H, COMSIG_MOVABLE_HEAR, PROC_REF(OnHear))
		RegisterSignal(H, COMSIG_MOB_EMOTE, PROC_REF(OnEmote))
		listening += H
	for(var/mob/living/carbon/human/H in listening)
		if(!QDELETED(H) && territory.Contains(get_turf(H)))
			continue
		StopListening(H)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/StopListening(mob/living/carbon/human/H)
	UnregisterSignal(H, list(COMSIG_MOVABLE_HEAR, COMSIG_MOB_EMOTE))
	listening -= H

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/OnHear(mob/living/carbon/human/hearer, list/hearing_args)
	SIGNAL_HANDLER
	if(hearing_args[HEARING_SPEAKER] != hearer)
		return
	var/list/message_mods = hearing_args[7]
	if(message_mods[WHISPER_MODE])
		return
	AddRecorded(hearer, speech_stacks)
	var/turf/T = get_turf(hearer)
	heard_turfs -= T
	heard_turfs += T
	if(length(heard_turfs) > max_heard_turfs)
		heard_turfs.Cut(1, 2)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/SelectPatrolLocation()
	for(var/i in length(heard_turfs) to 1 step -1)
		var/turf/T = heard_turfs[i]
		heard_turfs.Cut(i, i + 1)
		if(territory.Contains(T))
			return T
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/OnEmote(mob/living/carbon/human/emoter, datum/emote/P, act, m_type, message, intentional)
	SIGNAL_HANDLER
	if(!(P.key in record_emotes))
		return
	AddRecorded(emoter, emote_stacks)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/AddRecorded(mob/living/carbon/human/H, amount)
	var/datum/status_effect/stacking/aphonia_recorded/R = H.has_status_effect(/datum/status_effect/stacking/aphonia_recorded)
	if(R)
		R.add_stacks(amount)
		return
	R = H.apply_status_effect(/datum/status_effect/stacking/aphonia_recorded, amount)
	if(R)
		R.SetDistortion(src)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/ForceScream(mob/living/carbon/human/H, bonus_chance)
	var/chance = 100 - get_attribute_level(H, FORTITUDE_ATTRIBUTE) / 2 + bonus_chance
	chance = max(scream_min_chance, chance)
	if(!prob(chance))
		return
	H.emote("screams")

// TERRITORY SPEECH SECTION, END

// COMBAT SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/AttackingTarget(atom/attacked_target)
	if(!can_act)
		return FALSE
	if(ring_cooldown <= world.time)
		return Ring()
	return OpenFire(attacked_target)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/OpenFire(atom/A)
	if(!can_act)
		return FALSE
	if(ranged_cooldown > world.time)
		return FALSE
	ranged_cooldown = world.time + ranged_cooldown_time
	shots_fired++
	if(shots_fired >= feedback_every)
		shots_fired = 0
		INVOKE_ASYNC(src, PROC_REF(Feedback), A)
		return TRUE
	DiskShot(A)
	return TRUE

// All of the diffrent attacks are mainly copied from KoD, with their custom attacks.
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/DiskShot(atom/aim)
	face_atom(aim)
	var/dir_to_target = get_dir(src, aim)
	for(var/side in list(turn(dir_to_target, 90), turn(dir_to_target, -90)))
		var/turf/T = get_step(src, side)
		if(!T || T.density)
			T = get_turf(src)
		var/obj/projectile/P = DeferProjectile(/obj/projectile/aphonia_disk, aim, T, disk_telegraph)
		animate(P, alpha = 255, time = disk_telegraph)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/Feedback(atom/aim)
	can_act = FALSE
	visible_message(span_danger("[src]'s core flares, and it screeches with feedback!"))
	for(var/i in 1 to feedback_disks)
		var/obj/projectile/P = DeferProjectile(/obj/projectile/aphonia_disk, aim, get_turf(src), large_telegraph + (i - 1) * feedback_delay)
		P.spread = feedback_spread
		animate(P, alpha = 255, time = large_telegraph)
	SLEEP_CHECK_DEATH(large_telegraph + feedback_disks * feedback_delay)
	can_act = TRUE

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/Ring()
	ring_cooldown = world.time + ring_cooldown_time
	can_act = FALSE
	visible_message(span_danger("A ring of static gathers around [src]!"))
	for(var/dir in GLOB.alldirs)
		var/turf/start = get_step(src, dir)
		if(!start || start.density)
			continue
		var/turf/aim = get_ranged_target_turf(src, dir, 10)
		var/obj/projectile/P = DeferProjectile(/obj/projectile/aphonia_disk/ring, aim, start, large_telegraph)
		animate(P, alpha = 255, time = large_telegraph)
	SLEEP_CHECK_DEATH(large_telegraph)
	can_act = TRUE
	return TRUE

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/UpdateBarrier()
	ChangeResistances(barrier_resistances[batteries_left + 1])
	cut_overlay(barrier_overlay)
	if(!batteries_left)
		FadeStatic()
		return
	barrier_overlay.alpha = barrier_alpha[batteries_left + 1]
	add_overlay(barrier_overlay)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/BarrierShock(atom/source)
	if(!batteries_left)
		return
	if(!ishuman(source))
		return
	var/mob/living/carbon/human/H = source
	if(next_shock[H] > world.time)
		return
	next_shock[H] = world.time + shock_cooldown_base - batteries_left * shock_cooldown_per_battery
	playsound(H, 'sound/effects/sparks1.ogg', 50, TRUE)
	to_chat(H, span_userdanger("The barrier around [src] shocks you!"))
	H.deal_damage(shock_damage, BLACK_DAMAGE, src, attack_type = (ATTACK_TYPE_COUNTER))
	ForceScream(H, shock_scream_bonus)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/ClearShockCooldowns()
	for(var/attacker in next_shock)
		if(next_shock[attacker] <= world.time)
			next_shock -= attacker

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SungLine(line, word)
	var/split = findtext(line, blank_marker)
	if(!split)
		return Falter(line)
	var/before = copytext(line, 1, split)
	var/after = copytext(line, split + length(blank_marker))
	return "[Falter(before)][word][Falter(after)]"

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/Falter(text)
	var/list/words = splittext(text, " ")
	for(var/i in 1 to length(words) - 1)
		if(prob(pause_chance))
			words[i] += pause_mark
	return jointext(words, " ")

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SingLine(message)
	if(length(taken_names))
		name = pick(taken_names)
	say(message)
	name = initial(name)

// COMBAT SECTION, END

// PUZZLE SECTION, START
/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SpawnBatteries()
	var/list/spots = BatteryTurfs(length(song_lines))
	var/i = 0
	for(var/title in song_lines)
		i++
		var/obj/structure/aphonia_battery/B = new(spots[i])
		B.SetSong(title)
		B.owner = src
		Own(B)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/BatteryTurfs(count)
	var/list/open = list()
	for(var/turf/T in territory.claimed)
		if(T == get_turf(src))
			continue
		if(converted[T])
			continue
		if(locate(/obj/effect/aphonia_static) in T)
			continue
		if(T.is_blocked_turf(TRUE))
			continue
		open += T
	shuffle_inplace(open)
	var/list/chosen = list()
	for(var/turf/T in open)
		if(length(chosen) >= count)
			break
		var/too_close = FALSE
		for(var/turf/C in chosen)
			if(get_dist(T, C) < battery_spacing)
				too_close = TRUE
				break
		if(!too_close)
			chosen += T
	for(var/turf/T in open)
		if(length(chosen) >= count)
			break
		if(!(T in chosen))
			chosen += T
	while(length(chosen) < count)
		chosen += get_turf(src)
	return chosen

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RollSongWords()
	for(var/title in song_lines)
		var/list/fill = list()
		for(var/list/options in song_words[title])
			fill += pick(options)
		var/key = rand(1, length(fill))
		song_fill[title] = fill
		song_key_line[title] = key
		song_word[title] = fill[key]

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RadioLine(title, index)
	var/list/lines = song_lines[title]
	if(index == song_key_line[title])
		return replacetext(lines[index], blank_marker, censor_mark)
	var/list/fill = song_fill[title]
	return replacetext(lines[index], blank_marker, fill[index])

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/BroadcastInterval()
	return broadcast_intervals[territory.stage + 1]

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/CheckBroadcast()
	if(broadcasting)
		return
	if(next_broadcast > world.time)
		return
	next_broadcast = world.time + BroadcastInterval()
	INVOKE_ASYNC(src, PROC_REF(Broadcast))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/Broadcast()
	broadcasting = TRUE
	broadcast_index = broadcast_index % length(song_lines) + 1
	var/title = song_lines[broadcast_index]
	for(var/mob/living/carbon/human/H in RadioListeners())
		to_chat(H, span_notice("Your radio crackles. An old ad comes through, one that stopped airing years ago."))
	SendRadioLine("\[K Corp - edited for broadcast\] [title]")
	SingLine("\[[title]\]")
	var/list/lines = song_lines[title]
	var/list/fill = song_fill[title]
	for(var/i in 1 to length(lines))
		SLEEP_CHECK_DEATH(line_delay)
		SendRadioLine(RadioLine(title, i))
		SingLine(SungLine(lines[i], fill[i]))
	broadcasting = FALSE

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RadioListeners()
	var/list/listeners = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		var/turf/T = get_turf(H)
		if(!T || T.z != z)
			continue
		if(!HasWorkingRadio(H))
			continue
		listeners += H
	return listeners

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/HasWorkingRadio(mob/living/carbon/human/H)
	for(var/obj/item/radio/R in H.get_all_contents_type(/obj/item/radio))
		if(R.on && R.listening)
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SendRadioLine(message)
	var/speaker = span_name("\[Public Radio Channel\] [initial(name)]")
	var/spoken = span_message("[say_mod(message)], \"[message]\"")
	var/rendered = span_radio("[speaker] [spoken]")
	for(var/mob/living/carbon/human/H in RadioListeners())
		to_chat(H, rendered)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/BuildSickroom()
	var/list/turfs = RoomTurfs()
	ApplyCenterEffects(turfs)
	var/turf/cabinet_turf = RoomTurf(turfs, 2)
	var/obj/structure/bed/aphonia/bed = new(RoomTurf(turfs, 1))
	Own(bed)
	var/obj/structure/filingcabinet/chestdrawer/aphonia/cabinet = new(cabinet_turf)
	cabinet.owner = src
	Own(cabinet)
	var/obj/item/paper/aphonia_report/report = new(cabinet)
	report.FillIn(singer_name)
	Own(report)
	var/obj/item/taperecorder/aphonia/recorder = new(cabinet)
	Own(recorder)
	Own(recorder.mytape)
	var/obj/structure/aphonia_radio/radio = new(RoomTurf(turfs, 3))
	Own(radio)
	var/list/covered = turfs.Copy()
	for(var/turf/T in converted)
		if(!(T in covered))
			covered += T
	for(var/turf/T in covered)
		Own(new /obj/effect/aphonia_static(T))

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RoomTurfs()
	var/list/turfs = list(territory.origin)
	for(var/turf/T in RANGE_TURFS(room_radius, territory.origin))
		if(T == territory.origin)
			continue
		if(territory.Contains(T))
			turfs += T
	return turfs

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/RoomTurf(list/turfs, index)
	return turfs[min(index, length(turfs))]

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/ApplyCenterEffects(list/turfs)
	for(var/turf/open/T in turfs)
		if(!converted[T])
			if(!istype(T, room_floor))
				converted[T] = T.type
				T.ChangeTurf(room_floor)
		for(var/dir in GLOB.cardinals)
			var/turf/next = get_step(T, dir)
			if(!next)
				continue
			if(converted[next])
				continue
			if(!isclosedturf(next))
				continue
			if(istype(next, room_wall))
				continue
			converted[next] = next.type
			next.ChangeTurf(room_wall)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/FadeStatic()
	for(var/obj/effect/aphonia_static/S in owned)
		animate(S, alpha = 0, time = static_fade)
		QDEL_IN(S, static_fade)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/OnStageChange(old_stage, new_stage)
	. = ..()
	MoveBatteries()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/MoveBatteries()
	var/list/working = list()
	for(var/obj/structure/aphonia_battery/B in owned)
		if(!B.drained)
			working += B
	if(!length(working))
		return
	var/list/spots = BatteryTurfs(length(working))
	for(var/i in 1 to length(working))
		var/obj/structure/aphonia_battery/B = working[i]
		do_sparks(2, FALSE, B)
		B.forceMove(spots[i])
		do_sparks(2, FALSE, B)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, list/message_mods = list())
	. = ..()
	if(stat == DEAD)
		return
	if(undistorting)
		return
	if(!ishuman(speaker))
		return
	if(!SaidName(raw_message))
		return
	if(batteries_left)
		NameHint()
		return
	Undistort()

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/SaidName(spoken)
	var/list/words = splittext(lowertext(spoken), regex(@"[^a-z']+"))
	var/heard = " [jointext(words, " ")] "
	return findtext(heard, " [lowertext(singer_name)] ")

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/NameHint()
	if(next_name_hint > world.time)
		return
	next_name_hint = world.time + name_hint_cooldown
	visible_message(span_warning("[src] flinches. The batteries hold the voice back."))
	for(var/obj/structure/aphonia_battery/B in owned)
		if(!B.drained)
			do_sparks(2, FALSE, B)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/Undistort()
	undistorting = TRUE
	can_act = FALSE
	territory.paused = TRUE
	LoseTarget()
	toggle_ai(AI_OFF)
	visible_message(span_notice("[src] goes still at the sound of the name. The static in its core falls quiet, and for a moment it almost sounds like breathing."))
	add_filter("aphonia_rays", 1, rays_filter(size = 4, color = undistort_color, offset = 0, density = 10, threshold = 0.15))
	transition_filter("aphonia_rays", undistort_time, list("size" = 120, "offset" = 90), SINE_EASING | EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(FinishUndistort)), undistort_time)

/mob/living/simple_animal/hostile/distortion/advanced/aphonia/proc/FinishUndistort()
	if(stat == DEAD)
		return
	Unmanifest()

// PUZZLE SECTION, END

/obj/projectile/aphonia_disk
	name = "sound disk"
	desc = "A spinning disc of humming static. It sounds like a voice, cut off mid-word."
	icon_state = "aphonia_disk"
	damage_type = BLACK_DAMAGE
	damage = 15
	speed = 1.6
	alpha = 0
	hitsound = 'sound/weapons/slice.ogg'
	ricochets_max = 2
	ricochet_chance = 100
	ricochet_decay_chance = 1
	ricochet_decay_damage = 1
	ricochet_incidence_leeway = 0
	var/damage_per_record = 5

/obj/projectile/aphonia_disk/check_ricochet_flag(atom/A)
	if(istype(A, /turf/closed))
		return TRUE
	if(istype(A, /obj/structure/window))
		return TRUE
	if(istype(A, /obj/machinery/door))
		return TRUE
	return FALSE

/obj/projectile/aphonia_disk/can_hit_target(atom/target, direct_target = FALSE, ignore_loc = FALSE, cross_failed = FALSE)
	if(!fired)
		return FALSE
	if(target == firer)
		return FALSE
	return ..()

/obj/projectile/aphonia_disk/fire(angle, atom/direct_target)
	playsound(src, 'sound/weapons/ego/harmony1.ogg', 40, TRUE)
	. = ..()
	for(var/mob/living/L in starting)
		if(QDELETED(src))
			return
		if(!can_hit_target(L, ignore_loc = TRUE))
			continue
		Impact(L)

/obj/projectile/aphonia_disk/prehit_pierce(atom/A)
	damage = initial(damage)
	if(isliving(A))
		var/mob/living/L = A
		var/datum/status_effect/stacking/aphonia_recorded/R = L.has_status_effect(/datum/status_effect/stacking/aphonia_recorded)
		if(R)
			damage += R.stacks * damage_per_record
	return ..()

/obj/projectile/aphonia_disk/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(!ishuman(target))
		return
	if(!istype(firer, /mob/living/simple_animal/hostile/distortion/advanced/aphonia))
		return
	var/mob/living/simple_animal/hostile/distortion/advanced/aphonia/A = firer
	A.ForceScream(target, 0)

/obj/projectile/aphonia_disk/ring
	ricochets_max = 3

/datum/status_effect/stacking/aphonia_recorded
	id = "aphonia_recorded"
	alert_type = /atom/movable/screen/alert/status_effect/aphonia_recorded
	max_stacks = 10
	consumed_on_threshold = FALSE
	tick_interval = 1 SECONDS
	var/mob/living/simple_animal/hostile/distortion/advanced/aphonia/distortion
	var/decay_interval = 10 SECONDS
	var/next_decay = 0
	var/mutable_appearance/scanline

/atom/movable/screen/alert/status_effect/aphonia_recorded
	name = "Recorded"
	desc = "Something has your voice on tape, and it is coming for the rest. Stay quiet and leave its territory to let the recording fade."
	icon = 'ModularLobotomy/_Lobotomyicons/status_sprites.dmi'
	icon_state = "aphonia_recorded_alert_1"

/datum/status_effect/stacking/aphonia_recorded/on_apply()
	. = ..()
	if(!.)
		return
	next_decay = world.time + decay_interval
	scanline = mutable_appearance('ModularLobotomy/_Lobotomyicons/status_sprites.dmi', "aphonia_recorded")
	scanline.blend_mode = BLEND_INSET_OVERLAY
	scanline.pixel_x = -owner.pixel_x
	owner.add_overlay(scanline)

/datum/status_effect/stacking/aphonia_recorded/on_remove()
	owner.cut_overlay(scanline)
	if(distortion)
		if(owner in distortion.provoked_by)
			distortion.OnProvokerDeleted(owner)
		UnregisterSignal(distortion, COMSIG_PARENT_QDELETING)
		distortion = null
	return ..()

/datum/status_effect/stacking/aphonia_recorded/tick()
	if(!can_have_status())
		qdel(src)
		return
	UpdateAlert()
	if(world.time < next_decay)
		return
	next_decay = world.time + decay_interval
	if(IsInside())
		return
	add_stacks(-1)

/datum/status_effect/stacking/aphonia_recorded/add_stacks(stacks_added)
	. = ..()
	if(QDELETED(src))
		return
	UpdateAlert()

/datum/status_effect/stacking/aphonia_recorded/proc/IsInside()
	if(!distortion)
		return FALSE
	return distortion.territory.Contains(get_turf(owner))

/datum/status_effect/stacking/aphonia_recorded/proc/UpdateAlert()
	if(!linked_alert)
		return
	if(IsInside())
		linked_alert.icon_state = "aphonia_recorded_alert_inside_[stacks]"
		return
	linked_alert.icon_state = "aphonia_recorded_alert_[stacks]"

/datum/status_effect/stacking/aphonia_recorded/proc/SetDistortion(mob/living/simple_animal/hostile/distortion/advanced/aphonia/new_distortion)
	distortion = new_distortion
	RegisterSignal(distortion, COMSIG_PARENT_QDELETING, PROC_REF(OnDistortionDeleted))

/datum/status_effect/stacking/aphonia_recorded/proc/OnDistortionDeleted(datum/source)
	SIGNAL_HANDLER
	distortion = null

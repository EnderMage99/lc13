/obj/structure/aphonia_battery
	name = "voice-locked battery"
	desc = "A humming pillar wired into the air itself. Arcs of static jump from it toward something you can't see."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "shield_wall_gen_on"
	anchored = TRUE
	density = FALSE
	resistance_flags = INDESTRUCTIBLE
	flags_1 = HEAR_1
	var/title
	var/mob/living/simple_animal/hostile/distortion/advanced/aphonia/owner
	var/drained = FALSE
	var/next_error = 0
	var/error_cooldown = 2 SECONDS

/obj/structure/aphonia_battery/Destroy()
	owner = null
	return ..()

/obj/structure/aphonia_battery/examine(mob/user)
	. = ..()
	if(drained)
		. += span_notice("It is dark and silent.")

/obj/structure/aphonia_battery/Hear(message, atom/movable/speaker, message_langs, raw_message, radio_freq, spans, list/message_mods = list())
	. = ..()
	if(drained)
		return
	if(!owner)
		return
	if(!ishuman(speaker))
		return
	if(SaidWord(raw_message, owner.song_word[title]))
		Drain()
		return
	if(next_error > world.time)
		return
	next_error = world.time + error_cooldown
	playsound(src, 'sound/machines/terminal_error.ogg', 50, TRUE)
	say("ERROR. ANOTHER KEYWORD IS NEEDED.")

/obj/structure/aphonia_battery/proc/Drain()
	drained = TRUE
	icon_state = "shield_wall_gen"
	playsound(src, 'sound/machines/terminal_off.ogg', 50, TRUE)
	visible_message(span_notice("[src] sparks once and goes dark."))
	owner.batteries_left--
	owner.UpdateBarrier()

/obj/structure/aphonia_battery/proc/SetSong(new_title)
	title = new_title
	desc = "[initial(desc)] A scratched label on its side reads: \"[title]\", the K Corp ad it was wired to."

/obj/structure/aphonia_battery/proc/SaidWord(spoken, word)
	var/list/words = splittext(lowertext(spoken), regex(@"[^a-z']+"))
	return (lowertext(word) in words)

/obj/structure/bed/aphonia
	name = "sickbed"
	desc = "A narrow bed with stiff white sheets. The pillow is pressed flat, as if someone lay here for a very long time."
	resistance_flags = INDESTRUCTIBLE
	flags_1 = NODECONSTRUCT_1

/obj/structure/filingcabinet/chestdrawer/aphonia
	name = "bedside cabinet"
	desc = "A small white cabinet beside the bed. A patient number is stenciled on the top drawer."
	density = FALSE
	resistance_flags = INDESTRUCTIBLE
	flags_1 = NODECONSTRUCT_1
	var/mob/living/simple_animal/hostile/distortion/advanced/aphonia/owner

/obj/structure/filingcabinet/chestdrawer/aphonia/Destroy()
	owner = null
	return ..()

/obj/structure/filingcabinet/chestdrawer/aphonia/ui_interact(mob/user)
	if(!owner)
		return ..()
	if(owner.batteries_left)
		to_chat(user, span_warning("The drawers are held shut by static."))
		return
	return ..()

/obj/effect/aphonia_static
	name = "static"
	desc = "Hissing grey static, crawling over the surface like it's alive."
	icon = 'icons/effects/effects.dmi'
	icon_state = "static_base"
	alpha = 255
	anchored = TRUE
	layer = ABOVE_OBJ_LAYER
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	var/list/hidden = list()

/obj/effect/aphonia_static/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	Hide(T)
	for(var/atom/movable/AM in T)
		Hide(AM)
	RegisterSignal(T, COMSIG_ATOM_ENTERED, PROC_REF(OnEntered))
	RegisterSignal(T, COMSIG_ATOM_EXITED, PROC_REF(OnExited))

/obj/effect/aphonia_static/Destroy()
	for(var/atom/A in hidden)
		A.mouse_opacity = hidden[A]
	hidden.Cut()
	return ..()

/obj/effect/aphonia_static/proc/Hide(atom/A)
	if(A == src)
		return
	if(ismob(A))
		return
	if(A in hidden)
		return
	hidden[A] = A.mouse_opacity
	A.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/aphonia_static/proc/Reveal(atom/A)
	if(!(A in hidden))
		return
	A.mouse_opacity = hidden[A]
	hidden -= A

/obj/effect/aphonia_static/proc/OnEntered(datum/source, atom/movable/arrived, atom/old_loc)
	SIGNAL_HANDLER
	Hide(arrived)

/obj/effect/aphonia_static/proc/OnExited(datum/source, atom/movable/gone, atom/new_loc)
	SIGNAL_HANDLER
	Reveal(gone)

/obj/structure/aphonia_radio
	name = "old radio"
	desc = "A battered radio with its speaker grille dented in, as if something hit it hard. It is still tuned to a K Corp station, and it still hisses."
	icon = 'ModularLobotomy/_Lobotomyicons/32x32.dmi'
	icon_state = "radio-on"
	anchored = TRUE
	density = FALSE
	resistance_flags = INDESTRUCTIBLE

/obj/item/paper/aphonia_report
	name = "medical report"

/obj/item/paper/aphonia_report/proc/FillIn(patient)
	info = "<b>Patient:</b> [patient]<br>"
	info += "<b>Diagnosis:</b> aphonia.<br>"
	info += "<b>Injury:</b> crushed larynx, vocal cords torn.<br>"
	info += "<b>Cause, as reported:</b> accident (fall).<br>"
	info += "<b>Note:</b> injuries are not consistent with a fall.<br>"
	info += "<b>Prognosis:</b> full recovery with one K Corp Helapoiesis ampule.<br>"
	info += "<b>Cost:</b> 120,000 Ahn. Patient unable to pay.<br>"
	info += "Treatment declined. Discharged to home care."
	update_icon()

/obj/item/tape/aphonia
	name = "tape labeled 'last session'"
	desc = "A worn tape. The label is written in a shaky hand."
	icon_state = "tape_white"
	storedinfo = list(
		"A radio crackles. A cheerful jingle starts to play.",
		span_game_say(span_name("Radio") + span_message(" sings,") + " \"...one green drop for those who *BEEP*...\""),
		"A rasping breath. Someone tries to sing along, and nothing comes out.",
		span_game_say(span_name("Radio") + span_message(" sings,") + " \"...for those who *BEEP*...\""),
		"Something hits the radio, hard. Static.",
		"Silence. Then, very faint, someone humming.",
		"The humming breaks apart into static, and the static starts to sing.",
		"The tape ends.",
	)
	timestamp = list(2, 6, 10, 14, 18, 22, 26, 30)

/obj/item/taperecorder/aphonia
	starting_tape_type = /obj/item/tape/aphonia

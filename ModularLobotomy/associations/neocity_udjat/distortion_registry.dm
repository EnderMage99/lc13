/obj/machinery/computer/distortion_registry
	name = "distortion registry"
	desc = "An LCA Udjat terminal for recording Distortions from photographs."
	icon_screen = "udjat_registry"
	icon_keyboard = "udjat_key"
	resistance_flags = INDESTRUCTIBLE
	var/datum/picture/current_picture
	var/list/current_distortions = list()
	var/name_length = 64
	var/text_length = 1024
	var/max_scale = 10
	var/max_district = 25

/obj/machinery/computer/distortion_registry/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/photo))
		return ..()
	var/obj/item/photo/photo = I
	if(!photo.picture)
		to_chat(user, span_warning("[photo] is blank."))
		return TRUE

	var/list/found = list()
	for(var/mob/living/simple_animal/hostile/distortion/D in photo.picture.mobs_seen)
		// The |= adds the seen distortion's path to the found list. It also prevents duplicates.
		found |= D.type
	if(!length(found))
		to_chat(user, span_warning("[src] finds no Distortion in [photo]."))
		return TRUE
	current_picture = photo.picture
	current_distortions = found
	//This proc forces the UI to update for everyone who is reviewing the terminal. So they could see the new data.
	update_static_data_for_all_viewers()
	to_chat(user, span_notice("[src] reads [photo]. [length(found)] Distortion\s in frame."))
	return TRUE

/obj/machinery/computer/distortion_registry/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DistortionRegistry", name)
		ui.open()

/obj/machinery/computer/distortion_registry/ui_static_data(mob/user)
	var/list/data = list()
	//Sending over the current picture and the current distortions to the UI!
	data["photo"] = current_picture ? icon2base64(current_picture.picture_image) : null
	data["distortion_count"] = length(current_distortions)
	return data

/obj/machinery/computer/distortion_registry/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	//We check if we pressed the commit button
	if(action != "commit" || !current_picture)
		return
	var/list/record = list()

	//We check the
	for(var/key in list("name", "risk", "scale", "sin", "district", "visual", "behavior", "taboo", "handling"))
		// This gets the text written within the params, and records it as a text var.
		// For the name, there is a limit for how long it can be, in order to prevent players from messing up the UI.
		var/text = trim(params[key], (key == "name" ? name_length : text_length) + 1)
		if(!text)
			to_chat(usr, span_warning("The record is incomplete. Fill in every field."))
			return TRUE
		// This checks for prohibited words, since this is going to be persistent across rounds, I am adding this extra check
		// Used in code\modules\mob\living\living_say.dm, line 104
		if(CHAT_FILTER_CHECK(text))
			to_chat(usr, span_warning("The record contains a word prohibited in IC chat."))
			return TRUE
		record[key] = text
	if(!(record["risk"] in list("ZAYIN", "TETH", "HE", "WAW", "ALEPH")))
		return TRUE
	if(!(record["sin"] in list("IR", "LU", "PI", "GU", "TR", "SU", "IN")))
		return TRUE
	// ISINRANGE is proc that just checks if a number is between 2 numbers.
	if(!ISINRANGE(text2num(record["scale"]), 1, max_scale) || !ISINRANGE(text2num(record["district"]), 1, max_district))
		return TRUE
	to_chat(usr, span_notice("Record accepted."))
	return TRUE

/obj/machinery/computer/distortion_registry
	name = "distortion registry"
	desc = "An LCA Udjat terminal for recording Distortions from photographs."
	icon_screen = "udjat_registry"
	icon_keyboard = "udjat_key"
	resistance_flags = INDESTRUCTIBLE
	var/datum/picture/current_picture
	var/list/current_distortions = list()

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

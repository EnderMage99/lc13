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
	to_chat(user, span_notice("[src] reads [photo]. [length(found)] Distortion\s in frame."))
	return TRUE

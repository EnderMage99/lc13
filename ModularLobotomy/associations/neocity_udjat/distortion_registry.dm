/obj/machinery/computer/distortion_registry
	name = "distortion registry"
	desc = "An LCA Udjat terminal for recording Distortions from photographs."
	icon_screen = "udjat_registry"
	icon_keyboard = "udjat_key"
	resistance_flags = INDESTRUCTIBLE
	var/datum/picture/current_picture
	var/current_scribble
	// This holds a list of paths of the distortions within the current_picture
	// The reason we are storing paths instead of mobs, is due to distortions
	// deleting themselves on death. So if someone takes a photo and then the distortion
	// is killed, it could cause issues reading their info.
	var/list/current_distortions = list()
	var/chosen_distortion
	var/name_length = 64
	var/text_length = 2048
	var/max_scale = 10
	var/max_district = 25
	var/list/files = list()
	var/next_file = 1
	var/next_entry = 1
	var/save_path = "data/distortion_registry.json"
	var/archive_loaded = FALSE
	var/list/viewed_files = list()
	var/list/photo_cache = list()

/obj/machinery/computer/distortion_registry/Initialize(mapload)
	. = ..()
	LoadArchive()

/obj/machinery/computer/distortion_registry/proc/LoadArchive()
	var/archive_file = file(save_path)
	if(!fexists(archive_file))
		archive_loaded = TRUE
		return
	// Decodes a json file into list of distortion files, code\controllers\subsystem\persistence.dm used as reference
	var/list/json = json_decode(file2text(archive_file))
	if(!islist(json) || !islist(json["files"]))
		stack_trace("[src] could not read [save_path]. Saving is off so the file is not overwritten.")
		return
	// A list of all distortion files
	files = json["files"]
	// The number for the next file
	next_file = json["next_file"]
	// the entry number the next record will get, counted across the whole archive
	next_entry = json["next_entry"]
	archive_loaded = TRUE

/obj/machinery/computer/distortion_registry/proc/SaveArchive()
	if(!archive_loaded)
		return
	// Removes the old archive file, and then writes a new json file to save all of the distortion records.
	// Looked at code\modules\photography\_pictures.dm for reference.
	var/archive_file = file(save_path)
	fdel(archive_file)
	WRITE_FILE(archive_file, json_encode(list("files" = files, "next_file" = next_file, "next_entry" = next_entry)))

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
	current_scribble = photo.scribble
	current_distortions = found
	chosen_distortion = length(found) == 1 ? found[1] : null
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
	data["picture_ref"] = current_picture ? REF(current_picture) : null
	// We are also sending over the limits here, so we don't have to adjust DistortionRegistry.js directly
	data["name_length"] = name_length
	data["text_length"] = text_length
	data["max_scale"] = max_scale
	data["max_district"] = max_district
	var/list/target_file = chosen_distortion ? files["[chosen_distortion]"] : null
	data["record_number"] = target_file ? length(target_file["records"]) + 1 : 1
	var/list/target_top = target_file ? TopRecord(target_file) : null
	data["suggested_name"] = target_top?["name"]
	data["file_number"] = target_file ? target_file["number"] : next_file
	data["file_records"] = target_file ? OpenRecords(target_file) : 0
	data["round"] = GLOB.round_id
	var/archive_count = 0
	for(var/file_key in files)
		archive_count += OpenRecords(files[file_key])
	data["archive_count"] = archive_count
	data["recorder"] = user.mind?.assigned_role ? "[user.real_name], [user.mind.assigned_role]" : user.real_name
	data["subject_count"] = current_picture ? length(current_picture.mobs_seen) : 0
	data["photo_tiles"] = current_picture ? "[current_picture.psize_x / world.icon_size]x[current_picture.psize_y / world.icon_size]" : null
	data["scribble"] = current_scribble
	data["chosen"] = chosen_distortion ? current_distortions.Find(chosen_distortion) : null
	var/list/subjects = list()
	// If the photo contains more than 1 distortion, we save their icons, and other data about them.
	if(length(current_distortions) > 1)
		// We need to use the "as anything", since loops by default skip over paths, due to it using istype().
		for(var/mob/living/simple_animal/hostile/distortion/distortion_type as anything in current_distortions)
			var/list/subject_file = files["[distortion_type]"]
			// Use the TopRecord to find the highest rated record for this distortion, and use its name for it.
			var/list/subject_top = subject_file ? TopRecord(subject_file) : null
			subjects += list(list(
				"known_as" = subject_top?["name"],
				"icon" = icon2base64(icon(initial(distortion_type.icon), initial(distortion_type.icon_state), SOUTH, 1)),
				"file" = subject_file ? subject_file["number"] : null,
				"records" = subject_file ? length(subject_file["records"]) : 0,
			))
	data["subjects"] = subjects
	var/is_admin = check_rights_for(user.client, R_ADMIN)
	data["is_admin"] = is_admin
	// Creates an archive list out of the files list
	var/list/archive = list()
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		var/list/records = distortion_file["records"]
		var/list/votes = distortion_file["votes"]
		var/list/counts = CountVotes(distortion_file)
		var/list/approvals = counts["approvals"]
		var/list/disapprovals = counts["disapprovals"]
		var/list/my_vote = votes?[user.ckey]
		var/list/top = TopRecord(distortion_file)
		var/list/shown_records = list()
		for(var/i in 1 to length(records))
			var/list/record = records[i]
			//If the record is closed, hide it unless you are an admin.
			if(record["closed"] && !is_admin)
				continue
			var/list/shown = record.Copy()
			shown["number"] = i
			shown["can_close"] = !record["closed"] && CanClose(user, record)
			shown["approvals"] = approvals["[record["entry"]]"] || 0
			shown["disapprovals"] = disapprovals["[record["entry"]]"] || 0
			shown["my_vote"] = my_vote && my_vote["entry"] == record["entry"] ? my_vote["value"] : 0
			shown["can_vote"] = !record["closed"] && record["ckey"] != user.ckey
			shown["top"] = record == top
			if(!is_admin)
				shown -= "ckey"
			shown_records += list(shown)
		if(!length(shown_records))
			continue
		archive += list(list("number" = distortion_file["number"], "name" = top?["name"], "records" = shown_records))
	data["archive"] = archive
	var/list/viewed_file
	// For every list within the archive, to check which file we are currently viewing
	for(var/list/archive_file in archive)
		if(archive_file["number"] == viewed_files[user.ckey])
			viewed_file = archive_file
	if(!viewed_file && length(archive))
		viewed_file = archive[1]
	// Once we find the file we are viewing, we find its records' photo_ids
	// and then use it to show for each record
	if(viewed_file)
		data["viewed_file"] = viewed_file["number"]
		for(var/list/shown in viewed_file["records"])
			shown["photo"] = RecordPhoto(shown["photo_id"])
	return data

/obj/machinery/computer/distortion_registry/proc/RecordPhoto(photo_id)
	if(!photo_id)
		return null
	// We check if the photo_id is not within our photo cache, if it is not
	// then we load the picture and save its icon. load_picture_from_disk() is from
	// code\modules\photography\_pictures.dm, line 92.
	if(!(photo_id in photo_cache))
		var/datum/picture/loaded = load_picture_from_disk(photo_id)
		photo_cache[photo_id] = loaded ? icon2base64(loaded.picture_image) : null
	return photo_cache[photo_id]

// Basically, every distortion file has a list of votes, that could look like this:
// votes = list(
// "ckey_1" = list("entry" = 3, "value" = 1),
// "ckey_2" = list("entry" = 2, "value" = -1),
// "ckey_3" = list("entry" = 3, "value" = 1),
// "ckey_4" = list("entry" = 5, "value" = -1))
/obj/machinery/computer/distortion_registry/proc/CountVotes(list/distortion_file)
	var/list/votes = distortion_file["votes"]
	var/list/approvals = list()
	var/list/disapprovals = list()
	for(var/voter in votes)
		var/list/vote = votes[voter]
		if(vote["value"] > 0)
			approvals["[vote["entry"]]"]++
		else
			disapprovals["[vote["entry"]]"]++
	return list("approvals" = approvals, "disapprovals" = disapprovals)

// This reports the highest rated Record within a distortion file
/obj/machinery/computer/distortion_registry/proc/TopRecord(list/distortion_file)
	var/list/counts = CountVotes(distortion_file)
	var/list/approvals = counts["approvals"]
	var/list/disapprovals = counts["disapprovals"]
	var/list/top
	var/top_score
	var/top_approvals
	for(var/list/record in distortion_file["records"])
		// If it is closed, don't show it.
		if(record["closed"])
			continue
		var/record_approvals = approvals["[record["entry"]]"] || 0
		var/score = record_approvals - (disapprovals["[record["entry"]]"] || 0)
		if(!top || score > top_score || (score == top_score && record_approvals >= top_approvals))
			top = record
			top_score = score
			top_approvals = record_approvals
	return top

// Returns the total number of records within a distortion_file
/obj/machinery/computer/distortion_registry/proc/OpenRecords(list/distortion_file)
	. = 0
	for(var/list/record in distortion_file["records"])
		if(!record["closed"])
			.++

/obj/machinery/computer/distortion_registry/proc/CanClose(mob/user, list/record)
	return user.ckey == record["ckey"] || check_rights_for(user.client, R_ADMIN)

// This proc allows us to find a particular record, by scanning all distortion files.
/obj/machinery/computer/distortion_registry/proc/FindRecord(entry)
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		for(var/list/record in distortion_file["records"])
			if(record["entry"] == entry)
				return record

// This proc finds a distortion file, based on the particular record
/obj/machinery/computer/distortion_registry/proc/FindFile(entry)
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		for(var/list/record in distortion_file["records"])
			if(record["entry"] == entry)
				return distortion_file

/obj/machinery/computer/distortion_registry/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	if(action == "view_file")
		viewed_files[usr.ckey] = text2num(params["number"])
		update_static_data(usr)
		return TRUE
	if(action == "choose")
		// If we have 2 or more distortions within the photo, we ask the user to pick one
		// to write the log about.
		var/index = text2num(params["index"])
		if(!current_picture || !ISINRANGE(index, 1, length(current_distortions)))
			return
		chosen_distortion = current_distortions[index]
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "close")
		var/list/closing = FindRecord(text2num(params["entry"]))
		if(!closing || closing["closed"] || !CanClose(usr, closing))
			return
		var/closed_by = usr.ckey == closing["ckey"] ? "its author" : "admin [usr.ckey]"
		closing["closed"] = list("by" = closed_by, "round" = GLOB.round_id)
		SaveArchive()
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "vote")
		// Converts the param's entry and value into vars that can be adjusted here.
		// Also entry is the record's entry number, and value is this player's vote: 1 to approve, -1 to disapprove.
		var/entry = text2num(params["entry"])
		var/value = text2num(params["value"])
		var/list/voting_file = FindFile(entry)
		var/list/voted_record = FindRecord(entry)
		if(!voting_file || (value != 1 && value != -1) || voted_record["closed"] || voted_record["ckey"] == usr.ckey)
			return
		var/list/votes = voting_file["votes"]
		if(!votes)
			votes = list()
			voting_file["votes"] = votes
		var/list/current_vote = votes[usr.ckey]
		if(current_vote && current_vote["entry"] == entry && current_vote["value"] == value)
			votes -= usr.ckey
		else
			votes[usr.ckey] = list("entry" = entry, "value" = value)
		SaveArchive()
		update_static_data_for_all_viewers()
		return TRUE
	if(action != "commit" || !current_picture || !chosen_distortion)
		return
	// record is going to become an associative list, where every value has a key
	// example: list("name" = "Lantern", "risk" = "WAW", ...)
	var/list/record = list()

	for(var/key in list("name", "risk", "scale", "sin", "district", "visual", "behavior", "taboo", "handling"))
		// This gets the text written within the params, and records it as a text var.
		// There is a limit for how long it can be, in order to prevent players from messing up the UI.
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
	// ISINRANGE is a macro that just checks if a number is between 2 numbers.
	if(!ISINRANGE(text2num(record["scale"]), 1, max_scale) || !ISINRANGE(text2num(record["district"]), 1, max_district))
		return TRUE
	var/record_number = FileRecord(record, usr)
	to_chat(usr, span_notice("Filed as record [record_number]."))
	return TRUE

/obj/machinery/computer/distortion_registry/proc/FileRecord(list/record, mob/user)
	// Records the mob path of the chosen distortion, like .../distortion/another_day_work as the file key
	var/file_key = "[chosen_distortion]"
	// distortion_file is a list that holds a "number", its position in all recorded distortions
	// and it holds a records list, which will hold all of the records made across rounds.
	var/list/distortion_file = files[file_key]
	// If the distortion has no file yet, make one with a new number and an empty records list.
	if(!distortion_file)
		distortion_file = list("number" = next_file++, "records" = list())
		files[file_key] = distortion_file
	// Proc that saves the picture as a PNG and gives it an ID that can be used in the future.
	// Requires LOG_PICTURES to be on to work but the system will not break without a picture.
	// This proc is defined in code\modules\photography\_pictures.dm
	current_picture.log_to_file()
	// Adds a few more keys to the record
	record["entry"] = next_entry++
	record["round"] = GLOB.round_id
	record["date"] = time2text(world.realtime, "YYYY-MM-DD")
	record["round_time"] = gameTimestamp("hh:mm", world.time - SSticker.round_start_time)
	record["character"] = user.real_name
	record["job"] = user.mind?.assigned_role
	record["ckey"] = user.ckey
	record["photo_id"] = current_picture.id
	// We add this record to the records list within the distortion_file list.
	var/list/records = distortion_file["records"]
	records += list(record)
	SaveArchive()
	current_picture = null
	current_scribble = null
	current_distortions = list()
	chosen_distortion = null
	update_static_data_for_all_viewers()
	return length(records)

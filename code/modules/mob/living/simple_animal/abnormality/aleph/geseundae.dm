/mob/living/simple_animal/hostile/abnormality/geseundae
	name = "Geseundae"
	desc = "A gargantuan black mass, covered in long hair and wrapped in a coat woven of dark, sharp blades of grass."
	icon = 'ModularLobotomy/_Lobotomyicons/64x64.dmi'
	icon_state = "geseundae"
	icon_living = "geseundae"
	pixel_x = -16
	base_pixel_x = -16

	maxHealth = 4000
	health = 4000
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 1, BLACK_DAMAGE = 1, PALE_DAMAGE = 1)

	threat_level = ALEPH_LEVEL
	can_breach = FALSE
	abnormality_origin = ABNORMALITY_ORIGIN_LIMBUS
	chem_type = /datum/reagent/abnormality/sin/pride

	ego_list = list(
		/datum/ego_datum/weapon/bladesinger,
		/datum/ego_datum/armor/bladesinger,
	)
	gift_type = /datum/ego_gifts/geseundae

	observation_prompt = "The mass has grown since you last looked. Beneath its coat, white lights glimmer like stars, and the shadows around it creep toward your feet. In the dark, an eye like a moon turns to you. <br>\
		It is watching. Each moment you hold its gaze, you can feel the hands reaching further..."
	observation_choices = list(
		"Look away" = list(TRUE, "You lower your eyes and let the shadows be. <br>\
			The hands stop reaching, and the dark settles. When you look up again, a faint light rests in your palm."),
		"Stare back" = list(FALSE, "You hold its gaze, and the hands answer. <br>\
			They spread across the floor and the walls, and the coat opens to take you in."),
	)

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

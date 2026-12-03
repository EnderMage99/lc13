/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Pulse()
	if(hidden || stat == DEAD)
		return
	for(var/mob/living/carbon/human/victim in view(burn_range, src))
		if(victim.stat == DEAD)
			continue
		Burn(victim)
	GainAwareness()
	UpdateHunt()
	UpdateEyes()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Burn(mob/living/carbon/human/victim)
	var/distance = max(1, get_dist(src, victim))
	var/multiplier = 1
	if(victim.is_blind() || !is_A_facing_B(victim, src))
		multiplier = burn_look_away
	victim.deal_damage((burn_white - burn_white_falloff * (distance - 1)) * multiplier, WHITE_DAMAGE, src, attack_type = ATTACK_TYPE_SPECIAL)
	victim.deal_damage((burn_fire - burn_fire_falloff * (distance - 1)) * multiplier, FIRE, src, attack_type = ATTACK_TYPE_SPECIAL)

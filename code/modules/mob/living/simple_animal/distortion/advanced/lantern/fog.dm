/obj/effect/lantern_fog
	name = "dark fog"
	desc = "A wall of darkness. No light gets through it."
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi'
	icon_state = "lantern_fog_0"
	opacity = TRUE
	density = FALSE
	anchored = TRUE
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/smother = FALSE

/obj/effect/lantern_fog/smother
	smother = TRUE

// The icons are designed around being 4 tiles, so this update their icon_state to allow all 4 tiles to neatly join
/obj/effect/lantern_fog/Initialize(mapload)
	. = ..()
	icon_state = "lantern_fog_[x % 2 + 2 * (y % 2)]"

/obj/effect/lantern_fog_edge
	name = "dark fog"
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi'
	icon_state = "lantern_fog_edge"
	anchored = TRUE
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// Places a /obj/effect/lantern_fog on every turf in the frontier, and marks it as owned.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/UpdateFog()
	for(var/turf/T in territory.frontier)
		if(locate(/obj/effect/lantern_fog) in T)
			continue
		Own(new /obj/effect/lantern_fog(T))
		TrackFixtures(T)
		DimLamps(T)
		UpdateEdges(T)

//This checks turfs in a 3x3 area, causes them to updated their edge decals
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/UpdateEdges(turf/center)
	UpdateEdge(center)
	for(var/dir in GLOB.cardinals)
		UpdateEdge(get_step(center, dir))

// First remove all old edge decals within the turf/
// Then, if thus turf has a adjacent /obj/effect/lantern_fog, add the direction the fog effect is, to sides
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/UpdateEdge(turf/T)
	if(!T)
		return
	for(var/obj/effect/lantern_fog_edge/old_edge in T)
		qdel(old_edge)
	if(isclosedturf(T) || (locate(/obj/effect/lantern_fog) in T))
		return
	var/sides = NONE
	for(var/dir in GLOB.cardinals)
		var/turf/next = get_step(T, dir)
		if(next && (locate(/obj/effect/lantern_fog) in next))
			sides |= dir
	if(!sides)
		return
	//
	for(var/corner in GLOB.diagonals)
		if((sides & corner) == corner)
			AddEdge(T, corner)
			sides &= ~corner
	//This adds the decals to the 4 cardinal directions around the tile.
	for(var/side in GLOB.cardinals)
		if(sides & side)
			AddEdge(T, side)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/AddEdge(turf/T, side)
	var/obj/effect/lantern_fog_edge/edge = new(T)
	edge.setDir(side)
	Own(edge)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/OnTurfClaimed(turf/T)
	for(var/obj/effect/lantern_fog/old_fog in T)
		if(!old_fog.smother)
			qdel(old_fog)
			UpdateEdges(T)
	var/obj/effect/light_emitter/emitter = locate() in T
	if(emitter)
		Smother(emitter)
	TrackFixtures(T)
	DimLamps(T)
	FogWater(T)

//Since we don't want to leave large gaps within the territory, we place the fog around the water.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/FogWater(turf/T)
	for(var/dir in GLOB.cardinals)
		var/turf/open/water/water = get_step(T, dir)
		if(!istype(water) || (locate(/obj/effect/lantern_fog) in water))
			continue
		Own(new /obj/effect/lantern_fog(water))
		UpdateEdges(water)

//Placed over the obj/effect/light_emitter/emitter, to hid the daylight.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Smother(obj/effect/light_emitter/emitter)
	for(var/turf/T in RANGE_TURFS(1, emitter))
		if(locate(/obj/effect/lantern_fog/smother) in T)
			continue
		Own(new /obj/effect/lantern_fog/smother(T))
		TrackFixtures(T)
		DimLamps(T)
		UpdateEdges(T)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/OnTerritoryGrown()
	UpdateFog()
	LimitGrowth()

// Props of the music region, from the 3rd Floor Manager's organ hall. Sprites are built by
// workspace/art/gms_map/music_props.cs (the column and blocks are drawn in music_drawn.cs). Place each on the tile its foot stands on; it rises above that.
/obj/structure/gms_prop
	anchored = TRUE
	density = TRUE
	// Drawn over anyone walking behind it, and never in the way of a click on them.
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = INDESTRUCTIBLE

/// One tile wide and three tall. Repeat along the floor row under a north wall; they join without a seam.
/obj/structure/gms_prop/organ_pipes
	name = "organ pipes"
	icon = 'icons/GMS-Temp/objects/gms_music_pipes.dmi'
	icon_state = "pipes"

/// The centre of the organ, six tiles wide. Its edges continue the pipe rank on either side.
/obj/structure/gms_prop/organ
	name = "great organ"
	icon = 'icons/GMS-Temp/objects/gms_music_organ.dmi'
	icon_state = "organ"
	bound_width = 192

/obj/structure/gms_prop/pipe_column
	name = "pipe column"
	icon = 'icons/GMS-Temp/objects/gms_music_column.dmi'
	icon_state = "column"

// Scattered toy blocks. They can be walked over.
/obj/structure/gms_prop/block
	name = "letter block"
	icon = 'icons/GMS-Temp/objects/gms_music_blocks.dmi'
	icon_state = "block_a"
	density = FALSE
	layer = LOW_OBJ_LAYER

/obj/structure/gms_prop/block/b
	icon_state = "block_b"

/obj/structure/gms_prop/block/c
	icon_state = "block_c"

/obj/structure/gms_prop/block/d
	icon_state = "block_d"

/obj/structure/gms_prop/block/e
	icon_state = "block_e"

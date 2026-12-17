/obj/item/mine/shrapnel/human_only
	name = "sophisticated shrapnel mine"
	desc = "A deadly mine, this one seems to be modified to trigger for humans only?"

/obj/item/mine/shrapnel/human_only/on_entered(datum/source, atom/movable/arrived, atom/old_loc)
	if(!ishuman(arrived))
		return
	. = ..()

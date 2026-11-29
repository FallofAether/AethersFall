/datum/preferences/proc/ui_data_popup_skillbuy(mob/user)
	var/points = get_skillbuy_points(age)
	var/list/data = list(
		"skillbuy" = serialize_skillbuy(skillbuy),
		"skillbuy_points_total" = points,
		"skillbuy_points_remaining" = points - get_skillbuy_points_spent(skillbuy),
	)

	return data

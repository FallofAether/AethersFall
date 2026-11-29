/datum/preferences/proc/ui_act_popup_skillbuy(action, list/params, datum/tgui/ui, datum/ui_state/state)
	var/mob/user = ui.user

	switch(action)
		if("skillbuy_set")
			var/skill = text2path(params["skill"])
			if(!get_skillbuy_costs(skill))
				return CHARACTER_ACT_DATA_UPDATE

			var/level = params["level"]
			if(istext(level))
				level = text2num(level)
			if(!isnum(level))
				return CHARACTER_ACT_DATA_UPDATE
			level = clamp(round(level), SKILL_LEVEL_NONE, SKILLBUY_MAX_LEVEL)

			var/old_level = skillbuy[skill] || SKILL_LEVEL_NONE
			if(level == old_level)
				return CHARACTER_ACT_DATA_UPDATE

			var/new_cost = get_skillbuy_points_spent(skillbuy) - get_skillbuy_level_cost(skill, old_level) + get_skillbuy_level_cost(skill, level)
			if(new_cost > get_skillbuy_points(age))
				return CHARACTER_ACT_DATA_UPDATE

			var/datum/skill/skill_type = skill
			verbose_pref_log_change(user, "notice", "Skill [initial(skill_type.name)]", skill_to_string(old_level), skill_to_string(level))
			if(level)
				skillbuy[skill] = level
			else
				skillbuy -= skill
			return CHARACTER_ACT_DATA_UPDATE

		if("skillbuy_reset")
			if(!length(skillbuy))
				return CHARACTER_ACT_DATA_UPDATE

			verbose_pref_log_notification(user, "notice", "Skills reset")
			skillbuy = list()
			return CHARACTER_ACT_DATA_UPDATE

/// Called whenever something that affects skillbuy points changes, such as age. Resets the allocation if it no longer fits.
/datum/preferences/proc/validate_skillbuy(mob/user)
	var/list/sanitized = sanitize_skillbuy(skillbuy, age)
	if(length(sanitized) == length(skillbuy))
		return
	skillbuy = sanitized
	verbose_pref_log_notification(user, "warning", "Skills reset, as they cost more points than you now have")

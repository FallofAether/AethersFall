// Skillbuy: players spend a pool of points, scaling with their character's age, to set their starting skills.
// An allocation is an associative list of /datum/skill typepath -> level. Skills at SKILL_LEVEL_NONE are left out.
// Each level of a skill has its own cost, set by the skill's cost tier below. Buying a level means buying every level beneath it too.
// Allocations are applied in /datum/outfit/job/roguetown/pre_equip(), and any skills a subclass grants overwrite them.

/// The skills that can be bought, grouped into the categories the Preferences Menu displays them in.
/// Each skill maps to the cost of each level from SKILL_LEVEL_NOVICE up to SKILLBUY_MAX_LEVEL.
GLOBAL_LIST_INIT(skillbuy_categories, list(
	"Combat" = list(
		/datum/skill/combat/unarmed = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/wrestling = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/knives = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/swords = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/axes = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/maces = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/polearms = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/whipsflails = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/staves = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/shields = SKILLBUY_COST_AVERAGE,
		/datum/skill/combat/bows = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/crossbows = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/combat/slings = SKILLBUY_COST_AVERAGE,
	),
	"Physical" = list(
		/datum/skill/misc/athletics = SKILLBUY_COST_AVERAGE,
		/datum/skill/misc/climbing = SKILLBUY_COST_CHEAP,
		/datum/skill/misc/swimming = SKILLBUY_COST_CHEAP,
		/datum/skill/misc/riding = SKILLBUY_COST_AVERAGE,
		/datum/skill/misc/tracking = SKILLBUY_COST_AVERAGE,
	),
	"Subterfuge" = list(
		/datum/skill/misc/sneaking = SKILLBUY_COST_AVERAGE,
		/datum/skill/misc/stealing = SKILLBUY_COST_AVERAGE,
		/datum/skill/misc/lockpicking = SKILLBUY_COST_AVERAGE,
	),
	"Smithing & Construction" = list(
		/datum/skill/craft/blacksmithing = SKILLBUY_COST_AVERAGE,
		/datum/skill/craft/weaponsmithing = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/craft/armorsmithing = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/craft/smelting = SKILLBUY_COST_CHEAP,
		/datum/skill/craft/carpentry = SKILLBUY_COST_AVERAGE,
		/datum/skill/craft/masonry = SKILLBUY_COST_AVERAGE,
		/datum/skill/craft/engineering = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/labor/mining = SKILLBUY_COST_CHEAP,
		/datum/skill/labor/lumberjacking = SKILLBUY_COST_CHEAP,
	),
	"Provisioning" = list(
		/datum/skill/craft/cooking = SKILLBUY_COST_CHEAP,
		/datum/skill/labor/butchering = SKILLBUY_COST_CHEAP,
		/datum/skill/misc/hunting = SKILLBUY_COST_AVERAGE,
		/datum/skill/labor/fishing = SKILLBUY_COST_CHEAP,
		/datum/skill/labor/farming = SKILLBUY_COST_CHEAP,
	),
	"Handicraft" = list(
		/datum/skill/craft/crafting = SKILLBUY_COST_CHEAP,
		/datum/skill/craft/sewing = SKILLBUY_COST_AVERAGE,
		/datum/skill/craft/tanning = SKILLBUY_COST_AVERAGE,
		/datum/skill/craft/ceramics = SKILLBUY_COST_CHEAP,
		/datum/skill/craft/traps = SKILLBUY_COST_AVERAGE,
	),
	"Learning" = list(
		/datum/skill/misc/reading = SKILLBUY_COST_AVERAGE,
		/datum/skill/misc/medicine = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/craft/alchemy = SKILLBUY_COST_EXPENSIVE,
		/datum/skill/misc/music = SKILLBUY_COST_CHEAP,
	),
))

/// Returns the list of level costs for the given skill, or null if it can't be bought.
/proc/get_skillbuy_costs(skill)
	for(var/category in GLOB.skillbuy_categories)
		var/list/skills = GLOB.skillbuy_categories[category]
		if(skill in skills)
			return skills[skill]
	return null

/// Returns how many points a character of the given age has to spend.
/proc/get_skillbuy_points(age)
	switch(age)
		if(AGE_MIDDLEAGED)
			return SKILLBUY_POINTS_MIDDLEAGED
		if(AGE_OLD)
			return SKILLBUY_POINTS_OLD
	return SKILLBUY_POINTS_ADULT

/// Returns the total cost of raising the given skill from nothing to the given level.
/proc/get_skillbuy_level_cost(skill, level)
	. = 0
	var/list/costs = get_skillbuy_costs(skill)
	if(!costs)
		return
	for(var/i in 1 to min(level, length(costs)))
		. += costs[i]

/// Returns how many points the given allocation costs.
/proc/get_skillbuy_points_spent(list/skillbuy)
	. = 0
	for(var/skill in skillbuy)
		. += get_skillbuy_level_cost(skill, skillbuy[skill])

/// Returns a valid copy of the given allocation for a character of the given age. Anything that overspends the pool is reset entirely.
/// Accepts typepaths or text keys, so it can take an allocation straight from a savefile.
/proc/sanitize_skillbuy(list/skillbuy, age)
	. = list()
	if(!islist(skillbuy))
		return
	for(var/key in skillbuy)
		var/skill = istext(key) ? text2path(key) : key
		if(!get_skillbuy_costs(skill))
			continue
		var/level = skillbuy[key]
		if(!isnum(level))
			continue
		level = clamp(round(level), SKILL_LEVEL_NONE, SKILLBUY_MAX_LEVEL)
		if(level)
			.[skill] = level
	if(get_skillbuy_points_spent(.) > get_skillbuy_points(age))
		return list()

/// Returns the allocation with text keys, for writing to a savefile.
/proc/serialize_skillbuy(list/skillbuy)
	. = list()
	for(var/skill in skillbuy)
		.["[skill]"] = skillbuy[skill]

/// Generates a short summary for the Preferences Menu button.
/proc/generate_skillbuy_string(list/skillbuy, age)
	var/points = get_skillbuy_points(age)
	if(!length(skillbuy))
		return "Unassigned ([points] points)"
	return "[get_skillbuy_points_spent(skillbuy)]/[points] points spent"

/// Applies the given allocation to the recipient. Only ever raises skills, so it is safe to call more than once.
/proc/apply_skillbuy_to_human(mob/living/carbon/human/recipient, list/skillbuy)
	if(!recipient?.mind)
		return FALSE
	for(var/skill in skillbuy)
		recipient.adjust_skillrank_up_to(skill, skillbuy[skill], TRUE)
	return TRUE

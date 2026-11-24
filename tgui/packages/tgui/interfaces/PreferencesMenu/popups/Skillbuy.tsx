import { PrefPopupGuard } from 'pm/components';
import {
  type ConstantData,
  type ConstantSkillbuySkill,
  useConstantPrefs,
} from 'pm/constant_data';
import type { Path } from 'pm/data';
import { type PopupData, registerPopup, usePopupBackend } from 'pm/popups';
import { Fragment } from 'react';
import { Box, Button, Section, Stack, Table } from 'tgui-core/components';
/**
 * Skillbuy
 */
export type SkillbuyData = {
  skillbuy: Record<Path, number>;
  skillbuy_points_total: number;
  skillbuy_points_remaining: number;
} & PopupData;

const PopupSkillbuy = () => {
  const [constantData] = useConstantPrefs();
  const { data } = usePopupBackend<SkillbuyData>();
  const { popup_data_ready } = data;

  return (
    <PrefPopupGuard
      title="Setting Skills"
      disableScroll
      loadingScreenText="Skills Loading..."
      width="60vw"
      height="85vh"
      dependencies={[constantData, popup_data_ready]}
    >
      <PopupSkillbuyInner constantData={constantData!} />
    </PrefPopupGuard>
  );
};

// Register it
declare module 'pm/popups' {
  interface PopupRegistry {
    Skillbuy: 'skillbuy';
  }
}
registerPopup('Skillbuy', 'skillbuy', PopupSkillbuy);

// Keep in sync with SKILL_LEVEL_* in code/__DEFINES/skills.dm
const LEVEL_NAMES = [
  'Unskilled',
  'Novice',
  'Apprentice',
  'Journeyman',
  'Expert',
  'Master',
  'Legendary',
];

/** Total cost of raising a skill from nothing to the given level */
const costToLevel = (skill: ConstantSkillbuySkill, level: number) =>
  skill.costs.slice(0, level).reduce((total, cost) => total + cost, 0);

export const PopupSkillbuyInner = (props: { constantData: ConstantData }) => {
  const { constantData } = props;
  const { act, data } = usePopupBackend<SkillbuyData>();
  const { SKILLBUY_MAX_LEVEL, skillbuy_categories } = constantData;
  const { skillbuy, skillbuy_points_remaining, skillbuy_points_total } = data;
  const levels = LEVEL_NAMES.slice(0, SKILLBUY_MAX_LEVEL + 1);

  return (
    <Stack fill vertical p={2}>
      <Stack.Item>
        <Section>
          <Stack align="center">
            <Stack.Item grow>
              <Box bold fontSize={1.2}>
                Skill points remaining: {skillbuy_points_remaining} /{' '}
                {skillbuy_points_total}
              </Box>
              <Box color="label">
                Older characters have more points to spend. Each level costs
                the points shown, and needs every level beneath it. Skills your
                class grants will overwrite these.
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button icon="rotate-left" onClick={() => act('skillbuy_reset')}>
                Reset
              </Button>
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        <Section fill scrollable>
          <Table>
            {skillbuy_categories.map((category) => (
              <Fragment key={category.name}>
                <Table.Row>
                  <Table.Cell
                    bold
                    colSpan={levels.length + 1}
                    pt={1}
                    textAlign="center"
                  >
                    {category.name}
                  </Table.Cell>
                </Table.Row>
                {category.skills.map((skill) => {
                  const current = skillbuy[skill.path] || 0;
                  const currentCost = costToLevel(skill, current);
                  return (
                    <Table.Row key={skill.path}>
                      <Table.Cell collapsing pr={1} textAlign="right">
                        <Button tooltip={skill.desc}>
                          {skill.name} ({currentCost})
                        </Button>
                      </Table.Cell>
                      {levels.map((levelName, level) => {
                        const affordable =
                          costToLevel(skill, level) - currentCost <=
                          skillbuy_points_remaining;
                        return (
                          <Table.Cell key={levelName} collapsing pr={0.5}>
                            <Button
                              color={level <= current ? 'good' : 'transparent'}
                              disabled={!affordable}
                              onClick={() =>
                                act('skillbuy_set', {
                                  skill: skill.path,
                                  level,
                                })
                              }
                            >
                              {levelName} ({level ? skill.costs[level - 1] : 0})
                            </Button>
                          </Table.Cell>
                        );
                      })}
                    </Table.Row>
                  );
                })}
              </Fragment>
            ))}
          </Table>
        </Section>
      </Stack.Item>
    </Stack>
  );
};

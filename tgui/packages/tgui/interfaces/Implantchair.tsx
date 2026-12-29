import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

export type Data = {
  name: string | null;
  health: number | null;
  ready: BooleanLike;
  implants: number;
  replenishing: BooleanLike;
};

export const Implantchair = (props) => {
  const { act, data } = useBackend<Data>();

  const { name, health, ready, implants, replenishing } = data;

  return (
    <Window width={300} height={260}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <Section fill title="Occupant">
              <LabeledList>
                <LabeledList.Item label="Name">
                  {name ? name : <Box color="red">None</Box>}
                </LabeledList.Item>
                {typeof health === 'number' && (
                  <LabeledList.Item label="Health">
                    <ProgressBar
                      value={health}
                      ranges={{
                        bad: [-Infinity, 25],
                        average: [25, 50],
                        good: [50, Infinity],
                      }}
                      maxValue={100}
                    >
                      {health < 0 ? 'Dead' : health.toFixed(1)}
                    </ProgressBar>
                  </LabeledList.Item>
                )}
              </LabeledList>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Section
              fill
              title="Implants"
              buttons={
                <Stack>
                  {!implants && !replenishing && (
                    <Stack.Item>
                      <Button onClick={() => act('replenish')}>
                        Replenish
                      </Button>
                    </Stack.Item>
                  )}
                  <Stack.Item>
                    <Button
                      disabled={
                        !ready || typeof name !== 'string' || replenishing
                      }
                      onClick={() => act('implant')}
                    >
                      {!replenishing && ready ? 'Implant' : 'Recharging'}
                    </Button>
                  </Stack.Item>
                </Stack>
              }
            >
              <LabeledList>
                <LabeledList.Item label="Remaining">
                  {implants}
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  Dropdown,
  Icon,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';

type Data = {
  company: string;
  teleportlocs: string[];
  target: string | null;
  reload: number;
  reload_max: number;
};

export const BluespaceArtillery = (props) => {
  const { act, data } = useBackend<Data>();

  const { company, target, teleportlocs, reload, reload_max } = data;

  return (
    <Window width={430} height={320}>
      <Window.Content>
        <Section fill title="Fire Control">
          <Stack fill vertical>
            <Stack.Item grow>
              <LabeledList>
                <LabeledList.Item label="Target">
                  <Dropdown
                    selected={target ?? 'None'}
                    options={['None', ...teleportlocs]}
                    onSelected={(val) => act('set_target', { val: val })}
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Bluespace Artillery Control">
                  <Box bold color={target ? 'red' : 'green'}>
                    {target ? 'Locked On' : 'No Lock'}
                  </Box>
                </LabeledList.Item>
                <LabeledList.Item label="Charge progress">
                  <ProgressBar
                    value={reload}
                    maxValue={reload_max}
                    ranges={{
                      bad: [-Infinity, 150],
                      average: [150, 179],
                      good: [180, Infinity],
                    }}
                  />
                </LabeledList.Item>
                <LabeledList.Item
                  labelWrap
                  label="Weapon deployment authorized by"
                >
                  <Box inline bold>
                    {company}
                  </Box>
                  <Box inline>Naval Command</Box>
                </LabeledList.Item>
              </LabeledList>
            </Stack.Item>
            <Stack.Item align="center">
              <Button.Confirm
                disabled={!target}
                color="red"
                fontSize="2em"
                onClick={() => act('fire')}
              >
                <Stack>
                  <Stack.Item>
                    <Icon name="angles-right" />
                  </Stack.Item>
                  <Stack.Item>Open Fire</Stack.Item>
                  <Stack.Item>
                    <Icon name="angles-left" />
                  </Stack.Item>
                </Stack>
              </Button.Confirm>
            </Stack.Item>
            <Stack.Item textAlign="center">
              <Box bold color="red">
                Remember, friendly fire is grounds for termination of your
                contract and life.
              </Box>
            </Stack.Item>
          </Stack>
        </Section>
      </Window.Content>
    </Window>
  );
};

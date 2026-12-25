import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Button,
  LabeledList,
  NumberInput,
  Section,
  Stack,
} from 'tgui-core/components';
import { formatTime } from 'tgui-core/format';

export type Data = {
  button1: string;
  button2: string;
  time: number;
  pbutton: string;
};

export const Partyalarm = (props) => {
  const { act, data } = useBackend<Data>();

  const { button1, button2, time, pbutton } = data;

  return (
    <Window width={270} height={140}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <Section
              fill
              title={pbutton}
              buttons={<Button onClick={() => act('toggle')}>{button1}</Button>}
            >
              <LabeledList>
                <LabeledList.Item label="Timer System">
                  <Button onClick={() => act('time')}>{button2}</Button>
                </LabeledList.Item>
                <LabeledList.Item label="Time Left">
                  <NumberInput
                    value={time}
                    minValue={0}
                    maxValue={120}
                    format={(val) => formatTime(val * 10)}
                    onChange={(val) => act('tp', { val: val })}
                  />
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

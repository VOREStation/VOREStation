import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Button, LabeledList, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { InterfaceLockNoticeBox } from './common/InterfaceLockNoticeBox';

type Data = {
  siliconUser: BooleanLike;
  locked: BooleanLike;
  disabled: BooleanLike;
  uses: number;
  cooldown: BooleanLike;
  cd_left: number;
};

export const AISlipper = (props) => {
  const { act, data } = useBackend<Data>();
  const { locked, disabled, uses, cooldown, cd_left } = data;

  return (
    <Window width={280} height={150}>
      <Window.Content>
        <Stack vertical>
          <Stack.Item>
            <InterfaceLockNoticeBox />
          </Stack.Item>
          <Stack.Item>
            <Section
              title="Dispenser"
              buttons={
                <Button
                  disabled={locked}
                  onClick={() => act('toggle')}
                  color={disabled ? 'red' : 'green'}
                >
                  {disabled ? 'Dis' : 'En'}abled
                </Button>
              }
            >
              <LabeledList>
                <LabeledList.Item label="Uses Left">
                  <Stack>
                    <Stack.Item grow>{uses}</Stack.Item>
                    <Stack.Item>
                      <Button.Confirm
                        color={cooldown ? 'red' : undefined}
                        disabled={locked || disabled || cooldown}
                        onClick={() => act('use')}
                      >
                        {cooldown
                          ? `On Cooldown (${cd_left.toFixed()})`
                          : 'Activate'}
                      </Button.Confirm>
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

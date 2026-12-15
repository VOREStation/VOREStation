import { useBackend } from 'tgui/backend';
import {
  Button,
  Input,
  LabeledList,
  NumberInput,
  Section,
  Stack,
} from 'tgui-core/components';

import type { Data } from './types';

export const MenuCheckingOut = (props) => {
  const { act, data } = useBackend<Data>();

  const { buffer_book, buffer_mob, checkoutperiod } = data;

  return (
    <Section fill title="Check out a Book">
      <Stack vertical>
        <Stack.Item>
          <LabeledList>
            <LabeledList.Item label="Book">
              <Input
                fluid
                value={buffer_book}
                onBlur={(value) => act('editbook', { editbook: value })}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Recipient">
              <Input
                fluid
                value={buffer_mob}
                onBlur={(value) => act('editmob', { editmob: value })}
              />
            </LabeledList.Item>
            <LabeledList.Divider />
            <LabeledList.Item label="Checkout Period">
              <NumberInput
                fluid
                value={checkoutperiod}
                onChange={(value) =>
                  act('increasetime', { increasetime: value })
                }
              />
            </LabeledList.Item>
            <LabeledList.Divider />
          </LabeledList>
        </Stack.Item>
        <Stack.Item>
          <Stack justify="center">
            <Stack.Item>
              <Button icon="pen-to-square" onClick={() => act('checkout')}>
                Commit Entry
              </Button>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

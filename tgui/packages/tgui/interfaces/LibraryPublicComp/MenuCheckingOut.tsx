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
                maxLength={52}
                value={buffer_book}
                onBlur={(value) => act('editbook', { book_name: value })}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Recipient">
              <Input
                fluid
                maxLength={52}
                value={buffer_mob}
                onBlur={(value) => act('editmob', { recipient: value })}
              />
            </LabeledList.Item>
            <LabeledList.Divider />
            <LabeledList.Item label="Checkout Period">
              <NumberInput
                fluid
                minValue={5}
                value={checkoutperiod}
                onChange={(value) => act('adjust_time', { new_time: value })}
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

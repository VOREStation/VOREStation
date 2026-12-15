import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';
import type { Data } from './types';

export const MenuArcane = (props) => {
  const { act, data } = useBackend<Data>();

  return (
    <Section fill title="Forbidden Lore Vault v1.4">
      <Stack vertical textAlign="center" g={2}>
        <Stack.Item>
          Are you absolutely sure you want to proceed? EldritchTomes Inc. takes
          no responsibilities for loss of sanity resulting from this action.
        </Stack.Item>
        <Stack.Item>
          <Button.Confirm
            icon="circle-down"
            onClick={() =>
              act('arcane_checkout', { arcane_checkout: 'arcane_checkout' })
            }
          >
            Accept Responsibility
          </Button.Confirm>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

import { useBackend } from 'tgui/backend';
import { Box, Section, Stack } from 'tgui-core/components';

import type { Data } from './types';

export const MenuHome = (props) => {
  const { act, data } = useBackend<Data>();

  return (
    <Section fill title="Home">
      <Stack vertical justify="center">
        <Stack.Item>
          <Box bold fontSize="1.5em">
            NTos Library Manager V2.1
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Box bold fontSize="1.2em">
            Welcome librarian.
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Box bold fontSize="1.2em">
            The archive of the future awaits you.
          </Box>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

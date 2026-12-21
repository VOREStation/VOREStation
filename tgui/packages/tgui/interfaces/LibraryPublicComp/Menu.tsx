import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';
import {
  MENU_ENTRIES_ARCHIVE,
  MENU_ENTRIES_CHECKOUT,
  MENU_ENTRIES_MISC,
  MENU_ENTRIES_PUBLIC,
} from './constants';
import type { Data } from './types';
export const LibraryMainMenu = (props) => {
  const { act, data } = useBackend<Data>();

  const { is_public, screenstate } = data;

  const menu_entries_misc = data.emagged
    ? [
        ...MENU_ENTRIES_MISC,
        ['Forbidden Lore Vault', 'arcane', 'book-journal-whills'] as const,
      ]
    : MENU_ENTRIES_MISC;

  return (
    <Section fill scrollable>
      {is_public ? (
        <Section title="Catalog Browser">
          <Stack fill vertical>
            {MENU_ENTRIES_PUBLIC.map((entry) => (
              <Stack.Item key={entry[0]}>
                <Button
                  fluid
                  selected={entry[1] === screenstate}
                  icon="eye"
                  onClick={() =>
                    act('switchscreen', { switchscreen: entry[1] })
                  }
                >
                  {entry[0]}
                </Button>
              </Stack.Item>
            ))}
          </Stack>
        </Section>
      ) : (
        <>
          <Section title="Checkout System">
            <Stack fill vertical>
              {MENU_ENTRIES_CHECKOUT.map((entry) => (
                <Stack.Item key={entry[0]}>
                  <Button
                    fluid
                    selected={entry[1] === screenstate}
                    icon={entry[2]}
                    onClick={() =>
                      act('switchscreen', { switchscreen: entry[1] })
                    }
                  >
                    {entry[0]}
                  </Button>
                </Stack.Item>
              ))}
            </Stack>
          </Section>
          <Section title="Printable Archive">
            <Stack fill vertical>
              {MENU_ENTRIES_ARCHIVE.map((entry) => (
                <Stack.Item key={entry[0]}>
                  <Button
                    fluid
                    selected={entry[1] === screenstate}
                    icon={entry[2]}
                    onClick={() =>
                      act('switchscreen', { switchscreen: entry[1] })
                    }
                  >
                    {entry[0]}
                  </Button>
                </Stack.Item>
              ))}
            </Stack>
          </Section>
          <Section title="Misc">
            <Stack fill vertical>
              {menu_entries_misc.map((entry) => (
                <Stack.Item key={entry[0]}>
                  <Button
                    fluid
                    selected={entry[1] === screenstate}
                    icon={entry[2]}
                    onClick={() =>
                      act('switchscreen', { switchscreen: entry[1] })
                    }
                  >
                    {entry[0]}
                  </Button>
                </Stack.Item>
              ))}
            </Stack>
          </Section>
        </>
      )}
    </Section>
  );
};

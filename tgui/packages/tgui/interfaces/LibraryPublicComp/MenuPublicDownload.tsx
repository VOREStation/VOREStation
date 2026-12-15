import { useBackend } from 'tgui/backend';
import { Section, Stack } from 'tgui-core/components';

import {
  ErrorMessage,
  LibraryList,
  PageSelection,
} from './LibraryComponents/HelperComponents';
import type { Data } from './types';

export const MenuPublicDownload = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <Section title="Exonet Catalog">
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {inventory && inventory.length > 0 ? (
              inventory.map((book) => (
                <LibraryList
                  title={book.deleted ? `DELETED - ${book.title}` : book.title}
                  key={book.id}
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle="CANNOT CONNECT"
                errorBody="Contact a librarian for support."
              />
            )}
          </Section>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item>
          <PageSelection />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

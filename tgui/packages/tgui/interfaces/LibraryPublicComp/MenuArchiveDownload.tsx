import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';

import {
  ErrorMessage,
  LibraryList,
  PageSelection,
} from './LibraryComponents/HelperComponents';
import type { Data } from './types';

export const MenuArchiveDownload = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <Section fill title="Browsing Exonet">
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {inventory && inventory.length > 0 ? (
              inventory.map((book) => (
                <LibraryList
                  title={book.deleted ? `DELETED - ${book.title}` : book.title}
                  key={book.id}
                  buttons={
                    <Button
                      icon="print"
                      disabled={book.deleted}
                      onClick={() =>
                        act('hardprint', { hardprint: book.title })
                      }
                    >
                      Print
                    </Button>
                  }
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle="CANNOT CONNECT"
                errorBody="Exonet archive could not be reached."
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

import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';

import {
  ErrorMessage,
  LibraryList,
  PageSelection,
} from './LibraryComponents/HelperComponents';
import type { Data } from './types';

export const MenuArchiveStation = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory, max_page, current_page } = data;

  return (
    <Section fill title="Station Archive">
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {inventory && inventory.length > 0 ? (
              inventory.map((book) => (
                <LibraryList
                  title={book.deleted ? `DELETED - ${book.title}` : book.title}
                  key={book.id}
                  buttons={
                    <Stack>
                      <Stack.Item>
                        <Button
                          icon="eye"
                          disabled={book.deleted}
                          onClick={() =>
                            act('import_external', { import_external: book.id })
                          }
                        >
                          Print
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <Button.Confirm
                          icon="eye"
                          color="red"
                          disabled={book.protected || book.deleted}
                          onClick={() =>
                            act('delete_external', { delete_external: book.id })
                          }
                        >
                          {book.protected ? 'Protected' : 'Delete'}
                        </Button.Confirm>
                      </Stack.Item>
                      {!!data.admin_mode && (
                        <Stack.Item>
                          <Button
                            icon={
                              book.deleted
                                ? 'trash-arrow-up'
                                : book.protected
                                  ? 'unlock'
                                  : 'lock'
                            }
                            color="green"
                            onClick={() =>
                              act('protect_external', {
                                protect_external: book.id,
                              })
                            }
                          >
                            {book.deleted
                              ? 'Restore'
                              : book.protected
                                ? 'Unprotect'
                                : 'Protect'}
                          </Button>
                        </Stack.Item>
                      )}
                    </Stack>
                  }
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle="ARCHIVE EMPTY"
                errorBody="Use linked scanner to upload new titles."
              />
            )}
          </Section>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item>
          <PageSelection maxPage={max_page} curPage={current_page} />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

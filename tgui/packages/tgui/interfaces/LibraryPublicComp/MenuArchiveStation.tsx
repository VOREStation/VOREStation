import { useBackend } from 'tgui/backend';
import { Button, Stack } from 'tgui-core/components';

import { ArchiveList } from './LibraryComponents/ArchiveList';
import type { Data } from './types';

export const MenuArchiveStation = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory, max_page, current_page, admin_mode } = data;

  return (
    <ArchiveList
      inventory={inventory}
      title="Station Archive"
      errorTitle="ARCHIVE EMPTY"
      errorBody="Use linked scanner to upload new titles."
      max_page={max_page}
      current_page={current_page}
      buttonActions={(book) => (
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
          {!!admin_mode && (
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
      )}
    />
  );
};

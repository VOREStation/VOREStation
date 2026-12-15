import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';

import {
  ErrorMessage,
  LibraryList,
  PageSelection,
} from './LibraryComponents/HelperComponents';
import type { Data } from './types';

export const MenuArchiveInventory = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <Section title="Scanned Inventory">
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {inventory && inventory.length > 0 ? (
              inventory.map((book) => (
                <LibraryList
                  title={book.title}
                  key={book.id}
                  buttons={
                    <Stack>
                      <Stack.Item>
                        <Button.Confirm
                          icon="circle-down"
                          onClick={() =>
                            act('quickcheck', { delbook: book.ref })
                          }
                        >
                          Checkout
                        </Button.Confirm>
                      </Stack.Item>
                      <Stack.Item>
                        <Button.Confirm
                          icon="trash"
                          color="red"
                          onClick={() => act('delbook', { delbook: book.ref })}
                        >
                          Delete
                        </Button.Confirm>
                      </Stack.Item>
                    </Stack>
                  }
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle="CHECKOUT INVENTORY EMPTY"
                errorBody="
            Scan books with a barcode scanner in mode 3 to add them to the
            inventory. The inventory is visible from the guest computer."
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

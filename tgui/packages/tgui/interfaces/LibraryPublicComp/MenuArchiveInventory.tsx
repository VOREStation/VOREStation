import { useBackend } from 'tgui/backend';
import { Button, Stack } from 'tgui-core/components';

import { ArchiveList } from './LibraryComponents/ArchiveList';
import type { Data } from './types';

export const MenuArchiveInventory = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <ArchiveList
      inventory={inventory}
      title="Scanned Inventory"
      errorTitle="CHECKOUT INVENTORY EMPTY"
      errorBody="Scan books with a barcode scanner in mode 3 to add them to the inventory. The inventory is visible from the guest computer."
      buttonActions={(book) => (
        <Stack>
          <Stack.Item>
            <Button.Confirm
              icon="circle-down"
              onClick={() => act('quickcheck', { delbook: book.ref })}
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
      )}
    />
  );
};

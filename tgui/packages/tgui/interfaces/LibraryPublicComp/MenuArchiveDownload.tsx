import { useBackend } from 'tgui/backend';
import { Button } from 'tgui-core/components';

import { ArchiveList } from './LibraryComponents/ArchiveList';
import type { Data } from './types';

export const MenuArchiveDownload = (props) => {
  const { act, data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <ArchiveList
      inventory={inventory}
      title="Browsing Exonet"
      errorTitle="CANNOT CONNECT"
      errorBody="Exonet archive could not be reached."
      buttonActions={(book) => (
        <Button
          icon="print"
          disabled={book.deleted}
          onClick={() => act('hardprint', { hardprint: book.title })}
        >
          Print
        </Button>
      )}
    />
  );
};

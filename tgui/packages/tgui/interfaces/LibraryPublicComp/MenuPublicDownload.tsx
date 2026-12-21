import { useBackend } from 'tgui/backend';

import { ArchiveList } from './LibraryComponents/ArchiveList';
import type { Data } from './types';

export const MenuPublicDownload = (props) => {
  const { data } = useBackend<Data>();

  const { inventory } = data;

  return (
    <ArchiveList
      inventory={inventory}
      title="Exonet Catalog"
      errorTitle="CANNOT CONNECT"
      errorBody="Contact a librarian for support."
    />
  );
};

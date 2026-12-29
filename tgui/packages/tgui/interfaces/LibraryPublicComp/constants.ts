export const MENU_ENTRIES_CHECKOUT = [
  ['Scanned Inventory', 'inventory', 'qrcode'],
  ['Checkout a Book', 'checking', 'circle-down'],
  ['Checkout Status', 'checkedout', 'circle'],
] as const;

export const MENU_ENTRIES_ARCHIVE = [
  ['Upload New Title to Archive', 'upload', 'upload'],
  ['Access Station Archive', 'archive', 'box-archive'],
  ['Download Books Online', 'online', 'download'],
] as const;

export const MENU_ENTRIES_PUBLIC = [
  ['Search Station Archive', 'publicarchive', 'shuttle-space'],
  ['Search Online Archive', 'publiconline', 'globe'],
] as const;

export const MENU_ENTRIES_MISC = [['Print a Bible', 'bible', 'book-bible']];

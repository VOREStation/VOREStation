export type Data = {
  is_public?: boolean;
  screenstate: string;
  emagged?: boolean;
  max_page: number;
  current_page: number;
  // database
  admin_mode?: boolean;
  inventory: Book[] | null;
  // scanner
  scanned?: Book | null;
  scanner_error?: string;
  categories?: string[];
  // checkout
  checkoutperiod?: number;
  checks?: CheckedOut[] | null;
  buffer_book?: string;
  buffer_mob?: string;
};

export type Book = {
  id: string;
  title: string;
  author: string;
  category: string;
  protected?: boolean;
  deleted?: boolean;
  ref?: string;
  type?: string;
  unique?: boolean;
};

export type CheckedOut = {
  bookname: string;
  mobname: string;
  timetaken: number;
  timedue: number;
  ref: string;
};

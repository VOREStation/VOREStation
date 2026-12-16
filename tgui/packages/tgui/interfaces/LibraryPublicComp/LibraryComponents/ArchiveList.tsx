import { useState } from 'react';
import { Button, Input, Section, Stack } from 'tgui-core/components';
import { createSearch } from 'tgui-core/string';
import type { Book } from '../types';
import { ErrorMessage, LibraryList, PageSelection } from './HelperComponents';

export const ArchiveList = (props: {
  inventory: Book[] | null;
  title: string;
  errorTitle: string;
  errorBody: string;
  buttonActions?: (book: Book) => React.JSX.Element;
  max_page?: number;
  current_page?: number;
}) => {
  const {
    inventory,
    title,
    errorTitle,
    errorBody,
    buttonActions,
    max_page,
    current_page,
  } = props;

  const [search, setSearch] = useState('');
  const [searchTitle, setSearchTitle] = useState(true);
  const [searchAuthor, setSearchAuthor] = useState(true);
  const [searchCategory, setSearchCategory] = useState(true);

  const bookSearch = createSearch<Book>(search, (book) =>
    [
      ...(searchTitle ? [book.title] : []),
      ...(searchAuthor ? [book.author] : []),
      ...(searchCategory ? [book.category] : []),
    ].join(' '),
  );

  const filteredInventory = inventory?.filter(bookSearch);

  return (
    <Section fill title={title}>
      <Stack vertical fill>
        <Stack.Item>
          <Stack align="center">
            <Stack.Item grow>
              <Input
                fluid
                placeholder="Search..."
                value={search}
                onChange={setSearch}
              />
            </Stack.Item>
            <Stack.Item>
              <Button.Checkbox
                checked={searchTitle}
                onClick={() => setSearchTitle(!searchTitle)}
              >
                Title
              </Button.Checkbox>
            </Stack.Item>
            <Stack.Item>
              <Button.Checkbox
                checked={searchAuthor}
                onClick={() => setSearchAuthor(!searchAuthor)}
              >
                Author
              </Button.Checkbox>
            </Stack.Item>
            <Stack.Item>
              <Button.Checkbox
                checked={searchCategory}
                onClick={() => setSearchCategory(!searchCategory)}
              >
                Category
              </Button.Checkbox>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <Section fill scrollable>
            {filteredInventory && filteredInventory.length > 0 ? (
              filteredInventory.map((book) => (
                <LibraryList
                  title={book.deleted ? `DELETED - ${book.title}` : book.title}
                  key={book.id}
                  buttons={buttonActions?.(book)}
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle={search ? 'NO RESULTS' : errorTitle}
                errorBody={search ? 'No matching books found.' : errorBody}
              />
            )}
          </Section>
        </Stack.Item>

        {!!max_page && !!current_page && (
          <>
            <Stack.Divider />
            <Stack.Item>
              <PageSelection maxPage={max_page} curPage={current_page} />
            </Stack.Item>
          </>
        )}
      </Stack>
    </Section>
  );
};

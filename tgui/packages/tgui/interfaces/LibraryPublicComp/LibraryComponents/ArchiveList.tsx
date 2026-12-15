import { Section, Stack } from 'tgui-core/components';
import type { Book } from '../types';
import { ErrorMessage, LibraryList, PageSelection } from './HelperComponents';
export const ArchiveList = (props: {
  inventory: Book[] | null;
  title: string;
  errorTitle: string;
  errorBody: string;
  buttons?: (book: Book) => React.JSX.Element;
  max_page?: number;
  current_page?: number;
}) => {
  const {
    inventory,
    title,
    errorTitle,
    errorBody,
    buttons,
    max_page,
    current_page,
  } = props;

  return (
    <Section fill title={title}>
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {inventory && inventory.length > 0 ? (
              inventory.map((book) => (
                <LibraryList
                  title={book.deleted ? `DELETED - ${book.title}` : book.title}
                  key={book.id}
                  buttons={buttons?.(book)}
                  entry={`${book.author} - ${book.category}`}
                />
              ))
            ) : (
              <ErrorMessage errorTitle={errorTitle} errorBody={errorBody} />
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

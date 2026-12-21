import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Button, Input, Section, Stack } from 'tgui-core/components';
import { createSearch } from 'tgui-core/string';
import {
  ErrorMessage,
  LibraryList,
} from './LibraryComponents/HelperComponents';
import type { CheckedOut, Data } from './types';

export const MenuCheckedOut = (props) => {
  const { act, data } = useBackend<Data>();
  const { checks } = data;

  const [search, setSearch] = useState('');
  const [searchBook, setSearchBook] = useState(true);
  const [searchMob, setSearchMob] = useState(true);

  const checkoutSearch = createSearch<CheckedOut>(search, (checkout) =>
    [
      ...(searchBook ? [checkout.bookname] : []),
      ...(searchMob ? [checkout.mobname] : []),
    ].join(' '),
  );

  const filteredChecks = checks?.filter(checkoutSearch);

  return (
    <Section fill title="Checked Out Inventory">
      <Stack vertical fill>
        <Stack.Item>
          <Stack>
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
                checked={searchBook}
                onClick={() => setSearchBook(!searchBook)}
              >
                Book
              </Button.Checkbox>
            </Stack.Item>
            <Stack.Item>
              <Button.Checkbox
                checked={searchMob}
                onClick={() => setSearchMob(!searchMob)}
              >
                Mob
              </Button.Checkbox>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <Section fill scrollable>
            {filteredChecks && filteredChecks.length > 0 ? (
              filteredChecks.map((checkout) => (
                <LibraryList
                  title={checkout.bookname}
                  key={checkout.ref}
                  buttons={
                    <Button.Confirm
                      icon="eye"
                      onClick={() => act('checkin', { checkin: checkout.ref })}
                    >
                      Check In
                    </Button.Confirm>
                  }
                  entry={
                    <Stack vertical>
                      <Stack.Item>
                        Checked out to: {checkout.mobname}
                      </Stack.Item>
                      <Stack.Item>
                        {`--- Taken: ${checkout.timetaken} minutes ago, Due: in `}
                        {checkout.timedue <= 0
                          ? '(OVERDUE)'
                          : `${checkout.timedue} minutes`}
                      </Stack.Item>
                    </Stack>
                  }
                />
              ))
            ) : (
              <ErrorMessage
                errorTitle="CHECKOUT EMPTY"
                errorBody={
                  search
                    ? 'No matching checkouts found.'
                    : 'No books are currently checked out.'
                }
              />
            )}
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

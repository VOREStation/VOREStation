import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';

import {
  ErrorMessage,
  LibraryList,
  PageSelection,
} from './LibraryComponents/HelperComponents';
import type { Data } from './types';

export const MenuCheckedOut = (props) => {
  const { act, data } = useBackend<Data>();

  const { checks } = data;

  return (
    <Section title="Checked Out Inventory">
      <Stack vertical fill>
        <Stack.Item grow>
          <Section fill scrollable>
            {checks && checks.length > 0 ? (
              checks.map((checkout) => (
                <LibraryList
                  title={checkout.bookname}
                  key={checkout.bookname}
                  buttons={
                    <Button.Confirm
                      icon="eye"
                      onClick={() => act('checkin', { checkin: checkout.ref })}
                    >
                      Check In
                    </Button.Confirm>
                  }
                  entry={
                    <Stack>
                      <Stack.Item>
                        Checked out to: {checkout.bookname}
                      </Stack.Item>
                      <Stack.Item>
                        {`--- Taken: {checkout.timetaken} minutes ago, Due: in `}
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
                errorBody="No books are currently checked out."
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

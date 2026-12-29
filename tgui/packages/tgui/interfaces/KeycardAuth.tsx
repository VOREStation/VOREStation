import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Button, Section, Stack } from 'tgui-core/components';

export type Data = {
  screen: number;
  event: string;
};

export const KeycardAuth = (props) => {
  const { act, data } = useBackend<Data>();

  const { screen, event } = data;

  return (
    <Window width={450} height={260}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <Section fill title="Keycard Authentification">
              <Stack vertical>
                <Stack.Item bold>
                  This device is used to trigger some high security events. It
                  requires the simultaneous swipe of two high-level ID cards.
                </Stack.Item>
                <Stack.Divider />
                {screen === 1 ? (
                  <Stack vertical>
                    <Stack.Item color="label">
                      Select an event to trigger:
                    </Stack.Item>
                    <Stack.Item>
                      <Button onClick={() => act('red_alert')}>
                        Red alert
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button onClick={() => act('send_rteam')}>
                        Emergency Response Team
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button onClick={() => act('grant_maccess')}>
                        Grant Emergency Maintenance Access
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button onClick={() => act('revoke_maccess')}>
                        Revoke Emergency Maintenance Access
                      </Button>
                    </Stack.Item>
                  </Stack>
                ) : (
                  <Stack vertical>
                    <Stack.Item color="label">
                      Please swipe your card to authorize the following event:
                    </Stack.Item>
                    <Stack.Item bold>{event}</Stack.Item>
                    <Stack.Item>
                      <Button onClick={() => act('reset')}>Back</Button>
                    </Stack.Item>
                  </Stack>
                )}
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

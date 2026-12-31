import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, Button, Section, Stack, Table } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

export type Data = {
  beakers: BeakerData[] | null;
  ammo: number | null;
};

type BeakerData = {
  reagents: ReagentData[] | null;
  mixing: BooleanLike;
};

type ReagentData = {
  volume: number;
  name: string;
};

export const Dartgun = (props) => {
  const { act, data } = useBackend<Data>();

  const { beakers, ammo } = data;

  return (
    <Window width={400} height={450}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <Section title="Mixing Controls" fill scrollable>
              {beakers ? (
                <Stack vertical fill>
                  {beakers.map((beaker, index) => (
                    <Stack.Item key={index}>
                      <Section
                        scrollableHorizontal
                        title={`Beaker ${index}`}
                        buttons={
                          <Stack>
                            {!!beaker.reagents && (
                              <Stack.Item>
                                <Button
                                  color={beaker.mixing ? 'green' : 'red'}
                                  onClick={() =>
                                    act('mixing_change', { index: index + 1 })
                                  }
                                >
                                  {beaker.mixing ? 'Mixing' : 'Not mixing'}
                                </Button>
                              </Stack.Item>
                            )}
                            <Stack.Item>
                              <Button.Confirm
                                onClick={() =>
                                  act('eject', { index: index + 1 })
                                }
                              >
                                Eject
                              </Button.Confirm>
                            </Stack.Item>
                          </Stack>
                        }
                      >
                        {beaker.reagents ? (
                          <Table collapsing>
                            <Table.Row>
                              <Table.Cell header>Reagent</Table.Cell>
                              {beaker.reagents.map((reagent, index) => (
                                <Table.Cell key={index} textAlign="center">
                                  {reagent.name}
                                </Table.Cell>
                              ))}
                            </Table.Row>

                            <Table.Row>
                              <Table.Cell header>Units</Table.Cell>
                              {beaker.reagents.map((reagent, index) => (
                                <Table.Cell key={index} textAlign="center">
                                  {reagent.volume}
                                </Table.Cell>
                              ))}
                            </Table.Row>
                          </Table>
                        ) : (
                          <Box color="red">Empty.</Box>
                        )}
                      </Section>
                    </Stack.Item>
                  ))}
                </Stack>
              ) : (
                <Box color="red">There are no beakers inserted!</Box>
              )}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section
              title="Magazine"
              buttons={
                typeof ammo === 'number' && (
                  <Button.Confirm onClick={() => act('eject_cart')}>
                    Eject
                  </Button.Confirm>
                )
              }
            >
              {typeof ammo === 'number' ? (
                ammo > 0 ? (
                  <Box>The dart catridge has {ammo} shots remaining.</Box>
                ) : (
                  <Box color="orange">The dart catrige is empty!</Box>
                )
              ) : (
                <Box color="red">Dart catridge missing.</Box>
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

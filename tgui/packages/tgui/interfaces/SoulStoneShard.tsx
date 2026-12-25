import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, Button, LabeledList, Section } from 'tgui-core/components';

type Data = {
  captured: string[] | null;
};

export const SoulStoneShard = (props) => {
  const { act, data } = useBackend<Data>();

  const { captured } = data;

  return (
    <Window width={400} height={150}>
      <Window.Content>
        <Section
          fill
          scrollable
          title="Captured soul"
          buttons={
            <Button disabled={!captured} onClick={() => act('summon')}>
              Summon Shade
            </Button>
          }
        >
          {captured ? (
            <LabeledList>
              {captured.map((cap) => (
                <LabeledList.Item key={cap} label="Name">
                  {cap}
                </LabeledList.Item>
              ))}
            </LabeledList>
          ) : (
            <Box color="red">No soul captured.</Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};

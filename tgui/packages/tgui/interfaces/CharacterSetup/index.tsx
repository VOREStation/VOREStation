/* eslint-disable react/no-danger */
import { useBackend } from 'tgui/backend';
import { SafeHTML } from 'tgui/components';
import { Window } from 'tgui/layouts';

type Data = {
  header: string;
  content: string;
};

export const CharacterSetup = (props) => {
  const { act, data } = useBackend<Data>();

  return (
    <Window width={800} height={800}>
      <Window.Content>
        <SafeHTML html={data.header} />
        <SafeHTML html={data.content} />
      </Window.Content>
    </Window>
  );
};

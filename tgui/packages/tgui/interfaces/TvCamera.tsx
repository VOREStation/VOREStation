import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Button,
  Input,
  LabeledList,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

type Data = {
  name: string;
  mic: BooleanLike;
  feed: BooleanLike;
  freq: string;
  shown_name: string | null;
  chname: string;
};

export const TvCamera = (props) => {
  const { act, data } = useBackend<Data>();

  const { name, mic, feed, freq, shown_name, chname } = data;

  return (
    <Window width={400} height={150}>
      <Window.Content>
        <Section
          fill
          title="Eye Buddy Control"
          buttons={
            <Stack>
              <Stack.Item>
                <Button
                  selected={mic}
                  tooltip={`Toggle microphone ${mic ? 'off' : 'on'}`}
                  onClick={() => act('toggle_mic')}
                >
                  Mic
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  selected={feed}
                  tooltip={`Toggle video feed ${feed ? 'off' : 'on'}`}
                  onClick={() => act('toggle_feed')}
                >
                  Feed
                </Button>
              </Stack.Item>
            </Stack>
          }
        >
          <LabeledList>
            <LabeledList.Item label="Channel name">
              <Input
                fluid
                value={name}
                onBlur={(val) => act('set_name', { val: val })}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Sound broadcast frequency">
              {`${freq} (${chname})`}
            </LabeledList.Item>
            <LabeledList.Item label="Streaming name">
              {shown_name}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};

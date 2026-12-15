import { useBackend } from 'tgui/backend';
import { Box, Button, Divider, Section, Stack } from 'tgui-core/components';

export const PageSelection = (props) => {
  const { act } = useBackend();

  return (
    <Stack justify="center">
      <Stack.Item>
        <Button icon="chevron-left" onClick={() => act('dec_page')}>
          Prev
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="chevron-right"
          iconPosition="right"
          onClick={() => act('inc_page')}
        >
          Next
        </Button>
      </Stack.Item>
    </Stack>
  );
};

export const ErrorMessage = (props: {
  errorTitle: string;
  errorBody: string;
}) => {
  const { errorTitle, errorBody } = props;

  return (
    <Stack vertical textAlign="center" g={2}>
      <Stack.Item>
        <Box bold color="red" fontSize="2em">
          {errorTitle}
        </Box>
      </Stack.Item>
      <Stack.Item>{errorBody}</Stack.Item>
    </Stack>
  );
};

export const LibraryList = (props: {
  title: string;
  buttons?: React.JSX.Element;
  entry: React.JSX.Element | string;
}) => {
  const { title, buttons, entry } = props;

  return (
    <Section title={title} buttons={buttons}>
      {entry}
      <Divider />
    </Section>
  );
};

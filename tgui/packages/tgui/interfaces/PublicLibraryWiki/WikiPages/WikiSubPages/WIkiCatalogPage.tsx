import { SafeHTML } from 'tgui/components';
import { Section, Stack } from 'tgui-core/components';
import { capitalize } from 'tgui-core/string';
import type { CatalogData } from '../../types';

export const WikiCatalogPage = (props: { catalog: CatalogData }) => {
  const { catalog } = props;

  return (
    <Section fill scrollable title={capitalize(catalog.name)}>
      <Stack vertical fill>
        <Stack.Item grow>
          <SafeHTML html={catalog.desc} />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

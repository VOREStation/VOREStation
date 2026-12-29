import { useBackend } from 'tgui/backend';
import {
  Button,
  Dropdown,
  Input,
  LabeledList,
  Section,
} from 'tgui-core/components';

import type { Data } from './types';

export const MenuUpload = (props) => {
  const { act, data } = useBackend<Data>();

  const { scanned, scanner_error, categories = [] } = data;

  return (
    <Section fill title="Upload New Title">
      Scanner Data:
      {scanned ? (
        <Section
          title={scanned.title}
          key={scanned.id}
          buttons={
            <Button.Confirm
              icon="upload"
              disabled={scanned.unique}
              onClick={() => act('upload')}
            >
              Upload
            </Button.Confirm>
          }
        >
          <LabeledList>
            <LabeledList.Item label="Author">
              <Input
                fluid
                value={scanned.author}
                onBlur={(value) => act('setauthor', { new_author: value })}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Category">
              <Dropdown
                options={categories}
                selected={scanned.category}
                onSelected={(value) =>
                  act('setcategory', { new_category: value })
                }
              />
            </LabeledList.Item>
          </LabeledList>
        </Section>
      ) : (
        ` - ${scanner_error}`
      )}
    </Section>
  );
};

import { useBackend } from 'tgui/backend';
import {
  Button,
  LabeledList,
  ProgressBar,
  Stack,
  Tooltip,
} from 'tgui-core/components';

import { digestModeToColor, modeToTooltip, typeToTooltip } from '../constants';
import type { BellyModeData, DropdownEntry } from '../types';
import { VorePanelEditCheckboxes } from '../VorePanelElements/VorePanelEditCheckboxes';
import { VorePanelEditDropdown } from '../VorePanelElements/VorePanelEditDropdown';
import { VorePanelEditText } from '../VorePanelElements/VorePanelEditText';

export const VoreSelectedBellyControls = (props: {
  bellyDropdownNames: DropdownEntry[];
  editMode: boolean;
  belly_name: string;
  display_name: string;
  max_egg_cycles: number;
  bellyModeData: BellyModeData;
}) => {
  const { act } = useBackend();

  const {
    bellyDropdownNames,
    belly_name,
    display_name,
    max_egg_cycles,
    bellyModeData,
    editMode,
  } = props;
  const {
    mode,
    item_mode,
    egg_cycles,
    addons,
    vore_types,
    name_length,
    name_min,
    mode_options,
    item_mode_options,
  } = bellyModeData;

  const bellyNames = bellyDropdownNames.map((belly) => {
    return belly.displayText;
  });

  return (
    <LabeledList>
      {editMode && (
        <LabeledList.Item
          buttons={
            <Stack>
              {bellyNames.indexOf(belly_name) !== 0 && (
                <Stack.Item
                  mr={
                    bellyNames.indexOf(belly_name) === bellyNames.length - 1
                      ? '28px'
                      : undefined
                  }
                >
                  <Button
                    icon="arrow-up"
                    tooltipPosition="left"
                    tooltip="Move this belly tab up."
                    onClick={() => act('move_belly', { dir: -1 })}
                  />
                </Stack.Item>
              )}
              {bellyNames.indexOf(belly_name) !== bellyNames.length - 1 && (
                <Stack.Item>
                  <Button
                    icon="arrow-down"
                    tooltipPosition="left"
                    tooltip="Move this belly tab down."
                    onClick={() => act('move_belly', { dir: 1 })}
                  />
                </Stack.Item>
              )}
            </Stack>
          }
        />
      )}
      <LabeledList.Item label="Name">
        <VorePanelEditText
          editMode={editMode}
          limit={name_length}
          min={name_min}
          entry={belly_name}
          action={'set_attribute'}
          subAction={'b_name'}
          tooltip={
            'Adjust the name of your belly. [' +
            name_min +
            '-' +
            name_length +
            ' characters].'
          }
        />
      </LabeledList.Item>
      <LabeledList.Item label="Display Name">
        <VorePanelEditText
          editMode={editMode}
          limit={name_length}
          entry={display_name}
          action={'set_attribute'}
          subAction={'b_display_name'}
          tooltip={
            'Adjust the optional display name of your belly. This will be shown in chat if set instead of the original name [' +
            name_min +
            '-' +
            name_length +
            ' characters].'
          }
        />
      </LabeledList.Item>
      <LabeledList.Item label="Vore Type and Specifics">
        <VorePanelEditCheckboxes
          editMode={editMode}
          options={vore_types}
          action={'set_attribute'}
          subAction={'b_types'}
          tooltipList={typeToTooltip}
        />
      </LabeledList.Item>
      <LabeledList.Item label="Mode">
        <Stack align="center">
          <Stack.Item grow>
            <VorePanelEditDropdown
              searchInput
              editMode={editMode}
              options={mode_options}
              entry={mode}
              action={'set_attribute'}
              subAction={'b_mode'}
              color={digestModeToColor[mode]}
              tooltip="The digest mode which will be applied for prey."
            />
          </Stack.Item>
          {mode === 'Encase In Egg' && (
            <Stack.Item>
              <Tooltip content="Egg Progress">
                <ProgressBar
                  value={egg_cycles}
                  maxValue={max_egg_cycles}
                  width={6}
                />
              </Tooltip>
            </Stack.Item>
          )}
        </Stack>
      </LabeledList.Item>
      <LabeledList.Item label="Mode Addons">
        <VorePanelEditCheckboxes
          editMode={editMode}
          options={addons}
          action={'set_attribute'}
          subAction={'b_addons'}
          tooltipList={modeToTooltip}
        />
      </LabeledList.Item>
      <LabeledList.Item label="Item Mode">
        <VorePanelEditDropdown
          searchInput
          editMode={editMode}
          options={item_mode_options}
          entry={item_mode}
          action={'set_attribute'}
          subAction={'b_item_mode'}
          color={digestModeToColor[item_mode]}
          tooltip="The digest mode which will be applied for items."
        />
      </LabeledList.Item>
      <LabeledList.Item label="Quick Actions">
        <Button
          onClick={() => act('set_attribute', { attribute: 'b_create_egg' })}
        >
          Create Egg
        </Button>
      </LabeledList.Item>
      {editMode && (
        <LabeledList.Item>
          <Button.Confirm
            fluid
            icon="exclamation-triangle"
            confirmIcon="trash"
            color="red"
            confirmContent="This is irreversable!"
            onClick={() => act('set_attribute', { attribute: 'b_del' })}
          >
            Delete Belly
          </Button.Confirm>
        </LabeledList.Item>
      )}
    </LabeledList>
  );
};

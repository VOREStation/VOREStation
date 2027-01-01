import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Button,
  Divider,
  Icon,
  Input,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';

import { digestModeToColor } from '../constants';
import type { BellyData, HostMob, SelectedData } from '../types';
import { VorePanelEditToggle } from '../VorePanelElements/VorePanelCommonElements';
import { VoreSelectedBelly } from './VoreSelectedBelly';

export const VoreBellySelectionAndCustomization = (props: {
  activeVoreTab?: number;
  our_bellies: BellyData[];
  max_egg_cycles: number;
  selected: SelectedData | null;
  show_pictures: BooleanLike;
  host_mobtype: HostMob;
  icon_overflow: BooleanLike;
  vore_words: Record<string, string[]>;
  toggleEditMode: React.Dispatch<React.SetStateAction<boolean>>;
  editMode: boolean;
  persist_edit_mode: BooleanLike;
  minBellyName: number;
  maxBellyName: number;
  presets: string;
}) => {
  const { act } = useBackend();

  const {
    activeVoreTab = 0,
    our_bellies,
    max_egg_cycles,
    selected,
    show_pictures,
    host_mobtype,
    icon_overflow,
    vore_words,
    toggleEditMode,
    editMode,
    persist_edit_mode,
    minBellyName,
    maxBellyName,
    presets,
  } = props;

  const [showSearch, setShowSearch] = useState(false);
  const [createNewBelly, setCreateNewBelly] = useState(false);
  const [currentNewName, setCurrentNewName] = useState('');
  const [searchedBellies, setSearchedBellies] = useState('');

  const bellySearch = createSearch<BellyData>(
    searchedBellies,
    (belly) => belly.name,
  );

  const belliesToDisplay = our_bellies.filter(bellySearch);

  const bellyDropdownNames = our_bellies.map((belly) => {
    return { displayText: belly.name, value: belly.ref };
  });

  function applyNewBelly(newName: string) {
    act('newbelly', { val: newName });
    clearBellyNameInput();
  }

  function clearBellyNameInput() {
    setCreateNewBelly(false);
    setCurrentNewName('');
  }

  return (
    <Stack fill>
      <Stack.Item shrink basis="20%">
        <Section
          title="My Bellies"
          scrollable
          fill
          buttons={
            <Button
              icon="magnifying-glass"
              selected={showSearch}
              onClick={() => setShowSearch(!showSearch)}
            />
          }
        >
          <Tabs vertical>
            <Tabs.Tab onClick={() => setCreateNewBelly(true)}>
              {createNewBelly ? (
                <Input
                  fluid
                  autoFocus
                  value={currentNewName}
                  color={
                    currentNewName.length < minBellyName ? 'red' : undefined
                  }
                  maxLength={maxBellyName}
                  onEnter={(value) => {
                    applyNewBelly(value);
                  }}
                  onChange={(value) => setCurrentNewName(value)}
                  onEscape={() => clearBellyNameInput()}
                  onBlur={() => clearBellyNameInput()}
                />
              ) : (
                <>
                  New
                  <Icon name="plus" ml={0.5} />
                </>
              )}
            </Tabs.Tab>
            <Tabs.Tab onClick={() => act('exportpanel')}>
              Export
              <Icon name="file-export" ml={0.5} />
            </Tabs.Tab>
            <Tabs.Tab onClick={() => act('importpanel')}>
              Import
              <Icon name="file-import" ml={0.5} />
            </Tabs.Tab>
            <Divider />
            {showSearch && (
              <>
                <Input
                  fluid
                  placeholder="Search for bellies..."
                  onChange={(value) => setSearchedBellies(value)}
                />
                <Divider />
              </>
            )}
            {belliesToDisplay.map((belly) => (
              <Tabs.Tab
                key={belly.name}
                selected={!!belly.selected}
                textColor={digestModeToColor[belly.digest_mode!]}
                onClick={() => act('bellypick', { bellypick: belly.ref })}
                backgroundColor={belly.prevent_saving ? '#180000' : undefined}
              >
                <Stack
                  fill
                  textColor={
                    (belly.selected && digestModeToColor[belly.digest_mode!]) ||
                    null
                  }
                >
                  <Stack.Item grow>
                    {belly.name} ({belly.contents})
                  </Stack.Item>
                  <Stack.Item>
                    {!!belly.prevent_saving && (
                      <Tooltip position="right" content="Temporary belly">
                        <Icon
                          name="triangle-exclamation"
                          mr={0.5}
                          color="red"
                        />
                      </Tooltip>
                    )}
                  </Stack.Item>
                </Stack>
              </Tabs.Tab>
            ))}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        {selected && (
          <Section
            title={selected.belly_name}
            buttons={
              <VorePanelEditToggle
                editMode={editMode}
                persistEditMode={persist_edit_mode}
                toggleEditMode={toggleEditMode}
              />
            }
            fill
          >
            <VoreSelectedBelly
              bellyDropdownNames={bellyDropdownNames}
              activeVoreTab={activeVoreTab}
              vore_words={vore_words}
              max_egg_cycles={max_egg_cycles}
              belly={selected}
              show_pictures={show_pictures}
              host_mobtype={host_mobtype}
              icon_overflow={icon_overflow}
              editMode={editMode}
              presets={presets}
            />
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
};

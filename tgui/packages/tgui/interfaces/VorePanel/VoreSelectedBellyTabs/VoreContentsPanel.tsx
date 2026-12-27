import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  ColorBox,
  Dropdown,
  Image,
  Input,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';
import { stats } from '../constants';
import { ourTypeToOptions } from '../functions';
import type { ContentData, DropdownEntry, HostMob, IntentData } from '../types';
import { VoreContentIntent } from './ContentTab/VoreContentIntent';

export const VoreContentsPanel = (props: {
  contents?: ContentData[] | null;
  intent_data?: IntentData | null;
  targetBelly?: string;
  allow_absorbed_devour?: BooleanLike;
  onTargetBely?: React.Dispatch<React.SetStateAction<string>>;
  bellyDropdownNames?: DropdownEntry[];
  belly?: string;
  outside?: BooleanLike;
  hostMobtype?: HostMob;
  show_pictures: BooleanLike;
  icon_overflow: BooleanLike;
}) => {
  const { act } = useBackend();
  const [selectedAtom, setSelectedAtom] = useState<ContentData | null>(null);
  const [contentSearchText, setContentSearchText] = useState<string>('');

  const {
    contents = [],
    intent_data,
    targetBelly = '',
    onTargetBely,
    bellyDropdownNames,
    belly,
    outside = false,
    hostMobtype,
    show_pictures,
    icon_overflow,
  } = props;

  useEffect(() => {
    if (
      selectedAtom &&
      !contents?.some((item) => item.ref === selectedAtom.ref)
    ) {
      setSelectedAtom(null);
    }
  }, [contents]);

  function bellyValueToName(value: string) {
    const entry = bellyDropdownNames?.find((entry) => entry.value === value);
    return entry ? entry.displayText : '';
  }

  const contentSearch = createSearch<ContentData>(
    contentSearchText,
    (content) => content.name,
  );
  const displayedContents = contents?.filter(contentSearch);

  return (
    <Section
      fill
      title="Contents"
      buttons={
        <Stack>
          {!!intent_data && <VoreContentIntent intent_data={intent_data} />}
          <Stack.Item>
            <Input
              width="200px"
              value={contentSearchText}
              onChange={setContentSearchText}
              placeholder="Search contents..."
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              icon={show_pictures ? 'image' : 'list-check'}
              width="100px"
              selected={show_pictures}
              disabled={icon_overflow}
              tooltip={
                'Allows to toggle if belly contents are shown as icons or in list format. ' +
                (show_pictures
                  ? 'Contents shown as pictures.'
                  : 'Contents shown as lists.') +
                (show_pictures && icon_overflow
                  ? 'Temporarily disabled. Stomach contents above limits.'
                  : '')
              }
              backgroundColor={show_pictures && icon_overflow ? 'orange' : ''}
              onClick={() => act('show_pictures')}
            >
              {show_pictures ? 'Picture View' : 'List View'}
            </Button>
          </Stack.Item>
        </Stack>
      }
    >
      <Stack fill vertical>
        {!!outside && (
          <Stack.Item>
            <Stack align="baseline">
              <Stack.Item grow>
                <Button.Confirm
                  textAlign="center"
                  tooltip="Eject all contents at your current location."
                  confirmContent="Confirm Eject All?"
                  fluid
                  mb={1}
                  onClick={() =>
                    act('pick_from_outside', {
                      pickall: true,
                      intent: 'eject_all',
                    })
                  }
                >
                  Eject All
                </Button.Confirm>
              </Stack.Item>
              <Stack.Item grow>
                <Button.Confirm
                  textAlign="center"
                  tooltip="Move all contents towards the selected destination."
                  disabled={!targetBelly}
                  confirmContent="Confirm Move All?"
                  fluid
                  mb={1}
                  onClick={() =>
                    act('pick_from_outside', {
                      pickall: true,
                      intent: 'move_all',
                      val: targetBelly,
                    })
                  }
                >
                  Move All
                </Button.Confirm>
              </Stack.Item>
              {!!bellyDropdownNames && !!onTargetBely && (
                <>
                  <Stack.Item color="label">Destination:</Stack.Item>
                  <Stack.Item>
                    <Dropdown
                      searchInput
                      styledInput
                      onSelected={(value) => onTargetBely(value)}
                      options={bellyDropdownNames!}
                      selected={bellyValueToName(targetBelly)}
                      displayText={bellyValueToName(targetBelly)}
                    />
                  </Stack.Item>
                </>
              )}
            </Stack>
          </Stack.Item>
        )}
        <Stack.Item>
          {selectedAtom ? (
            <Stack>
              {ourTypeToOptions(
                selectedAtom.our_type,
                !!selectedAtom.outside,
                !!hostMobtype?.is_cyborg,
                bellyValueToName(targetBelly),
              ).map((option) => (
                <Stack.Item key={option.name}>
                  {option.needsConfirm ? (
                    <Button.Confirm
                      color={option.color}
                      tooltip={option.tooltip}
                      disabled={option.disabled}
                      onClick={() =>
                        act(
                          selectedAtom.outside
                            ? 'pick_from_outside'
                            : 'pick_from_inside',
                          {
                            option: option.name,
                            pick: selectedAtom.ref,
                            targetBelly: targetBelly,
                            belly: belly,
                          },
                        )
                      }
                    >
                      {option.name}
                    </Button.Confirm>
                  ) : (
                    <Button
                      color={option.color}
                      tooltip={option.tooltip}
                      disabled={option.disabled}
                      onClick={() =>
                        act(
                          selectedAtom.outside
                            ? 'pick_from_outside'
                            : 'pick_from_inside',
                          {
                            option: option.name,
                            pick: selectedAtom.ref,
                            targetBelly: targetBelly,
                            belly: belly,
                          },
                        )
                      }
                    >
                      {option.name}
                    </Button>
                  )}
                </Stack.Item>
              ))}
              <Stack.Item grow />
              <Stack.Item>
                <Button
                  tooltip="Open legacy list selection which persists UI closing."
                  onClick={() =>
                    act(
                      selectedAtom.outside
                        ? 'pick_from_outside'
                        : 'pick_from_inside',
                      {
                        pick: selectedAtom.ref,
                        belly: belly,
                      },
                    )
                  }
                  disabled={!selectedAtom}
                >
                  List Window
                </Button>
              </Stack.Item>
            </Stack>
          ) : (
            <Box height="20px">Select something to interact with it.</Box>
          )}
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <Section fill scrollable>
            {(show_pictures && !icon_overflow && (
              <Stack wrap="wrap" justify="center" align="center">
                {displayedContents?.map((thing) => (
                  <Stack.Item key={thing.ref} basis="32%">
                    <Stack>
                      <Stack.Item>
                        <Button
                          width="64px"
                          selected={thing.ref === selectedAtom?.ref}
                          color={thing.absorbed ? 'purple' : stats[thing.stat]}
                          style={{
                            verticalAlign: 'middle',
                            marginRight: '5px',
                            borderRadius: '20px',
                          }}
                          onClick={() => {
                            if (selectedAtom?.ref === thing.ref) {
                              setSelectedAtom(null);
                            } else {
                              setSelectedAtom(thing);
                            }
                          }}
                        >
                          <Image
                            src={`data:image/jpeg;base64,${thing.icon}`}
                            width="64px"
                            height="64px"
                            style={{
                              marginLeft: '-5px',
                            }}
                          />
                        </Button>
                        {thing.ref === selectedAtom?.ref &&
                          (!!stats[thing.stat] || !!thing.absorbed) && (
                            <>
                              <ColorBox
                                color={
                                  thing.absorbed ? 'purple' : stats[thing.stat]
                                }
                              />
                              <Box inline preserveWhitespace>
                                {' '}
                              </Box>
                            </>
                          )}
                      </Stack.Item>
                      <Stack.Item grow>
                        <Stack vertical g={0}>
                          <Stack.Item>
                            <ProgressBar
                              minValue={0}
                              value={thing.damage}
                              ranges={{
                                bad: [0, 0.25],
                                average: [0.25, 0.5],
                                yellow: [0.5, 0.75],
                                good: [0.75, 1],
                              }}
                            />
                          </Stack.Item>
                          {!!thing.nutrition && (
                            <Stack.Item>
                              Nutrition: {thing.nutrition}
                            </Stack.Item>
                          )}
                          <Stack.Item>{thing.name}</Stack.Item>
                        </Stack>
                      </Stack.Item>
                    </Stack>
                  </Stack.Item>
                ))}
              </Stack>
            )) || (
              <LabeledList>
                {displayedContents?.map((thing) => (
                  <LabeledList.Item key={thing.ref} label={thing.name}>
                    <Button
                      fluid
                      mt={-1}
                      mb={-1}
                      selected={thing.ref === selectedAtom?.ref}
                      color={thing.absorbed ? 'purple' : stats[thing.stat]}
                      onClick={() => {
                        if (selectedAtom?.ref === thing.ref) {
                          setSelectedAtom(null);
                        } else {
                          setSelectedAtom(thing);
                        }
                      }}
                    >
                      <Stack align="center">
                        <Stack.Item grow>
                          <ProgressBar
                            value={thing.damage}
                            ranges={{
                              bad: [0, 0.2],
                              average: [0.2, 0.8],
                              good: [0.8, 1],
                            }}
                          />
                        </Stack.Item>
                        {!!thing.nutrition && (
                          <Stack.Item grow>
                            Nutrition: {thing.nutrition}
                          </Stack.Item>
                        )}
                        <Stack.Item grow>Interact</Stack.Item>
                        {thing.ref === selectedAtom?.ref && (
                          <ColorBox
                            color={
                              thing.absorbed ? 'purple' : stats[thing.stat]
                            }
                          />
                        )}
                      </Stack>
                    </Button>
                  </LabeledList.Item>
                ))}
              </LabeledList>
            )}
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

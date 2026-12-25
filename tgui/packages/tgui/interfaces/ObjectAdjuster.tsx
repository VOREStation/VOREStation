import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Button,
  LabeledList,
  Section,
  Slider,
  Stack,
} from 'tgui-core/components';

type Data = {
  x: number;
  y: number;
  rotation: number;
  layer: number;
  max_shift: number;
  max_tilt: number;
  max_layer: number;
};

export const ObjectAdjuster = (props) => {
  const { act, data } = useBackend<Data>();
  const { max_shift, max_tilt, max_layer } = data;

  const [x, setX] = useState(data.x);
  const [y, setY] = useState(data.y);
  const [rotation, setRotation] = useState(data.rotation);
  const [layer, setLayer] = useState(data.layer);

  return (
    <Window width={350} height={230}>
      <Window.Content>
        <Section fill title="Adjust">
          <Stack vertical fill>
            <Stack.Item>
              <LabeledList>
                <LabeledList.Item label="X">
                  <Stack>
                    <Stack.Item>
                      <Button
                        icon="angle-down"
                        disabled={x <= -max_shift}
                        onClick={() => setX((value) => value - 1)}
                      />
                    </Stack.Item>
                    <Stack.Item grow>
                      <Slider
                        minValue={-max_shift}
                        maxValue={max_shift}
                        step={1}
                        stepPixelSize={7}
                        value={x}
                        unit="px"
                        onChange={(e, value) => setX(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="angle-up"
                        disabled={x >= max_shift}
                        onClick={() => setX((value) => value + 1)}
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Y">
                  <Stack>
                    <Stack.Item>
                      <Button
                        icon="angle-down"
                        disabled={y <= -max_shift}
                        onClick={() => setY((value) => value - 1)}
                      />
                    </Stack.Item>
                    <Stack.Item grow>
                      <Slider
                        minValue={-max_shift}
                        maxValue={max_shift}
                        step={1}
                        stepPixelSize={7}
                        value={y}
                        unit="px"
                        onChange={(e, value) => setY(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="angle-up"
                        disabled={y >= max_shift}
                        onClick={() => setY((value) => value + 1)}
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Rotation">
                  <Stack>
                    <Stack.Item>
                      <Button
                        icon="angle-down"
                        disabled={rotation <= -max_tilt}
                        onClick={() => setRotation((value) => value - 1)}
                      />
                    </Stack.Item>
                    <Stack.Item grow>
                      <Slider
                        minValue={-max_tilt}
                        maxValue={max_tilt}
                        step={1}
                        value={rotation}
                        unit="°"
                        onChange={(e, value) => setRotation(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="angle-up"
                        disabled={rotation >= max_tilt}
                        onClick={() => setRotation((value) => value + 1)}
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Layer">
                  <Stack>
                    <Stack.Item>
                      <Button
                        icon="angle-down"
                        disabled={layer <= -max_layer}
                        onClick={() =>
                          setLayer((value) =>
                            Math.max(
                              -max_layer,
                              Number((value - 0.1).toFixed(1)),
                            ),
                          )
                        }
                      />
                    </Stack.Item>
                    <Stack.Item grow>
                      <Slider
                        minValue={-max_layer}
                        maxValue={max_layer}
                        step={0.1}
                        value={layer}
                        format={(value) => value.toFixed(1)}
                        onChange={(e, value) => setLayer(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="angle-up"
                        disabled={layer >= max_layer}
                        onClick={() =>
                          setLayer((value) =>
                            Math.min(
                              max_layer,
                              Number((value + 0.1).toFixed(1)),
                            ),
                          )
                        }
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
              </LabeledList>
            </Stack.Item>
            <Stack.Item>
              <Stack>
                <Stack.Item>
                  <Button
                    icon="check"
                    onClick={() => act('apply', { x, y, rotation, layer })}
                  >
                    Apply
                  </Button>
                </Stack.Item>
                <Stack.Item>
                  <Button icon="undo" onClick={() => act('reset')}>
                    Reset
                  </Button>
                </Stack.Item>
              </Stack>
            </Stack.Item>
          </Stack>
        </Section>
      </Window.Content>
    </Window>
  );
};

import { useState } from 'react';
import { Box, Button, LabeledList, Section, Stack } from 'tgui-core/components';
import type { sensor } from './types';

export const AtmoControlSensors = (props: { sensors: sensor[] }) => {
  const { sensors } = props;

  const [showMissing, setShowMissing] = useState(true);

  if (!sensors) {
    return (
      <Section title="Sensors">
        <Box color="bad">No Sensors Connected.</Box>
      </Section>
    );
  } else {
    return (
      <Section
        title="Sensors"
        fill
        scrollable
        buttons={
          <Button.Checkbox
            checked={showMissing}
            onClick={() => setShowMissing(!showMissing)}
          >
            Show Missing
          </Button.Checkbox>
        }
      >
        {sensors.map(
          (sensor) =>
            !sensor.sensor_data &&
            showMissing && (
              <Section title={sensor.long_name} key={sensor.long_name}>
                <AtmoSensor sensor={sensor} />
              </Section>
            ),
        )}
      </Section>
    );
  }
};

const AtmoSensor = (props: { sensor: sensor }) => {
  const { sensor } = props;

  if (!sensor.sensor_data) {
    return <Box color="bad">UNABLE TO FIND SENSOR</Box>;
  }

  const {
    pressure,
    temperature,
    oxygen,
    nitrogen,
    carbon_dioxide,
    phoron,
    methane,
  } = sensor.sensor_data;

  //We need to not say false and not print a value on our sensors
  const hasValue = (value?: number | null): value is number =>
    typeof value === 'number';

  const labeledListContents: React.JSX.Element[] = [];
  if (hasValue(pressure)) {
    labeledListContents.push(
      <LabeledList.Item label="Pressure">{pressure} kPa</LabeledList.Item>,
    );
  }

  if (hasValue(temperature)) {
    labeledListContents.push(
      <LabeledList.Item label="Temperature">{temperature} K</LabeledList.Item>,
    );
  }

  if (oxygen || nitrogen || carbon_dioxide || phoron) {
    labeledListContents.push(
      <LabeledList.Item label="Gas Composition">
        <Stack justify="space-around">
          {oxygen ? <Stack.Item>({oxygen}% O²)</Stack.Item> : null}
          {nitrogen ? <Stack.Item>({nitrogen}% N²)</Stack.Item> : null}
          {carbon_dioxide ? (
            <Stack.Item>({carbon_dioxide}% CO²)</Stack.Item>
          ) : null}
          {phoron ? <Stack.Item>({phoron}% PH)</Stack.Item> : null}
          {methane ? <Stack.Item>({methane}% CH₄)</Stack.Item> : null}
        </Stack>
      </LabeledList.Item>,
    );
  }

  return <LabeledList>{labeledListContents.map((item) => item)}</LabeledList>;
};

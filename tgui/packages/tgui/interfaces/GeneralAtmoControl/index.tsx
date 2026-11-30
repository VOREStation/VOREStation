import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Stack } from 'tgui-core/components';
import { AtmoControlFuel } from './FuelControls';
import { AtmoControlSensors } from './Sensors';
import { AtmoControlTankCore } from './TankControls';
import type { Data } from './types';

export const GeneralAtmoControl = (props) => {
  const { data } = useBackend<Data>();

  // While many of these variables are unused, it's helpful to have a consistent
  // list of all possible parameters in the core component of this UI.
  // So, keep them here and update them as necessary, pretty please.
  const {
    // All
    sensors,
    // Tanks /obj/machinery/computer/general_air_control
    tanks,
    // Core /obj/machinery/computer/general_air_control/supermatter_core
    core,
    // Fuel /obj/machinery/computer/general_air_control/fuel_injection
    fuel,
  } = data;

  return (
    <Window width={600} height={600}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <AtmoControlSensors sensors={sensors} />
          </Stack.Item>
          {(core || tanks) && (
            <Stack.Item>
              <AtmoControlTankCore />
            </Stack.Item>
          )}
          {fuel && (
            <Stack.Item>
              <AtmoControlFuel />
            </Stack.Item>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};

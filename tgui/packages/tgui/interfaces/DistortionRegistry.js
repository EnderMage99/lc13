import { useBackend } from '../backend';
import { Box, NoticeBox, Section } from '../components';
import { Window } from '../layouts';

export const DistortionRegistry = props => {
  const { data } = useBackend();
  const { photo, distortion_count } = data;
  return (
    // The window size, and everything within it will be fitted into this size.
    <Window width={760} height={620}>
      <Window.Content scrollable>
        <Section title="Photograph">
          // This is the section where we show the photograph. If there is no photo, it will instead show the notice box.
          {photo ? (
            <>
              <Box
                as="img"
                // data:image/png;base64 directly translates the base64 string into an image.
                // Copied from interfaces/EgoPurchaseConsole.js, line 299
                src={`data:image/png;base64,${photo}`}
                width="192px"
                style={{ imageRendering: 'pixelated' }} />
              <Box mt={1}>
                {distortion_count} Distortion{distortion_count === 1 ? '' : 's'} in frame.
              </Box>
            </>
          ) : (
            // What is shown before a photo is given.
            <NoticeBox>Hand a photograph to the console.</NoticeBox>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};

import { useBackend, useLocalState } from '../backend';
import { Box, Button, Dropdown, Input, LabeledList, NoticeBox, Section, Stack, Tabs, TextArea } from '../components';
import { Window } from '../layouts';

// A list of strings that are used in making the 4 text fields.
const TEXT_FIELDS = [
  ['visual', 'Visual description'],
  ['behavior', 'Behavior'],
  ['taboo', 'Taboo'],
  ['handling', 'Handling'],
];

const numbers = count => {
  const list = [];
  for (let i = 1; i <= count; i++) {
    list.push(String(i).padStart(2, '0'));
  }
  return list;
};

const pad = (number, size) => String(number).padStart(size, '0');

const fileTitle = distortion_file => `File ${pad(distortion_file.number, 4)}`
  + (distortion_file.name ? ` - ${distortion_file.name}` : '');

// This is a proc that takes all of the text in the distortion_file,
// and makes it into one long string. Then it checks if the search
// term can be found inside that long string.
const matchesSearch = (distortion_file, search) => {
  if (!search) {
    return true;
  }
  const text = [
    fileTitle(distortion_file),
    ...distortion_file.records.map(record => [
      record.name,
      `${record.risk}-${record.scale} ${record.sin}-${record.district}`,
      record.visual,
      record.behavior,
      record.taboo,
      record.handling,
      record.character,
      record.ckey,
      `round ${record.round}`,
    ].join(' ')),
  ].join(' ').toLowerCase();
  return text.includes(search.toLowerCase());
};

const ArchiveRecord = props => {
  const { act, data } = useBackend();
  const { record, photos } = props;
  return (
    <Box mb={2} style={{ opacity: record.closed ? 0.6 : 1 }}>
      <Stack mb={1}>
        {!!photos && (
          <Stack.Item>
            {record.photo ? (
              <Box
                as="img"
                src={`data:image/png;base64,${record.photo}`}
                width="96px"
                style={{ imageRendering: 'pixelated' }} />
            ) : (
              <Box width="96px" py={4} color="label" textAlign="center" style={{ border: '1px dashed' }}>
                Photo not found
              </Box>
            )}
          </Stack.Item>
        )}
        <Stack.Item grow>
          <Box bold>
            {record.name}
            {!!record.top && <Box inline color="good" ml={1}>Top record</Box>}
          </Box>
          <Box>
            {record.risk}-{record.scale} {record.sin}-{record.district}-{pad(record.number, 2)}
          </Box>
          <Box color="label">
            Entry {pad(record.entry, 4)} | Round {record.round} | {record.date} | {record.round_time}
            {!!data.is_admin && ` | ckey ${record.ckey}`}
          </Box>
          <Box color="label">
            Recorded by {record.character}{record.job ? `, ${record.job}` : ''}
          </Box>
        </Stack.Item>
      </Stack>
      <LabeledList>
        {TEXT_FIELDS.map(([key, label]) => (
          <LabeledList.Item key={key} label={label}>
            {record[key]}
          </LabeledList.Item>
        ))}
      </LabeledList>
      {!record.closed && (
        <Box mt={1}>
          <Button
            icon="thumbs-up"
            selected={record.my_vote === 1}
            disabled={!record.can_vote}
            content={`Approve ${record.approvals}`}
            onClick={() => act('vote', { entry: record.entry, value: 1 })} />
          <Button
            icon="thumbs-down"
            selected={record.my_vote === -1}
            disabled={!record.can_vote}
            content={`Disapprove ${record.disapprovals}`}
            onClick={() => act('vote', { entry: record.entry, value: -1 })} />
          <Box inline color="label" ml={1}>
            Score {record.approvals - record.disapprovals}.
            {' '}{record.can_vote
              ? 'One vote per file. Click your vote again to take it back.'
              : 'You cannot vote on your own record.'}
          </Box>
        </Box>
      )}
      {!!record.closed && (
        <Box color="bad" mt={1}>
          Closed by {record.closed.by} in round {record.closed.round}. Hidden from players.
        </Box>
      )}
      {!!record.can_close && (
        <Button.Confirm
          mt={1}
          color="bad"
          icon="times"
          content="Close record"
          confirmContent="Players will no longer see it. Close?"
          onClick={() => act('close', { entry: record.entry })} />
      )}
    </Box>
  );
};

// This is the page with all of the distortion_file, across all rounds.
const RegistryArchive = props => {
  const { act, data } = useBackend();
  const archive = data.archive || [];
  const [search, setSearch] = useLocalState('archive_search', '');
  if (!archive.length) {
    return <NoticeBox>The archive is empty.</NoticeBox>;
  }
  const shown = archive.filter(distortion_file => matchesSearch(distortion_file, search));
  const current = shown.find(distortion_file => distortion_file.number === data.viewed_file) || shown[0];
  return (
    <Stack>
      <Stack.Item width="230px">
        <Section title="Files">
          <Input
            fluid
            placeholder="Search names, codes, text"
            value={search}
            onInput={(e, value) => setSearch(value)} />
          {shown.map(distortion_file => (
            <Button
              key={distortion_file.number}
              fluid
              mt={0.5}
              selected={distortion_file === current}
              onClick={() => act('view_file', { number: distortion_file.number })}>
              {fileTitle(distortion_file)} ({distortion_file.records.length})
            </Button>
          ))}
          {!shown.length && (
            <Box color="label" mt={1}>No file matches that search.</Box>
          )}
        </Section>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        {!!current && (
          <Section title={fileTitle(current)}>
            {[...current.records]
              .sort((a, b) => b.top - a.top || b.entry - a.entry)
              .map(record => (
                <ArchiveRecord
                  key={record.entry}
                  record={record}
                  photos={current.number === data.viewed_file} />
              ))}
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
};

export const DistortionRegistry = props => {
  const { act, data } = useBackend();
  const {
    photo,
    distortion_count,
    picture_ref,
    name_length,
    text_length,
    max_scale,
    max_district,
    record_number,
    chosen,
    suggested_name,
  } = data;
  const subjects = data.subjects || [];
  const CODE_FIELDS = [
    ['risk', 'Risk', ['ZAYIN', 'TETH', 'HE', 'WAW', 'ALEPH']],
    ['scale', 'Scale', numbers(max_scale)],
    ['sin', 'Sin', ['IR Wrath', 'LU Lust', 'PI Sloth', 'GU Gluttony', 'TR Gloom', 'SU Pride', 'IN Envy']],
    ['district', 'District', numbers(max_district)],
  ];
  const [fields, setFields] = useLocalState(`fields-${picture_ref}`, {});
  const setField = (key, value) => setFields({ ...fields, [key]: value });
  const [tab, setTab] = useLocalState('tab', 'record');
  return (
    // The window size, and everything within it will be fitted into this size.
    // <Section title="Photograph"> is the section where we show the photograph.
    // If there is no photo, it will instead show the notice box.
    <Window width={760} height={620} theme="udjat">
      <Window.Content scrollable>
        <Tabs>
          <Tabs.Tab
            icon="pen"
            selected={tab === 'record'}
            onClick={() => setTab('record')}>
            New Record
          </Tabs.Tab>
          <Tabs.Tab
            icon="archive"
            selected={tab === 'archive'}
            onClick={() => setTab('archive')}>
            Archive
          </Tabs.Tab>
        </Tabs>
        {tab === 'archive' && <RegistryArchive />}
        {tab === 'record' && (
          <>
            <Section title="Photograph">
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
            {subjects.length > 1 && (
              <Section title="Which Distortion is this record for?">
                {subjects.map((subject, index) => (
                  <Button
                    key={index}
                    selected={chosen === index + 1}
                    onClick={() => act('choose', { index: index + 1 })}>
                    <Box
                      as="img"
                      src={`data:image/png;base64,${subject.icon}`}
                      width="48px"
                      style={{ imageRendering: 'pixelated', verticalAlign: 'middle' }} />
                    {' '}Subject {String.fromCharCode(65 + index)}:{' '}
                    {subject.records
                      ? `File ${pad(subject.file, 4)}, ${subject.records} record${subject.records === 1 ? '' : 's'}`
                      : 'No file yet'}
                    {!!subject.known_as && `, known as ${subject.known_as}`}
                  </Button>
                ))}
              </Section>
            )}
            {!!photo && !!chosen && (
              // If we have a photo, we show the record section.
              // This is where the user can input the information about the distortion.
              <Section title="Record">
                <LabeledList>
                  <LabeledList.Item label="Designation">
                    <Input
                      fluid
                      maxLength={name_length}
                      placeholder={suggested_name ? `Top record calls it: ${suggested_name}` : 'Name the Distortion'}
                      value={fields.name || ''}
                      onInput={(e, value) => setField('name', value)} />
                  </LabeledList.Item>
                  {CODE_FIELDS.map(([key, label, options]) => (
                    // This is where the user can select the code for the distortion
                    // Example: WAW-08-IR-20-02
                    <LabeledList.Item key={key} label={label}>
                      <Dropdown
                        width="160px"
                        options={options}
                        displayText={fields[key] || '--'}
                        onSelected={value => setField(key, value.split(' ')[0])} />
                    </LabeledList.Item>
                  ))}
                  <LabeledList.Item label="Code">
                    <Box bold>
                      {fields.risk || '??'}-{fields.scale || '??'}
                      {' '}{fields.sin || '??'}-{fields.district || '??'}
                      -{String(record_number).padStart(2, '0')}
                    </Box>
                  </LabeledList.Item>
                </LabeledList>
                {TEXT_FIELDS.map(([key, label]) => (
                  <Box key={key} mt={1}>
                    <Box bold mb={0.5}>{label}</Box>
                    <TextArea
                      width="100%"
                      height="64px"
                      maxLength={text_length}
                      value={fields[key] || ''}
                      onInput={(e, value) => setField(key, value)} />
                  </Box>
                ))}
                <Button
                  mt={1}
                  icon="save"
                  content="Commit record"
                  onClick={() => act('commit', fields)} />
              </Section>
            )}
          </>
        )}
      </Window.Content>
    </Window>
  );
};

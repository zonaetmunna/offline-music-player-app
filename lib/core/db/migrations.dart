/// Ordered schema migrations. The key is the schema version the statements
/// bring the database to. Never edit a shipped step: add a new version.
const Map<int, List<String>> schemaMigrations = {
  1: [
    '''
    CREATE TABLE playlists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE playlist_songs (
      playlist_id INTEGER NOT NULL
        REFERENCES playlists(id) ON DELETE CASCADE,
      position INTEGER NOT NULL,
      song_id INTEGER NOT NULL,
      PRIMARY KEY (playlist_id, position)
    )''',
    '''
    CREATE TABLE favorites (
      song_id INTEGER PRIMARY KEY,
      added_at INTEGER NOT NULL
    )''',
  ],
  2: [
    '''
    CREATE TABLE lyrics_cache (
      cache_key TEXT PRIMARY KEY,
      synced TEXT,
      plain TEXT,
      instrumental INTEGER NOT NULL DEFAULT 0,
      fetched_at INTEGER NOT NULL
    )''',
  ],
};

int get latestSchemaVersion =>
    schemaMigrations.keys.reduce((a, b) => a > b ? a : b);

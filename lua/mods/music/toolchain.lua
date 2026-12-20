---@class MusicRedirectProps
---@field host string
---@field port integer
---@field path string

---@class MusicConfigProps
---@field state_directory string
---@field soloist_data_directory string
---@field spotify_player_cache_directory string
---@field device_name string
---@field redirect MusicRedirectProps
---@field scopes string[]
---@field liked_playlist_id string
---@field liked_playlist_name string
---@field trash_playlist_name string
---@field discover_weekly_playlist_id string
---@field discover_weekly_playlist_name string
---@field page_limit integer
---@field search_limit integer
---@field context_uris_limit integer
---@field search_debounce_ms integer
---@field cover_width integer
---@field cover_fetch_delay_ms integer
---@field cover_neighbor_count integer
---@field cover_gap integer
---@field cover_current_height_ratio number
---@field rate_limit_retries integer
---@field rate_limit_max_wait_seconds integer
---@field soloist_startup_timeout_ms integer
---@field soloist_poll_interval_ms integer
---@field soloist_response_timeout_ms integer
---@field queue_limit integer
---@field device_lookup_delay_ms integer
---@field login_timeout_ms integer
---@field lastfm_request_interval_ms integer
---@field genre_tags_per_artist integer
---@field genre_min_tag_count integer
---@field genre_save_interval integer
---@field notify_options ToastNotifyOptsProps
---@field soloist_initial_volume integer

local home_directory = vim.uv.os_homedir() or ''

---@type MusicConfigProps
return {
  state_directory = vim.fs.joinpath(vim.fn.stdpath 'state', 'music'),
  soloist_data_directory = vim.fs.joinpath(
    vim.env.XDG_DATA_HOME or vim.fs.joinpath(home_directory, '.local', 'share'),
    'soloist'
  ),
  spotify_player_cache_directory = vim.fs.joinpath(
    home_directory,
    '.cache',
    'spotify-player'
  ),
  device_name = vim.uv.os_gethostname() or error 'No hostname',
  redirect = { host = '127.0.0.1', port = 8989, path = '/login' },
  scopes = {
    'user-read-playback-state',
    'user-modify-playback-state',
    'user-read-currently-playing',
    'playlist-read-private',
    'playlist-read-collaborative',
    'playlist-modify-private',
    'playlist-modify-public',
    'user-library-read',
    'user-library-modify',
  },
  liked_playlist_id = 'liked',
  liked_playlist_name = 'Liked Songs',
  trash_playlist_name = 'Trash',
  discover_weekly_playlist_id = '37i9dQZEVXcCqyksQ5UwvM',
  discover_weekly_playlist_name = 'Discover Weekly',
  page_limit = 50,
  search_limit = 10,
  context_uris_limit = 50,
  search_debounce_ms = 300,
  cover_width = 300,
  cover_fetch_delay_ms = 300,
  cover_neighbor_count = 4,
  cover_gap = 1,
  cover_current_height_ratio = 0.4,
  rate_limit_retries = 5,
  rate_limit_max_wait_seconds = 30,
  soloist_startup_timeout_ms = 10000,
  soloist_poll_interval_ms = 100,
  soloist_response_timeout_ms = 5000,
  queue_limit = 50,
  device_lookup_delay_ms = 1000,
  login_timeout_ms = 300000,
  lastfm_request_interval_ms = 250,
  genre_tags_per_artist = 3,
  genre_min_tag_count = 50,
  genre_save_interval = 50,
  notify_options = { title = 'Music' },
  soloist_initial_volume = 100,
}

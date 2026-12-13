local async = require 'utils.async'
local credentials = require 'mods.music.credentials'
local http = require 'utils.http'
local music_config = require 'mods.music.toolchain'
local storage = require 'utils.storage'
local HttpMethodEnum = require('utils.enums').HttpMethodEnum
local HttpResponseDto = require('utils.dtos').HttpResponseDto
local TrackDto = require('mods.music.dtos').TrackDto

---@class MusicGenreCountProps
---@field name string
---@field track_count integer

local M = {}
local GENRES_PATH = vim.fs.joinpath(music_config.state_directory, 'genres.json')
local LASTFM_API_URL = 'https://ws.audioscrobbler.com/2.0/'
local LASTFM_TOP_TAGS_METHOD = 'artist.gettoptags'
local LASTFM_ARTIST_NOT_FOUND_ERROR = 6
local NOTIFY_OPTIONS = vim.tbl_extend(
  'force',
  music_config.notify_options,
  { id = 'music-genre-indexing' }
)
---@type table<string, string[]>|nil
local artist_genres = nil

---@return table<string, string[]>
local function get_artist_genres()
  artist_genres = artist_genres or storage.read_json(GENRES_PATH) or {}
  return artist_genres
end

local function save_artist_genres()
  storage.write_json(GENRES_PATH, get_artist_genres(), false)
end

---@param data table
---@return string[]
local function select_genres(data)
  local tags = vim.tbl_get(data, 'toptags', 'tag') or {}
  if tags.name then tags = { tags } end

  local genres = {}
  for _, tag in ipairs(tags) do
    if #genres >= music_config.genre_tags_per_artist then break end
    if (tonumber(tag.count) or 0) >= music_config.genre_min_tag_count then
      genres[#genres + 1] = vim.fn.tolower(vim.trim(tag.name))
    end
  end
  return genres
end

---@async
---@param api_key string
---@param artist string
---@return string[]|nil
local function fetch_artist_genres(api_key, artist)
  local response = http.request_async {
    method = HttpMethodEnum.get,
    url = LASTFM_API_URL,
    query = {
      method = LASTFM_TOP_TAGS_METHOD,
      artist = artist,
      api_key = api_key,
      autocorrect = 1,
      format = 'json',
    },
  }
  local data = storage.decode_json(response.body or '')
  if data and data.error == LASTFM_ARTIST_NOT_FOUND_ERROR then return {} end
  if not HttpResponseDto.is_success(response) or not data or data.error then
    return nil
  end
  return select_genres(data)
end

---@param tracks TrackDto[]
---@return string[]
local function collect_unindexed_artists(tracks)
  local cache = get_artist_genres()
  local artists = {}
  ---@type table<string, boolean>
  local seen = {}
  for _, track in ipairs(tracks) do
    for _, artist in ipairs(TrackDto.split_artists(track)) do
      if cache[artist] == nil and not seen[artist] then
        seen[artist] = true
        artists[#artists + 1] = artist
      end
    end
  end
  return artists
end

---@async
---@param tracks TrackDto[]
---@return boolean
local function index_artists(tracks)
  local artists = collect_unindexed_artists(tracks)
  if #artists == 0 then return true end

  local api_key = credentials.resolve_lastfm_api_key()
  if not api_key then return false end

  local cache = get_artist_genres()
  for index, artist in ipairs(artists) do
    if index % music_config.genre_save_interval == 1 then
      save_artist_genres()
      vim.notify.info(
        ('Indexing genres %d/%d'):format(index, #artists),
        NOTIFY_OPTIONS
      )
    end
    local genres = fetch_artist_genres(api_key, artist)
    if not genres then
      save_artist_genres()
      vim.notify.error('Could not read genres from Last.fm', NOTIFY_OPTIONS)
      return false
    end
    cache[artist] = genres
    async.sleep(music_config.lastfm_request_interval_ms)
  end
  save_artist_genres()
  return true
end

---@param track TrackDto
---@return table<string, boolean>
local function collect_track_genres(track)
  local cache = get_artist_genres()
  ---@type table<string, boolean>
  local genres = {}
  for _, artist in ipairs(TrackDto.split_artists(track)) do
    for _, genre in ipairs(cache[artist] or {}) do
      genres[genre] = true
    end
  end
  return genres
end

---@async
---@param tracks TrackDto[]
---@return MusicGenreCountProps[]|nil
function M.count_genres(tracks)
  if not index_artists(tracks) then return nil end

  ---@type table<string, integer>
  local counts = {}
  for _, track in ipairs(tracks) do
    for genre in pairs(collect_track_genres(track)) do
      counts[genre] = (counts[genre] or 0) + 1
    end
  end

  local genre_counts = {}
  for name, track_count in pairs(counts) do
    genre_counts[#genre_counts + 1] = { name = name, track_count = track_count }
  end
  table.sort(genre_counts, function(left, right)
    if left.track_count ~= right.track_count then
      return left.track_count > right.track_count
    end
    return left.name < right.name
  end)
  return genre_counts
end

---@param tracks TrackDto[]
---@param genre string
---@return TrackDto[]
function M.filter_by_genre(tracks, genre)
  return vim.tbl_filter(
    function(track) return collect_track_genres(track)[genre] == true end,
    tracks
  )
end

return M

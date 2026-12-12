# Changelog

All notable changes to Playlist Downloader are recorded here. The format follows
Keep a Changelog; the newest version is first.

## [3.0.1] - 2026-12-13

### Fixed
- **Signing in with Google works again**: Google turned the built-in browser away with "This
  browser or app may not be secure" after you entered your email address. It now lets you sign
  in, and if Google refused you before, the sign-in page opens afresh by itself.
- **The app not opening when the graphics driver reports many errors**: a burst of graphics
  errors at start could leave the app running without ever showing its window. It now opens, and
  switches to software rendering when the graphics driver keeps failing.

## [3.0.0] - 2026-09-27

The same flow as before (search or paste, browse the playlist, play, choose the download
options, watch the queue) on a new foundation, with a left rail for the Search, Playlist,
Browser and Downloads pages.

### Added
- Search: playlist search with suggestions as you type, recent queries, a card grid with
  the video count on every playlist, a list view, and Load more for the next page.
- Playlists from any site: paste a playlist link from SoundCloud, Bandcamp, Vimeo and
  hundreds of other sites into the search field, or a link to a single video or track, and
  the app opens it. YouTube links open directly.
- Browser: tabs that open empty (or on YouTube, or an address of your own: Settings,
  Browser), any site with sign-in, find in page, an ad blocker with a blocked-request
  count, full screen, and a Download button that knows whether the page is a playlist or a
  single item.
- Downloads: one queue with pause, resume, retry, cancel, remove, open and show in folder;
  a playlist is one entry that shows which video it is on; filters for active, finished
  and failed; notifications with Open and Show in folder; taskbar progress; the screen
  stays awake while downloads run.
- A downloaded playlist plays as a whole: a playlist file (.m3u8) is written next to the
  videos, and Open on the card lists the videos, lets you arrange them and plays them all
  in your media player.
- The download engine sets itself up on first use and keeps itself updated; your sign-ins
  in the browser are reused for downloads.
- Light and dark themes drawn from the new icon, a tray icon, single instance with
  `playlist-dl <link>` and `playlist-dl --download <link>`, a shortcuts sheet, What's new,
  diagnostics and Report a bug.

### Changed
- The player is now the Browser page; the desktop or mobile site switch became the browser
  identity setting.
- Download quality is chosen from a list (Best, 2160p to 360p; MP3, M4A, Opus, FLAC, WAV)
  instead of three sliders.

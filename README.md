# Wallhive

A lively, full-screen wallpaper picker. Your wallpapers fill the screen as a honeycomb, and the selected one swells up
and pushes its neighbours aside. Filter by colour, shuffle like a slot machine, or switch to one of four other views.

![The honeycomb, sorted by colour](screenshots/honeycomb.webp)

## Plugin

| Field | Value |
| --- | --- |
| ID | `jgarza/wallhive` |
| Entries | Bar widget: `widget`; panel: `picker`; layer: `stage`; service: `service` |

The panel is the control bar at the bottom. It opens and closes the `stage` layer, which draws the wallpapers.

## Requirements

- `magick` (ImageMagick 7 with WebP support) makes the thumbnails.
- `find` (GNU findutils) lists the wallpaper folders.

## Usage

Add the **Wallhive** widget (`jgarza/wallhive:widget`) to a bar section in Settings. Click it to open the picker, or
right-click it for a random wallpaper.

To open it from a terminal or a keybind, run this. You can add the name of a view: `honeycomb`, `slices`, `fan`, `grid`
or `bubbles`.

```sh
noctalia msg panel-toggle jgarza/wallhive:picker
noctalia msg panel-toggle jgarza/wallhive:picker slices
```

Move to a wallpaper and press `Enter`, or click it. It is set through Noctalia, so your own transition, theming and
hooks run as usual.

### Views

Switch with the buttons in the control bar or the number keys, and the cards fly to their new places.

| Bubbles | Slices |
| :---: | :---: |
| ![Bubbles](screenshots/bubbles.webp) | ![Slices](screenshots/slices.webp) |

| Card fan | Grid |
| :---: | :---: |
| ![Card fan](screenshots/fan.webp) | ![Grid](screenshots/grid.webp) |

### Keys

| Key | Action |
| --- | --- |
| Arrows or `h` `j` `k` `l` | Move. Hold to glide. |
| `Enter` | Set the wallpaper and close. |
| `Space` | Peek: hide the cards and show the wallpaper in full. |
| `r` | Shuffle: spin, slow down and land on a random wallpaper. |
| `/` | Search by name. `Enter` goes back to the cards. |
| `s` | Sort by name, colour or newest, until the picker closes. |
| `f` | Add the wallpaper to your favourites, or remove it. |
| `Tab` | Show only favourites. |
| `1` to `5` | Honeycomb, slices, card fan, grid, bubbles. |
| `Esc` | Close. |

### Mouse

- In the honeycomb, bubbles and grid, point at a card to select it and click to set it. In the slices and the fan, click
  once to select and again to set, or double-click (double-tap on a touchpad).
- Turn the wheel over a card to move, or slide two fingers up or down on a touchpad.
- Click a colour dot in the control bar to show only wallpapers of that colour.
- Click next to the cards to close.

### Install

Add my plugin source once, then enable the plugin. Noctalia keeps it up to date.

```sh
noctalia msg plugins source add jgarza git https://github.com/jgarza9788/noctalia-plugins
noctalia msg plugins enable jgarza/wallhive
```

To work on the code instead, clone it into a folder for local plugins and add that folder as a source:

```sh
git clone https://github.com/jgarza9788/wallhive ~/.local/share/noctalia-plugins/wallhive
noctalia msg plugins source add local path ~/.local/share/noctalia-plugins
noctalia msg plugins enable jgarza/wallhive
```

## Settings

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `default_view` | `select` | `honeycomb` | The view the picker opens in: `honeycomb`, `slices`, `fan`, `grid` or `bubbles`. |
| `default_sort` | `select` | `name` | The order the picker opens in: `name`, `colour` or `newest` (newest first). |
| `wallpaper_dir` | `folder` | empty | The folder to show. Empty uses the wallpaper folder set in Noctalia. |
| `extra_dirs` | `string_list` | empty | More folders to show. |
| `subfolders` | `bool` | `true` | Also look inside subfolders. |
| `speed` | `select` | `snappy` | `relaxed`, `snappy`, or `instant` for no motion. |
| `backdrop` | `bool` | `true` | Show the selected wallpaper, dark and blurred, behind the cards. |
| `adaptive` | `bool` | `true` | Leave out effects when frames are slow. See Performance. |
| `pause_blur` | `select` | `never` | Umbriel only: turn the compositor's blur off while the picker is open: `never`, `slow` (when frames are slow; needs `adaptive`) or `always`. See Performance. |

The bar widget has settings of its own. They apply when you open the picker with that button:

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `view` | `select` | `default` | The view this button opens. `default` uses the plugin's `default_view`. |
| `sort` | `select` | `default` | The order this button opens the picker in. `default` uses the plugin's `default_sort`. |
| `adapt` | `select` | `default` | `on` or `off`. `default` uses the plugin's `adaptive`. |
| `blur` | `select` | `default` | `never`, `slow` or `always`. `default` uses the plugin's `pause_blur`. |

## IPC

While the picker is open, the `stage` entry accepts the name of a key from the table above, such as `r`, `space` or `2`:

```sh
noctalia msg plugin jgarza/wallhive:stage all r
```

The event `stats` writes the frame times since the last `stats`, and the quality level, to Noctalia's log.

## Performance

While you move, only positions, scales and opacities change, and drawing stops once everything rests. The compositor
still has to redraw every window behind the picker on each frame. With translucent, blurred windows on a 4K screen and
integrated graphics, that can cost more than the picker itself and make it stutter.

With `adaptive` on, the picker watches its own frame times and leaves out more, one level at a time, while they are slow:

1. The selected card's shadow and the cross-fade between views. Only one thumbnail is made at a time, and the blur is
   paused if `pause_blur` is `slow`.
2. The backdrop and the ripple.
3. All movement, if it is still very slow.

It never turns on what your settings turn off. The level is remembered until the shell restarts, and after 10 minutes the
picker tries one level better when it opens. The screen's refresh rate is learned from the fastest frames, so 30 fps
counts as fine until the picker has seen the screen do better.

If it stutters on Umbriel, set `pause_blur` to `slow` or `always`. In a test with four translucent windows on an Intel UHD 630, the
compositor's time per frame fell from 26 to 8 ms.

On the same GPU with a 4K screen at 30 Hz, moving through the cards took 54 to 71 ms per frame before adaptive mode, and
33 to 35 ms with it and `pause_blur` on `slow`. That is all a 30 Hz screen can show. Nearly all of the gain comes from
pausing the blur; without that, leaving out effects only got it to about 47 to 52 ms.

## Notes

- **Files:** thumbnails, the index and your favourites are stored in the plugin's data folder. Your wallpapers are only
  read. 128 wallpapers took about 45 seconds and 27 MB the first time, and you can use the picker meanwhile. After that,
  only new or changed files are processed.
- **Commands:** `find` and `magick` as described above, `true` to let the service take a short break during long work, and
  `noctalia msg wallpaper-random` for a right-click on the bar widget. Unless `pause_blur` is `never`, it also checks
  `appearance.blur.enabled` with `umbriel config get`, turns it off with `umbriel config set` when the picker opens, and
  restores it with `umbriel config unset` when it closes. This does not change your config file.
- **Network:** none.
- Files that ImageMagick can't read are skipped and named in the log. HEIC needs an ImageMagick built with HEIC support.
- Video wallpapers are not supported.
- If wallpaper rotation is on in Noctalia, it replaces your pick at its next turn.
- Made for and tested on Umbriel. Nothing except `pause_blur` depends on it.

## Credits

Inspired by [Wallpaper Deck](https://github.com/ishan0121/wallpaper-deck) and [skwd](https://github.com/liixini/skwd).
No code was copied from either. The wallpapers in the screenshots were generated for this page.

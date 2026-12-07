<div align="center">

# Spotify UI Library

A polished Roblox UI library written in Luau, crafted after Spotify's Encore Desktop dark interface.

![Version](https://img.shields.io/badge/version-3.0.0-1DB954?style=for-the-badge)
![Language](https://img.shields.io/badge/Luau-Roblox-00A2FF?style=for-the-badge)
![Theme](https://img.shields.io/badge/theme-Spotify_Encore-121212?style=for-the-badge)

</div>

## Update logs

### v3.0.0

#### Added

- True **Spotify Encore Desktop** layout architecture: pure `#000000` outer canvas with `8px` gutters separating floating rounded `#121212` panels (Left Sidebar, Center Content, Docked Right Settings Panel) and a full-width topbar + bottom Now Playing bar.
- Topbar circular **Home** button beside the centered `#1F1F1F` pill search bar.
- Docked right-side **Settings** panel (inspired by Spotify's Now Playing view) that smoothly resizes the center panel on desktop widths and falls back to an overlay on compact widths — never covering topbar controls.
- **Collapsible sections**: every named section header now has a chevron arrow (`chevron-down`) to smoothly collapse or expand its content (`Section:SetCollapsed`, `Section:ToggleCollapsed`, `Section:IsCollapsed`, plus `Collapsed`/`Collapsible` options), and search results auto-expand collapsed sections.
- Automatic single-instance protection: re-executing the UI automatically destroys any previously running instance before opening the new one (configurable via `AllowMultiple = true`).
- Clicking the window **X** button now plays the smooth close animation and automatically destroys the UI and all listeners (`CloseBehavior` defaults to `"Destroy"`, with `"Hide"` still supported if explicitly requested).
- Built-in **Profile & Config Manager** tab pinned directly above **Settings** in the left sidebar: displays the player's Roblox avatar & identity, lets users create, save, overwrite, load, rename, and delete multiple named configs, and mark any config as **Autoload** for automatic restoration on startup.
- Automatic state registration for `Toggle`, `Slider`, `Dropdown`, `Input`, and `KeybindPicker` components (with optional custom `Flag` and `IgnoreConfig` overrides), persistent JSON storage via executor filesystem APIs with seamless in-memory fallback, and public `Window` config APIs (`SaveConfig`, `LoadConfig`, `DeleteConfig`, `RenameConfig`, `SetAutoloadConfig`, `ClearAutoloadConfig`, `GetAutoloadConfig`, `ListConfigs`, `GetConfigManager`, `GetProfileTab`).
- Built-in **Interface** controls inside Settings for `Keybind`, `Animations`, `ShowSearch`, `ShowNowPlaying`, `ShowSessionTimer`, `SessionTimerDuration`, and `Reset session timer`.
- New window methods: `Window:SetAnimationsEnabled(enabled)`, `Window:AreAnimationsEnabled()`, `Window:SetSessionTimerDuration(secondsOrFalse)`, and `Window:GetSessionTimerDuration()`.
- Bottom-right utility button in the Now Playing bar to toggle the docked Settings panel with an active green indicator dot.
- `Toggle:SetValue()` and `Toggle:GetValue()` aliases alongside `Toggle:Set()` and `Toggle:Get()`.
- `Pressed` callback support on `CreateKeybindPicker`.
- `house` -> `home` Lucide icon alias so both icon names resolve to a crisp Lucide `ImageLabel`.

#### Changed

- **Eliminated dark-gradient elevation bug & border spam**: removed multiplying dark `UIGradient`s and heavy `2px` `UIStroke` borders across sections, rows, tabs, dropdown options, and toasts. Surfaces now use flat Encore dark tones (`#000000`, `#121212`, `#181818`, `#242424`, `#282828`) with restrained `1px` hairlines.
- **Redesigned Loading screen** (`364×158` Encore splash card): `#121212` card with subtle neutral ambient sheen, dark circular emblem with spinning `#1ED760` icon, hairline divider, and slim `4px` Spotify progress bar with leading white dot. Automatically uses the window's `Title` and `Subtitle` with built-in defaults.
- **Redesigned components**: borderless Encore hover rows with `AutomaticSize.Y` description wrapping; `42×22` borderless pill toggles; slim `4px` Spotify sliders (white fill turning `#1DB954` on hover/drag); flat `#282828` dropdown popovers with `#1ED760` active text and checkmarks; proportional inputs with legible placeholders; compact centered keycaps without ASCII brackets.
- **Redesigned Notifications**: compact `#282828` floating toasts with soft semantic icon chips, high-contrast white pill action buttons, inset rounded `2px` progress bars, and smooth fade + slide + height-collapse dismiss animations.
- **Redesigned Now Playing bar & Mini Player**: unobscured artwork thumbnails, Spotify green verified check icon, slim `4px` session timeline, muted right-side `- 100% +` scale utility (click `%` to reset to `100%`), and a crisp `#181818` `316×94` Mini Player with Scale-based viewport persistence.
- Removed fake flat `WindowShadow` / toast / mini-player shadow rectangles.

#### Fixed

- **Atomic window, loading, mini player, and notification fade animations**: switched `ScreenGui.ZIndexBehavior` to `Sibling` (required by Roblox `CanvasGroup` compositing) and replaced nested `CanvasGroup` tab pages with plain `Frame`s so `GroupTransparency` smoothly fades every component in 100% lockstep.
- **UICorner corner-bleed fix**: `Topbar` and `NowPlaying` are now transparent over `Main`'s rounded `#000000` canvas, and `AmbientWash` + artwork thumbnails apply matching `UICorner`s so no square corners poke past rounded edges.
- Fixed duplicate icons on bottom scale buttons.
- Fixed `Quick mute` / inline keycap label centering inside compact keycaps.
- Fixed `MiniPlayer` losing its bottom-right anchor after viewport resizes and added a `4px` drag threshold.

<details>
<summary><strong>v2.2.0</strong></summary>

#### Added

- Optional Lucide `refresh-cw` button beside dropdown selectors.
- `RefreshCallback` can return a new options table after synchronous or yielding work.
- `Refreshable`, `ShowRefresh`, `RefreshIcon`, `RefreshKeepValue`, and `Refreshed` dropdown options.
- `Dropdown:Refresh()`, `Dropdown:GetOptions()`, `Dropdown:SetRefreshing()`, and `Dropdown:IsRefreshing()`.

#### Changed

- Refreshing dropdowns display a native spinning state and temporarily block repeated refresh clicks.
- The selector automatically reserves space for the refresh control without changing dropdowns that do not enable it.
- Existing selections can be preserved automatically when refreshed options still contain them.

#### Fixed

- Refresh tasks are invalidated when the dropdown is destroyed, preventing late callbacks from touching removed UI.
- Refresh icon tweens are cancelled through the component lifecycle.

</details>

<details>
<summary><strong>v2.1.1</strong></summary>

#### Changed

- The loading screen no longer adds a full-screen black background by default.
- Loading now uses a transparent full-screen input layer and fades only the centered loading card.
- The example script now follows the project `Source.luau` loader and the current showcase structure.

#### Added

- `LoadingBackdropTransparency` to optionally restore a dimmed loading backdrop. The default is `1` (fully transparent).
- `LoadingBackdropColor` for customizing the optional loading backdrop color.
- `LoadingBlockInput` for controlling whether the transparent loading layer captures input while loading.

#### Fixed

- The loading fade no longer changes the transparency of the entire screen-sized container.
- The loading card now owns its own `CanvasGroup`, preventing the game view from fading with the UI card.

</details>

<details>
<summary><strong>v2.1.0</strong></summary>

#### Added

- Spotify-inspired loading screen with animated progress, rotating Lucide icon, status stages, and custom title/subtitle.
- First-class `LoadingController` with progress, status, running-state, and finish APIs.
- Notification types: `Success`, `Info`, `Warning`, and `Error`.
- Optional notification action button, persistent notifications, dismiss reasons, and mutable title/content APIs.

#### Changed

- Notification timers pause while hovered.
- Toast width adapts to narrow viewports while preserving the bottom-right stack.
- The main window is revealed only after the loading screen completes.

</details>

<details>
<summary><strong>v2.0.1 – v1.7.0</strong></summary>

- **v2.0.1**: Direct `lucide-roblox` `GetAsset` integration with per-size caching, `SetLucideLibrary` / `GetLucideLibrary` / `GetLucideAsset`.
- **v2.0.0**: Native `SearchController` and metadata registry, Lucide icons across all components.
- **v1.9.0**: Added global search bar and right-side Settings panel.
- **v1.8.0**: Synchronized minimize transitions and refined mini player.
- **v1.7.0**: Draggable mini player positioning and multi-select dropdowns.

</details>

## Features

- Single ModuleScript with no required Roblox packages.
- Authentic **Spotify Encore Desktop** visual hierarchy (`#000000` canvas, `8px` gutters, floating `#121212` panels, restrained `1px` hairlines, zero neon border clutter).
- Direct `lucide-roblox` integration through `GetAsset`, with automatic loading, icon aliases, and fallback glyphs.
- Responsive viewport scaling (`AutoScale`) with muted `- 100% +` scale utility controls (click `%` to reset to `100%`).
- Sidebar tabs, borderless sections, buttons, toggles, sliders, single/multi-select & async-refreshable dropdowns, inputs, labels, paragraphs, and compact keybind pickers.
- Topbar circular Home button + centered pill search bar powered by a first-class `SearchController`.
- Built-in **Profile & Config Manager** tab above Settings for saving, loading, renaming, deleting, and autoloading multiple named UI configs.
- Docked right-side **Settings** panel (Now Playing view) with experience artwork and built-in interface controls.
- Compact `#181818` draggable **Mini Player** anchored in the bottom-right corner with Scale-based viewport persistence.
- Bottom **Now Playing** bar with experience metadata and live session timeline.
- Compact `#282828` bottom-right **Notifications** with semantic icon chips, high-contrast white pill actions, hover-paused timers, persistent mode, and smooth collapse animations.
- Built-in `364×158` Encore **Loading** splash screen that automatically uses the window's `Title` and `Subtitle`.
- Centralized `Maid` cleanup for connections, tweens, tasks, and temporary instances.

## Quick Start

```lua
local Library =
	loadstring(game:HttpGet("https://raw.githubusercontent.com/spectronal/Spotify-UI/refs/heads/main/Source.luau"))()

local Window = Library:CreateWindow({
	Title = "My Menu",
	Subtitle = "Modern Roblox interface",
	Size = Vector2.new(940, 590),
})
```

## Lucide icons

Icons are powered by [Lucide](https://lucide.dev/). Pass any Lucide icon name to `Icon` (direct Roblox asset IDs and URLs are also supported):

```lua
local HomeTab = Window:CreateTab({
	Name = "Home",
	Icon = "home",
})

local VisualsTab = Window:CreateTab({
	Name = "Visuals",
	Icon = "sparkles",
})
```

## Complete example

```lua
-- Spotify UI Library v3.0.0 Example

local Library =
	loadstring(game:HttpGet("https://raw.githubusercontent.com/spectronal/Spotify-UI/refs/heads/main/Source.luau"))()

local Window = Library:CreateWindow({
	Title = "Spotify UI Example",
	Subtitle = "Modern Roblox interface",
	Size = Vector2.new(940, 590),
})

local Home = Window:CreateTab({
	Name = "Home",
	Icon = "home",
})

local General = Home:CreateSection("General")

General:CreateButton({
	Text = "Show success notification",
	Description = "Displays the redesigned Encore toast notification.",
	Callback = function()
		Window:Notify({
			Type = "Success",
			Title = "Everything is ready",
			Content = "The interface finished loading successfully.",
			Duration = 4.5,
		})
	end,
})

General:CreateButton({
	Text = "Show notification action",
	Description = "Displays a warning with a pill action button.",
	Callback = function()
		Window:Notify({
			Type = "Warning",
			Title = "Pending changes",
			Content = "Apply the new graphics settings now?",
			ActionText = "Apply",
			ActionCallback = function()
				print("Settings applied")
			end,
		})
	end,
})

General:CreateToggle({
	Text = "Music enabled",
	Description = "Enables or disables game music.",
	Default = true,
	Callback = function(enabled)
		print("Music enabled:", enabled)
	end,
})

General:CreateSlider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 70,
	Increment = 1,
	Suffix = "%",
	Callback = function(value)
		print("Volume:", value)
	end,
})

General:CreateDropdown({
	Text = "Visual effects",
	Description = "Select active post-processing layers.",
	Options = { "Bloom", "Shadows", "Particles", "Reflections" },
	Multi = true,
	Default = { "Bloom", "Shadows" },
	Refreshable = true,
	RefreshCallback = function()
		return { "Bloom", "Shadows", "Particles", "Reflections", "Motion blur" }
	end,
	Callback = function(selected)
		print(table.concat(selected, ", "))
	end,
})

General:CreateInput({
	Text = "Playlist name",
	Description = "Custom label shown in your profile.",
	Placeholder = "Type a name...",
	Callback = function(text)
		print("Playlist:", text)
	end,
})

General:CreateKeybindPicker({
	Text = "Quick mute",
	Description = "Mutes audio immediately when pressed.",
	Default = Enum.KeyCode.M,
	BindToWindow = false,
	Pressed = function()
		print("Quick mute pressed")
	end,
})

local About = Window:CreateTab({
	Name = "About",
	Icon = "info",
})

About:CreateParagraph({
	Title = "Spotify UI Library",
	Content = "A responsive Roblox UI library crafted after Spotify's Encore Desktop interface, with Lucide icons, native search, loading screen, notifications, docked Settings panel, and mini player.",
})

About:CreateLabel({
	Text = "Version " .. Library.Version,
	Bold = true,
	Color = Library.Theme.AccentHover,
})
```

## Window options

Options marked **In Settings** can be adjusted live by users inside the right-side Settings panel. Script-defined defaults (`Title`, `Subtitle`, `Size`, `Scale`, `AutoScale`, `SearchPlaceholder`) are configured when creating the window and are not placed in Settings.

| Option | Type | Default | Location | Description |
|---|---|---|---|---|
| `Title` | `string` | `Spotify UI` | Script | Window title. |
| `Subtitle` | `string` | `""` | Script | Optional topbar subtitle. |
| `Size` | `Vector2` | `Vector2.new(940, 590)` | Script | Base window size (`720–1280` × `460–820`). |
| `Scale` | `number` | `1` | Script / Bottom bar | User scale (`- 100% +` utility in bottom bar). |
| `MinScale` | `number` | `0.65` | Script | Minimum scale. |
| `MaxScale` | `number` | `1.5` | Script | Maximum scale. |
| `AutoScale` | `boolean` | `true` | Script | Fits the interface to the viewport automatically. |
| `SearchPlaceholder` | `string` | `What do you want to find?` | Script | Search bar placeholder text. |
| `Animations` | `boolean` | `true` | In Settings | Enables smooth UI tweens. |
| `Keybind` | `Enum.KeyCode` | `RightShift` | In Settings | Shows or hides the UI. |
| `ShowSearch` | `boolean` | `true` | In Settings | Shows the topbar search bar. |
| `MaxSearchResults` | `number` | `6` | Script | Maximum visible search results. |
| `ShowNowPlaying` | `boolean` | `true` | In Settings | Shows the bottom Now Playing bar. |
| `ShowSessionTimer` | `boolean` | `true` | In Settings | Shows the session timeline. |
| `SessionTimerDuration` | `number/false` | `3600` | In Settings | Visual timeline duration (`false` for no limit). |
| `ConfigFolder` | `string` | `SpotifyUI/<Title>` | Script | Folder path used to store saved JSON config profiles. |
| `AutoLoad` | `boolean` | `true` | Script | Automatically loads the user's autoload config on startup. |
| `NotifyAutoload` | `boolean` | `true` | Script | Shows a toast notification when an autoload config is applied. |
| `CloseBehavior` | `string` | `"Destroy"` | Script | `"Destroy"` (smooth close animation then destroy) or `"Hide"`. |
| `AllowMultiple` | `boolean` | `false` | Script | When `false`, re-executing closes the previous UI instance automatically. |
| `Minimized` | `boolean` | `false` | Script | Starts in mini-player mode. |
| `LoadLucide` | `boolean` | `true` | Script | Automatically loads `lucide-roblox`. |
| `LucideUrl` | `string` | `Library.LucideUrl` | Script | Custom Lucide source URL. |
| `Lucide` | `table` | `nil` | Script | Pre-loaded `lucide-roblox` table. |

## Tabs and sections

```lua
local Tab = Window:CreateTab({
	Name = "Player",
	Icon = "user",
})

local Section = Tab:CreateSection("Movement")
-- Or with options:
local Advanced = Tab:CreateSection({
	Name = "Advanced",
	Collapsed = true,
	Collapsible = true,
})

Section:SetCollapsed(true)
Section:ToggleCollapsed()
print(Section:IsCollapsed())
```

A string is also accepted:

```lua
local Tab = Window:CreateTab("Home")
```

## Components

### Button

```lua
Section:CreateButton({
	Text = "Run action",
	Description = "Optional secondary text.",
	Callback = function()
	end,
})
```

### Toggle

```lua
local Toggle = Section:CreateToggle({
	Text = "Enabled",
	Description = "Optional description.",
	Default = false,
	Callback = function(value)
	end,
})

Toggle:SetValue(true) -- alias for Toggle:Set(true)
print(Toggle:GetValue()) -- alias for Toggle:Get()
```

### Slider

```lua
local Slider = Section:CreateSlider({
	Text = "Speed",
	Min = 0,
	Max = 100,
	Default = 50,
	Increment = 1,
	Suffix = "%",
})

Slider:SetValue(75)
```

### Dropdown

```lua
local Dropdown = Section:CreateDropdown({
	Text = "Quality",
	Options = { "Low", "Medium", "High" },
	Default = "High",
})
```

With async refresh and multi-select:

```lua
local PlayersDropdown = Section:CreateDropdown({
	Text = "Players",
	Options = {},
	Multi = true,
	Refreshable = true,
	RefreshKeepValue = true,
	RefreshCallback = function(dropdown)
		local names = {}
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			table.insert(names, player.Name)
		end
		return names
	end,
	Refreshed = function(success, result, dropdown)
		print("Refresh completed:", success)
	end,
})

PlayersDropdown:Refresh()
PlayersDropdown:Select("Player1")
PlayersDropdown:Deselect("Player1")
PlayersDropdown:Clear()
```

### Input

```lua
Section:CreateInput({
	Text = "Name",
	Description = "Optional helper text.",
	Placeholder = "Type here...",
	Callback = function(text, enterPressed)
	end,
})
```

### Label and paragraph

```lua
Section:CreateLabel({
	Text = "Version " .. Library.Version,
	Bold = true,
})

Section:CreateParagraph({
	Title = "Information",
	Content = "Longer explanatory content.",
})
```

### Keybind Picker

```lua
Section:CreateKeybindPicker({
	Text = "Open inventory",
	Description = "Press a key to bind.",
	Default = Enum.KeyCode.I,
	BindToWindow = false,
	Callback = function(keyCode)
	end,
	Pressed = function(keyCode)
	end,
})
```

## Native search controller

```lua
local Search = Window:GetSearchController()

Window:SetSearchQuery("volume")
print(Window:GetSearchQuery())
Window:FocusSearch()
Window:SetSearchVisible(false)

Search:SetQuery("effects")
```

Every component accepts optional custom search keywords via `SearchKeywords = { "fps", "graphics" }`.

## Profile & Config Manager

Every window includes a built-in **Profile** button directly above **Settings** in the left sidebar. All stateful components (`Toggle`, `Slider`, `Dropdown`, `Input`, `KeybindPicker`) are registered automatically so players can save, load, overwrite, rename, delete, and autoload multiple named configs without extra boilerplate.

You can also customize component keys or exclude specific controls:

```lua
General:CreateSlider({
	Text = "Volume",
	Flag = "Audio/Volume", -- optional custom config key
	Min = 0,
	Max = 100,
	Default = 70,
})

General:CreateInput({
	Text = "Temporary search note",
	IgnoreConfig = true, -- excluded from saved configs
})
```

Programmatic config APIs:

```lua
Window:SaveConfig("Legit")
Window:LoadConfig("Legit")
Window:RenameConfig("Legit", "Main")
Window:SetAutoloadConfig("Main")
print(Window:GetAutoloadConfig()) -- "Main"
Window:ClearAutoloadConfig()
Window:DeleteConfig("Main")

local configs = Window:ListConfigs()
local manager = Window:GetConfigManager()
local profileTab = Window:GetProfileTab()
```

## Settings panel

```lua
Window:SetSettingsPanelVisible(true)
Window:SetSettingsPanelVisible(false)
Window:ToggleSettingsPanel()

local SettingsTab = Window:GetSettingsTab()
local Custom = SettingsTab:CreateSection("Preferences")
Custom:CreateToggle({
	Text = "Extra option",
})
```

On desktop widths (`>= 780px`), opening Settings docks cleanly beside the center content panel with an `8px` gutter so no controls are obscured. On compact widths, it opens as a body overlay beneath the topbar.

## Mini player

```lua
Window:SetMinimized(true)
Window:SetMinimized(false)
Window:ToggleMinimized()
Window:ResetMiniPlayerPosition()
```

## Session timeline & animations

```lua
print(Window:GetSessionElapsed())
Window:ResetSessionTimer()
Window:SetSessionTimerVisible(false)
Window:SetSessionTimerDuration(1800) -- or false for no limit

Window:SetAnimationsEnabled(true)
print(Window:AreAnimationsEnabled())
```

## Loading screen

The built-in Encore loading screen runs automatically when the window is created, using your window's `Title` and `Subtitle` before smoothly revealing the interface. Tabs and components can be created normally while it is active.

```lua
print(Window:IsLoading())
Window:FinishLoading()
```

## Notifications

Notifications support `Success`, `Info`, `Warning`, and `Error`:

```lua
Window:Notify({
	Type = "Warning",
	Title = "Changes not applied",
	Content = "Your graphics settings are still pending.",
	ActionText = "Apply",
	ActionCallback = function(notification)
		print("Settings applied")
	end,
})
```

Persistent notifications:

```lua
local Notification = Window:Notify({
	Type = "Info",
	Title = "Background task",
	Content = "Waiting for a server response...",
	Persistent = true,
})

Notification:SetContent("The server responded.")
Notification:Dismiss()
```

## Cleanup

```lua
Window:Destroy()
Library:DestroyAll()
```

## License

MIT License

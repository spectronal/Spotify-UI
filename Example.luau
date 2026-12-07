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
	Description = "Displays the redesigned Encore notification toast.",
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

General:CreateButton({
	Text = "Show error notification",
	Description = "Displays an error notification.",
	Callback = function()
		Window:Notify({
			Type = "Error",
			Title = "Something went wrong",
			Content = "An error occurred while applying the settings.",
			Duration = 4.5,
		})
	end,
})

General:CreateButton({
	Text = "Show info notification",
	Description = "Displays an informational notification.",
	Callback = function()
		Window:Notify({
			Type = "Info",
			Title = "Information",
			Content = "This is an informational message.",
			Duration = 4.5,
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
		print("Quick mute triggered")
	end,
})

local About = Window:CreateTab({
	Name = "About",
	Icon = "info",
})

About:CreateParagraph({
	Title = "Spotify UI Library",
	Content = "A responsive Roblox UI library crafted after Spotify's Encore Desktop design system, with Lucide icons, native search, loading screen, notifications, docked Settings panel, and mini player.",
})

About:CreateLabel({
	Text = "Version " .. Library.Version,
	Bold = true,
	Color = Library.Theme.AccentHover,
})

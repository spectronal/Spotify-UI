-- Source Spotify Library 3.0.0
-- Authentic Spotify Encore Desktop Design System
-- MIT License
-- Copyright (c) 2026 spectronal

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Library = {
	Version = "3.0.0",
	_windows = {},
	_windowCounter = 0,
}

-- Authentic Spotify Encore Dark Palette
-- All legacy Theme keys are preserved for full backward compatibility.
local Theme = {
	Background = Color3.fromRGB(0, 0, 0),
	BackgroundAlt = Color3.fromRGB(10, 10, 10),
	Sidebar = Color3.fromRGB(18, 18, 18),
	Panel = Color3.fromRGB(18, 18, 18),
	PanelAlt = Color3.fromRGB(24, 24, 24),
	Card = Color3.fromRGB(26, 26, 26),
	CardHover = Color3.fromRGB(35, 35, 35),
	CardPressed = Color3.fromRGB(44, 44, 44),
	Input = Color3.fromRGB(36, 36, 36),
	InputHover = Color3.fromRGB(44, 44, 44),
	Popover = Color3.fromRGB(40, 40, 40),
	PopoverHover = Color3.fromRGB(62, 62, 62),
	Accent = Color3.fromRGB(29, 185, 84),
	AccentHover = Color3.fromRGB(30, 215, 96),
	AccentSoft = Color3.fromRGB(22, 66, 39),
	Text = Color3.fromRGB(255, 255, 255),
	Subtext = Color3.fromRGB(179, 179, 179),
	Muted = Color3.fromRGB(114, 114, 114),
	Stroke = Color3.fromRGB(48, 48, 48),
	Outline = Color3.fromRGB(42, 42, 42),
	Divider = Color3.fromRGB(40, 40, 40),
	Selected = Color3.fromRGB(35, 35, 35),
	Track = Color3.fromRGB(77, 77, 77),
	ToggleOff = Color3.fromRGB(83, 83, 83),
	ToggleOffHover = Color3.fromRGB(106, 106, 106),
	Shadow = Color3.fromRGB(0, 0, 0),
	Danger = Color3.fromRGB(233, 20, 41),
	Info = Color3.fromRGB(46, 119, 208),
	Warning = Color3.fromRGB(255, 164, 43),
}

-- Refined motion curves (crisp Encore feel, no cartoonish overshoot)
local TWEEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local FAST_TWEEN_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local POP_TWEEN_INFO = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local FADE_TWEEN_INFO = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local CLOSE_TWEEN_INFO = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Library owner recognition (unlocks owner-only Loading configuration in Settings)
local OWNER_USER_IDS = {
	[1110615128] = true,
}
local OWNER_NAMES = {
	spectronal = true,
	spectronal7 = true,
}

local function isOwnerPlayer()
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return false
	end
	if OWNER_USER_IDS[localPlayer.UserId] then
		return true
	end
	if OWNER_NAMES[string.lower(localPlayer.Name or "")] then
		return true
	end
	if OWNER_NAMES[string.lower(localPlayer.DisplayName or "")] then
		return true
	end
	return false
end

-- Locked layout & radius tokens
local GUTTER = 8
local TOPBAR_HEIGHT = 54
local NOW_PLAYING_HEIGHT = 76
local NOW_PLAYING_COMPACT_HEIGHT = 64
local RADIUS_SM = 4
local RADIUS_MD = 8
local RADIUS_LG = 12
local RADIUS_PILL = 999

local WINDOW_OUTLINE_TRANSPARENCY = 0.18
local MINI_PLAYER_SIZE = Vector2.new(316, 94)
local MINI_PLAYER_MARGIN = 16
local SETTINGS_PANEL_MIN_WIDTH = 256
local SETTINGS_PANEL_MAX_WIDTH = 296
local SEARCH_BAR_HEIGHT = 36
local SEARCH_RESULTS_MAX_HEIGHT = 264
local DEFAULT_SEARCH_RESULTS = 6
local NOTIFICATION_WIDTH = 344
local LOADING_CARD_WIDTH = 364
local LOADING_CARD_HEIGHT = 158
local DEFAULT_LOADING_DURATION = 1.8

local DEFAULT_LOADING_STAGES = {
	{ Progress = 0.2, Text = "Loading visual assets" },
	{ Progress = 0.48, Text = "Building interface" },
	{ Progress = 0.76, Text = "Connecting interactions" },
	{ Progress = 0.94, Text = "Finalizing experience" },
	{ Progress = 1, Text = "Ready" },
}

local LUCIDE_SOURCE_URL = "https://raw.githubusercontent.com/spectronal/Spotify-UI/refs/heads/main/Libs/Lucide.luau"

local DEFAULT_TAB_ICONS = {
	home = "home",
	main = "home",
	about = "info",
	player = "play",
	music = "music-2",
	settings = "settings",
}

local ICON_ALIASES = {
	house = "home",
	close = "x",
	clear = "x",
	minimize = "minus",
	expand = "maximize-2",
	previous = "minus",
	next = "plus",
	search = "search",
	button = "chevron-right",
	dropdown = "chevron-down",
	selected = "check",
	game = "gamepad-2",
	success = "circle-check",
	info = "info",
	warning = "triangle-alert",
	error = "circle-x",
	loading = "loader-circle",
	refresh = "refresh-cw",
}

local ICON_FALLBACKS = {
	["home"] = "⌂",
	["house"] = "⌂",
	["info"] = "i",
	["play"] = "▶",
	["music-2"] = "♫",
	["settings"] = "⚙",
	["search"] = "⌕",
	["x"] = "×",
	["minus"] = "−",
	["plus"] = "+",
	["maximize-2"] = "↗",
	["chevron-right"] = "›",
	["chevron-down"] = "⌄",
	["check"] = "✓",
	["gamepad-2"] = "◇",
	["circle-check"] = "✓",
	["triangle-alert"] = "!",
	["circle-x"] = "×",
	["loader-circle"] = "◌",
	["refresh-cw"] = "↻",
	["panel-right"] = "◫",
	["disc-3"] = "◉",
	["circle-user"] = "◉",
	["save"] = "▤",
	["folder"] = "▣",
	["trash-2"] = "×",
	["star"] = "★",
	["rotate-ccw"] = "↺",
}

local NOTIFICATION_STYLES = {
	Success = {
		Title = "Success",
		Icon = "circle-check",
		Color = Theme.AccentHover,
		SoftColor = Color3.fromRGB(22, 54, 34),
	},
	Info = {
		Title = "Information",
		Icon = "info",
		Color = Theme.Info,
		SoftColor = Color3.fromRGB(24, 46, 74),
	},
	Warning = {
		Title = "Warning",
		Icon = "triangle-alert",
		Color = Theme.Warning,
		SoftColor = Color3.fromRGB(68, 49, 20),
	},
	Error = {
		Title = "Error",
		Icon = "circle-x",
		Color = Theme.Danger,
		SoftColor = Color3.fromRGB(68, 22, 29),
	},
}

local function normalizeNotificationType(value)
	local requested = string.lower(tostring(value or "Info"))
	for name in pairs(NOTIFICATION_STYLES) do
		if string.lower(name) == requested then
			return name
		end
	end
	return "Info"
end

local function resolveNotificationStyle(config)
	local notificationType = normalizeNotificationType(config.Type)
	local preset = NOTIFICATION_STYLES[notificationType]
	return notificationType,
		{
			Title = preset.Title,
			Icon = config.Icon or preset.Icon,
			Color = config.Color or preset.Color,
			SoftColor = config.SoftColor or preset.SoftColor,
		}
end

local function normalizeIconName(value)
	local name = string.lower(tostring(value or ""))
	name = string.gsub(name, "[%s_]", "-")
	name = string.gsub(name, "%-+", "-")
	return ICON_ALIASES[name] or name
end

local LucideState = {
	Library = nil,
	Attempted = false,
	SourceUrl = LUCIDE_SOURCE_URL,
	AssetCache = {},
}

local function isLucideLibrary(value)
	return type(value) == "table"
		and type(value.GetAsset) == "function"
		and type(value.ImageLabel) == "function"
		and type(value.IconNames) == "table"
end

local function clearLucideCache()
	LucideState.AssetCache = {}
end

local function loadLucideLibrary(sourceUrl)
	LucideState.Attempted = true
	LucideState.SourceUrl = tostring(sourceUrl or LUCIDE_SOURCE_URL)
	clearLucideCache()

	local ok, result = pcall(function()
		assert(type(loadstring) == "function", "loadstring is unavailable")
		local lucide = loadstring(game:HttpGet(LucideState.SourceUrl))()
		assert(isLucideLibrary(lucide), "The loaded source is not a compatible lucide-roblox library")
		return lucide
	end)

	if ok then
		LucideState.Library = result
		return result
	end

	warn("[SpotifyUI] lucide-roblox could not be loaded; fallback glyphs will be used:", result)
	LucideState.Library = nil
	return nil
end

local function getLucideLibrary()
	if not LucideState.Attempted then
		loadLucideLibrary(LucideState.SourceUrl)
	end
	return LucideState.Library
end

local function getRequestedIconSize(size)
	if typeof(size) ~= "UDim2" then
		return 24
	end
	local largestOffset = math.max(math.abs(size.X.Offset), math.abs(size.Y.Offset))
	if largestOffset <= 0 then
		return 24
	end
	return math.max(1, math.floor(largestOffset + 0.5))
end

local function getDirectIconImage(iconName)
	if type(iconName) == "number" then
		return "rbxassetid://" .. tostring(iconName)
	end
	if type(iconName) ~= "string" then
		return nil
	end
	if
		string.match(iconName, "^rbxasset")
		or string.match(iconName, "^rbxthumb")
		or string.match(iconName, "^https?://")
	then
		return iconName
	end
	return nil
end

local function getLucideAsset(iconName, iconSize)
	local normalizedName = normalizeIconName(iconName)
	local lucide = getLucideLibrary()
	if not lucide then
		return nil, normalizedName
	end

	local requestedSize = tonumber(iconSize) or 24
	requestedSize = math.max(1, math.floor(requestedSize + 0.5))
	local cacheKey = normalizedName .. ":" .. tostring(requestedSize)
	local cached = LucideState.AssetCache[cacheKey]
	if cached then
		return cached, normalizedName
	end

	local ok, asset = pcall(lucide.GetAsset, normalizedName, requestedSize)
	if not ok or type(asset) ~= "table" then
		return nil, normalizedName
	end

	local url = asset.Url
	if type(url) ~= "string" or url == "" then
		if type(asset.Id) == "number" then
			url = "rbxassetid://" .. tostring(asset.Id)
		else
			return nil, normalizedName
		end
	end

	local normalizedAsset = {
		IconName = asset.IconName or normalizedName,
		Id = asset.Id,
		Url = url,
		ImageRectOffset = asset.ImageRectOffset,
		ImageRectSize = asset.ImageRectSize,
	}

	LucideState.AssetCache[cacheKey] = normalizedAsset
	return normalizedAsset, normalizedName
end

-- Lightweight cleanup container for connections, tweens, threads, and temporary instances.
local Maid = {}
Maid.__index = Maid

local function cleanupTask(taskItem)
	if taskItem == nil then
		return
	end

	local itemType = typeof(taskItem)
	if itemType == "RBXScriptConnection" then
		if taskItem.Connected then
			taskItem:Disconnect()
		end
	elseif itemType == "Tween" then
		taskItem:Cancel()
	elseif itemType == "Instance" then
		taskItem:Destroy()
	elseif type(taskItem) == "function" then
		taskItem()
	elseif type(taskItem) == "thread" then
		pcall(task.cancel, taskItem)
	elseif type(taskItem) == "table" then
		if type(taskItem.Destroy) == "function" then
			taskItem:Destroy()
		elseif type(taskItem.Cleanup) == "function" then
			taskItem:Cleanup()
		end
	end
end

function Maid.new()
	return setmetatable({
		_tasks = {},
		_nextId = 0,
		_cleaned = false,
	}, Maid)
end

function Maid:Give(taskItem)
	if self._cleaned then
		cleanupTask(taskItem)
		return nil
	end
	self._nextId += 1
	self._tasks[self._nextId] = taskItem
	return self._nextId
end

function Maid:Forget(taskId)
	if taskId ~= nil then
		self._tasks[taskId] = nil
	end
end

function Maid:Remove(taskId)
	if taskId == nil then
		return
	end
	local taskItem = self._tasks[taskId]
	self._tasks[taskId] = nil
	cleanupTask(taskItem)
end

function Maid:Cleanup()
	if self._cleaned then
		return
	end
	self._cleaned = true

	local tasks = self._tasks
	self._tasks = {}

	for _, taskItem in pairs(tasks) do
		local ok, err = pcall(cleanupTask, taskItem)
		if not ok then
			warn("[SpotifyUI] Cleanup error:", err)
		end
	end
end

local function create(className, properties)
	local instance = Instance.new(className)
	local parent = properties.Parent

	for property, value in pairs(properties) do
		if property ~= "Parent" then
			instance[property] = value
		end
	end

	if parent ~= nil then
		instance.Parent = parent
	end

	return instance
end

local function addCorner(parent, radius)
	return create("UICorner", {
		CornerRadius = UDim.new(0, radius or RADIUS_MD),
		Parent = parent,
	})
end

local function addStroke(parent, color, transparency, thickness)
	return create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color or Theme.Stroke,
		Transparency = transparency == nil and 0.5 or transparency,
		Thickness = thickness or 1,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

local function playTween(instance, tweenInfo, properties)
	local tween = TweenService:Create(instance, tweenInfo or TWEEN_INFO, properties)
	tween:Play()
	return tween
end

local function replaceTween(owner, key, tween)
	local previous = owner[key]
	if previous then
		previous:Cancel()
	end
	owner[key] = tween
	return tween
end

local function safeCallback(callback, ...)
	if type(callback) ~= "function" then
		return
	end

	local arguments = table.pack(...)
	task.spawn(function()
		local ok, err = xpcall(function()
			callback(table.unpack(arguments, 1, arguments.n))
		end, debug.traceback)

		if not ok then
			warn("[SpotifyUI] Callback error:\n" .. tostring(err))
		end
	end)
end

local function normalizeConfig(config, textKey)
	if type(config) == "string" then
		return { [textKey or "Text"] = config }
	end
	return config or {}
end

local function formatElapsedTime(seconds)
	local totalSeconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local hours = math.floor(totalSeconds / 3600)
	local minutes = math.floor((totalSeconds % 3600) / 60)
	local secs = totalSeconds % 60

	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, secs)
	end
	return string.format("%d:%02d", minutes, secs)
end

local function normalizeKeyCode(value)
	if value == nil or value == false or value == Enum.KeyCode.Unknown then
		return nil
	end

	if typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode then
		return value
	end

	if type(value) == "string" then
		local ok, keyCode = pcall(function()
			return Enum.KeyCode[value]
		end)
		if ok then
			return keyCode
		end
	end

	return nil
end

local function getKeyCodeDisplayName(keyCode)
	if keyCode == nil or keyCode == Enum.KeyCode.Unknown then
		return "None"
	end

	local ok, displayName = pcall(function()
		return UserInputService:GetStringForKeyCode(keyCode)
	end)

	if ok and type(displayName) == "string" and displayName ~= "" and #displayName <= 12 then
		return displayName
	end

	return keyCode.Name
end

local function normalizeTabConfig(nameOrConfig, iconOverride)
	local config
	if type(nameOrConfig) == "table" then
		config = table.clone(nameOrConfig)
	else
		config = {
			Name = tostring(nameOrConfig or "Tab"),
			Icon = iconOverride,
		}
	end

	config.Name = tostring(config.Name or config.Text or "Tab")
	if config.Icon == nil then
		local normalizedName = string.lower(config.Name)
		config.Icon = DEFAULT_TAB_ICONS[normalizedName] or "circle"
	end

	return config
end

local function attachComponentLifecycle(api, maid, root, beforeDestroy)
	local destroyed = false
	maid:Give(root)

	function api:IsDestroyed()
		return destroyed
	end

	function api:Destroy()
		if destroyed then
			return
		end
		destroyed = true

		if type(beforeDestroy) == "function" then
			local ok, err = pcall(beforeDestroy)
			if not ok then
				warn("[SpotifyUI] Component destruction error:", err)
			end
		end

		maid:Cleanup()
	end

	return api
end

local function makeTextLabel(parent, properties)
	properties = properties or {}
	properties.Parent = parent
	properties.BackgroundTransparency = properties.BackgroundTransparency == nil and 1
		or properties.BackgroundTransparency
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or Enum.Font.Gotham
	properties.TextColor3 = properties.TextColor3 or Theme.Text
	properties.TextSize = properties.TextSize or 13
	return create("TextLabel", properties)
end

local function makeTextButton(parent, properties)
	properties = properties or {}
	properties.Parent = parent
	properties.AutoButtonColor = false
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or Enum.Font.GothamMedium
	properties.TextColor3 = properties.TextColor3 or Theme.Text
	properties.TextSize = properties.TextSize or 13
	return create("TextButton", properties)
end

local function makeIcon(parent, properties)
	properties = properties or {}
	local iconName = properties.Icon or properties.Name or "circle"
	local color = properties.Color or properties.ImageColor3 or properties.TextColor3 or Theme.Text
	local position = properties.Position or UDim2.fromOffset(0, 0)
	local size = properties.Size or UDim2.fromOffset(18, 18)
	local zIndex = properties.ZIndex or ((parent and parent.ZIndex or 1) + 1)
	local rotation = properties.Rotation or 0
	local visible = properties.Visible ~= false
	local normalizedName = normalizeIconName(iconName)
	local directImage = getDirectIconImage(iconName)
	local lucideAsset = nil

	if not directImage then
		lucideAsset, normalizedName = getLucideAsset(normalizedName, getRequestedIconSize(size))
	end

	local image = directImage or (lucideAsset and lucideAsset.Url)
	if image then
		local icon = create("ImageLabel", {
			Name = properties.InstanceName or "Icon",
			Position = position,
			Size = size,
			AnchorPoint = properties.AnchorPoint or Vector2.zero,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = image,
			ImageColor3 = color,
			ImageTransparency = properties.Transparency or properties.ImageTransparency or 0,
			ScaleType = Enum.ScaleType.Fit,
			Rotation = rotation,
			Visible = visible,
			ZIndex = zIndex,
			Parent = parent,
		})

		if lucideAsset then
			if typeof(lucideAsset.ImageRectOffset) == "Vector2" then
				icon.ImageRectOffset = lucideAsset.ImageRectOffset
			end
			if typeof(lucideAsset.ImageRectSize) == "Vector2" then
				icon.ImageRectSize = lucideAsset.ImageRectSize
			end
		end

		icon:SetAttribute("LucideIcon", directImage and "custom-asset" or normalizedName)
		return icon, lucideAsset ~= nil
	end

	local fallback = properties.Fallback or ICON_FALLBACKS[normalizedName] or "•"
	local icon = makeTextLabel(parent, {
		Name = properties.InstanceName or "Icon",
		Position = position,
		Size = size,
		AnchorPoint = properties.AnchorPoint or Vector2.zero,
		Font = Enum.Font.GothamBold,
		Text = fallback,
		TextColor3 = color,
		TextTransparency = properties.Transparency or properties.TextTransparency or 0,
		TextSize = properties.TextSize or math.max(math.floor(size.Y.Offset * 0.72), 12),
		Rotation = rotation,
		Visible = visible,
		ZIndex = zIndex,
	})
	icon:SetAttribute("LucideIcon", normalizedName)
	return icon, false
end

local function setIconColor(icon, color, tweenInfo)
	if not icon then
		return nil
	end
	local property = icon:IsA("ImageLabel") and "ImageColor3" or "TextColor3"
	if tweenInfo then
		return playTween(icon, tweenInfo, { [property] = color })
	end
	icon[property] = color
	return nil
end

local function formatNumber(value, increment)
	local decimals = 0
	local incrementText = tostring(increment)
	local decimalPart = incrementText:match("%.(%d+)")
	if decimalPart then
		decimals = math.min(#decimalPart, 4)
	end
	return string.format("%." .. decimals .. "f", value)
end

local function getPlayerGui(parentOverride)
	if parentOverride then
		return parentOverride
	end
	local localPlayer = Players.LocalPlayer
	assert(localPlayer, "[SpotifyUI] The library must be created from a LocalScript.")
	return localPlayer:WaitForChild("PlayerGui")
end

local function createComponentMaid(window, owner)
	local componentMaid = Maid.new()
	local windowTaskId = window._maid:Give(componentMaid)
	componentMaid:Give(function()
		window._maid:Forget(windowTaskId)
	end)

	if owner then
		owner._componentMaids = owner._componentMaids or {}
		owner._componentMaids[componentMaid] = true
		componentMaid:Give(function()
			if owner._componentMaids then
				owner._componentMaids[componentMaid] = nil
			end
		end)
	end

	return componentMaid
end

-- Spotify Encore borderless hover row (transparent at rest, smooth #232323 hover)
local function createEncoreRow(section, height)
	local row = create("Frame", {
		Name = "Component",
		Size = height and UDim2.new(1, 0, 0, height) or UDim2.new(1, 0, 0, 0),
		AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = section._content,
	})
	addCorner(row, RADIUS_MD)
	row:SetAttribute("RestTransparency", 1)
	row:SetAttribute("RestColor", Theme.CardHover)
	return row
end

local function bindRowHover(hitbox, maid, surface, options)
	options = options or {}
	local restTransparency = options.RestTransparency == nil and 1 or options.RestTransparency
	local hoverTransparency = options.HoverTransparency == nil and 0 or options.HoverTransparency
	local pressedTransparency = options.PressedTransparency == nil and 0 or options.PressedTransparency
	local hoverColor = options.HoverColor or Theme.CardHover
	local pressedColor = options.PressedColor or Theme.CardPressed
	local hovered = false
	local pressed = false

	local function render()
		if pressed then
			playTween(surface, FAST_TWEEN_INFO, {
				BackgroundColor3 = pressedColor,
				BackgroundTransparency = pressedTransparency,
			})
		elseif hovered then
			playTween(surface, FAST_TWEEN_INFO, {
				BackgroundColor3 = hoverColor,
				BackgroundTransparency = hoverTransparency,
			})
		else
			playTween(surface, FAST_TWEEN_INFO, {
				BackgroundColor3 = hoverColor,
				BackgroundTransparency = restTransparency,
			})
		end
	end

	maid:Give(hitbox.MouseEnter:Connect(function()
		hovered = true
		render()
	end))
	maid:Give(hitbox.MouseLeave:Connect(function()
		hovered = false
		pressed = false
		render()
	end))
	if hitbox:IsA("GuiButton") then
		maid:Give(hitbox.MouseButton1Down:Connect(function()
			pressed = true
			render()
		end))
		maid:Give(hitbox.MouseButton1Up:Connect(function()
			pressed = false
			render()
		end))
	end
end

local function bindIconButton(button, maid, icon, options)
	options = options or {}
	local normalBg = options.NormalBg or Theme.CardHover
	local normalBgTr = options.NormalBgTransparency == nil and 1 or options.NormalBgTransparency
	local hoverBg = options.HoverBg or Theme.CardHover
	local hoverBgTr = options.HoverBgTransparency == nil and 0 or options.HoverBgTransparency
	local pressedBg = options.PressedBg or Theme.CardPressed
	local normalIcon = options.NormalIcon or Theme.Subtext
	local hoverIcon = options.HoverIcon or Theme.Text
	local hovered = false
	local pressed = false

	local function render()
		if pressed then
			playTween(button, FAST_TWEEN_INFO, {
				BackgroundColor3 = pressedBg,
				BackgroundTransparency = hoverBgTr,
			})
			if icon then
				setIconColor(icon, hoverIcon, FAST_TWEEN_INFO)
			end
		elseif hovered then
			playTween(button, FAST_TWEEN_INFO, {
				BackgroundColor3 = hoverBg,
				BackgroundTransparency = hoverBgTr,
			})
			if icon then
				setIconColor(icon, hoverIcon, FAST_TWEEN_INFO)
			end
		else
			playTween(button, FAST_TWEEN_INFO, {
				BackgroundColor3 = normalBg,
				BackgroundTransparency = normalBgTr,
			})
			if icon then
				setIconColor(icon, normalIcon, FAST_TWEEN_INFO)
			end
		end
	end

	maid:Give(button.MouseEnter:Connect(function()
		hovered = true
		render()
	end))
	maid:Give(button.MouseLeave:Connect(function()
		hovered = false
		pressed = false
		render()
	end))
	maid:Give(button.MouseButton1Down:Connect(function()
		pressed = true
		render()
	end))
	maid:Give(button.MouseButton1Up:Connect(function()
		pressed = false
		render()
	end))
end

local ConfigManager = {}
ConfigManager.__index = ConfigManager

local function getExecutorFs()
	local env = (type(getgenv) == "function" and getgenv()) or _G
	local function pick(name)
		local fn = env and env[name]
		if type(fn) == "function" then
			return fn
		end
		if type(_G) == "table" and type(_G[name]) == "function" then
			return _G[name]
		end
		return nil
	end

	local isfolderFn = pick("isfolder")
	local makefolderFn = pick("makefolder")
	local writefileFn = pick("writefile")
	local readfileFn = pick("readfile")
	local isfileFn = pick("isfile")
	local delfileFn = pick("delfile")
	local listfilesFn = pick("listfiles")

	local available = type(isfolderFn) == "function"
		and type(makefolderFn) == "function"
		and type(writefileFn) == "function"
		and type(readfileFn) == "function"
		and type(isfileFn) == "function"
		and type(delfileFn) == "function"
		and type(listfilesFn) == "function"

	return {
		available = available,
		isfolder = isfolderFn,
		makefolder = makefolderFn,
		writefile = writefileFn,
		readfile = readfileFn,
		isfile = isfileFn,
		delfile = delfileFn,
		listfiles = listfilesFn,
	}
end

local function sanitizePathSegment(value, fallback)
	local cleaned = tostring(value or "")
	cleaned = string.gsub(cleaned, "^%s+", "")
	cleaned = string.gsub(cleaned, "%s+$", "")
	cleaned = string.gsub(cleaned, '[<>:"/\\|%?%*%c]', "_")
	cleaned = string.gsub(cleaned, "%s+", "_")
	cleaned = string.gsub(cleaned, "_+", "_")
	cleaned = string.gsub(cleaned, "^[._]+", "")
	cleaned = string.gsub(cleaned, "[._]+$", "")
	if cleaned == "" then
		return fallback or "Default"
	end
	if string.lower(cleaned) == "_autoload" then
		cleaned = "autoload_cfg"
	end
	return string.sub(cleaned, 1, 48)
end

local function normalizeConfigName(name)
	if type(name) ~= "string" then
		return nil
	end
	local trimmed = string.gsub(name, "^%s+", "")
	trimmed = string.gsub(trimmed, "%s+$", "")
	if trimmed == "" then
		return nil
	end
	return string.sub(trimmed, 1, 40)
end

local function ensureFolderRecursive(fs, folderPath)
	if not fs.available then
		return false
	end
	local normalized = string.gsub(folderPath, "\\", "/")
	local current = ""
	for segment in string.gmatch(normalized, "[^/]+") do
		current = current == "" and segment or (current .. "/" .. segment)
		local okExists, exists = pcall(fs.isfolder, current)
		if not okExists or not exists then
			pcall(fs.makefolder, current)
		end
	end
	local okFinal, finalExists = pcall(fs.isfolder, normalized)
	return okFinal and finalExists == true
end

function ConfigManager.new(window, folderName)
	local fs = getExecutorFs()
	local rawFolder = type(folderName) == "string" and string.gsub(folderName, "\\", "/") or ""
	rawFolder = string.gsub(rawFolder, "^/+", "")
	rawFolder = string.gsub(rawFolder, "/+$", "")
	if rawFolder == "" then
		rawFolder = "SpotifyUI/" .. sanitizePathSegment(window._titleLabel and window._titleLabel.Text or "Default", "Default")
	end

	local self = setmetatable({
		_window = window,
		_fs = fs,
		_folder = rawFolder,
		_autoloadFile = rawFolder .. "/_autoload.json",
		_entries = {},
		_entryOrder = {},
		_listeners = {},
		_activeConfig = nil,
		_autoloadRan = false,
		_memoryStore = {},
		_memoryAutoload = nil,
	}, ConfigManager)

	if fs.available then
		ensureFolderRecursive(fs, rawFolder)
	end

	return self
end

function ConfigManager:IsPersistent()
	return self._fs.available == true
end

function ConfigManager:GetFolder()
	return self._folder
end

function ConfigManager:GetActiveConfig()
	return self._activeConfig
end

function ConfigManager:_notifyChanged()
	for _, callback in ipairs(table.clone(self._listeners)) do
		safeCallback(callback)
	end
end

function ConfigManager:OnChanged(callback)
	if type(callback) ~= "function" then
		return function() end
	end
	table.insert(self._listeners, callback)
	return function()
		for index, existing in ipairs(self._listeners) do
			if existing == callback then
				table.remove(self._listeners, index)
				break
			end
		end
	end
end

function ConfigManager:Register(entry)
	local baseFlag = tostring(entry.Flag or "Item")
	local flag = baseFlag
	local suffix = 2
	while self._entries[flag] ~= nil do
		flag = baseFlag .. "#" .. tostring(suffix)
		suffix += 1
	end

	entry.Flag = flag
	self._entries[flag] = entry
	table.insert(self._entryOrder, flag)

	return function()
		if self._entries[flag] == entry then
			self._entries[flag] = nil
			for index, existingFlag in ipairs(self._entryOrder) do
				if existingFlag == flag then
					table.remove(self._entryOrder, index)
					break
				end
			end
		end
	end
end

function ConfigManager:_resolveFilePath(name)
	local safeKey = sanitizePathSegment(name, "Config")
	return self._folder .. "/" .. safeKey .. ".json", safeKey
end

function ConfigManager:_readPayloadByName(name)
	local cleanName = normalizeConfigName(name)
	if not cleanName then
		return nil, nil
	end

	if self._fs.available then
		local directPath = self:_resolveFilePath(cleanName)
		local okExists, exists = pcall(self._fs.isfile, directPath)
		if okExists and exists then
			local okRead, raw = pcall(self._fs.readfile, directPath)
			if okRead and type(raw) == "string" then
				local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
				if okDecode and type(decoded) == "table" then
					return decoded, directPath
				end
			end
		end

		local okList, files = pcall(self._fs.listfiles, self._folder)
		if okList and type(files) == "table" then
			local targetLower = string.lower(cleanName)
			for _, filePath in ipairs(files) do
				local normPath = string.gsub(tostring(filePath), "\\", "/")
				if string.sub(string.lower(normPath), -5) == ".json" and not string.find(string.lower(normPath), "/_autoload%.json$") then
					local okRead, raw = pcall(self._fs.readfile, filePath)
					if okRead and type(raw) == "string" then
						local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
						if okDecode and type(decoded) == "table" and string.lower(tostring(decoded.name or "")) == targetLower then
							return decoded, filePath
						end
					end
				end
			end
		end
		return nil, nil
	end

	local _, safeKey = self:_resolveFilePath(cleanName)
	local payload = self._memoryStore[safeKey]
	if payload then
		return payload, safeKey
	end
	local targetLower = string.lower(cleanName)
	for key, stored in pairs(self._memoryStore) do
		if string.lower(tostring(stored.name or "")) == targetLower then
			return stored, key
		end
	end
	return nil, nil
end

function ConfigManager:Capture()
	local values = {}
	local count = 0
	for _, flag in ipairs(self._entryOrder) do
		local entry = self._entries[flag]
		if entry and type(entry.Get) == "function" then
			local ok, value = pcall(entry.Get)
			if ok and value ~= nil then
				values[flag] = value
				count += 1
			end
		end
	end
	return values, count
end

function ConfigManager:Apply(values)
	if type(values) ~= "table" then
		return 0
	end
	local applied = 0
	for _, flag in ipairs(self._entryOrder) do
		local entry = self._entries[flag]
		local storedValue = values[flag]
		if entry and storedValue ~= nil and type(entry.Set) == "function" then
			local ok = pcall(entry.Set, storedValue)
			if ok then
				applied += 1
			end
		end
	end
	return applied
end

function ConfigManager:Save(name)
	local cleanName = normalizeConfigName(name)
	if not cleanName then
		return false, "Enter a config name first."
	end

	local values, count = self:Capture()
	local payload = {
		name = cleanName,
		version = Library.Version,
		updatedAt = os.time(),
		count = count,
		values = values,
	}

	if self._fs.available then
		ensureFolderRecursive(self._fs, self._folder)
		local filePath = self:_resolveFilePath(cleanName)
		local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
		if not okEncode then
			return false, "Failed to encode config JSON."
		end
		local okWrite, writeErr = pcall(self._fs.writefile, filePath, encoded)
		if not okWrite then
			return false, tostring(writeErr or "Failed to write config file.")
		end
	else
		local _, safeKey = self:_resolveFilePath(cleanName)
		self._memoryStore[safeKey] = payload
	end

	self._activeConfig = cleanName
	self:_notifyChanged()
	return true, cleanName
end

function ConfigManager:Load(name)
	local cleanName = normalizeConfigName(name)
	if not cleanName then
		return false, "Invalid config name."
	end

	local payload = self:_readPayloadByName(cleanName)
	if not payload or type(payload.values) ~= "table" then
		return false, "Config not found."
	end

	local applied = self:Apply(payload.values)
	self._activeConfig = tostring(payload.name or cleanName)
	self:_notifyChanged()
	return true, applied
end

function ConfigManager:Delete(name)
	local cleanName = normalizeConfigName(name)
	if not cleanName then
		return false, "Invalid config name."
	end

	local payload, locator = self:_readPayloadByName(cleanName)
	if not payload or not locator then
		return false, "Config not found."
	end

	local deletedDisplayName = tostring(payload.name or cleanName)
	if self._fs.available then
		local okDel, delErr = pcall(self._fs.delfile, locator)
		if not okDel then
			return false, tostring(delErr or "Failed to delete config file.")
		end
	else
		self._memoryStore[locator] = nil
	end

	local currentAutoload = self:GetAutoload()
	if currentAutoload and string.lower(currentAutoload) == string.lower(deletedDisplayName) then
		self:ClearAutoload()
	end
	if self._activeConfig and string.lower(self._activeConfig) == string.lower(deletedDisplayName) then
		self._activeConfig = nil
	end

	self:_notifyChanged()
	return true, deletedDisplayName
end

function ConfigManager:Rename(oldName, newName)
	local cleanOld = normalizeConfigName(oldName)
	local cleanNew = normalizeConfigName(newName)
	if not cleanOld or not cleanNew then
		return false, "Provide both current and new config names."
	end

	local payload, oldLocator = self:_readPayloadByName(cleanOld)
	if not payload or not oldLocator then
		return false, "Original config not found."
	end

	local existingTarget, targetLocator = self:_readPayloadByName(cleanNew)
	if existingTarget and targetLocator ~= oldLocator then
		return false, "A config with that name already exists."
	end

	local previousDisplayName = tostring(payload.name or cleanOld)
	payload.name = cleanNew
	payload.updatedAt = os.time()

	if self._fs.available then
		ensureFolderRecursive(self._fs, self._folder)
		local newPath = self:_resolveFilePath(cleanNew)
		local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
		if not okEncode then
			return false, "Failed to encode config JSON."
		end
		local okWrite, writeErr = pcall(self._fs.writefile, newPath, encoded)
		if not okWrite then
			return false, tostring(writeErr or "Failed to write renamed config.")
		end
		if string.lower(string.gsub(tostring(oldLocator), "\\", "/")) ~= string.lower(string.gsub(newPath, "\\", "/")) then
			pcall(self._fs.delfile, oldLocator)
		end
	else
		local _, newKey = self:_resolveFilePath(cleanNew)
		self._memoryStore[newKey] = payload
		if oldLocator ~= newKey then
			self._memoryStore[oldLocator] = nil
		end
	end

	local currentAutoload = self:GetAutoload()
	if currentAutoload and string.lower(currentAutoload) == string.lower(previousDisplayName) then
		self:SetAutoload(cleanNew)
	end
	if self._activeConfig and string.lower(self._activeConfig) == string.lower(previousDisplayName) then
		self._activeConfig = cleanNew
	end

	self:_notifyChanged()
	return true, cleanNew
end

function ConfigManager:GetAutoload()
	if self._fs.available then
		local okExists, exists = pcall(self._fs.isfile, self._autoloadFile)
		if not okExists or not exists then
			return nil
		end
		local okRead, raw = pcall(self._fs.readfile, self._autoloadFile)
		if not okRead or type(raw) ~= "string" then
			return nil
		end
		local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		if okDecode and type(decoded) == "table" and type(decoded.config) == "string" and decoded.config ~= "" then
			return decoded.config
		end
		return nil
	end
	return self._memoryAutoload
end

function ConfigManager:SetAutoload(name)
	local cleanName = normalizeConfigName(name)
	if not cleanName then
		return false, "Invalid config name."
	end
	local payload = self:_readPayloadByName(cleanName)
	if not payload then
		return false, "Save the config before setting autoload."
	end

	local displayName = tostring(payload.name or cleanName)
	if self._fs.available then
		ensureFolderRecursive(self._fs, self._folder)
		local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, {
			config = displayName,
			updatedAt = os.time(),
		})
		if not okEncode then
			return false, "Failed to encode autoload file."
		end
		local okWrite, writeErr = pcall(self._fs.writefile, self._autoloadFile, encoded)
		if not okWrite then
			return false, tostring(writeErr or "Failed to write autoload file.")
		end
	else
		self._memoryAutoload = displayName
	end

	self:_notifyChanged()
	return true, displayName
end

function ConfigManager:ClearAutoload()
	if self._fs.available then
		local okExists, exists = pcall(self._fs.isfile, self._autoloadFile)
		if okExists and exists then
			pcall(self._fs.delfile, self._autoloadFile)
		end
	else
		self._memoryAutoload = nil
	end
	self:_notifyChanged()
	return true
end

function ConfigManager:List()
	local items = {}
	local autoloadName = self:GetAutoload()
	local autoloadLower = autoloadName and string.lower(autoloadName) or nil
	local activeLower = self._activeConfig and string.lower(self._activeConfig) or nil

	if self._fs.available then
		ensureFolderRecursive(self._fs, self._folder)
		local okList, files = pcall(self._fs.listfiles, self._folder)
		if okList and type(files) == "table" then
			for _, filePath in ipairs(files) do
				local normPath = string.gsub(tostring(filePath), "\\", "/")
				local lowerPath = string.lower(normPath)
				if string.sub(lowerPath, -5) == ".json" and not string.find(lowerPath, "/_autoload%.json$") then
					local okRead, raw = pcall(self._fs.readfile, filePath)
					if okRead and type(raw) == "string" then
						local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
						if okDecode and type(decoded) == "table" and type(decoded.values) == "table" then
							local baseName = string.match(normPath, "([^/]+)%.json$") or "Config"
							local displayName = tostring(decoded.name or baseName)
							local count = tonumber(decoded.count)
							if not count then
								count = 0
								for _ in pairs(decoded.values) do
									count += 1
								end
							end
							table.insert(items, {
								Name = displayName,
								UpdatedAt = tonumber(decoded.updatedAt) or 0,
								Count = count,
								IsAutoload = autoloadLower ~= nil and string.lower(displayName) == autoloadLower,
								IsActive = activeLower ~= nil and string.lower(displayName) == activeLower,
							})
						end
					end
				end
			end
		end
	else
		for _, payload in pairs(self._memoryStore) do
			local displayName = tostring(payload.name or "Config")
			local count = tonumber(payload.count) or 0
			table.insert(items, {
				Name = displayName,
				UpdatedAt = tonumber(payload.updatedAt) or 0,
				Count = count,
				IsAutoload = autoloadLower ~= nil and string.lower(displayName) == autoloadLower,
				IsActive = activeLower ~= nil and string.lower(displayName) == activeLower,
			})
		end
	end

	table.sort(items, function(a, b)
		if a.IsAutoload ~= b.IsAutoload then
			return a.IsAutoload
		end
		if a.UpdatedAt ~= b.UpdatedAt then
			return a.UpdatedAt > b.UpdatedAt
		end
		return string.lower(a.Name) < string.lower(b.Name)
	end)

	return items
end

function ConfigManager:TryAutoload(notifyUser)
	if self._autoloadRan then
		return false, nil
	end
	self._autoloadRan = true

	local autoloadName = self:GetAutoload()
	if not autoloadName then
		return false, nil
	end

	local ok, applied = self:Load(autoloadName)
	if ok and notifyUser ~= false and self._window and not self._window._destroyed then
		self._window:Notify({
			Type = "Success",
			Title = "Config Autoloaded",
			Content = string.format("Loaded \"%s\" (%d settings).", autoloadName, tonumber(applied) or 0),
			Duration = 3,
		})
	end
	return ok, autoloadName
end

local function registerConfigComponent(section, maid, kind, config, getter, setter)
	if not section or not section._window or not section._window._configManager then
		return
	end
	if config.IgnoreConfig == true then
		return
	end
	if section._tab and section._tab._isProfile then
		return
	end

	local flag = type(config.Flag) == "string" and config.Flag ~= "" and config.Flag
		or string.format(
			"%s/%s/%s/%s",
			tostring(section._tab and section._tab._name or "Tab"),
			tostring(section._name or "General"),
			tostring(kind),
			tostring(config.Text or kind)
		)

	local unregister = section._window._configManager:Register({
		Flag = flag,
		Tab = section._tab,
		Section = section,
		Kind = kind,
		Get = getter,
		Set = setter,
	})
	maid:Give(unregister)
end

local function registerComponentSearch(section, maid, root, metadata)
	local controller = section._window._searchController
	if not controller then
		return
	end

	local unregister = controller:Register({
		Tab = section._tab,
		Section = section,
		Root = root,
		Title = metadata.Title,
		Description = metadata.Description,
		Keywords = metadata.Keywords,
	})
	maid:Give(unregister)
end

local SectionMethods = {}
SectionMethods.__index = SectionMethods

function SectionMethods:IsCollapsed()
	return self._collapsed == true
end

function SectionMethods:SetCollapsed(collapsed, instant)
	if self._destroyed or not self._collapsible or not self._content then
		return self
	end
	local targetCollapsed = collapsed == true
	if self._collapsed == targetCollapsed and not self._collapseTween then
		return self
	end
	self._collapsed = targetCollapsed

	if self._collapseConnection then
		self._collapseConnection:Disconnect()
		self._collapseConnection = nil
	end
	if self._collapseTween then
		self._collapseTween:Cancel()
		self._collapseTween = nil
	end

	local animate = self._window
		and self._window._animationsEnabled
		and instant ~= true
	local targetRotation = targetCollapsed and -90 or 0

	if self._chevron then
		if animate then
			playTween(self._chevron, FAST_TWEEN_INFO, { Rotation = targetRotation })
		else
			self._chevron.Rotation = targetRotation
		end
	end

	local content = self._content
	local contentLayout = self._contentLayout

	if not animate then
		if targetCollapsed then
			content.AutomaticSize = Enum.AutomaticSize.None
			content.ClipsDescendants = true
			content.Size = UDim2.new(1, 0, 0, 0)
			content.Visible = false
		else
			content.Visible = true
			content.ClipsDescendants = false
			content.Size = UDim2.new(1, 0, 0, 0)
			content.AutomaticSize = Enum.AutomaticSize.Y
		end
		return self
	end

	if targetCollapsed then
		local startHeight = math.max(content.AbsoluteSize.Y, contentLayout and contentLayout.AbsoluteContentSize.Y or 0)
		content.AutomaticSize = Enum.AutomaticSize.None
		content.ClipsDescendants = true
		content.Size = UDim2.new(1, 0, 0, startHeight)
		content.Visible = true

		local tween = playTween(content, TWEEN_INFO, {
			Size = UDim2.new(1, 0, 0, 0),
		})
		self._collapseTween = tween
		local conn
		conn = tween.Completed:Connect(function()
			if conn then
				conn:Disconnect()
			end
			if self._collapseConnection == conn then
				self._collapseConnection = nil
			end
			if self._collapseTween == tween then
				self._collapseTween = nil
			end
			if not self._destroyed and self._collapsed then
				content.Visible = false
			end
		end)
		self._collapseConnection = conn
	else
		content.Visible = true
		content.AutomaticSize = Enum.AutomaticSize.None
		content.ClipsDescendants = true
		local currentHeight = content.AbsoluteSize.Y
		local targetHeight = math.max(contentLayout and contentLayout.AbsoluteContentSize.Y or 0, 0)
		content.Size = UDim2.new(1, 0, 0, currentHeight)

		if targetHeight <= 0 then
			content.ClipsDescendants = false
			content.Size = UDim2.new(1, 0, 0, 0)
			content.AutomaticSize = Enum.AutomaticSize.Y
			return self
		end

		local tween = playTween(content, TWEEN_INFO, {
			Size = UDim2.new(1, 0, 0, targetHeight),
		})
		self._collapseTween = tween
		local conn
		conn = tween.Completed:Connect(function()
			if conn then
				conn:Disconnect()
			end
			if self._collapseConnection == conn then
				self._collapseConnection = nil
			end
			if self._collapseTween == tween then
				self._collapseTween = nil
			end
			if not self._destroyed and not self._collapsed then
				content.ClipsDescendants = false
				content.Size = UDim2.new(1, 0, 0, 0)
				content.AutomaticSize = Enum.AutomaticSize.Y
			end
		end)
		self._collapseConnection = conn
	end

	return self
end

function SectionMethods:ToggleCollapsed()
	return self:SetCollapsed(not self._collapsed)
end

function SectionMethods:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	if self._collapseConnection then
		self._collapseConnection:Disconnect()
		self._collapseConnection = nil
	end
	if self._collapseTween then
		self._collapseTween:Cancel()
		self._collapseTween = nil
	end
	if self._headerMaid then
		self._headerMaid:Cleanup()
	end

	local componentMaids = {}
	for componentMaid in pairs(self._componentMaids or {}) do
		table.insert(componentMaids, componentMaid)
	end
	for _, componentMaid in ipairs(componentMaids) do
		componentMaid:Cleanup()
	end

	if self._frame then
		self._frame:Destroy()
	end

	if self._tab then
		for index, section in ipairs(self._tab._sections) do
			if section == self then
				table.remove(self._tab._sections, index)
				break
			end
		end
		if self._tab._defaultSection == self then
			self._tab._defaultSection = nil
		end
	end
end

function SectionMethods:CreateButton(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local row = createEncoreRow(self, if hasDesc then nil else 44)

	local button = makeTextButton(row, {
		Name = "Button",
		Size = hasDesc and UDim2.new(1, 0, 0, 0) or UDim2.fromScale(1, 1),
		AutomaticSize = hasDesc and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 9,
	})

	local title
	if hasDesc then
		create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = button,
		})
		local textColumn = create("Frame", {
			Name = "TextColumn",
			Size = UDim2.new(1, -30, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = button,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = textColumn,
		})
		title = makeTextLabel(textColumn, {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 20),
			Font = Enum.Font.GothamMedium,
			Text = config.Text or "Button",
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			ZIndex = 10,
		})
		makeTextLabel(textColumn, {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextSize = 12,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 10,
		})
	else
		title = makeTextLabel(button, {
			Name = "Title",
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Font = Enum.Font.GothamMedium,
			Text = config.Text or "Button",
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		})
	end

	local arrow = makeIcon(row, {
		Icon = "chevron-right",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		Color = Theme.Muted,
		ZIndex = 10,
	})

	bindRowHover(button, maid, row)

	maid:Give(button.MouseEnter:Connect(function()
		playTween(arrow, FAST_TWEEN_INFO, {
			Position = UDim2.new(1, -11, 0.5, 0),
		})
		setIconColor(arrow, Theme.Text, FAST_TWEEN_INFO)
	end))
	maid:Give(button.MouseLeave:Connect(function()
		playTween(arrow, FAST_TWEEN_INFO, {
			Position = UDim2.new(1, -14, 0.5, 0),
		})
		setIconColor(arrow, Theme.Muted, FAST_TWEEN_INFO)
	end))

	maid:Give(button.MouseButton1Click:Connect(function()
		local flash = create("Frame", {
			Name = "ClickFlash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			ZIndex = 9,
			Parent = row,
		})
		addCorner(flash, RADIUS_MD)
		local flashTween = playTween(flash, FADE_TWEEN_INFO, {
			BackgroundTransparency = 1,
		})
		local completedTaskId
		completedTaskId = maid:Give(flashTween.Completed:Connect(function()
			maid:Remove(completedTaskId)
			if flash.Parent then
				flash:Destroy()
			end
		end))
		safeCallback(config.Callback)
	end))

	local api = {}
	function api:SetText(text)
		title.Text = tostring(text)
	end
	function api:Fire()
		safeCallback(config.Callback)
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = function()
			return title.Text
		end,
		Description = config.Description,
		Keywords = config.SearchKeywords,
	})
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateToggle(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local row = createEncoreRow(self, if hasDesc then nil else 44)
	local value = config.Default == true
	local rowHovered = false

	local button = makeTextButton(row, {
		Name = "ToggleHitbox",
		Size = hasDesc and UDim2.new(1, 0, 0, 0) or UDim2.fromScale(1, 1),
		AutomaticSize = hasDesc and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 9,
	})

	if hasDesc then
		create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = button,
		})
		local textColumn = create("Frame", {
			Name = "TextColumn",
			Size = UDim2.new(1, -58, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = button,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = textColumn,
		})
		makeTextLabel(textColumn, {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 20),
			Font = Enum.Font.GothamMedium,
			Text = config.Text or "Toggle",
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			ZIndex = 10,
		})
		makeTextLabel(textColumn, {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextSize = 12,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 10,
		})
	else
		makeTextLabel(row, {
			Name = "Title",
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -76, 1, 0),
			Font = Enum.Font.GothamMedium,
			Text = config.Text or "Toggle",
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		})
	end

	-- Authentic Spotify Encore 42x22 borderless pill switch
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = value and Theme.Accent or Theme.ToggleOff,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = row,
	})
	addCorner(track, RADIUS_PILL)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = value and UDim2.new(1, -11, 0.5, 0) or UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = track,
	})
	addCorner(knob, RADIUS_PILL)

	local function getTrackColor()
		if value then
			return rowHovered and Theme.AccentHover or Theme.Accent
		end
		return rowHovered and Theme.ToggleOffHover or Theme.ToggleOff
	end

	local function render(animated)
		local info = animated and TWEEN_INFO or TweenInfo.new(0)
		local position = value and UDim2.new(1, -11, 0.5, 0) or UDim2.new(0, 11, 0.5, 0)
		playTween(track, animated and FAST_TWEEN_INFO or TweenInfo.new(0), {
			BackgroundColor3 = getTrackColor(),
		})
		playTween(knob, info, {
			Position = position,
		})
	end

	local function setValue(newValue, fireCallback)
		newValue = newValue == true
		if value == newValue then
			return
		end
		value = newValue
		render(true)
		if fireCallback ~= false then
			safeCallback(config.Callback, value)
		end
	end

	bindRowHover(button, maid, row)
	maid:Give(button.MouseEnter:Connect(function()
		rowHovered = true
		playTween(track, FAST_TWEEN_INFO, { BackgroundColor3 = getTrackColor() })
	end))
	maid:Give(button.MouseLeave:Connect(function()
		rowHovered = false
		playTween(track, FAST_TWEEN_INFO, { BackgroundColor3 = getTrackColor() })
	end))
	maid:Give(button.MouseButton1Click:Connect(function()
		setValue(not value, true)
	end))

	local api = {}
	function api:Set(newValue, fireCallback)
		setValue(newValue, fireCallback)
	end
	function api:Get()
		return value
	end
	function api:SetValue(newValue, fireCallback)
		setValue(newValue, fireCallback)
	end
	function api:GetValue()
		return value
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = config.Text or "Toggle",
		Description = config.Description,
		Keywords = function()
			return {
				config.SearchKeywords,
				value and "enabled on true" or "disabled off false",
			}
		end,
	})
	registerConfigComponent(self, maid, "Toggle", config, function()
		return value
	end, function(savedValue)
		setValue(savedValue == true, true)
	end)
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateSlider(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local row = createEncoreRow(self, hasDesc and 76 or 62)

	local minimum = tonumber(config.Min) or 0
	local maximum = tonumber(config.Max) or 100
	if maximum < minimum then
		minimum, maximum = maximum, minimum
	end
	if maximum == minimum then
		maximum = minimum + 1
	end

	local increment = math.abs(tonumber(config.Increment) or 1)
	if increment == 0 then
		increment = 1
	end

	local value = math.clamp(tonumber(config.Default) or minimum, minimum, maximum)
	local dragging = false
	local dragInput = nil
	local rowHovered = false

	makeTextLabel(row, {
		Name = "Title",
		Position = UDim2.fromOffset(12, 9),
		Size = UDim2.new(1, -92, 0, 20),
		Font = Enum.Font.GothamMedium,
		Text = config.Text or "Slider",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 10,
	})

	local valueLabel = makeTextLabel(row, {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 9),
		Size = UDim2.fromOffset(72, 20),
		Font = Enum.Font.GothamMedium,
		Text = formatNumber(value, increment) .. (config.Suffix or ""),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 13,
		ZIndex = 10,
	})

	if hasDesc then
		makeTextLabel(row, {
			Name = "Description",
			Position = UDim2.fromOffset(12, 29),
			Size = UDim2.new(1, -24, 0, 16),
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		})
	end

	-- Generous 22px invisible hitbox centered over Spotify's slim 4px track
	local trackHitbox = create("Frame", {
		Name = "TrackHitbox",
		Position = UDim2.new(0, 12, 1, -26),
		Size = UDim2.new(1, -24, 0, 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 10,
		Parent = row,
	})

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = Theme.Track,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = trackHitbox,
	})
	addCorner(track, RADIUS_PILL)

	-- Spotify signature: white fill at rest, turns #1DB954 on hover/drag
	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = track,
	})
	addCorner(fill, RADIUS_PILL)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = track,
	})
	addCorner(knob, RADIUS_PILL)

	local function roundToIncrement(rawValue)
		local steps = math.floor(((rawValue - minimum) / increment) + 0.5)
		return math.clamp(minimum + steps * increment, minimum, maximum)
	end

	local function updateActiveVisual()
		local active = rowHovered or dragging
		playTween(row, FAST_TWEEN_INFO, {
			BackgroundTransparency = active and 0 or 1,
		})
		playTween(fill, FAST_TWEEN_INFO, {
			BackgroundColor3 = active and Theme.Accent or Theme.Text,
		})
		playTween(valueLabel, FAST_TWEEN_INFO, {
			TextColor3 = active and Theme.Text or Theme.Subtext,
		})
		playTween(knob, FAST_TWEEN_INFO, {
			Size = dragging and UDim2.fromOffset(14, 14)
				or (rowHovered and UDim2.fromOffset(12, 12) or UDim2.fromOffset(10, 10)),
		})
	end

	local function render(animated)
		local alpha = (value - minimum) / (maximum - minimum)
		local info = animated and FAST_TWEEN_INFO or TweenInfo.new(0)
		playTween(fill, info, { Size = UDim2.fromScale(alpha, 1) })
		playTween(knob, info, { Position = UDim2.fromScale(alpha, 0.5) })
		valueLabel.Text = formatNumber(value, increment) .. (config.Suffix or "")
	end

	local function setValue(newValue, fireCallback, animated)
		newValue = roundToIncrement(tonumber(newValue) or minimum)
		if newValue == value then
			return
		end
		value = newValue
		render(animated ~= false)
		if fireCallback ~= false then
			safeCallback(config.Callback, value)
		end
	end

	local function updateFromX(screenX)
		if track.AbsoluteSize.X <= 0 then
			return
		end
		local alpha = math.clamp((screenX - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		setValue(minimum + (maximum - minimum) * alpha, true, false)
	end

	maid:Give(trackHitbox.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragInput = input
			updateFromX(input.Position.X)
			updateActiveVisual()
		end
	end))

	maid:Give(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
		local isTrackedTouch = dragInput and dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
		if isMouseMovement or isTrackedTouch then
			updateFromX(input.Position.X)
		end
	end))

	maid:Give(UserInputService.InputEnded:Connect(function(input)
		local endedMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local endedTouch = dragInput and dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
		if dragging and (endedMouse or endedTouch) then
			dragging = false
			dragInput = nil
			updateActiveVisual()
		end
	end))

	maid:Give(row.MouseEnter:Connect(function()
		rowHovered = true
		updateActiveVisual()
	end))
	maid:Give(row.MouseLeave:Connect(function()
		rowHovered = false
		updateActiveVisual()
	end))

	render(false)

	local api = {}
	function api:SetValue(newValue, fireCallback)
		setValue(newValue, fireCallback, true)
	end
	function api:GetValue()
		return value
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = config.Text or "Slider",
		Description = config.Description,
		Keywords = function()
			return {
				config.SearchKeywords,
				formatNumber(value, increment) .. (config.Suffix or ""),
				minimum,
				maximum,
			}
		end,
	})
	registerConfigComponent(self, maid, "Slider", config, function()
		return value
	end, function(savedValue)
		if type(savedValue) == "number" then
			setValue(savedValue, true, true)
		end
	end)
	return attachComponentLifecycle(api, maid, row, function()
		dragging = false
		dragInput = nil
	end)
end

function SectionMethods:CreateDropdown(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local optionsMaid = Maid.new()
	local optionsMaidTaskId = maid:Give(optionsMaid)

	local options = table.clone(config.Options or {})
	local multi = config.Multi == true
	local value = multi and nil or config.Default
	local selectedValues = {}
	local opened = false
	local isNarrow = self._tab and self._tab._isSettings == true
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local collapsedHeight = isNarrow and (hasDesc and 90 or 74) or (hasDesc and 60 or 50)

	local refreshCallback = type(config.RefreshCallback) == "function" and config.RefreshCallback
		or (type(config.Refresh) == "function" and config.Refresh or nil)
	local showRefresh = config.Refreshable == true
		or config.ShowRefresh == true
		or config.Refresh == true
		or refreshCallback ~= nil
	local refreshKeepValue = config.RefreshKeepValue ~= false
	local refreshing = false
	local refreshGeneration = 0
	local refreshTween = nil
	local refreshThread = nil
	local api = {}

	local function optionExists(candidate)
		for _, option in ipairs(options) do
			if option == candidate then
				return true
			end
		end
		return false
	end

	local function assignMultiValues(newValue)
		table.clear(selectedValues)
		if type(newValue) == "table" then
			for _, item in ipairs(newValue) do
				if optionExists(item) then
					selectedValues[item] = true
				end
			end
		elseif newValue ~= nil and optionExists(newValue) then
			selectedValues[newValue] = true
		end
	end

	local function getMultiValues()
		local result = {}
		for _, option in ipairs(options) do
			if selectedValues[option] then
				table.insert(result, option)
			end
		end
		return result
	end

	if multi then
		assignMultiValues(config.Default)
	end

	local row = createEncoreRow(self, collapsedHeight)
	row.ClipsDescendants = true

	makeTextLabel(row, {
		Name = "Title",
		Position = UDim2.fromOffset(12, isNarrow and 8 or (hasDesc and 9 or 0)),
		Size = isNarrow and UDim2.new(1, -24, 0, 20)
			or (hasDesc and UDim2.new(0.5, -16, 0, 20) or UDim2.new(0.5, -16, 0, collapsedHeight)),
		Font = Enum.Font.GothamMedium,
		Text = config.Text or "Dropdown",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 10,
	})

	if hasDesc then
		makeTextLabel(row, {
			Name = "Description",
			Position = UDim2.fromOffset(12, isNarrow and 28 or 30),
			Size = isNarrow and UDim2.new(1, -24, 0, 16) or UDim2.new(0.5, -16, 0, 18),
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		})
	end

	local selectorY = isNarrow and (hasDesc and 50 or 34) or math.floor((collapsedHeight - 34) / 2)
	local selectorRightGap = showRefresh and 52 or 12
	local selector = makeTextButton(row, {
		Name = "Selector",
		Position = isNarrow and UDim2.fromOffset(12, selectorY) or UDim2.new(0.52, 0, 0, selectorY),
		Size = isNarrow and UDim2.new(1, -(12 + selectorRightGap), 0, 34)
			or UDim2.new(0.48, -selectorRightGap, 0, 34),
		BackgroundColor3 = Theme.Input,
		Text = "",
		ZIndex = 11,
	})
	addCorner(selector, RADIUS_MD)
	local selectorStroke = addStroke(selector, Theme.Stroke, 0.55, 1)

	local selectedLabel = makeTextLabel(selector, {
		Name = "Selected",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})

	local arrow = makeIcon(selector, {
		Icon = "chevron-down",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(15, 15),
		Color = Theme.Subtext,
		ZIndex = 12,
	})

	local refreshButton = nil
	local refreshIcon = nil
	local refreshStroke = nil
	if showRefresh then
		refreshButton = makeTextButton(row, {
			Name = "RefreshButton",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, selectorY),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Theme.Input,
			Text = "",
			ZIndex = 11,
		})
		addCorner(refreshButton, RADIUS_MD)
		refreshStroke = addStroke(refreshButton, Theme.Stroke, 0.55, 1)
		refreshIcon = makeIcon(refreshButton, {
			Icon = config.RefreshIcon or "refresh-cw",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(15, 15),
			Color = Theme.Subtext,
			ZIndex = 12,
		})
		maid:Give(refreshButton.MouseEnter:Connect(function()
			playTween(refreshButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
			if not refreshing then
				setIconColor(refreshIcon, Theme.Text, FAST_TWEEN_INFO)
			end
		end))
		maid:Give(refreshButton.MouseLeave:Connect(function()
			playTween(refreshButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
			if not refreshing then
				setIconColor(refreshIcon, Theme.Subtext, FAST_TWEEN_INFO)
			end
		end))
	end

	-- Elevated Spotify context-menu popover tray (flat #282828, hairline 1px stroke, zero inner borders)
	local optionsTray = create("Frame", {
		Name = "OptionsTray",
		Position = UDim2.fromOffset(12, collapsedHeight + 2),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundColor3 = Theme.Popover,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 12,
		Parent = row,
	})
	addCorner(optionsTray, RADIUS_MD)
	addStroke(optionsTray, Theme.Stroke, 0.35, 1)

	local optionsHolder = create("ScrollingFrame", {
		Name = "Options",
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarImageColor3 = Theme.Subtext,
		ScrollBarImageTransparency = 0.5,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 13,
		Parent = optionsTray,
	})

	local optionsLayout = create("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = optionsHolder,
	})

	local function updateSelectedLabel()
		if multi then
			local selected = getMultiValues()
			if #selected == 0 then
				selectedLabel.Text = config.Placeholder or "Select"
				selectedLabel.TextColor3 = Theme.Subtext
			else
				local labels = {}
				for _, item in ipairs(selected) do
					table.insert(labels, tostring(item))
				end
				selectedLabel.Text = table.concat(labels, ", ")
				selectedLabel.TextColor3 = Theme.Text
			end
		else
			selectedLabel.Text = value ~= nil and tostring(value) or (config.Placeholder or "Select")
			selectedLabel.TextColor3 = value ~= nil and Theme.Text or Theme.Subtext
		end
	end

	local function getTrayHeight()
		local visibleOptions = math.clamp(#options, 1, 5)
		return visibleOptions * 34 + math.max(visibleOptions - 1, 0) * 2 + 8
	end

	local function getExpandedHeight()
		return collapsedHeight + getTrayHeight() + 10
	end

	local function setOpened(newOpened)
		opened = newOpened == true
		local trayHeight = opened and getTrayHeight() or 0
		local targetHeight = opened and getExpandedHeight() or collapsedHeight

		if opened then
			optionsTray.Visible = true
		end

		playTween(row, TWEEN_INFO, {
			Size = UDim2.new(1, 0, 0, targetHeight),
			BackgroundTransparency = opened and 0 or 1,
		})
		local trayTween = playTween(optionsTray, TWEEN_INFO, {
			Size = UDim2.new(1, -24, 0, trayHeight),
		})
		if not opened then
			local closeConn
			closeConn = trayTween.Completed:Connect(function()
				if closeConn then
					closeConn:Disconnect()
				end
				if not opened and optionsTray.Parent then
					optionsTray.Visible = false
				end
			end)
			maid:Give(closeConn)
		end

		playTween(arrow, FAST_TWEEN_INFO, { Rotation = opened and 180 or 0 })
		setIconColor(arrow, opened and Theme.Text or Theme.Subtext, FAST_TWEEN_INFO)
		playTween(selectorStroke, FAST_TWEEN_INFO, {
			Color = opened and Theme.Text or Theme.Stroke,
			Transparency = opened and 0.45 or 0.55,
		})
	end

	local function setValue(newValue, fireCallback)
		if multi then
			assignMultiValues(newValue)
			updateSelectedLabel()
			if fireCallback ~= false then
				safeCallback(config.Callback, table.clone(getMultiValues()))
			end
		else
			value = newValue
			updateSelectedLabel()
			if fireCallback ~= false then
				safeCallback(config.Callback, value)
			end
		end
	end

	local rebuildOptions
	rebuildOptions = function()
		maid:Forget(optionsMaidTaskId)
		optionsMaid:Cleanup()
		optionsMaid = Maid.new()
		optionsMaidTaskId = maid:Give(optionsMaid)

		for _, child in ipairs(optionsHolder:GetChildren()) do
			if child ~= optionsLayout then
				child:Destroy()
			end
		end

		if #options == 0 then
			makeTextLabel(optionsHolder, {
				Name = "Empty",
				Size = UDim2.new(1, 0, 0, 34),
				Font = Enum.Font.Gotham,
				Text = "No options available",
				TextColor3 = Theme.Subtext,
				TextSize = 12,
				LayoutOrder = 1,
				ZIndex = 14,
			})
		else
			for index, option in ipairs(options) do
				local optionValue = option
				local selected = value == optionValue
				if multi then
					selected = selectedValues[optionValue] == true
				end

				local optionButton = makeTextButton(optionsHolder, {
					Name = "Option",
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundColor3 = Theme.PopoverHover,
					BackgroundTransparency = 1,
					Text = "",
					LayoutOrder = index,
					ZIndex = 14,
				})
				addCorner(optionButton, RADIUS_SM)

				makeTextLabel(optionButton, {
					Name = "OptionText",
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, selected and -38 or -20, 1, 0),
					Font = selected and Enum.Font.GothamBold or Enum.Font.GothamMedium,
					Text = tostring(optionValue),
					TextColor3 = selected and Theme.AccentHover or Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 15,
				})

				if selected then
					makeIcon(optionButton, {
						Icon = "check",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0),
						Size = UDim2.fromOffset(15, 15),
						Color = Theme.AccentHover,
						ZIndex = 15,
					})
				end

				optionsMaid:Give(optionButton.MouseEnter:Connect(function()
					playTween(optionButton, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
				end))
				optionsMaid:Give(optionButton.MouseLeave:Connect(function()
					playTween(optionButton, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
				end))

				optionsMaid:Give(optionButton.MouseButton1Click:Connect(function()
					if multi then
						if selectedValues[optionValue] then
							selectedValues[optionValue] = nil
						else
							selectedValues[optionValue] = true
						end
						updateSelectedLabel()
						safeCallback(config.Callback, table.clone(getMultiValues()))
						rebuildOptions()
					else
						setValue(optionValue, true)
						setOpened(false)
						rebuildOptions()
					end
				end))
			end
		end

		if opened then
			setOpened(true)
		end
	end

	local function setRefreshing(newValue)
		if not showRefresh or not refreshButton or not refreshIcon then
			return
		end

		refreshing = newValue == true
		refreshButton.Active = not refreshing
		setIconColor(refreshIcon, refreshing and Theme.AccentHover or Theme.Subtext, FAST_TWEEN_INFO)
		if refreshStroke then
			playTween(refreshStroke, FAST_TWEEN_INFO, {
				Color = refreshing and Theme.Accent or Theme.Stroke,
				Transparency = refreshing and 0.35 or 0.55,
			})
		end

		if refreshTween then
			refreshTween:Cancel()
			refreshTween = nil
		end

		if refreshing then
			refreshIcon.Rotation = 0
			refreshTween = TweenService:Create(
				refreshIcon,
				TweenInfo.new(0.72, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
				{ Rotation = 360 }
			)
			refreshTween:Play()
		else
			playTween(refreshIcon, FAST_TWEEN_INFO, { Rotation = 0 })
		end
	end

	local function runRefresh()
		if not showRefresh or refreshing then
			return
		end

		if refreshThread then
			pcall(task.cancel, refreshThread)
			refreshThread = nil
		end

		refreshGeneration += 1
		local generation = refreshGeneration
		setRefreshing(true)

		refreshThread = task.spawn(function()
			local success = true
			local result = nil

			if refreshCallback then
				success, result = xpcall(function()
					return refreshCallback(api)
				end, debug.traceback)
			end

			if generation ~= refreshGeneration or not row.Parent then
				return
			end

			if success then
				if type(result) == "table" then
					api:SetOptions(result, refreshKeepValue)
				else
					rebuildOptions()
				end
			else
				warn("[SpotifyUI] Dropdown refresh error:\n" .. tostring(result))
			end

			refreshThread = nil
			setRefreshing(false)
			safeCallback(config.Refreshed, success, result, api)
		end)
	end

	maid:Give(row.MouseEnter:Connect(function()
		playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
	end))
	maid:Give(row.MouseLeave:Connect(function()
		if not opened then
			playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
		end
	end))

	maid:Give(selector.MouseEnter:Connect(function()
		playTween(selector, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
		if not opened then
			playTween(selectorStroke, FAST_TWEEN_INFO, { Transparency = 0.35 })
		end
	end))
	maid:Give(selector.MouseLeave:Connect(function()
		playTween(selector, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
		if not opened then
			playTween(selectorStroke, FAST_TWEEN_INFO, { Transparency = 0.55 })
		end
	end))
	maid:Give(selector.MouseButton1Click:Connect(function()
		setOpened(not opened)
	end))

	if refreshButton then
		maid:Give(refreshButton.MouseButton1Click:Connect(runRefresh))
	end

	maid:Give(function()
		refreshGeneration += 1
		if refreshThread then
			pcall(task.cancel, refreshThread)
			refreshThread = nil
		end
		if refreshTween then
			refreshTween:Cancel()
			refreshTween = nil
		end
	end)

	updateSelectedLabel()
	rebuildOptions()

	function api:SetValue(newValue, fireCallback)
		setValue(newValue, fireCallback)
		rebuildOptions()
	end
	function api:GetValue()
		if multi then
			return table.clone(getMultiValues())
		end
		return value
	end
	function api:GetOptions()
		return table.clone(options)
	end
	function api:SetOptions(newOptions, keepValue)
		options = table.clone(newOptions or {})
		if not keepValue then
			setValue(nil, false)
		elseif multi then
			for selectedValue in pairs(selectedValues) do
				if not optionExists(selectedValue) then
					selectedValues[selectedValue] = nil
				end
			end
			updateSelectedLabel()
		elseif value ~= nil and not optionExists(value) then
			setValue(nil, false)
		end
		rebuildOptions()
	end
	function api:Refresh()
		runRefresh()
	end
	function api:SetRefreshing(isRefreshing)
		setRefreshing(isRefreshing)
	end
	function api:IsRefreshing()
		return refreshing
	end
	function api:Select(optionValue, fireCallback)
		if not multi or not optionExists(optionValue) then
			return
		end
		selectedValues[optionValue] = true
		updateSelectedLabel()
		rebuildOptions()
		if fireCallback ~= false then
			safeCallback(config.Callback, table.clone(getMultiValues()))
		end
	end
	function api:Deselect(optionValue, fireCallback)
		if not multi then
			return
		end
		selectedValues[optionValue] = nil
		updateSelectedLabel()
		rebuildOptions()
		if fireCallback ~= false then
			safeCallback(config.Callback, table.clone(getMultiValues()))
		end
	end
	function api:Clear(fireCallback)
		if multi then
			table.clear(selectedValues)
			updateSelectedLabel()
			rebuildOptions()
			if fireCallback ~= false then
				safeCallback(config.Callback, {})
			end
		else
			setValue(nil, fireCallback)
			rebuildOptions()
		end
	end
	function api:IsMulti()
		return multi
	end
	function api:SetOpen(isOpen)
		setOpened(isOpen)
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = config.Text or "Dropdown",
		Description = config.Description,
		Keywords = function()
			return {
				config.SearchKeywords,
				options,
				selectedLabel.Text,
				multi and "multiple multi select" or "single select",
				showRefresh and "refresh reload update" or nil,
			}
		end,
	})
	registerConfigComponent(self, maid, "Dropdown", config, function()
		if multi then
			return table.clone(getMultiValues())
		end
		return value == nil and false or value
	end, function(savedValue)
		if multi then
			if type(savedValue) == "table" then
				api:SetValue(savedValue, true)
			end
		else
			if savedValue == false then
				api:Clear(true)
			else
				api:SetValue(savedValue, true)
			end
		end
	end)
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateInput(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local isNarrow = self._tab and self._tab._isSettings == true
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local rowHeight = isNarrow and (hasDesc and 90 or 74) or (hasDesc and 60 or 50)
	local row = createEncoreRow(self, rowHeight)
	local focused = false

	makeTextLabel(row, {
		Name = "Title",
		Position = UDim2.fromOffset(12, isNarrow and 8 or (hasDesc and 9 or 0)),
		Size = isNarrow and UDim2.new(1, -24, 0, 20)
			or (hasDesc and UDim2.new(0.5, -16, 0, 20) or UDim2.new(0.5, -16, 1, 0)),
		Font = Enum.Font.GothamMedium,
		Text = config.Text or "Input",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 10,
	})

	if hasDesc then
		makeTextLabel(row, {
			Name = "Description",
			Position = UDim2.fromOffset(12, isNarrow and 28 or 30),
			Size = isNarrow and UDim2.new(1, -24, 0, 16) or UDim2.new(0.5, -16, 0, 18),
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		})
	end

	local inputY = isNarrow and (hasDesc and 50 or 34) or math.floor((rowHeight - 34) / 2)
	local textBox = create("TextBox", {
		Name = "InputBox",
		AnchorPoint = isNarrow and Vector2.zero or Vector2.new(1, 0),
		Position = isNarrow and UDim2.fromOffset(12, inputY) or UDim2.new(1, -12, 0, inputY),
		Size = isNarrow and UDim2.new(1, -24, 0, 34) or UDim2.new(0.42, 0, 0, 34),
		BackgroundColor3 = Theme.Input,
		BorderSizePixel = 0,
		ClearTextOnFocus = config.ClearTextOnFocus == true,
		Font = Enum.Font.Gotham,
		PlaceholderColor3 = Color3.fromRGB(142, 142, 142),
		PlaceholderText = config.Placeholder or "Type here...",
		Text = tostring(config.Default or ""),
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = row,
	})
	if not isNarrow then
		create("UISizeConstraint", {
			MinSize = Vector2.new(150, 34),
			MaxSize = Vector2.new(256, 34),
			Parent = textBox,
		})
	end
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = textBox,
	})
	addCorner(textBox, RADIUS_MD)
	local inputStroke = addStroke(textBox, Theme.Stroke, 0.55, 1)

	maid:Give(row.MouseEnter:Connect(function()
		playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
	end))
	maid:Give(row.MouseLeave:Connect(function()
		if not focused then
			playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
		end
	end))

	maid:Give(textBox.MouseEnter:Connect(function()
		if not focused then
			playTween(textBox, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
			playTween(inputStroke, FAST_TWEEN_INFO, { Transparency = 0.35 })
		end
	end))
	maid:Give(textBox.MouseLeave:Connect(function()
		if not focused then
			playTween(textBox, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
			playTween(inputStroke, FAST_TWEEN_INFO, { Transparency = 0.55 })
		end
	end))

	maid:Give(textBox.Focused:Connect(function()
		focused = true
		playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
		playTween(textBox, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
		playTween(inputStroke, FAST_TWEEN_INFO, {
			Color = Theme.Text,
			Transparency = 0.2,
		})
	end))

	maid:Give(textBox.FocusLost:Connect(function(enterPressed)
		focused = false
		playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
		playTween(textBox, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
		playTween(inputStroke, FAST_TWEEN_INFO, {
			Color = Theme.Stroke,
			Transparency = 0.55,
		})
		safeCallback(config.Callback, textBox.Text, enterPressed)
	end))

	if type(config.Changed) == "function" then
		maid:Give(textBox:GetPropertyChangedSignal("Text"):Connect(function()
			safeCallback(config.Changed, textBox.Text)
		end))
	end

	local api = {}
	function api:SetText(text, fireCallback)
		textBox.Text = tostring(text or "")
		if fireCallback then
			safeCallback(config.Callback, textBox.Text, false)
		end
	end
	function api:GetText()
		return textBox.Text
	end
	function api:Focus()
		textBox:CaptureFocus()
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = config.Text or "Input",
		Description = config.Description,
		Keywords = function()
			return {
				config.SearchKeywords,
				config.Placeholder,
				textBox.Text,
			}
		end,
	})
	registerConfigComponent(self, maid, "Input", config, function()
		return textBox.Text
	end, function(savedValue)
		api:SetText(tostring(savedValue or ""), true)
	end)
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateLabel(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local maid = createComponentMaid(self._window, self)
	local row = create("Frame", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = self._content,
	})
	row:SetAttribute("RestTransparency", 1)
	row:SetAttribute("RestColor", Theme.CardHover)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = row,
	})

	local label = makeTextLabel(row, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = config.Bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		Text = config.Text or "Label",
		TextColor3 = config.Color or Theme.Subtext,
		TextXAlignment = config.Alignment or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = config.TextSize or 13,
		TextWrapped = true,
		ZIndex = 10,
	})

	local api = {}
	function api:SetText(text)
		label.Text = tostring(text)
	end
	function api:SetColor(color)
		label.TextColor3 = color
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = function()
			return label.Text
		end,
		Keywords = config.SearchKeywords,
	})
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateParagraph(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Content")
	local maid = createComponentMaid(self._window, self)
	local row = create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = self._content,
	})
	addCorner(row, RADIUS_MD)
	row:SetAttribute("RestTransparency", 0)
	row:SetAttribute("RestColor", Theme.PanelAlt)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = row,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = row,
	})

	local title = nil
	if config.Title then
		title = makeTextLabel(row, {
			Size = UDim2.new(1, 0, 0, 20),
			Font = Enum.Font.GothamBold,
			Text = tostring(config.Title),
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			LayoutOrder = 1,
			ZIndex = 10,
		})
	end

	local content = makeTextLabel(row, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Enum.Font.Gotham,
		Text = tostring(config.Content or config.Text or ""),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = 13,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 10,
	})

	local api = {}
	function api:SetTitle(text)
		if title then
			title.Text = tostring(text)
		end
	end
	function api:SetContent(text)
		content.Text = tostring(text)
	end
	function api:SetVisible(visible)
		row.Visible = visible == true
	end
	registerComponentSearch(self, maid, row, {
		Title = function()
			return title and title.Text or content.Text
		end,
		Description = function()
			return title and content.Text or nil
		end,
		Keywords = config.SearchKeywords,
	})
	return attachComponentLifecycle(api, maid, row)
end

function SectionMethods:CreateKeybindPicker(config)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The section or window has already been destroyed."
	)
	config = normalizeConfig(config, "Text")
	local window = self._window
	local maid = createComponentMaid(window, self)
	local isNarrow = self._tab and self._tab._isSettings == true
	local hasDesc = config.Description ~= nil and tostring(config.Description) ~= ""
	local row = createEncoreRow(self, nil)
	local listening = false
	local bindToWindow = config.BindToWindow ~= false
	local value

	if config.Default ~= nil then
		value = normalizeKeyCode(config.Default)
	elseif bindToWindow then
		value = window:GetKeybind()
	else
		value = nil
	end

	create("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = row,
	})

	local textColumn = create("Frame", {
		Name = "TextColumn",
		Size = isNarrow and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -138, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = row,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = textColumn,
	})

	makeTextLabel(textColumn, {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 20),
		Font = Enum.Font.GothamMedium,
		Text = config.Text or "Menu shortcut",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 1,
		ZIndex = 10,
	})

	if hasDesc then
		makeTextLabel(textColumn, {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Enum.Font.Gotham,
			Text = tostring(config.Description),
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextSize = 12,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 10,
		})
	end

	if isNarrow then
		create("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = row,
		})
		textColumn.LayoutOrder = 1
	end

	-- Compact, proportional dark keycap pill with dead-center key label
	local pickerButton = makeTextButton(row, {
		Name = "Keycap",
		AnchorPoint = isNarrow and Vector2.zero or Vector2.new(1, 0.5),
		Position = isNarrow and UDim2.fromOffset(0, 0) or UDim2.new(1, 0, 0.5, 0),
		Size = isNarrow and UDim2.new(1, 0, 0, 32) or UDim2.fromOffset(0, 30),
		AutomaticSize = isNarrow and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Input,
		Text = "",
		LayoutOrder = 2,
		ZIndex = 11,
	})
	if not isNarrow then
		create("UISizeConstraint", {
			MinSize = Vector2.new(44, 30),
			MaxSize = Vector2.new(128, 30),
			Parent = pickerButton,
		})
	end
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = pickerButton,
	})
	addCorner(pickerButton, RADIUS_MD)
	local pickerStroke = addStroke(pickerButton, Theme.Stroke, 0.35, 1)

	local pickerLabel = makeTextLabel(pickerButton, {
		Name = "KeyLabel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = isNarrow and UDim2.fromScale(1, 1) or UDim2.new(0, 0, 1, 0),
		AutomaticSize = isNarrow and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		Font = Enum.Font.GothamBold,
		Text = "",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})

	local api = {}

	local function render()
		if listening then
			pickerLabel.Text = "Press key..."
			playTween(pickerLabel, FAST_TWEEN_INFO, { TextColor3 = Theme.AccentHover })
			playTween(pickerButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
			playTween(pickerStroke, FAST_TWEEN_INFO, {
				Color = Theme.Accent,
				Transparency = 0.15,
			})
		else
			pickerLabel.Text = getKeyCodeDisplayName(value)
			playTween(pickerLabel, FAST_TWEEN_INFO, {
				TextColor3 = value and Theme.Text or Theme.Subtext,
			})
			playTween(pickerButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
			playTween(pickerStroke, FAST_TWEEN_INFO, {
				Color = Theme.Stroke,
				Transparency = 0.35,
			})
		end
	end

	local function stopListening()
		if not listening then
			return
		end
		listening = false
		if window._activeKeybindPicker == api then
			window._activeKeybindPicker = nil
		end
		render()
	end

	local function setValue(newValue, fireCallback)
		newValue = normalizeKeyCode(newValue)
		value = newValue

		if bindToWindow then
			window:SetKeybind(newValue)
		else
			render()
		end

		if fireCallback ~= false then
			safeCallback(config.Callback, value)
		end
	end

	function api:BeginListening()
		if window._activeKeybindPicker and window._activeKeybindPicker ~= api then
			window._activeKeybindPicker:CancelListening()
		end
		listening = true
		window._activeKeybindPicker = api
		render()
	end

	function api:CancelListening()
		stopListening()
	end

	function api:SetKeybind(newValue, fireCallback)
		stopListening()
		setValue(newValue, fireCallback)
	end

	function api:GetKeybind()
		return value
	end

	function api:SetVisible(visible)
		row.Visible = visible == true
	end

	maid:Give(row.MouseEnter:Connect(function()
		playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
	end))
	maid:Give(row.MouseLeave:Connect(function()
		if not listening then
			playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
		end
	end))

	maid:Give(pickerButton.MouseEnter:Connect(function()
		if not listening then
			playTween(pickerButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
			playTween(pickerStroke, FAST_TWEEN_INFO, { Transparency = 0.18 })
		end
	end))
	maid:Give(pickerButton.MouseLeave:Connect(function()
		if not listening then
			playTween(pickerButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
			playTween(pickerStroke, FAST_TWEEN_INFO, { Transparency = 0.35 })
		end
	end))
	maid:Give(pickerButton.MouseButton1Click:Connect(function()
		if listening then
			stopListening()
		else
			api:BeginListening()
		end
	end))

	maid:Give(UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then
			return
		end

		if listening then
			window._capturedKeybindInput = input
			local capturedInput = input
			local clearCaptureTaskId
			clearCaptureTaskId = maid:Give(task.defer(function()
				maid:Forget(clearCaptureTaskId)
				if window._capturedKeybindInput == capturedInput then
					window._capturedKeybindInput = nil
				end
			end))

			local capturedKey = input.KeyCode
			if capturedKey == Enum.KeyCode.Backspace or capturedKey == Enum.KeyCode.Delete then
				capturedKey = nil
			end

			stopListening()
			setValue(capturedKey, true)
			return
		end

		if
			type(config.Pressed) == "function"
			and value ~= nil
			and input.KeyCode == value
			and not gameProcessedEvent
			and window._activeKeybindPicker == nil
			and UserInputService:GetFocusedTextBox() == nil
		then
			safeCallback(config.Pressed, value)
		end
	end))

	local listenerToken = {}
	window._keybindListeners[listenerToken] = function(newKeybind)
		if bindToWindow then
			value = newKeybind
			render()
		end
	end

	maid:Give(function()
		window._keybindListeners[listenerToken] = nil
		if window._activeKeybindPicker == api then
			window._activeKeybindPicker = nil
		end
		if window._settingsKeybindPicker == api then
			window._settingsKeybindPicker = nil
		end
	end)

	if bindToWindow and config.Default ~= nil then
		window:SetKeybind(value)
	else
		render()
	end

	registerComponentSearch(self, maid, row, {
		Title = config.Text or "Menu shortcut",
		Description = config.Description,
		Keywords = function()
			return {
				config.SearchKeywords,
				getKeyCodeDisplayName(value),
				"keybind shortcut hotkey",
			}
		end,
	})
	registerConfigComponent(self, maid, "Keybind", config, function()
		return value and value.Name or false
	end, function(savedValue)
		if savedValue == false or savedValue == "" then
			api:SetValue(nil, true)
		else
			local resolvedKey = normalizeKeyCode(savedValue)
			if resolvedKey then
				api:SetValue(resolvedKey, true)
			end
		end
	end)
	return attachComponentLifecycle(api, maid, row, stopListening)
end

local TabMethods = {}
TabMethods.__index = TabMethods

function TabMethods:Select()
	self._window:SelectTab(self)
end

function TabMethods:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	local sections = table.clone(self._sections)
	for _, section in ipairs(sections) do
		section:Destroy()
	end

	local window = self._window
	for index, tab in ipairs(window._tabs) do
		if tab == self then
			table.remove(window._tabs, index)
			break
		end
	end

	local wasCurrent = window._currentTab == self
	if wasCurrent then
		window._currentTab = nil
	end

	if window._settingsTab == self then
		window._settingsTab = nil
		window._settingsKeybindPicker = nil
	end

	self._maid:Cleanup()

	if wasCurrent then
		for _, candidate in ipairs(window._tabs) do
			if not candidate._destroyed and not candidate._isSettings then
				window:SelectTab(candidate)
				return
			end
		end
		for _, candidate in ipairs(window._tabs) do
			if not candidate._destroyed then
				window:SelectTab(candidate)
				return
			end
		end
		window._currentTabLabel.Text = ""
	end
end

function TabMethods:CreateSection(nameOrConfig, options)
	assert(
		not self._destroyed and not self._window._destroyed,
		"[SpotifyUI] The tab or window has already been destroyed."
	)
	local sectionName = ""
	local collapsible = true
	local initialCollapsed = false

	if type(nameOrConfig) == "table" then
		sectionName = nameOrConfig.Name or nameOrConfig.Title or nameOrConfig.Text or ""
		if nameOrConfig.Collapsible == false then
			collapsible = false
		end
		initialCollapsed = nameOrConfig.Collapsed == true
	else
		sectionName = nameOrConfig and tostring(nameOrConfig) or ""
		if type(options) == "table" then
			if options.Collapsible == false then
				collapsible = false
			end
			initialCollapsed = options.Collapsed == true
		end
	end
	local hasTitle = sectionName ~= ""
	if not hasTitle then
		collapsible = false
	end

	local hasPreviousSection = #self._sections > 0
	local sectionFrame = create("Frame", {
		Name = "Section",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 6,
		Parent = self._scroll,
	})

	local padding = create("UIPadding", {
		PaddingTop = UDim.new(0, hasPreviousSection and 8 or 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 0),
		PaddingRight = UDim.new(0, 0),
		Parent = sectionFrame,
	})

	local layout = create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = sectionFrame,
	})

	if hasPreviousSection then
		create("Frame", {
			Name = "SectionDivider",
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundColor3 = Theme.Divider,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			LayoutOrder = -2,
			ZIndex = 7,
			Parent = sectionFrame,
		})
	end

	local headerMaid = Maid.new()
	local headerButton = nil
	local chevronIcon = nil

	if hasTitle then
		if collapsible then
			headerButton = makeTextButton(sectionFrame, {
				Name = "SectionHeader",
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 1,
				Text = "",
				LayoutOrder = -1,
				ZIndex = 8,
			})
			addCorner(headerButton, RADIUS_MD)
			makeTextLabel(headerButton, {
				Name = "SectionTitle",
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -44, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = tostring(sectionName),
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 15,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 9,
			})
			chevronIcon = makeIcon(headerButton, {
				Icon = "chevron-down",
				InstanceName = "SectionChevron",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(15, 15),
				Color = Theme.Subtext,
				ZIndex = 9,
			})
		else
			local titleHolder = create("Frame", {
				Name = "SectionHeader",
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				ZIndex = 8,
				Parent = sectionFrame,
			})
			makeTextLabel(titleHolder, {
				Name = "SectionTitle",
				Position = UDim2.fromOffset(12, 2),
				Size = UDim2.new(1, -24, 0, 20),
				Font = Enum.Font.GothamBold,
				Text = tostring(sectionName),
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 15,
				ZIndex = 8,
			})
		end
	end

	local contentContainer = create("Frame", {
		Name = "SectionContent",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = sectionFrame,
	})
	local contentLayout = create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = contentContainer,
	})

	local section = setmetatable({
		_window = self._window,
		_name = tostring(sectionName),
		_tab = self,
		_frame = sectionFrame,
		_content = contentContainer,
		_contentLayout = contentLayout,
		_padding = padding,
		_layout = layout,
		_chevron = chevronIcon,
		_headerMaid = headerMaid,
		_collapsible = collapsible,
		_collapsed = false,
		_collapseTween = nil,
		_collapseConnection = nil,
		_componentMaids = {},
		_destroyed = false,
	}, SectionMethods)

	if headerButton and chevronIcon then
		headerMaid:Give(headerButton.MouseEnter:Connect(function()
			playTween(headerButton, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
			setIconColor(chevronIcon, Theme.Text, FAST_TWEEN_INFO)
		end))
		headerMaid:Give(headerButton.MouseLeave:Connect(function()
			playTween(headerButton, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
			setIconColor(chevronIcon, Theme.Subtext, FAST_TWEEN_INFO)
		end))
		headerMaid:Give(headerButton.MouseButton1Click:Connect(function()
			section:ToggleCollapsed()
		end))
		if initialCollapsed then
			section:SetCollapsed(true, true)
		end
	end

	table.insert(self._sections, section)
	return section
end

function TabMethods:_getDefaultSection()
	if not self._defaultSection then
		self._defaultSection = self:CreateSection(nil)
	end
	return self._defaultSection
end

for _, methodName in ipairs({
	"CreateButton",
	"CreateToggle",
	"CreateSlider",
	"CreateDropdown",
	"CreateInput",
	"CreateLabel",
	"CreateParagraph",
	"CreateKeybindPicker",
}) do
	TabMethods[methodName] = function(self, config)
		return self:_getDefaultSection()[methodName](self:_getDefaultSection(), config)
	end
end

local function normalizeSearchText(value)
	local text = string.lower(tostring(value or ""))
	local replacements = {
		["á"] = "a",
		["à"] = "a",
		["â"] = "a",
		["ã"] = "a",
		["ä"] = "a",
		["é"] = "e",
		["è"] = "e",
		["ê"] = "e",
		["ë"] = "e",
		["í"] = "i",
		["ì"] = "i",
		["î"] = "i",
		["ï"] = "i",
		["ó"] = "o",
		["ò"] = "o",
		["ô"] = "o",
		["õ"] = "o",
		["ö"] = "o",
		["ú"] = "u",
		["ù"] = "u",
		["û"] = "u",
		["ü"] = "u",
		["ç"] = "c",
	}
	for accented, plain in pairs(replacements) do
		text = string.gsub(text, accented, plain)
	end
	text = string.gsub(text, "[%c%p]", " ")
	text = string.gsub(text, "%s+", " ")
	return string.gsub(text, "^%s*(.-)%s*$", "%1")
end

local function resolveSearchMetadata(value)
	if type(value) == "function" then
		local ok, result = pcall(value)
		if not ok then
			return ""
		end
		return resolveSearchMetadata(result)
	elseif type(value) == "table" then
		local parts = {}
		for _, item in pairs(value) do
			local resolved = resolveSearchMetadata(item)
			if resolved ~= "" then
				table.insert(parts, resolved)
			end
		end
		return table.concat(parts, " ")
	elseif value == nil then
		return ""
	end
	return tostring(value)
end

local WindowMethods = {}
WindowMethods.__index = WindowMethods

local SearchController = {}
SearchController.__index = SearchController

function SearchController.new(window, references, config)
	local self = setmetatable({
		_window = window,
		_maid = Maid.new(),
		_container = references.Container,
		_stroke = references.Stroke,
		_icon = references.Icon,
		_input = references.Input,
		_clearButton = references.ClearButton,
		_clearIcon = references.ClearIcon,
		_enabled = config.ShowSearch ~= false,
		_query = "",
		_focused = false,
		_updatingInput = false,
		_entries = {},
		_entryCounter = 0,
	}, SearchController)

	self._container.Visible = self._enabled
	window._searchEnabled = self._enabled

	self._maid:Give(self._container.MouseEnter:Connect(function()
		if not self._focused then
			playTween(self._container, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
			playTween(self._stroke, FAST_TWEEN_INFO, { Color = Theme.Stroke, Transparency = 0.25 })
			setIconColor(self._icon, Theme.Text, FAST_TWEEN_INFO)
		end
	end))
	self._maid:Give(self._container.MouseLeave:Connect(function()
		if not self._focused then
			playTween(self._container, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
			playTween(self._stroke, FAST_TWEEN_INFO, { Color = Theme.Stroke, Transparency = 0.72 })
			setIconColor(self._icon, Theme.Subtext, FAST_TWEEN_INFO)
		end
	end))

	self._maid:Give(self._input:GetPropertyChangedSignal("Text"):Connect(function()
		if self._updatingInput then
			return
		end
		self._query = self._input.Text
		window:_renderSearchResultsInternal(self._query)
	end))

	self._maid:Give(self._input.Focused:Connect(function()
		self._focused = true
		playTween(self._container, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
		playTween(self._stroke, FAST_TWEEN_INFO, {
			Color = Theme.Text,
			Transparency = 0.12,
		})
		setIconColor(self._icon, Theme.Text, FAST_TWEEN_INFO)
		window:_renderSearchResultsInternal(self._query)
	end))

	self._maid:Give(self._input.FocusLost:Connect(function(enterPressed)
		self._focused = false
		playTween(self._container, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
		playTween(self._stroke, FAST_TWEEN_INFO, {
			Color = Theme.Stroke,
			Transparency = 0.72,
		})
		setIconColor(self._icon, Theme.Subtext, FAST_TWEEN_INFO)
		if enterPressed and window._searchResultCache and window._searchResultCache[1] then
			window:_activateSearchResult(window._searchResultCache[1])
		end
	end))

	self._maid:Give(self._clearButton.MouseButton1Click:Connect(function()
		self:SetQuery("")
		self:Focus()
	end))
	self._maid:Give(self._clearButton.MouseEnter:Connect(function()
		setIconColor(self._clearIcon, Theme.Text, FAST_TWEEN_INFO)
	end))
	self._maid:Give(self._clearButton.MouseLeave:Connect(function()
		setIconColor(self._clearIcon, Theme.Subtext, FAST_TWEEN_INFO)
	end))

	return self
end

function SearchController:Register(entry)
	assert(type(entry) == "table", "SearchController:Register expects a table.")
	self._entryCounter += 1
	local entryId = self._entryCounter
	entry.Id = entryId
	self._entries[entryId] = entry

	local registered = true
	return function()
		if registered then
			registered = false
			self._entries[entryId] = nil
		end
	end
end

function SearchController:GetEntries()
	return self._entries
end

function SearchController:SetQuery(query)
	if not self._window or self._window._destroyed then
		return
	end
	local nextQuery = tostring(query or "")
	self._query = nextQuery
	if self._input.Text ~= nextQuery then
		self._updatingInput = true
		self._input.Text = nextQuery
		self._updatingInput = false
	end
	self._window:_renderSearchResultsInternal(nextQuery)
end

function SearchController:GetQuery()
	return self._query
end

function SearchController:Focus()
	if self._enabled and self._input then
		self._input:CaptureFocus()
	end
end

function SearchController:Close()
	if self._input then
		self._input:ReleaseFocus()
	end
	if self._window and not self._window._destroyed then
		self._window:_clearSearchResultsInternal()
	end
end

function SearchController:SetVisible(visible)
	self._enabled = visible == true
	self._window._searchEnabled = self._enabled
	self._container.Visible = self._enabled
	if not self._enabled then
		self:Close()
	end
end

function SearchController:Resize(width, offset)
	local horizontalOffset = offset or 0
	if self._window._searchGroup then
		local groupWidth = width + 44
		self._window._searchGroup.Position = UDim2.new(0.5, horizontalOffset, 0.5, 0)
		self._window._searchGroup.Size = UDim2.fromOffset(groupWidth, SEARCH_BAR_HEIGHT)
		self._container.Position = UDim2.new(0, 44, 0.5, 0)
		self._container.Size = UDim2.fromOffset(width, SEARCH_BAR_HEIGHT)
		local results = self._window._searchResults
		results.Position = UDim2.new(0.5, horizontalOffset + 22, 0, TOPBAR_HEIGHT - 2)
		results.Size = UDim2.new(0, width, 0, results.Visible and results.Size.Y.Offset or 0)
	else
		self._container.Position = UDim2.new(0.5, horizontalOffset, 0.5, 0)
		self._container.Size = UDim2.fromOffset(width, SEARCH_BAR_HEIGHT)
		local results = self._window._searchResults
		results.Position = UDim2.new(0.5, horizontalOffset, 0, TOPBAR_HEIGHT - 2)
		results.Size = UDim2.new(0, width, 0, results.Visible and results.Size.Y.Offset or 0)
	end
end

function SearchController:Destroy()
	if self._maid then
		self._maid:Cleanup()
	end
	table.clear(self._entries)
	self._maid = nil
	self._window = nil
end

local LoadingController = {}
LoadingController.__index = LoadingController

local function normalizeLoadingStages(stages)
	if type(stages) ~= "table" or #stages == 0 then
		return DEFAULT_LOADING_STAGES
	end

	local normalized = {}
	local previousProgress = 0
	for _, stage in ipairs(stages) do
		if type(stage) == "table" then
			local progress = math.clamp(tonumber(stage.Progress) or previousProgress, previousProgress, 1)
			table.insert(normalized, {
				Progress = progress,
				Text = tostring(stage.Text or stage.Status or "Loading"),
			})
			previousProgress = progress
		end
	end

	if #normalized == 0 then
		return DEFAULT_LOADING_STAGES
	end
	if normalized[#normalized].Progress < 1 then
		table.insert(normalized, { Progress = 1, Text = "Ready" })
	end
	return normalized
end

function LoadingController.new(window, screenGui, config)
	local defaultTitle = tostring(config.LoadingTitle or config.Title or "Spotify UI")
	local defaultSubtitle = tostring(
		config.LoadingSubtitle ~= nil and config.LoadingSubtitle
			or (config.Subtitle ~= nil and config.Subtitle or "Modern Roblox interface")
	)
	local defaultText = tostring(config.LoadingText or "Preparing your interface")
	local defaultIcon = tostring(config.LoadingIcon or "loader-circle")

	local self = setmetatable({
		_window = window,
		_maid = Maid.new(),
		_animationMaid = Maid.new(),
		_enabled = config.ShowLoading ~= false,
		_running = false,
		_finishing = false,
		_destroyed = false,
		_progress = 0,
		_title = defaultTitle,
		_subtitle = defaultSubtitle,
		_defaultText = defaultText,
		_iconName = defaultIcon,
		_accentColor = config.LoadingColor or Theme.AccentHover,
		_duration = math.max(tonumber(config.LoadingDuration) or DEFAULT_LOADING_DURATION, 0.35),
		_stages = normalizeLoadingStages(config.LoadingStages),
		_onComplete = config.LoadingCallback,
		_animateWindow = config.AnimateOnStart ~= false,
	}, LoadingController)

	local accentColor = self._accentColor
	local backdropTransparency = math.clamp(tonumber(config.LoadingBackdropTransparency) or 1, 0, 1)
	local overlay = create("Frame", {
		Name = "LoadingScreen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = config.LoadingBackdropColor or Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = backdropTransparency,
		BorderSizePixel = 0,
		Visible = false,
		Active = config.LoadingBlockInput ~= false,
		ZIndex = 300,
		Parent = screenGui,
	})
	self._maid:Give(overlay)

	-- Authentic Spotify Encore Splash Card (exact 364x158 footprint, crisp #121212 surface)
	local card = create("CanvasGroup", {
		Name = "LoadingCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.84, 0, 0, LOADING_CARD_HEIGHT),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 302,
		Parent = overlay,
	})
	addCorner(card, RADIUS_LG)
	local cardStroke = addStroke(card, Theme.Outline, 0.15, 1)
	create("UISizeConstraint", {
		MinSize = Vector2.new(280, LOADING_CARD_HEIGHT),
		MaxSize = Vector2.new(LOADING_CARD_WIDTH, LOADING_CARD_HEIGHT),
		Parent = card,
	})
	local cardScale = create("UIScale", {
		Scale = 0.95,
		Parent = card,
	})

	-- Subtle neutral top ambient sheen matching the main Encore window
	local cardWash = create("Frame", {
		Name = "AmbientWash",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 88),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 303,
		Parent = card,
	})
	addCorner(cardWash, RADIUS_LG)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 44)),
			ColorSequenceKeypoint.new(1, Theme.Panel),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.68),
			NumberSequenceKeypoint.new(0.7, 0.92),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
		Parent = cardWash,
	})

	-- Refined circular dark emblem with vibrant Spotify green spinning icon
	local iconBadge = create("Frame", {
		Name = "IconBadge",
		Position = UDim2.fromOffset(20, 20),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Color3.fromRGB(28, 28, 28),
		BorderSizePixel = 0,
		ZIndex = 304,
		Parent = card,
	})
	addCorner(iconBadge, RADIUS_PILL)
	addStroke(iconBadge, Color3.fromRGB(48, 48, 48), 0.25, 1)

	local loadingIcon = makeIcon(iconBadge, {
		Icon = defaultIcon,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		Color = accentColor,
		ZIndex = 305,
	})

	local titleLabel = makeTextLabel(card, {
		Name = "LoadingTitle",
		Position = UDim2.fromOffset(76, 21),
		Size = UDim2.new(1, -96, 0, 22),
		Font = Enum.Font.GothamBold,
		Text = defaultTitle,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 17,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 304,
	})
	local subtitleLabel = makeTextLabel(card, {
		Name = "LoadingSubtitle",
		Position = UDim2.fromOffset(76, 44),
		Size = UDim2.new(1, -96, 0, 17),
		Font = Enum.Font.Gotham,
		Text = defaultSubtitle,
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 304,
	})

	create("Frame", {
		Name = "Divider",
		Position = UDim2.fromOffset(20, 82),
		Size = UDim2.new(1, -40, 0, 1),
		BackgroundColor3 = Theme.Divider,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 304,
		Parent = card,
	})

	local statusLabel = makeTextLabel(card, {
		Name = "Status",
		Position = UDim2.fromOffset(20, 96),
		Size = UDim2.new(1, -92, 0, 18),
		Font = Enum.Font.GothamMedium,
		Text = defaultText,
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 304,
	})
	local percentageLabel = makeTextLabel(card, {
		Name = "Percentage",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 96),
		Size = UDim2.fromOffset(52, 18),
		Font = Enum.Font.GothamBold,
		Text = "0%",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 12,
		ZIndex = 304,
	})

	local track = create("Frame", {
		Name = "ProgressTrack",
		Position = UDim2.fromOffset(20, 124),
		Size = UDim2.new(1, -40, 0, 4),
		BackgroundColor3 = Color3.fromRGB(56, 56, 56),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 304,
		Parent = card,
	})
	addCorner(track, RADIUS_PILL)

	local fill = create("Frame", {
		Name = "ProgressFill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = accentColor,
		BorderSizePixel = 0,
		ZIndex = 305,
		Parent = track,
	})
	addCorner(fill, RADIUS_PILL)

	local progressKnob = create("Frame", {
		Name = "ProgressKnob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 306,
		Parent = track,
	})
	addCorner(progressKnob, RADIUS_PILL)

	local progressValue = create("NumberValue", {
		Name = "LoadingProgress",
		Value = 0,
	})
	self._maid:Give(progressValue)
	self._maid:Give(progressValue:GetPropertyChangedSignal("Value"):Connect(function()
		local progress = math.clamp(progressValue.Value, 0, 1)
		self._progress = progress
		fill.Size = UDim2.fromScale(progress, 1)
		progressKnob.Position = UDim2.fromScale(progress, 0.5)
		progressKnob.Visible = progress > 0.015 and progress < 0.995
		percentageLabel.Text = string.format("%d%%", math.floor(progress * 100 + 0.5))
	end))

	self._overlay = overlay
	self._card = card
	self._cardStroke = cardStroke
	self._cardScale = cardScale
	self._iconBadge = iconBadge
	self._icon = loadingIcon
	self._titleLabel = titleLabel
	self._subtitleLabel = subtitleLabel
	self._statusLabel = statusLabel
	self._percentageLabel = percentageLabel
	self._progressValue = progressValue
	self._fill = fill
	return self
end

function LoadingController:IsEnabled()
	return self._enabled == true
end

function LoadingController:SetEnabled(enabled)
	self._enabled = enabled == true
	return self
end

function LoadingController:IsRunning()
	return self._running == true and not self._destroyed
end

function LoadingController:GetProgress()
	return self._progress or 0
end

function LoadingController:SetTitle(title)
	self._title = tostring(title or "Spotify UI")
	if self._titleLabel then
		self._titleLabel.Text = self._title
	end
	return self
end

function LoadingController:SetSubtitle(subtitle)
	self._subtitle = tostring(subtitle or "")
	if self._subtitleLabel then
		self._subtitleLabel.Text = self._subtitle
		self._subtitleLabel.Visible = self._subtitle ~= ""
	end
	return self
end

function LoadingController:SetDefaultText(text)
	self._defaultText = tostring(text or "Preparing your interface")
	if self._statusLabel and not self._running then
		self._statusLabel.Text = self._defaultText
	end
	return self
end

function LoadingController:SetDuration(duration)
	self._duration = math.clamp(tonumber(duration) or DEFAULT_LOADING_DURATION, 0.35, 15)
	return self
end

function LoadingController:SetIcon(iconName)
	local nextName = tostring(iconName or "loader-circle")
	if nextName == "" then
		nextName = "loader-circle"
	end
	self._iconName = nextName
	if self._iconBadge and self._iconBadge.Parent then
		if self._icon then
			self._icon:Destroy()
		end
		self._icon = makeIcon(self._iconBadge, {
			Icon = nextName,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			Color = self._accentColor,
			ZIndex = 305,
		})
	end
	return self
end

function LoadingController:SetStatus(text)
	if self._statusLabel then
		self._statusLabel.Text = tostring(text or "Loading")
	end
	return self
end

function LoadingController:SetProgress(progress, status)
	if self._destroyed then
		return self
	end
	if status ~= nil then
		self:SetStatus(status)
	end
	local normalized = math.clamp(tonumber(progress) or 0, 0, 1)
	if self._progressValue then
		self._progressValue.Value = normalized
	else
		self._progress = normalized
	end
	return self
end

function LoadingController:_cancelActiveTween()
	if self._activeProgressTween then
		self._activeProgressTween:Cancel()
		self._activeProgressTween = nil
	end
end

function LoadingController:_tweenProgress(target, duration)
	self:_cancelActiveTween()
	if not self._progressValue then
		return false
	end
	local tween =
		playTween(self._progressValue, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Value = math.clamp(target, 0, 1),
		})
	self._activeProgressTween = tween
	local playbackState = tween.Completed:Wait()
	if self._activeProgressTween == tween then
		self._activeProgressTween = nil
	end
	return playbackState ~= Enum.PlaybackState.Cancelled
end

function LoadingController:Play(forcePreview)
	if self._destroyed or self._running then
		return self
	end
	if not self._enabled and forcePreview ~= true then
		self._window:SetVisible(true, not self._animateWindow)
		return self
	end

	self._window:SetVisible(false, true)
	self._running = true
	self._finishing = false
	self:SetProgress(0, self._defaultText)
	self._overlay.Visible = true
	self._card.GroupTransparency = 1
	self._cardScale.Scale = 0.95
	if self._cardStroke then
		self._cardStroke.Transparency = 1
	end
	playTween(self._card, POP_TWEEN_INFO, { GroupTransparency = 0 })
	playTween(self._cardScale, POP_TWEEN_INFO, { Scale = 1 })
	if self._cardStroke then
		playTween(self._cardStroke, POP_TWEEN_INFO, { Transparency = 0.15 })
	end

	self._animationMaid:Cleanup()
	self._animationMaid = Maid.new()
	self._animationMaid:Give(RunService.RenderStepped:Connect(function(deltaTime)
		if self._icon and self._icon.Parent then
			self._icon.Rotation = (self._icon.Rotation + deltaTime * 210) % 360
		end
	end))

	task.spawn(function()
		local previousProgress = 0
		for index, stage in ipairs(self._stages) do
			if self._destroyed or not self._running then
				return
			end
			local statusText = index == 1 and self._defaultText or stage.Text
			self:SetStatus(statusText)
			local distance = math.max(stage.Progress - previousProgress, 0.01)
			local stageDuration = math.max(self._duration * distance, 0.08)
			if not self:_tweenProgress(stage.Progress, stageDuration) then
				return
			end
			previousProgress = stage.Progress
			task.wait(0.03)
		end
		if not self._destroyed and self._running then
			self:Finish(false)
		end
	end)
	return self
end

function LoadingController:Finish(instant)
	if self._destroyed or self._finishing then
		return self
	end
	if not self._overlay then
		self._window:SetVisible(true, instant == true or not self._animateWindow)
		return self
	end

	self._finishing = true
	self._running = false
	self:_cancelActiveTween()
	self:SetProgress(1, "Ready")

	local function complete()
		if self._destroyed then
			return
		end
		self._overlay.Visible = false
		self._card.GroupTransparency = 1
		self._animationMaid:Cleanup()
		self._finishing = false
		self._window:SetVisible(true, instant == true or not self._animateWindow)
		safeCallback(self._onComplete, self._window)
	end

	if instant == true or not self._window._animationsEnabled then
		complete()
		return self
	end

	local cardTween = playTween(self._card, CLOSE_TWEEN_INFO, {
		GroupTransparency = 1,
	})
	playTween(self._cardScale, CLOSE_TWEEN_INFO, {
		Scale = 0.95,
	})
	if self._cardStroke then
		playTween(self._cardStroke, CLOSE_TWEEN_INFO, {
			Transparency = 1,
		})
	end
	local connection
	connection = cardTween.Completed:Connect(function()
		if connection then
			connection:Disconnect()
		end
		complete()
	end)
	self._maid:Give(connection)
	return self
end

function LoadingController:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._running = false
	self:_cancelActiveTween()
	self._animationMaid:Cleanup()
	self._maid:Cleanup()
	self._window = nil
end

function WindowMethods:_clearSearchResultsInternal()
	if self._searchResultsMaid then
		self._searchResultsMaid:Cleanup()
	end
	self._searchResultsMaid = Maid.new()

	if self._searchResultsList then
		for _, child in ipairs(self._searchResultsList:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	self._searchResultCache = {}
	if self._searchResults then
		self._searchResults.Visible = false
		self._searchResults.Size = UDim2.new(0, self._searchBarWidth or 340, 0, 0)
	end
end

function WindowMethods:_collectSearchResults(query)
	local normalizedQuery = normalizeSearchText(query)
	if normalizedQuery == "" then
		return {}
	end

	local queryTokens = {}
	for token in string.gmatch(normalizedQuery, "%S+") do
		table.insert(queryTokens, token)
	end

	local results = {}
	local entries = self._searchController and self._searchController:GetEntries() or {}
	for _, entry in pairs(entries) do
		local tab = entry.Tab
		local section = entry.Section
		local root = entry.Root
		if tab and section and root and root.Parent and not tab._destroyed and not section._destroyed then
			local title = resolveSearchMetadata(entry.Title)
			local description = resolveSearchMetadata(entry.Description)
			local keywords = resolveSearchMetadata(entry.Keywords)
			local sectionName = section._name or ""
			local haystack = normalizeSearchText(table.concat({
				title,
				description,
				keywords,
				tab._name or "",
				sectionName,
			}, " "))

			local matches = true
			for _, token in ipairs(queryTokens) do
				if not string.find(haystack, token, 1, true) then
					matches = false
					break
				end
			end

			if matches then
				local normalizedTitle = normalizeSearchText(title)
				local score = 20
				if normalizedTitle == normalizedQuery then
					score = 120
				elseif string.sub(normalizedTitle, 1, #normalizedQuery) == normalizedQuery then
					score = 90
				elseif string.find(normalizedTitle, normalizedQuery, 1, true) then
					score = 70
				elseif string.find(normalizeSearchText(tab._name), normalizedQuery, 1, true) then
					score = 50
				elseif
					sectionName ~= "" and string.find(normalizeSearchText(sectionName), normalizedQuery, 1, true)
				then
					score = 42
				end

				table.insert(results, {
					Title = title ~= "" and title or "Untitled component",
					Description = description ~= "" and description or nil,
					Tab = tab,
					Section = section,
					Root = root,
					Score = score,
				})
			end
		end
	end

	table.sort(results, function(a, b)
		if a.Score == b.Score then
			return tostring(a.Title) < tostring(b.Title)
		end
		return a.Score > b.Score
	end)

	return results
end

function WindowMethods:_activateSearchResult(result)
	if self._destroyed or not result or not result.Tab or result.Tab._destroyed then
		return
	end

	if self._searchBox then
		self._searchBox:ReleaseFocus()
	end
	self:_clearSearchResults()

	if result.Tab._isSettings then
		self:SetSettingsPanelVisible(true)
	else
		self:SelectTab(result.Tab)
	end

	if result.Section and not result.Section._destroyed and result.Section:IsCollapsed() then
		result.Section:SetCollapsed(false, true)
	end

	task.defer(function()
		if self._destroyed or not result.Root or not result.Root.Parent then
			return
		end
		local scroll = result.Tab._scroll
		if scroll and scroll.Parent then
			local offset = result.Root.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y - 14
			scroll.CanvasPosition = Vector2.new(0, math.max(offset, 0))
		end

		if result.Root:IsA("Frame") then
			local restTransparency = result.Root:GetAttribute("RestTransparency")
			if restTransparency == nil then
				restTransparency = result.Root.BackgroundTransparency
			end
			local restColor = result.Root:GetAttribute("RestColor") or result.Root.BackgroundColor3

			playTween(result.Root, FAST_TWEEN_INFO, {
				BackgroundColor3 = Theme.CardPressed,
				BackgroundTransparency = 0,
			})
			local resetTaskId
			resetTaskId = self._maid:Give(task.delay(0.45, function()
				self._maid:Forget(resetTaskId)
				if not self._destroyed and result.Root.Parent then
					playTween(result.Root, TWEEN_INFO, {
						BackgroundColor3 = restColor,
						BackgroundTransparency = restTransparency,
					})
				end
			end))
		end
	end)
end

function WindowMethods:_renderSearchResultsInternal(query)
	if self._destroyed or not self._searchEnabled then
		return
	end

	self:_clearSearchResults()
	local normalizedQuery = normalizeSearchText(query)
	self._searchClearButton.Visible = normalizedQuery ~= ""
	if normalizedQuery == "" then
		return
	end

	local results = self:_collectSearchResults(normalizedQuery)
	self._searchResultCache = results
	local maximum = math.max(tonumber(self._maxSearchResults) or DEFAULT_SEARCH_RESULTS, 1)
	local visibleCount = math.min(#results, maximum)
	local rowHeight = 46
	local panelHeight = math.min(visibleCount * (rowHeight + 2) + 12, SEARCH_RESULTS_MAX_HEIGHT)

	if visibleCount == 0 then
		local empty = makeTextLabel(self._searchResultsList, {
			Name = "EmptySearch",
			Size = UDim2.new(1, -4, 0, 44),
			Font = Enum.Font.Gotham,
			Text = "No results for “" .. tostring(query) .. "”",
			TextColor3 = Theme.Subtext,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 77,
		})
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			Parent = empty,
		})
		panelHeight = 56
	else
		for index = 1, visibleCount do
			local result = results[index]
			local selectedResult = result
			local row = makeTextButton(self._searchResultsList, {
				Name = "SearchResult",
				Size = UDim2.new(1, -4, 0, rowHeight),
				BackgroundColor3 = Theme.PopoverHover,
				BackgroundTransparency = 1,
				Text = "",
				LayoutOrder = index,
				ZIndex = 77,
			})
			addCorner(row, RADIUS_SM)

			makeTextLabel(row, {
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -36, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = tostring(result.Title),
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 78,
			})
			local pathText = result.Tab._name
			if result.Section._name and result.Section._name ~= "" then
				pathText ..= "  ·  " .. result.Section._name
			end
			makeTextLabel(row, {
				Position = UDim2.fromOffset(10, 24),
				Size = UDim2.new(1, -36, 0, 16),
				Font = Enum.Font.Gotham,
				Text = pathText,
				TextColor3 = Theme.Subtext,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 78,
			})
			local chevron = makeIcon(row, {
				Icon = "chevron-right",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				Color = Theme.Muted,
				ZIndex = 78,
			})

			self._searchResultsMaid:Give(row.MouseEnter:Connect(function()
				playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
				setIconColor(chevron, Theme.Text, FAST_TWEEN_INFO)
			end))
			self._searchResultsMaid:Give(row.MouseLeave:Connect(function()
				playTween(row, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
				setIconColor(chevron, Theme.Muted, FAST_TWEEN_INFO)
			end))
			self._searchResultsMaid:Give(row.MouseButton1Click:Connect(function()
				self:_activateSearchResult(selectedResult)
			end))
		end
	end

	self._searchResults.Visible = true
	self._searchResults.Size = UDim2.new(0, self._searchBarWidth or 340, 0, panelHeight)
end

function WindowMethods:_clearSearchResults()
	self:_clearSearchResultsInternal()
end

function WindowMethods:_renderSearchResults(query)
	if self._searchController then
		self._searchController:SetQuery(query)
	else
		self:_renderSearchResultsInternal(query)
	end
end

function WindowMethods:GetSearchController()
	return self._searchController
end

function WindowMethods:SetSearchQuery(query)
	if not self._destroyed and self._searchController then
		self._searchController:SetQuery(query)
	end
	return self
end

function WindowMethods:GetSearchQuery()
	return self._searchController and self._searchController:GetQuery() or ""
end

function WindowMethods:FocusSearch()
	if not self._destroyed and self._searchController then
		self._searchController:Focus()
	end
	return self
end

function WindowMethods:SetSearchVisible(visible)
	if self._searchController then
		self._searchController:SetVisible(visible)
	end
	return self
end

function WindowMethods:SetKeybind(keyCode)
	local normalized = normalizeKeyCode(keyCode)
	if keyCode ~= nil and keyCode ~= false and keyCode ~= Enum.KeyCode.Unknown and normalized == nil then
		warn("[SpotifyUI] Invalid keybind:", keyCode)
		return self
	end

	self._keybind = normalized
	for _, listener in pairs(self._keybindListeners) do
		local ok, err = pcall(listener, normalized)
		if not ok then
			warn("[SpotifyUI] Keybind Picker update error:", err)
		end
	end

	return self
end

function WindowMethods:GetKeybind()
	return self._keybind
end

function WindowMethods:GetSettingsTab()
	return self._settingsTab
end

function WindowMethods:SetGameInfo(config)
	config = config or {}
	if config.Name ~= nil then
		local value = tostring(config.Name)
		for _, label in ipairs({ self._gameNameLabel, self._miniGameNameLabel, self._settingsGameNameLabel }) do
			if label then
				label.Text = value
			end
		end
	end
	if config.Creator ~= nil then
		local value = tostring(config.Creator)
		for _, label in ipairs({ self._gameCreatorLabel, self._miniGameCreatorLabel, self._settingsGameCreatorLabel }) do
			if label then
				label.Text = value
			end
		end
	end
	if config.Icon ~= nil then
		local value = tostring(config.Icon)
		for _, image in ipairs({ self._gameIcon, self._miniGameIcon, self._settingsGameIcon }) do
			if image then
				image.Image = value
			end
		end
	end
	return self
end

function WindowMethods:SetNowPlayingVisible(visible)
	self._nowPlayingVisible = visible == true
	self._nowPlaying.Visible = self._nowPlayingVisible
	self:_updateResponsiveScale()
	return self
end

function WindowMethods:GetSessionElapsed()
	return math.max(0, os.clock() - (self._sessionStartedAt or os.clock()))
end

function WindowMethods:ResetSessionTimer()
	self._sessionStartedAt = os.clock()
	self._sessionLastDisplayedSecond = -1
	self:_updateSessionTimer(0)
	return self
end

function WindowMethods:SetSessionTimerVisible(visible)
	self._sessionTimerVisible = visible == true
	if self._sessionTimerContainer then
		self._sessionTimerContainer.Visible = self._sessionTimerVisible
	end
	for _, item in ipairs({ self._miniSessionTrack, self._miniSessionElapsedLabel, self._miniSessionTotalLabel }) do
		if item then
			item.Visible = self._sessionTimerVisible
		end
	end
	self:_updateResponsiveScale()
	return self
end

function WindowMethods:SetSessionTimerDuration(secondsOrFalse)
	if secondsOrFalse == false or secondsOrFalse == nil then
		self._sessionTimerDuration = nil
	else
		self._sessionTimerDuration = math.max(tonumber(secondsOrFalse) or 3600, 1)
	end
	local totalText = self._sessionTimerDuration and formatElapsedTime(self._sessionTimerDuration) or "Live"
	if self._sessionTotalLabel then
		self._sessionTotalLabel.Text = totalText
	end
	if self._miniSessionTotalLabel then
		self._miniSessionTotalLabel.Text = totalText
	end
	self:_updateSessionTimer(self:GetSessionElapsed())
	return self
end

function WindowMethods:GetSessionTimerDuration()
	return self._sessionTimerDuration
end

function WindowMethods:SetAnimationsEnabled(enabled)
	self._animationsEnabled = enabled == true
	return self
end

function WindowMethods:AreAnimationsEnabled()
	return self._animationsEnabled == true
end

function WindowMethods:IsOwner()
	return isOwnerPlayer()
end

function WindowMethods:_updateSessionTimer(elapsed)
	if self._destroyed or not self._sessionTimerFill then
		return
	end

	local currentElapsed = math.max(0, tonumber(elapsed) or self:GetSessionElapsed())
	local duration = self._sessionTimerDuration
	local progress = duration and math.clamp(currentElapsed / duration, 0, 1) or 0

	self._sessionTimerFill.Size = UDim2.new(progress, 0, 1, 0)
	self._sessionTimerKnob.Position = UDim2.new(progress, 0, 0.5, 0)

	if self._miniSessionFill then
		self._miniSessionFill.Size = UDim2.new(progress, 0, 1, 0)
	end

	local displayedSecond = math.floor(currentElapsed)
	if displayedSecond ~= self._sessionLastDisplayedSecond then
		self._sessionLastDisplayedSecond = displayedSecond
		local formatted = formatElapsedTime(displayedSecond)
		self._sessionElapsedLabel.Text = formatted
		if self._miniSessionElapsedLabel then
			self._miniSessionElapsedLabel.Text = formatted
		end
	end
end

function WindowMethods:_clampToViewport(viewport, effectiveScale)
	local scaledSize = self._baseSize * effectiveScale
	local halfSize = scaledSize / 2
	local position = self._main.Position
	local center = Vector2.new(
		viewport.X * position.X.Scale + position.X.Offset,
		viewport.Y * position.Y.Scale + position.Y.Offset
	)

	local minimumX = math.min(halfSize.X + 6, viewport.X / 2)
	local maximumX = math.max(viewport.X - halfSize.X - 6, viewport.X / 2)
	local minimumY = math.min(halfSize.Y + 6, viewport.Y / 2)
	local maximumY = math.max(viewport.Y - halfSize.Y - 6, viewport.Y / 2)

	center = Vector2.new(math.clamp(center.X, minimumX, maximumX), math.clamp(center.Y, minimumY, maximumY))
	self._main.Position = UDim2.fromScale(center.X / math.max(viewport.X, 1), center.Y / math.max(viewport.Y, 1))
end

function WindowMethods:_clampMiniPlayer(viewport)
	if self._destroyed or not self._miniPlayer then
		return
	end

	local currentViewport = viewport
	if not currentViewport then
		local camera = Workspace.CurrentCamera
		currentViewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	end

	if not self._miniWasDragged then
		self._miniPlayer.AnchorPoint = Vector2.new(1, 1)
		self._miniPlayer.Position = UDim2.new(1, -MINI_PLAYER_MARGIN, 1, -MINI_PLAYER_MARGIN)
		return
	end

	local scale = self._miniEffectiveScale or 1
	local renderedSize = MINI_PLAYER_SIZE * scale
	local position = self._miniPlayer.Position
	local anchor = Vector2.new(
		currentViewport.X * position.X.Scale + position.X.Offset,
		currentViewport.Y * position.Y.Scale + position.Y.Offset
	)

	anchor = Vector2.new(
		math.clamp(anchor.X, renderedSize.X + 6, math.max(renderedSize.X + 6, currentViewport.X - 6)),
		math.clamp(anchor.Y, renderedSize.Y + 6, math.max(renderedSize.Y + 6, currentViewport.Y - 6))
	)

	self._miniPlayer.AnchorPoint = Vector2.new(1, 1)
	self._miniPlayer.Position =
		UDim2.fromScale(anchor.X / math.max(currentViewport.X, 1), anchor.Y / math.max(currentViewport.Y, 1))
end

function WindowMethods:ResetMiniPlayerPosition()
	self._miniWasDragged = false
	self:_clampMiniPlayer()
	return self
end

function WindowMethods:_syncWindowLayers()
	if self._destroyed then
		return
	end

	local position = self._main.Position
	local size = self._main.Size

	self._outline.Position = position
	self._outline.Size = size
end

function WindowMethods:_cancelVisibilityTweens()
	if self._visibilityConnection then
		self._visibilityConnection:Disconnect()
		self._visibilityConnection = nil
	end

	for _, tween in pairs(self._visibilityTweens or {}) do
		tween:Cancel()
	end
	self._visibilityTweens = {}
	self._visibilityAnimating = false
end

function WindowMethods:_updateNotificationInset()
	if not self._notificationPadding then
		return
	end
	local bottomInset = 18
	if self._visible and self._minimized then
		bottomInset = math.floor(MINI_PLAYER_MARGIN + MINI_PLAYER_SIZE.Y * (self._miniEffectiveScale or 1) + 12)
	end
	self._notificationPadding.PaddingBottom = UDim.new(0, bottomInset)
end

function WindowMethods:_setLayerVisibility(visible)
	local showMain = visible and not self._minimized
	local showMini = visible and self._minimized

	self._main.Visible = showMain
	self._outline.Visible = showMain
	if self._miniPlayer then
		self._miniPlayer.Visible = showMini
	end
	self._notificationContainer.Visible = visible
	self:_updateNotificationInset()
end

function WindowMethods:_cancelResponsiveTweens()
	for _, tweenKey in ipairs({
		"_responsiveMainTween",
		"_responsiveOutlineTween",
		"_responsiveMiniTween",
	}) do
		local tween = self[tweenKey]
		if tween then
			tween:Cancel()
			self[tweenKey] = nil
		end
	end
end

function WindowMethods:SetScale(scale)
	self._userScale = math.clamp(tonumber(scale) or 1, self._minScale, self._maxScale)
	local text = string.format("%d%%", math.floor(self._userScale * 100 + 0.5))
	self._scaleLabel.Text = text
	if self._miniScaleLabel then
		self._miniScaleLabel.Text = text
	end
	self:_updateResponsiveScale(true)
	return self
end

function WindowMethods:GetScale()
	return self._userScale
end

function WindowMethods:GetEffectiveScale()
	if self._minimized and self._miniEffectiveScale then
		return self._miniEffectiveScale
	end
	return self._effectiveScale or self._uiScale.Scale
end

function WindowMethods:SetAutoScale(enabled)
	self._autoScale = enabled == true
	self:_updateResponsiveScale(true)
	return self
end

function WindowMethods:SetSize(width, height)
	local newSize
	if typeof(width) == "Vector2" then
		newSize = width
	else
		newSize = Vector2.new(tonumber(width) or self._baseSize.X, tonumber(height) or self._baseSize.Y)
	end

	self._baseSize = Vector2.new(math.clamp(newSize.X, 720, 1280), math.clamp(newSize.Y, 460, 820))
	self._main.Size = UDim2.fromOffset(self._baseSize.X, self._baseSize.Y)
	self:_syncWindowLayers()
	self:_updateResponsiveScale(true)
	return self
end

function WindowMethods:GetSize()
	return self._baseSize
end

function WindowMethods:SetTitle(title, subtitle)
	self._titleLabel.Text = tostring(title or "Spotify UI")
	if subtitle ~= nil then
		local sub = tostring(subtitle)
		self._subtitleLabel.Text = sub
		self._subtitleLabel.Visible = sub ~= ""
	end
	return self
end

function WindowMethods:GetLoadingController()
	return self._loadingController
end

function WindowMethods:IsLoading()
	return self._loadingController ~= nil and self._loadingController:IsRunning()
end

function WindowMethods:SetLoadingProgress(progress, status)
	if self._loadingController then
		self._loadingController:SetProgress(progress, status)
	end
	return self
end

function WindowMethods:FinishLoading(instant)
	if self._loadingController then
		self._loadingController:Finish(instant)
	end
	return self
end

function WindowMethods:SetVisible(visible, instant)
	if self._destroyed then
		return self
	end
	if self._closing and visible == true then
		return self
	end

	local isVisible = visible == true
	if self._visible == isVisible and not self._visibilityAnimating then
		return self
	end
	self._visible = isVisible
	if not isVisible then
		self:_clearSearchResults()
		if self._searchBox then
			self._searchBox:ReleaseFocus()
		end
	end
	self:_cancelVisibilityTweens()
	self:_cancelResponsiveTweens()
	self:_cancelModeTransition()

	if not isVisible and self._activeKeybindPicker then
		self._activeKeybindPicker:CancelListening()
	end

	local animationsEnabled = self._animationsEnabled and instant ~= true
	local mainTargetScale = self._effectiveScale or self._uiScale.Scale
	local miniTargetScale = self._miniEffectiveScale or self._miniScale.Scale

	if not animationsEnabled then
		self:_setLayerVisibility(isVisible)
		self._main.GroupTransparency = isVisible and not self._minimized and 0 or 1
		self._outlineStroke.Transparency = isVisible and not self._minimized and WINDOW_OUTLINE_TRANSPARENCY or 1
		self._miniPlayer.GroupTransparency = isVisible and self._minimized and 0 or 1
		self._uiScale.Scale = mainTargetScale
		self._outlineScale.Scale = mainTargetScale
		self._miniScale.Scale = miniTargetScale
		return self
	end

	self._visibilityAnimating = true
	self:_setLayerVisibility(true)

	if self._minimized then
		self._main.Visible = false
		self._outline.Visible = false
		self._miniPlayer.Visible = true

		local motionInfo = isVisible and POP_TWEEN_INFO or CLOSE_TWEEN_INFO
		local target = isVisible and miniTargetScale or miniTargetScale * 0.94
		if isVisible then
			self._miniPlayer.GroupTransparency = 1
			self._miniScale.Scale = miniTargetScale * 0.94
		end

		local groupTween = playTween(self._miniPlayer, motionInfo, {
			GroupTransparency = isVisible and 0 or 1,
		})
		local scaleTween = playTween(self._miniScale, motionInfo, { Scale = target })
		self._visibilityTweens = { groupTween, scaleTween }
		local visibilityConnection
		visibilityConnection = groupTween.Completed:Connect(function()
			if visibilityConnection then
				visibilityConnection:Disconnect()
			end
			if self._visibilityConnection == visibilityConnection then
				self._visibilityConnection = nil
			end
			self._visibilityAnimating = false
			self._visibilityTweens = {}
			if self._destroyed then
				return
			end
			if not self._visible then
				self:_setLayerVisibility(false)
				if self._destroyOnClose then
					self:Destroy()
					return
				end
			else
				self._miniScale.Scale = miniTargetScale
			end
		end)
		self._visibilityConnection = visibilityConnection
		return self
	end

	-- Atomic synchronized fade + subtle scale (no nested CanvasGroups inside Main)
	local motionInfo = isVisible and POP_TWEEN_INFO or CLOSE_TWEEN_INFO
	local scaleTo = isVisible and mainTargetScale or mainTargetScale * 0.95
	if isVisible then
		self._main.GroupTransparency = 1
		self._outlineStroke.Transparency = 1
		self._uiScale.Scale = mainTargetScale * 0.95
		self._outlineScale.Scale = mainTargetScale * 0.95
	end

	local groupTween = playTween(self._main, motionInfo, {
		GroupTransparency = isVisible and 0 or 1,
	})
	local outlineTween = playTween(self._outlineStroke, motionInfo, {
		Transparency = isVisible and WINDOW_OUTLINE_TRANSPARENCY or 1,
	})
	local mainScaleTween = playTween(self._uiScale, motionInfo, { Scale = scaleTo })
	local outlineScaleTween = playTween(self._outlineScale, motionInfo, { Scale = scaleTo })

	self._visibilityTweens = {
		groupTween,
		outlineTween,
		mainScaleTween,
		outlineScaleTween,
	}

	local visibilityConnection
	visibilityConnection = groupTween.Completed:Connect(function()
		if visibilityConnection then
			visibilityConnection:Disconnect()
		end
		if self._visibilityConnection == visibilityConnection then
			self._visibilityConnection = nil
		end
		self._visibilityAnimating = false
		self._visibilityTweens = {}

		if self._destroyed then
			return
		end

		if not self._visible then
			self:_setLayerVisibility(false)
			if self._destroyOnClose then
				self:Destroy()
				return
			end
		else
			self._uiScale.Scale = mainTargetScale
			self._outlineScale.Scale = mainTargetScale
		end
	end)
	self._visibilityConnection = visibilityConnection

	return self
end

function WindowMethods:_cancelModeTransition()
	self._modeTransitionId = (self._modeTransitionId or 0) + 1
	if self._modeMaid then
		self._modeMaid:Cleanup()
	end
	self._modeMaid = Maid.new()
end

function WindowMethods:IsMinimized()
	return self._minimized == true
end

function WindowMethods:SetMinimized(minimized, instant)
	if self._destroyed then
		return self
	end

	local targetMinimized = minimized == true
	if targetMinimized then
		self:_clearSearchResults()
		if self._searchBox then
			self._searchBox:ReleaseFocus()
		end
	end
	if self._minimized == targetMinimized then
		return self
	end

	if targetMinimized and self._settingsPanelOpen then
		self:SetSettingsPanelVisible(false, true)
	end

	self:_cancelVisibilityTweens()
	self:_cancelModeTransition()
	local transitionId = self._modeTransitionId
	self._minimized = targetMinimized
	self:_updateResponsiveScale(false)

	if not self._visible then
		self:_setLayerVisibility(false)
		return self
	end

	local animate = self._animationsEnabled and instant ~= true
	local mainScale = self._effectiveScale or self._uiScale.Scale
	local miniScale = self._miniEffectiveScale or self._miniScale.Scale

	local function transitionIsCurrent()
		return not self._destroyed and self._minimized == targetMinimized and self._modeTransitionId == transitionId
	end

	local function finish()
		if not transitionIsCurrent() then
			return
		end

		self._main.Visible = not targetMinimized
		self._outline.Visible = not targetMinimized
		self._miniPlayer.Visible = targetMinimized

		self._main.GroupTransparency = targetMinimized and 1 or 0
		self._outlineStroke.Transparency = targetMinimized and 1 or WINDOW_OUTLINE_TRANSPARENCY
		self._miniPlayer.GroupTransparency = targetMinimized and 0 or 1

		self._uiScale.Scale = mainScale
		self._outlineScale.Scale = mainScale
		self._miniScale.Scale = miniScale

		if targetMinimized then
			self:_clampMiniPlayer()
		end
		self:_updateNotificationInset()
	end

	if targetMinimized then
		self._main.Visible = false
		self._outline.Visible = false
		self._main.GroupTransparency = 1
		self._outlineStroke.Transparency = 1

		self:_clampMiniPlayer()
		self._miniPlayer.Visible = true
		self._miniPlayer.GroupTransparency = animate and 1 or 0
		self._miniScale.Scale = animate and (miniScale * 0.94) or miniScale

		if not animate then
			finish()
			return self
		end

		local fadeTween = playTween(self._miniPlayer, FAST_TWEEN_INFO, {
			GroupTransparency = 0,
		})
		local scaleTween = playTween(self._miniScale, POP_TWEEN_INFO, {
			Scale = miniScale,
		})
		self._modeMaid:Give(fadeTween)
		self._modeMaid:Give(scaleTween)

		local connection
		connection = scaleTween.Completed:Connect(function()
			if connection then
				connection:Disconnect()
			end
			finish()
		end)
		self._modeMaid:Give(connection)
	else
		self._miniPlayer.Visible = false
		self._miniPlayer.GroupTransparency = 1

		self._main.Visible = true
		self._outline.Visible = true
		self._main.GroupTransparency = 0
		self._outlineStroke.Transparency = WINDOW_OUTLINE_TRANSPARENCY

		local startScale = animate and (mainScale * 0.97) or mainScale
		self._uiScale.Scale = startScale
		self._outlineScale.Scale = startScale

		if not animate then
			finish()
			return self
		end

		local mainTween = playTween(self._uiScale, POP_TWEEN_INFO, { Scale = mainScale })
		local outlineTween = playTween(self._outlineScale, POP_TWEEN_INFO, { Scale = mainScale })
		self._modeMaid:Give(mainTween)
		self._modeMaid:Give(outlineTween)

		local connection
		connection = mainTween.Completed:Connect(function()
			if connection then
				connection:Disconnect()
			end
			finish()
		end)
		self._modeMaid:Give(connection)
	end

	return self
end

function WindowMethods:ToggleMinimized()
	self:SetMinimized(not self._minimized)
	return self._minimized
end

function WindowMethods:_setSettingsTabVisual(open)
	local tab = self._settingsTab
	if tab and not tab._destroyed then
		playTween(tab._button, FAST_TWEEN_INFO, {
			BackgroundColor3 = Theme.Selected,
			BackgroundTransparency = open and 0 or 1,
		})
		tab._label.Font = open and Enum.Font.GothamBold or Enum.Font.GothamMedium
		playTween(tab._label, FAST_TWEEN_INFO, {
			TextColor3 = open and Theme.Text or Theme.Subtext,
		})
		setIconColor(tab._icon, open and Theme.AccentHover or tab._iconColor, FAST_TWEEN_INFO)
	end

	if self._bottomSettingsIcon then
		setIconColor(self._bottomSettingsIcon, open and Theme.AccentHover or Theme.Subtext, FAST_TWEEN_INFO)
	end
	if self._bottomSettingsDot then
		playTween(self._bottomSettingsDot, FAST_TWEEN_INFO, {
			BackgroundTransparency = open and 0 or 1,
		})
	end
end

function WindowMethods:IsSettingsPanelVisible()
	return self._settingsPanelOpen == true
end

function WindowMethods:_getContentTargetSize(open)
	local sidebarWidth = self._sidebarWidth or 208
	local panelWidth = self._settingsPanelWidth or SETTINGS_PANEL_MAX_WIDTH
	if open and self._settingsDocked then
		return UDim2.new(1, -(sidebarWidth + GUTTER + panelWidth + GUTTER), 1, 0)
	end
	return UDim2.new(1, -(sidebarWidth + GUTTER), 1, 0)
end

function WindowMethods:SetSettingsPanelVisible(visible, instant)
	if self._destroyed or not self._settingsPanel then
		return self
	end

	local open = visible == true
	if open then
		self:_clearSearchResults()
		if self._searchBox then
			self._searchBox:ReleaseFocus()
		end
	end
	if open and self._minimized then
		self:SetMinimized(false, true)
	end
	if self._settingsPanelOpen == open and self._settingsPanel.Visible == open then
		return self
	end

	self._settingsPanelOpen = open
	self:_setSettingsTabVisual(open)

	if self._settingsPanelConnection then
		self._settingsPanelConnection:Disconnect()
		self._settingsPanelConnection = nil
	end
	for _, key in ipairs({ "_settingsPanelTween", "_settingsBackdropTween", "_settingsContentTween" }) do
		if self[key] then
			self[key]:Cancel()
			self[key] = nil
		end
	end

	local panelWidth = self._settingsPanelWidth or SETTINGS_PANEL_MAX_WIDTH
	local shownPosition = UDim2.new(1, -panelWidth, 0, 0)
	local hiddenPosition = UDim2.new(1, GUTTER, 0, 0)
	local contentTargetSize = self:_getContentTargetSize(open)
	local useOverlayBackdrop = not self._settingsDocked
	local animate = self._animationsEnabled and instant ~= true and self._visible

	if not animate then
		self._settingsBackdrop.Visible = open and useOverlayBackdrop
		self._settingsBackdrop.BackgroundTransparency = (open and useOverlayBackdrop) and 0.45 or 1
		self._settingsPanel.Visible = open
		self._settingsPanel.Position = open and shownPosition or hiddenPosition
		self._content.Size = contentTargetSize
		return self
	end

	if useOverlayBackdrop then
		self._settingsBackdrop.Visible = true
	else
		self._settingsBackdrop.Visible = false
		self._settingsBackdrop.BackgroundTransparency = 1
	end

	self._settingsPanel.Visible = true
	if open then
		self._settingsPanel.Position = hiddenPosition
	end

	if useOverlayBackdrop then
		self._settingsBackdropTween = playTween(self._settingsBackdrop, FAST_TWEEN_INFO, {
			BackgroundTransparency = open and 0.45 or 1,
		})
	end
	self._settingsContentTween = playTween(self._content, TWEEN_INFO, {
		Size = contentTargetSize,
	})
	self._settingsPanelTween = playTween(self._settingsPanel, TWEEN_INFO, {
		Position = open and shownPosition or hiddenPosition,
	})

	local activeTween = self._settingsPanelTween
	local completionConnection
	completionConnection = activeTween.Completed:Connect(function(playbackState)
		if completionConnection then
			completionConnection:Disconnect()
		end
		if self._settingsPanelConnection == completionConnection then
			self._settingsPanelConnection = nil
			self._settingsPanelTween = nil
			self._settingsBackdropTween = nil
			self._settingsContentTween = nil
		end
		if self._destroyed or playbackState == Enum.PlaybackState.Cancelled then
			return
		end
		if not self._settingsPanelOpen then
			self._settingsBackdrop.Visible = false
			self._settingsPanel.Visible = false
		end
	end)
	self._settingsPanelConnection = completionConnection
	return self
end

function WindowMethods:ToggleSettingsPanel()
	self:SetSettingsPanelVisible(not self._settingsPanelOpen)
	return self._settingsPanelOpen
end

function WindowMethods:ToggleVisible()
	local isVisible = not self._visible
	self:SetVisible(isVisible)
	return isVisible
end

function WindowMethods:_updateResponsiveScale(animated)
	if self._destroyed then
		return
	end

	local camera = Workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local margin = self._viewportMargin
	local fitX = math.max((viewport.X - margin * 2) / self._baseSize.X, 0.25)
	local fitY = math.max((viewport.Y - margin * 2) / self._baseSize.Y, 0.25)
	local fitScale = math.min(fitX, fitY, self._maxAutoScale)
	local effectiveScale = self._autoScale and math.min(self._userScale, fitScale) or self._userScale
	effectiveScale = math.clamp(effectiveScale, 0.25, self._maxScale)
	self._effectiveScale = effectiveScale

	local miniFitX = math.max((viewport.X - MINI_PLAYER_MARGIN * 2) / MINI_PLAYER_SIZE.X, 0.25)
	local miniFitY = math.max((viewport.Y - MINI_PLAYER_MARGIN * 2) / MINI_PLAYER_SIZE.Y, 0.25)
	local miniFitScale = math.min(miniFitX, miniFitY, self._maxAutoScale)
	local miniEffectiveScale = self._autoScale and math.min(self._userScale, miniFitScale) or self._userScale
	miniEffectiveScale = math.clamp(miniEffectiveScale, 0.25, self._maxScale)
	self._miniEffectiveScale = miniEffectiveScale

	if not self._visibilityAnimating then
		if animated and self._animationsEnabled and self._visible then
			replaceTween(self, "_responsiveMainTween", playTween(self._uiScale, TWEEN_INFO, { Scale = effectiveScale }))
			replaceTween(
				self,
				"_responsiveOutlineTween",
				playTween(self._outlineScale, TWEEN_INFO, { Scale = effectiveScale })
			)
			replaceTween(
				self,
				"_responsiveMiniTween",
				playTween(self._miniScale, TWEEN_INFO, { Scale = miniEffectiveScale })
			)
		else
			self._uiScale.Scale = effectiveScale
			self._outlineScale.Scale = effectiveScale
			self._miniScale.Scale = miniEffectiveScale
		end
	end
	self._notificationScale.Scale = 1

	local windowLogicalWidth = self._baseSize.X
	local compact = windowLogicalWidth < 780
	local sidebarWidth = compact and 176 or math.clamp(math.floor(windowLogicalWidth * 0.215), 192, 218)
	self._sidebarWidth = sidebarWidth
	self._settingsDocked = not compact

	local nowPlayingHeight = 0
	if self._nowPlayingVisible then
		nowPlayingHeight = self._sessionTimerVisible and NOW_PLAYING_HEIGHT or NOW_PLAYING_COMPACT_HEIGHT
	end

	-- Body container sits cleanly between full-width Topbar and full-width NowPlaying bar
	local bodyBottomPad = self._nowPlayingVisible and nowPlayingHeight or GUTTER
	self._body.Position = UDim2.fromOffset(GUTTER, TOPBAR_HEIGHT)
	self._body.Size = UDim2.new(1, -GUTTER * 2, 1, -(TOPBAR_HEIGHT + bodyBottomPad))

	self._sidebar.Position = UDim2.fromOffset(0, 0)
	self._sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)

	local panelWidth = math.clamp(
		math.floor(windowLogicalWidth * (compact and 0.42 or 0.295)),
		SETTINGS_PANEL_MIN_WIDTH,
		SETTINGS_PANEL_MAX_WIDTH
	)
	self._settingsPanelWidth = panelWidth

	self._content.Position = UDim2.fromOffset(sidebarWidth + GUTTER, 0)
	self._content.Size = self:_getContentTargetSize(self._settingsPanelOpen)

	self._settingsPanel.Size = UDim2.new(0, panelWidth, 1, 0)
	self._settingsPanel.Position = self._settingsPanelOpen and UDim2.new(1, -panelWidth, 0, 0)
		or UDim2.new(1, GUTTER, 0, 0)
	self._settingsBackdrop.Visible = self._settingsPanelOpen and not self._settingsDocked
	self._settingsBackdrop.BackgroundTransparency = (self._settingsPanelOpen and not self._settingsDocked) and 0.45
		or 1

	self._nowPlaying.Position = UDim2.new(0, 0, 1, -nowPlayingHeight)
	self._nowPlaying.Size = UDim2.new(1, 0, 0, nowPlayingHeight)

	-- Center timeline width scales gracefully with window width
	local timelineWidth = math.clamp(math.floor(windowLogicalWidth * 0.36), 210, 380)
	if self._sessionTimerContainer then
		self._sessionTimerContainer.Size = UDim2.fromOffset(timelineWidth, 42)
	end

	-- Keep game info text cleanly bounded before center timeline
	local leftZoneMax = math.max(math.floor((windowLogicalWidth - timelineWidth) * 0.5) - 96, 108)
	self._gameNameLabel.Size = UDim2.fromOffset(leftZoneMax, 20)
	self._gameCreatorLabel.Size = UDim2.fromOffset(leftZoneMax - 18, 16)

	-- Topbar centered Home + Search bar width (never collides with brand left or window buttons right)
	local searchWidth = math.clamp(math.floor(windowLogicalWidth * 0.36), 210, 360)
	self._searchBarWidth = searchWidth
	if self._searchController then
		self._searchController:Resize(searchWidth, 0)
	else
		self._searchGroup.Position = UDim2.fromScale(0.5, 0.5)
		self._searchGroup.Size = UDim2.fromOffset(searchWidth + 44, SEARCH_BAR_HEIGHT)
		self._searchContainer.Position = UDim2.new(0, 44, 0.5, 0)
		self._searchContainer.Size = UDim2.fromOffset(searchWidth, SEARCH_BAR_HEIGHT)
		self._searchResults.Position = UDim2.new(0.5, 22, 0, TOPBAR_HEIGHT - 2)
		self._searchResults.Size =
			UDim2.new(0, searchWidth, 0, self._searchResults.Visible and self._searchResults.Size.Y.Offset or 0)
	end

	self:_syncWindowLayers()
	self:_clampToViewport(viewport, effectiveScale)
	self:_clampMiniPlayer(viewport)
	self:_updateNotificationInset()
end

function WindowMethods:_bindCurrentCamera()
	self._cameraMaid:Cleanup()
	self._cameraMaid = Maid.new()

	local camera = Workspace.CurrentCamera
	if camera then
		self._cameraMaid:Give(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			self:_updateResponsiveScale()
		end))
	end

	self:_updateResponsiveScale()
end

function WindowMethods:CreateTab(nameOrConfig, iconOverride)
	assert(not self._destroyed, "[SpotifyUI] The window has already been destroyed.")
	local tabConfig = normalizeTabConfig(nameOrConfig, iconOverride)
	local tabName = tabConfig.Name
	local isSettings = tabConfig.IsSettings == true
	local isProfile = tabConfig.IsProfile == true

	if
		not tabConfig._Internal
		and string.lower(tabName) == "settings"
		and self._settingsTab
		and not self._settingsTab._destroyed
	then
		return self._settingsTab
	end
	if
		not tabConfig._Internal
		and string.lower(tabName) == "profile"
		and self._profileTab
		and not self._profileTab._destroyed
	then
		return self._profileTab
	end

	local tabMaid = createComponentMaid(self)
	local buttonParent = isSettings and self._settingsTabsContainer
		or (isProfile and self._profileTabsContainer or self._tabsContainer)
	local tabButton = makeTextButton(buttonParent, {
		Name = "TabButton_" .. tabName,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Theme.Selected,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = (isSettings or isProfile) and 1 or (#self._tabs + 1),
		ZIndex = 7,
	})
	addCorner(tabButton, RADIUS_MD)

	local tabIcon, iconIsImage = makeIcon(tabButton, {
		Icon = tabConfig.Icon or "circle",
		InstanceName = "Icon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		Color = tabConfig.IconColor or Theme.Subtext,
		ZIndex = 8,
	})

	local tabLabel = makeTextLabel(tabButton, {
		Name = "Label",
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Font = Enum.Font.GothamMedium,
		Text = tabName,
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local pageParent = isSettings and self._settingsPageContainer or self._pageContainer
	-- Plain Frame (not nested CanvasGroup) so Main.GroupTransparency fades every component atomically
	local page = create("Frame", {
		Name = "Page_" .. tabName,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = isSettings,
		ZIndex = isSettings and 34 or 7,
		Parent = pageParent,
	})

	local scroll = create("ScrollingFrame", {
		Name = "Scroll",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Theme.Muted,
		ScrollBarImageTransparency = 0.45,
		ScrollBarThickness = 3,
		ZIndex = isSettings and 34 or 7,
		Parent = page,
	})
	create("UIPadding", {
		PaddingTop = UDim.new(0, isSettings and 4 or 6),
		PaddingBottom = UDim.new(0, 18),
		PaddingLeft = UDim.new(0, isSettings and 6 or 10),
		PaddingRight = UDim.new(0, isSettings and 10 or 14),
		Parent = scroll,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = scroll,
	})

	local tab = setmetatable({
		_window = self,
		_name = tabName,
		_button = tabButton,
		_icon = tabIcon,
		_iconIsImage = iconIsImage,
		_iconColor = tabConfig.IconColor or Theme.Subtext,
		_label = tabLabel,
		_page = page,
		_scroll = scroll,
		_sections = {},
		_maid = tabMaid,
		_isSettings = isSettings,
		_isProfile = isProfile,
		_destroyed = false,
	}, TabMethods)

	tabMaid:Give(tabButton)
	tabMaid:Give(page)

	tabMaid:Give(tabButton.MouseEnter:Connect(function()
		if self._currentTab ~= tab and not (isSettings and self._settingsPanelOpen) then
			playTween(tabButton, FAST_TWEEN_INFO, {
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
			})
			playTween(tabLabel, FAST_TWEEN_INFO, { TextColor3 = Theme.Text })
			setIconColor(tab._icon, Theme.Text, FAST_TWEEN_INFO)
		end
	end))

	tabMaid:Give(tabButton.MouseLeave:Connect(function()
		if self._currentTab ~= tab and not (isSettings and self._settingsPanelOpen) then
			playTween(tabButton, FAST_TWEEN_INFO, {
				BackgroundTransparency = 1,
			})
			playTween(tabLabel, FAST_TWEEN_INFO, { TextColor3 = Theme.Subtext })
			setIconColor(tab._icon, tab._iconColor, FAST_TWEEN_INFO)
		end
	end))

	tabMaid:Give(tabButton.MouseButton1Click:Connect(function()
		if isSettings then
			self:ToggleSettingsPanel()
		else
			self:SelectTab(tab)
		end
	end))

	table.insert(self._tabs, tab)
	if isSettings then
		self._settingsTab = tab
	elseif isProfile then
		self._profileTab = tab
	elseif not self._currentTab then
		self:SelectTab(tab)
	end
	return tab
end

function WindowMethods:SelectTab(tabOrName)
	local target = nil
	if type(tabOrName) == "string" then
		for _, tab in ipairs(self._tabs) do
			if tab._name == tabOrName then
				target = tab
				break
			end
		end
	else
		target = tabOrName
	end

	if not target or target._window ~= self or target._destroyed then
		return false
	end

	if target._isSettings then
		self:SetSettingsPanelVisible(true)
		return true
	end

	if self._settingsPanelOpen and not self._settingsDocked then
		self:SetSettingsPanelVisible(false)
	end

	for _, tab in ipairs(self._tabs) do
		if not tab._destroyed and not tab._isSettings then
			local selected = tab == target
			tab._page.Visible = selected

			if selected then
				tab._page.Position = self._animationsEnabled and UDim2.fromOffset(0, 6) or UDim2.fromOffset(0, 0)
				if self._animationsEnabled then
					playTween(tab._page, FAST_TWEEN_INFO, {
						Position = UDim2.fromOffset(0, 0),
					})
				end
			end

			tab._label.Font = selected and Enum.Font.GothamBold or Enum.Font.GothamMedium
			playTween(tab._button, FAST_TWEEN_INFO, {
				BackgroundColor3 = Theme.Selected,
				BackgroundTransparency = selected and 0 or 1,
			})
			playTween(tab._label, FAST_TWEEN_INFO, {
				TextColor3 = selected and Theme.Text or Theme.Subtext,
			})
			setIconColor(tab._icon, selected and Theme.AccentHover or tab._iconColor, FAST_TWEEN_INFO)
		end
	end

	self._currentTab = target
	self._currentTabLabel.Text = target._name
	return true
end

function WindowMethods:GetConfigManager()
	return self._configManager
end

function WindowMethods:GetProfileTab()
	return self._profileTab
end

function WindowMethods:SaveConfig(name)
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:Save(name)
end

function WindowMethods:LoadConfig(name)
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:Load(name)
end

function WindowMethods:DeleteConfig(name)
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:Delete(name)
end

function WindowMethods:RenameConfig(oldName, newName)
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:Rename(oldName, newName)
end

function WindowMethods:SetAutoloadConfig(name)
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:SetAutoload(name)
end

function WindowMethods:ClearAutoloadConfig()
	if not self._configManager then
		return false, "Config manager unavailable."
	end
	return self._configManager:ClearAutoload()
end

function WindowMethods:GetAutoloadConfig()
	if not self._configManager then
		return nil
	end
	return self._configManager:GetAutoload()
end

function WindowMethods:ListConfigs()
	if not self._configManager then
		return {}
	end
	return self._configManager:List()
end

function WindowMethods:_createProfileTab()
	if self._profileTab and not self._profileTab._destroyed then
		return self._profileTab
	end

	local profileTab = self:CreateTab({
		Name = "Profile",
		Icon = "circle-user",
		IsProfile = true,
		_Internal = true,
	})

	local scroll = profileTab._scroll
	local configManager = self._configManager
	local localPlayer = Players.LocalPlayer
	local displayName = localPlayer and localPlayer.DisplayName or "Player"
	local username = localPlayer and localPlayer.Name or "local"
	local userId = localPlayer and localPlayer.UserId or 0

	local rootContainer = create("Frame", {
		Name = "ProfileRoot",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 8,
		Parent = scroll,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = rootContainer,
	})

	-- 1. Profile Hero Card (#181818, Spotify Encore style)
	local heroCard = create("Frame", {
		Name = "ProfileHero",
		Size = UDim2.new(1, 0, 0, 88),
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 9,
		Parent = rootContainer,
	})
	addCorner(heroCard, RADIUS_MD)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = heroCard,
	})

	local avatarHolder = create("Frame", {
		Name = "AvatarHolder",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(56, 56),
		BackgroundColor3 = Theme.CardHover,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = heroCard,
	})
	addCorner(avatarHolder, RADIUS_PILL)

	if userId > 0 then
		create("ImageLabel", {
			Name = "Avatar",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 11,
			Parent = avatarHolder,
		})
	else
		makeIcon(avatarHolder, {
			Icon = "circle-user",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			Color = Theme.Subtext,
			ZIndex = 11,
		})
	end

	local identityColumn = create("Frame", {
		Name = "IdentityColumn",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 70, 0.5, 0),
		Size = UDim2.new(1, -240, 0, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = heroCard,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = identityColumn,
	})

	makeTextLabel(identityColumn, {
		Name = "DisplayName",
		Size = UDim2.new(1, 0, 0, 22),
		Font = Enum.Font.GothamBold,
		Text = displayName,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 1,
		ZIndex = 10,
	})

	local profileMetaLabel = makeTextLabel(identityColumn, {
		Name = "Meta",
		Size = UDim2.new(1, 0, 0, 16),
		Font = Enum.Font.Gotham,
		Text = string.format("@%s  •  0 saved configs", username),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		ZIndex = 10,
	})

	local autoloadBadge = create("Frame", {
		Name = "AutoloadBadge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Input,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = heroCard,
	})
	addCorner(autoloadBadge, RADIUS_PILL)
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = autoloadBadge,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = autoloadBadge,
	})

	local autoloadBadgeIcon = makeIcon(autoloadBadge, {
		Icon = "star",
		Size = UDim2.fromOffset(13, 13),
		Color = Theme.Subtext,
		LayoutOrder = 1,
		ZIndex = 11,
	})

	local autoloadBadgeText = makeTextLabel(autoloadBadge, {
		Name = "Label",
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = Enum.Font.GothamMedium,
		Text = "No autoload",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		LayoutOrder = 2,
		ZIndex = 11,
	})

	-- 2. Create / Update / Rename Config Card
	local editorCard = create("Frame", {
		Name = "ConfigEditorCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 9,
		Parent = rootContainer,
	})
	addCorner(editorCard, RADIUS_MD)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = editorCard,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = editorCard,
	})

	makeTextLabel(editorCard, {
		Name = "Heading",
		Size = UDim2.new(1, 0, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = "Create or update config",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		LayoutOrder = 1,
		ZIndex = 10,
	})

	local actionBar = create("Frame", {
		Name = "ActionBar",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 10,
		Parent = editorCard,
	})

	local nameInputShell = create("Frame", {
		Name = "NameInputShell",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -208, 1, 0),
		BackgroundColor3 = Theme.Input,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = actionBar,
	})
	addCorner(nameInputShell, RADIUS_MD)
	local nameInputStroke = addStroke(nameInputShell, Theme.Border, 1, 0.7)

	local nameBox = create("TextBox", {
		Name = "ConfigNameBox",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Config name (e.g. Legit, Main)...",
		PlaceholderColor3 = Theme.Muted,
		Text = "",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		ZIndex = 11,
		Parent = nameInputShell,
	})

	profileTab._maid:Give(nameBox.Focused:Connect(function()
		playTween(nameInputStroke, FAST_TWEEN_INFO, { Color = Theme.Text, Transparency = 0.1 })
		playTween(nameInputShell, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.InputHover })
	end))
	profileTab._maid:Give(nameBox.FocusLost:Connect(function()
		playTween(nameInputStroke, FAST_TWEEN_INFO, { Color = Theme.Border, Transparency = 0.7 })
		playTween(nameInputShell, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
	end))

	local saveBtn = makeTextButton(actionBar, {
		Name = "SaveConfigButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -126, 0.5, 0),
		Size = UDim2.fromOffset(74, 34),
		BackgroundColor3 = Theme.Accent,
		Font = Enum.Font.GothamBold,
		Text = "Save",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 12,
		ZIndex = 11,
	})
	addCorner(saveBtn, RADIUS_PILL)

	profileTab._maid:Give(saveBtn.MouseEnter:Connect(function()
		playTween(saveBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.AccentHover })
	end))
	profileTab._maid:Give(saveBtn.MouseLeave:Connect(function()
		playTween(saveBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Accent })
	end))

	local renameBtn = makeTextButton(actionBar, {
		Name = "RenameConfigButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -42, 0.5, 0),
		Size = UDim2.fromOffset(76, 34),
		BackgroundColor3 = Theme.CardHover,
		Font = Enum.Font.GothamMedium,
		Text = "Rename",
		TextColor3 = Theme.Text,
		TextSize = 12,
		ZIndex = 11,
	})
	addCorner(renameBtn, RADIUS_PILL)

	profileTab._maid:Give(renameBtn.MouseEnter:Connect(function()
		playTween(renameBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.CardPressed })
	end))
	profileTab._maid:Give(renameBtn.MouseLeave:Connect(function()
		playTween(renameBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.CardHover })
	end))

	local refreshBtn = makeTextButton(actionBar, {
		Name = "RefreshConfigsButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Theme.Input,
		Text = "",
		ZIndex = 11,
	})
	addCorner(refreshBtn, RADIUS_PILL)
	local refreshIcon = makeIcon(refreshBtn, {
		Icon = "refresh-cw",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 12,
	})

	profileTab._maid:Give(refreshBtn.MouseEnter:Connect(function()
		playTween(refreshBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.CardHover })
		setIconColor(refreshIcon, Theme.Text, FAST_TWEEN_INFO)
	end))
	profileTab._maid:Give(refreshBtn.MouseLeave:Connect(function()
		playTween(refreshBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
		setIconColor(refreshIcon, Theme.Subtext, FAST_TWEEN_INFO)
	end))

	local storageModeText = configManager:IsPersistent() and ("Folder: " .. configManager:GetFolder())
		or "Session memory (filesystem unavailable)"
	local editorCaption = makeTextLabel(editorCard, {
		Name = "Caption",
		Size = UDim2.new(1, 0, 0, 16),
		Font = Enum.Font.Gotham,
		Text = "Active: None  •  " .. storageModeText,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 3,
		ZIndex = 10,
	})

	-- 3. Saved Configs List Card
	local listCard = create("Frame", {
		Name = "SavedConfigsCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		ZIndex = 9,
		Parent = rootContainer,
	})
	addCorner(listCard, RADIUS_MD)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = listCard,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = listCard,
	})

	local listHeader = create("Frame", {
		Name = "ListHeader",
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 10,
		Parent = listCard,
	})

	local listTitle = makeTextLabel(listHeader, {
		Name = "Title",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -130, 1, 0),
		Font = Enum.Font.GothamBold,
		Text = "Saved configs (0)",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		ZIndex = 10,
	})

	local clearAutoloadBtn = makeTextButton(listHeader, {
		Name = "ClearAutoloadButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(104, 24),
		BackgroundColor3 = Theme.Input,
		Font = Enum.Font.GothamMedium,
		Text = "Clear autoload",
		TextColor3 = Theme.Subtext,
		TextSize = 11,
		Visible = false,
		ZIndex = 11,
	})
	addCorner(clearAutoloadBtn, RADIUS_PILL)

	profileTab._maid:Give(clearAutoloadBtn.MouseEnter:Connect(function()
		playTween(clearAutoloadBtn, FAST_TWEEN_INFO, {
			BackgroundColor3 = Theme.CardHover,
			TextColor3 = Theme.Text,
		})
	end))
	profileTab._maid:Give(clearAutoloadBtn.MouseLeave:Connect(function()
		playTween(clearAutoloadBtn, FAST_TWEEN_INFO, {
			BackgroundColor3 = Theme.Input,
			TextColor3 = Theme.Subtext,
		})
	end))

	local rowsContainer = create("Frame", {
		Name = "Rows",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 10,
		Parent = listCard,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = rowsContainer,
	})

	local rowsMaid = nil
	profileTab._maid:Give(function()
		if rowsMaid then
			rowsMaid:Cleanup()
			rowsMaid = nil
		end
	end)

	local selectedForEdit = nil

	local function refreshList()
		if self._destroyed or profileTab._destroyed then
			return
		end
		if rowsMaid then
			rowsMaid:Cleanup()
		end
		rowsMaid = Maid.new()

		local configs = configManager:List()
		local autoloadName = configManager:GetAutoload()
		local activeName = configManager:GetActiveConfig()

		local plural = #configs == 1 and "config" or "configs"
		profileMetaLabel.Text = string.format("@%s  •  %d saved %s", username, #configs, plural)
		listTitle.Text = string.format("Saved configs (%d)", #configs)
		editorCaption.Text = string.format(
			"Active: %s  •  %s",
			activeName or "None",
			storageModeText
		)

		if autoloadName then
			autoloadBadge.BackgroundColor3 = Theme.CardHover
			autoloadBadgeText.Text = "Autoload: " .. autoloadName
			autoloadBadgeText.TextColor3 = Theme.Text
			setIconColor(autoloadBadgeIcon, Theme.AccentHover)
			clearAutoloadBtn.Visible = true
		else
			autoloadBadge.BackgroundColor3 = Theme.Input
			autoloadBadgeText.Text = "No autoload"
			autoloadBadgeText.TextColor3 = Theme.Subtext
			setIconColor(autoloadBadgeIcon, Theme.Subtext)
			clearAutoloadBtn.Visible = false
		end

		if #configs == 0 then
			local emptyLabel = makeTextLabel(rowsContainer, {
				Name = "EmptyState",
				Size = UDim2.new(1, 0, 0, 44),
				Font = Enum.Font.Gotham,
				Text = "No saved configs yet. Enter a name above and click Save.",
				TextColor3 = Theme.Muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextSize = 12,
				ZIndex = 10,
			})
			rowsMaid:Give(emptyLabel)
			return
		end

		for index, item in ipairs(configs) do
			local rowBg = item.IsActive and Theme.Selected or Theme.Card
			local rowBgTrans = item.IsActive and 0 or 1
			local row = create("Frame", {
				Name = "ConfigRow_" .. item.Name,
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundColor3 = rowBg,
				BackgroundTransparency = rowBgTrans,
				BorderSizePixel = 0,
				LayoutOrder = index,
				ZIndex = 10,
				Parent = rowsContainer,
			})
			addCorner(row, RADIUS_MD)
			rowsMaid:Give(row)

			local selectHitbox = makeTextButton(row, {
				Name = "SelectHitbox",
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.new(1, -162, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 11,
			})

			makeIcon(row, {
				Icon = "folder",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				Color = item.IsActive and Theme.AccentHover or Theme.Subtext,
				ZIndex = 11,
			})

			makeTextLabel(row, {
				Name = "ConfigName",
				Position = UDim2.fromOffset(38, 7),
				Size = UDim2.new(1, -206, 0, 18),
				Font = item.IsActive and Enum.Font.GothamBold or Enum.Font.GothamMedium,
				Text = item.Name,
				TextColor3 = item.IsActive and Theme.AccentHover or Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 11,
			})

			local tags = { string.format("%d settings", item.Count) }
			if item.IsActive then
				table.insert(tags, "Active")
			end
			if item.IsAutoload then
				table.insert(tags, "Autoload")
			end
			makeTextLabel(row, {
				Name = "ConfigMeta",
				Position = UDim2.fromOffset(38, 25),
				Size = UDim2.new(1, -206, 0, 15),
				Font = Enum.Font.Gotham,
				Text = table.concat(tags, "  •  "),
				TextColor3 = item.IsAutoload and Theme.AccentHover or Theme.Muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 11,
			})

			rowsMaid:Give(selectHitbox.MouseEnter:Connect(function()
				if not item.IsActive then
					playTween(row, FAST_TWEEN_INFO, {
						BackgroundColor3 = Theme.CardHover,
						BackgroundTransparency = 0,
					})
				end
			end))
			rowsMaid:Give(selectHitbox.MouseLeave:Connect(function()
				if not item.IsActive then
					playTween(row, FAST_TWEEN_INFO, {
						BackgroundTransparency = 1,
					})
				end
			end))
			rowsMaid:Give(selectHitbox.MouseButton1Click:Connect(function()
				selectedForEdit = item.Name
				nameBox.Text = item.Name
			end))

			local rowActions = create("Frame", {
				Name = "RowActions",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(148, 28),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 11,
				Parent = row,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = rowActions,
			})

			-- Load pill
			local loadIdleBg = item.IsActive and Theme.CardPressed or Theme.CardHover
			local loadBtn = makeTextButton(rowActions, {
				Name = "LoadButton",
				Size = UDim2.fromOffset(50, 26),
				BackgroundColor3 = loadIdleBg,
				Font = Enum.Font.GothamMedium,
				Text = "Load",
				TextColor3 = Theme.Text,
				TextSize = 11,
				LayoutOrder = 1,
				ZIndex = 12,
			})
			addCorner(loadBtn, RADIUS_PILL)
			rowsMaid:Give(loadBtn.MouseEnter:Connect(function()
				playTween(loadBtn, FAST_TWEEN_INFO, {
					BackgroundColor3 = Theme.Accent,
					TextColor3 = Color3.fromRGB(0, 0, 0),
				})
			end))
			rowsMaid:Give(loadBtn.MouseLeave:Connect(function()
				playTween(loadBtn, FAST_TWEEN_INFO, {
					BackgroundColor3 = loadIdleBg,
					TextColor3 = Theme.Text,
				})
			end))
			rowsMaid:Give(loadBtn.MouseButton1Click:Connect(function()
				local ok, result = configManager:Load(item.Name)
				if ok then
					selectedForEdit = item.Name
					nameBox.Text = item.Name
					self:Notify({
						Type = "Success",
						Title = "Config Loaded",
						Content = string.format("Applied \"%s\" (%d settings).", item.Name, tonumber(result) or 0),
						Duration = 2.5,
					})
				else
					self:Notify({
						Type = "Error",
						Title = "Load Failed",
						Content = tostring(result),
						Duration = 3,
					})
				end
			end))

			-- Overwrite (Save) icon button
			local overwriteBtn = makeTextButton(rowActions, {
				Name = "OverwriteButton",
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Theme.Input,
				Text = "",
				LayoutOrder = 2,
				ZIndex = 12,
			})
			addCorner(overwriteBtn, RADIUS_PILL)
			local overwriteIcon = makeIcon(overwriteBtn, {
				Icon = "save",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				Color = Theme.Subtext,
				ZIndex = 13,
			})
			rowsMaid:Give(overwriteBtn.MouseEnter:Connect(function()
				playTween(overwriteBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.CardPressed })
				setIconColor(overwriteIcon, Theme.Text, FAST_TWEEN_INFO)
			end))
			rowsMaid:Give(overwriteBtn.MouseLeave:Connect(function()
				playTween(overwriteBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
				setIconColor(overwriteIcon, Theme.Subtext, FAST_TWEEN_INFO)
			end))
			rowsMaid:Give(overwriteBtn.MouseButton1Click:Connect(function()
				local ok, result = configManager:Save(item.Name)
				if ok then
					self:Notify({
						Type = "Success",
						Title = "Config Saved",
						Content = string.format("Updated \"%s\".", tostring(result)),
						Duration = 2.5,
					})
				else
					self:Notify({
						Type = "Error",
						Title = "Save Failed",
						Content = tostring(result),
						Duration = 3,
					})
				end
			end))

			-- Autoload star toggle button
			local autoBg = item.IsAutoload and Color3.fromRGB(22, 66, 39) or Theme.Input
			local autoIconColor = item.IsAutoload and Theme.AccentHover or Theme.Subtext
			local autoloadBtn = makeTextButton(rowActions, {
				Name = "AutoloadButton",
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = autoBg,
				Text = "",
				LayoutOrder = 3,
				ZIndex = 12,
			})
			addCorner(autoloadBtn, RADIUS_PILL)
			local autoloadIcon = makeIcon(autoloadBtn, {
				Icon = "star",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				Color = autoIconColor,
				ZIndex = 13,
			})
			rowsMaid:Give(autoloadBtn.MouseEnter:Connect(function()
				if not item.IsAutoload then
					playTween(autoloadBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.CardPressed })
					setIconColor(autoloadIcon, Theme.AccentHover, FAST_TWEEN_INFO)
				end
			end))
			rowsMaid:Give(autoloadBtn.MouseLeave:Connect(function()
				if not item.IsAutoload then
					playTween(autoloadBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
					setIconColor(autoloadIcon, Theme.Subtext, FAST_TWEEN_INFO)
				end
			end))
			rowsMaid:Give(autoloadBtn.MouseButton1Click:Connect(function()
				if item.IsAutoload then
					configManager:ClearAutoload()
					self:Notify({
						Type = "Info",
						Title = "Autoload Cleared",
						Content = string.format("Disabled autoload for \"%s\".", item.Name),
						Duration = 2.5,
					})
				else
					local ok, result = configManager:SetAutoload(item.Name)
					if ok then
						self:Notify({
							Type = "Success",
							Title = "Autoload Set",
							Content = string.format("\"%s\" will load automatically on startup.", tostring(result)),
							Duration = 2.5,
						})
					end
				end
			end))

			-- Delete button
			local deleteBtn = makeTextButton(rowActions, {
				Name = "DeleteButton",
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Theme.Input,
				Text = "",
				LayoutOrder = 4,
				ZIndex = 12,
			})
			addCorner(deleteBtn, RADIUS_PILL)
			local deleteIcon = makeIcon(deleteBtn, {
				Icon = "trash-2",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				Color = Theme.Subtext,
				ZIndex = 13,
			})
			rowsMaid:Give(deleteBtn.MouseEnter:Connect(function()
				playTween(deleteBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Color3.fromRGB(74, 31, 36) })
				setIconColor(deleteIcon, Theme.Danger, FAST_TWEEN_INFO)
			end))
			rowsMaid:Give(deleteBtn.MouseLeave:Connect(function()
				playTween(deleteBtn, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Input })
				setIconColor(deleteIcon, Theme.Subtext, FAST_TWEEN_INFO)
			end))
			rowsMaid:Give(deleteBtn.MouseButton1Click:Connect(function()
				local ok, result = configManager:Delete(item.Name)
				if ok then
					if selectedForEdit == item.Name then
						selectedForEdit = nil
					end
					self:Notify({
						Type = "Warning",
						Title = "Config Deleted",
						Content = string.format("Removed \"%s\".", tostring(result)),
						Duration = 2.5,
					})
				else
					self:Notify({
						Type = "Error",
						Title = "Delete Failed",
						Content = tostring(result),
						Duration = 3,
					})
				end
			end))
		end
	end

	profileTab._maid:Give(saveBtn.MouseButton1Click:Connect(function()
		local targetName = nameBox.Text
		if targetName == "" and configManager:GetActiveConfig() then
			targetName = configManager:GetActiveConfig()
		end
		local ok, result = configManager:Save(targetName)
		if ok then
			selectedForEdit = result
			nameBox.Text = result
			self:Notify({
				Type = "Success",
				Title = "Config Saved",
				Content = string.format("Saved \"%s\".", tostring(result)),
				Duration = 2.5,
			})
		else
			self:Notify({
				Type = "Warning",
				Title = "Config Name Required",
				Content = tostring(result),
				Duration = 2.5,
			})
		end
	end))

	profileTab._maid:Give(renameBtn.MouseButton1Click:Connect(function()
		local sourceName = selectedForEdit or configManager:GetActiveConfig()
		if not sourceName then
			self:Notify({
				Type = "Warning",
				Title = "Select a Config",
				Content = "Click a saved config first, type the new name, then click Rename.",
				Duration = 3,
			})
			return
		end
		local newName = nameBox.Text
		local ok, result = configManager:Rename(sourceName, newName)
		if ok then
			selectedForEdit = result
			nameBox.Text = result
			self:Notify({
				Type = "Success",
				Title = "Config Renamed",
				Content = string.format("Renamed \"%s\" to \"%s\".", sourceName, tostring(result)),
				Duration = 2.5,
			})
		else
			self:Notify({
				Type = "Warning",
				Title = "Rename Failed",
				Content = tostring(result),
				Duration = 3,
			})
		end
	end))

	profileTab._maid:Give(refreshBtn.MouseButton1Click:Connect(function()
		refreshList()
	end))

	profileTab._maid:Give(clearAutoloadBtn.MouseButton1Click:Connect(function()
		configManager:ClearAutoload()
		self:Notify({
			Type = "Info",
			Title = "Autoload Cleared",
			Content = "No config will load automatically on startup.",
			Duration = 2.5,
		})
	end))

	profileTab._maid:Give(configManager:OnChanged(refreshList))
	refreshList()

	return profileTab
end

function WindowMethods:_createSettingsTab()
	if self._settingsTab and not self._settingsTab._destroyed then
		return self._settingsTab
	end

	local settingsTab = self:CreateTab({
		Name = "Settings",
		Icon = "settings",
		IsSettings = true,
		_Internal = true,
	})

	local interfaceSection = settingsTab:CreateSection("Interface")
	self._settingsKeybindPicker = interfaceSection:CreateKeybindPicker({
		Text = "Toggle menu",
		Description = "Click and press a key. Backspace clears.",
		BindToWindow = true,
	})

	interfaceSection:CreateToggle({
		Text = "Animations",
		Description = "Smooth window and control transitions.",
		Default = self._animationsEnabled,
		Callback = function(enabled)
			self:SetAnimationsEnabled(enabled)
		end,
	})

	interfaceSection:CreateToggle({
		Text = "Search bar",
		Description = "Show the global search bar in the topbar.",
		Default = self._searchEnabled,
		Callback = function(enabled)
			self:SetSearchVisible(enabled)
		end,
	})

	interfaceSection:CreateToggle({
		Text = "Now playing bar",
		Description = "Show the bottom experience and scale bar.",
		Default = self._nowPlayingVisible,
		Callback = function(enabled)
			self:SetNowPlayingVisible(enabled)
		end,
	})

	interfaceSection:CreateToggle({
		Text = "Session timer",
		Description = "Show elapsed time in the bottom bar.",
		Default = self._sessionTimerVisible,
		Callback = function(enabled)
			self:SetSessionTimerVisible(enabled)
		end,
	})

	local durationPresets = {
		["15 min"] = 900,
		["30 min"] = 1800,
		["1 hour"] = 3600,
		["2 hours"] = 7200,
		["No limit"] = false,
	}
	local initialDurationLabel = "1 hour"
	if self._sessionTimerDuration == nil then
		initialDurationLabel = "No limit"
	elseif self._sessionTimerDuration == 900 then
		initialDurationLabel = "15 min"
	elseif self._sessionTimerDuration == 1800 then
		initialDurationLabel = "30 min"
	elseif self._sessionTimerDuration == 7200 then
		initialDurationLabel = "2 hours"
	end

	interfaceSection:CreateDropdown({
		Text = "Session duration",
		Options = { "15 min", "30 min", "1 hour", "2 hours", "No limit" },
		Default = initialDurationLabel,
		Callback = function(choice)
			local preset = durationPresets[choice]
			if preset ~= nil then
				self:SetSessionTimerDuration(preset)
			end
		end,
	})

	interfaceSection:CreateButton({
		Text = "Reset session timer",
		Description = "Restarts the elapsed session counter.",
		Callback = function()
			self:ResetSessionTimer()
		end,
	})

	-- Owner-only Loading screen customization section
	if isOwnerPlayer() and self._loadingController then
		local loading = self._loadingController
		local loadingSection = settingsTab:CreateSection("Loading (Owner)")

		loadingSection:CreateToggle({
			Text = "Show loading",
			Description = "Enable splash screen before revealing UI.",
			Default = loading:IsEnabled(),
			IgnoreConfig = true,
			Callback = function(enabled)
				loading:SetEnabled(enabled)
			end,
		})

		loadingSection:CreateInput({
			Text = "Loading title",
			Placeholder = "Splash title...",
			Default = loading._title,
			IgnoreConfig = true,
			Callback = function(text)
				loading:SetTitle(text ~= "" and text or self._titleLabel.Text)
			end,
		})

		loadingSection:CreateInput({
			Text = "Loading subtitle",
			Placeholder = "Splash subtitle...",
			Default = loading._subtitle,
			IgnoreConfig = true,
			Callback = function(text)
				loading:SetSubtitle(text)
			end,
		})

		loadingSection:CreateInput({
			Text = "Loading text",
			Placeholder = "Initial status text...",
			Default = loading._defaultText,
			IgnoreConfig = true,
			Callback = function(text)
				loading:SetDefaultText(text ~= "" and text or "Preparing your interface")
			end,
		})

		loadingSection:CreateSlider({
			Text = "Loading duration",
			Min = 0.5,
			Max = 8,
			Default = math.clamp(loading._duration, 0.5, 8),
			Increment = 0.1,
			Suffix = "s",
			IgnoreConfig = true,
			Callback = function(seconds)
				loading:SetDuration(seconds)
			end,
		})

		loadingSection:CreateInput({
			Text = "Loading icon",
			Placeholder = "loader-circle",
			Default = loading._iconName,
			IgnoreConfig = true,
			Callback = function(iconName)
				loading:SetIcon(iconName)
			end,
		})

		loadingSection:CreateButton({
			Text = "Preview loading screen",
			Description = "Replays the splash screen with current settings.",
			Callback = function()
				loading:Play(true)
			end,
		})
	end

	return settingsTab
end

-- Redesigned Spotify Encore Toast: compact, borderless elevated #282828 surface, high-contrast white CTA pill
function WindowMethods:Notify(config)
	config = normalizeConfig(config, "Content")
	if self._destroyed then
		return nil
	end

	local notificationType, style = resolveNotificationStyle(config)
	local toastMaid = Maid.new()
	local rootTaskId = self._maid:Give(toastMaid)
	local dismissed = false
	local paused = false
	local remaining = math.max(tonumber(config.Duration) or 4.5, 0.5)
	local duration = remaining
	local persistent = config.Persistent == true
	local actionText = config.ActionText and tostring(config.ActionText) or nil
	local actionCallback = config.ActionCallback or config.Callback
	local titleText = tostring(config.Title or style.Title)
	local contentText = tostring(config.Content or config.Text or "Notification")
	local camera = Workspace.CurrentCamera
	local viewportWidth = camera and camera.ViewportSize.X or 1280
	local maxToastWidth = actionText and (NOTIFICATION_WIDTH + 24) or NOTIFICATION_WIDTH
	local toastWidth = math.clamp(viewportWidth - 36, 270, maxToastWidth)
	local toastHeight = actionText and 76 or 66

	self._notificationCounter += 1

	local slot = create("Frame", {
		Name = "NotificationSlot",
		Size = UDim2.fromOffset(toastWidth, toastHeight + 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = self._notificationCounter,
		ZIndex = 201,
		Parent = self._notificationContainer,
	})
	toastMaid:Give(slot)

	local toast = create("CanvasGroup", {
		Name = "Notification",
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		GroupTransparency = 1,
		ZIndex = 202,
		Parent = slot,
	})
	local toastScale = create("UIScale", {
		Scale = 0.97,
		Parent = toast,
	})

	local surface = create("Frame", {
		Name = "Surface",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 1, -4),
		BackgroundColor3 = Theme.Popover,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 203,
		Parent = toast,
	})
	addCorner(surface, RADIUS_MD)
	local surfaceStroke = addStroke(surface, Theme.Stroke, 0.35, 1)

	local iconChip = create("Frame", {
		Name = "IconChip",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, -1),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = style.SoftColor,
		BorderSizePixel = 0,
		ZIndex = 205,
		Parent = surface,
	})
	addCorner(iconChip, RADIUS_PILL)

	local statusIcon = makeIcon(iconChip, {
		Icon = style.Icon,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		Color = style.Color,
		ZIndex = 206,
	})

	local actionButtonWidth = actionText and math.clamp(#actionText * 8 + 26, 68, 112) or 0
	local rightReserved = actionText and (actionButtonWidth + 52) or 40

	local titleLabel = makeTextLabel(surface, {
		Name = "Title",
		Position = UDim2.fromOffset(54, actionText and 13 or 11),
		Size = UDim2.new(1, -(54 + rightReserved), 0, 18),
		Font = Enum.Font.GothamBold,
		Text = titleText,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 205,
	})

	local contentLabel = makeTextLabel(surface, {
		Name = "Content",
		Position = UDim2.fromOffset(54, actionText and 32 or 30),
		Size = UDim2.new(1, -(54 + rightReserved), 0, 30),
		Font = Enum.Font.Gotham,
		Text = contentText,
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 205,
	})

	local closeButton = makeTextButton(surface, {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Theme.PopoverHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 208,
	})
	addCorner(closeButton, RADIUS_PILL)
	local closeIcon = makeIcon(closeButton, {
		Icon = "x",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		Color = Theme.Subtext,
		ZIndex = 209,
	})

	local actionButton
	if actionText then
		actionButton = makeTextButton(surface, {
			Name = "Action",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -40, 0.5, -1),
			Size = UDim2.fromOffset(actionButtonWidth, 28),
			BackgroundColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			Text = actionText,
			TextColor3 = Theme.Background,
			TextSize = 12,
			ZIndex = 208,
		})
		addCorner(actionButton, RADIUS_PILL)
	end

	-- Ultra-thin 2px progress line inset cleanly inside rounded corners (never bleeds square)
	local progressTrack = create("Frame", {
		Name = "ProgressTrack",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -2),
		Size = UDim2.new(1, -16, 0, 2),
		BackgroundColor3 = Theme.Track,
		BackgroundTransparency = persistent and 1 or 0.65,
		BorderSizePixel = 0,
		ZIndex = 206,
		Parent = surface,
	})
	addCorner(progressTrack, RADIUS_PILL)
	local progress = create("Frame", {
		Name = "ProgressFill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = style.Color,
		BackgroundTransparency = persistent and 1 or 0.15,
		BorderSizePixel = 0,
		ZIndex = 207,
		Parent = progressTrack,
	})
	addCorner(progress, RADIUS_PILL)

	local api = {}
	local timerConnection
	local function dismiss(reason)
		if dismissed then
			return
		end
		dismissed = true
		closeButton.Active = false
		if actionButton then
			actionButton.Active = false
		end
		if timerConnection then
			timerConnection:Disconnect()
			timerConnection = nil
		end

		slot.ClipsDescendants = true
		local fadeTween = playTween(toast, CLOSE_TWEEN_INFO, {
			GroupTransparency = 1,
			Position = UDim2.fromOffset(22, 0),
		})
		local scaleTween = playTween(toastScale, CLOSE_TWEEN_INFO, { Scale = 0.94 })
		local strokeTween = playTween(surfaceStroke, CLOSE_TWEEN_INFO, { Transparency = 1 })
		local collapseTween = playTween(slot, TWEEN_INFO, {
			Size = UDim2.fromOffset(toastWidth, 0),
		})
		toastMaid:Give(fadeTween)
		toastMaid:Give(scaleTween)
		toastMaid:Give(strokeTween)
		toastMaid:Give(collapseTween)

		local connection
		connection = collapseTween.Completed:Connect(function()
			if connection then
				connection:Disconnect()
			end
			self._maid:Forget(rootTaskId)
			task.defer(function()
				toastMaid:Cleanup()
			end)
			safeCallback(config.OnDismiss, reason or "Dismissed")
		end)
		toastMaid:Give(connection)
	end

	function api:Dismiss()
		dismiss("Manual")
	end
	function api:IsDismissed()
		return dismissed
	end
	function api:SetTitle(value)
		titleLabel.Text = tostring(value)
	end
	function api:SetContent(value)
		contentLabel.Text = tostring(value)
	end

	bindIconButton(closeButton, toastMaid, closeIcon, {
		HoverBg = Theme.PopoverHover,
		PressedBg = Theme.CardPressed,
		NormalIcon = Theme.Subtext,
		HoverIcon = Theme.Text,
	})
	toastMaid:Give(closeButton.MouseButton1Click:Connect(function()
		dismiss("CloseButton")
	end))

	if actionButton then
		toastMaid:Give(actionButton.MouseEnter:Connect(function()
			playTween(actionButton, FAST_TWEEN_INFO, { BackgroundColor3 = Color3.fromRGB(235, 235, 235) })
		end))
		toastMaid:Give(actionButton.MouseLeave:Connect(function()
			playTween(actionButton, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Text })
		end))
		toastMaid:Give(actionButton.MouseButton1Click:Connect(function()
			safeCallback(actionCallback, api)
			if config.CloseOnAction ~= false then
				dismiss("Action")
			end
		end))
	end

	toastMaid:Give(surface.MouseEnter:Connect(function()
		paused = true
		playTween(surfaceStroke, FAST_TWEEN_INFO, { Transparency = 0.18 })
		setIconColor(statusIcon, style.Color:Lerp(Theme.Text, 0.12), FAST_TWEEN_INFO)
	end))
	toastMaid:Give(surface.MouseLeave:Connect(function()
		paused = false
		playTween(surfaceStroke, FAST_TWEEN_INFO, { Transparency = 0.38 })
		setIconColor(statusIcon, style.Color, FAST_TWEEN_INFO)
	end))

	if not persistent then
		timerConnection = RunService.Heartbeat:Connect(function(deltaTime)
			if dismissed or paused then
				return
			end
			remaining = math.max(remaining - deltaTime, 0)
			progress.Size = UDim2.fromScale(remaining / duration, 1)
			if remaining <= 0 then
				dismiss("Timeout")
			end
		end)
		toastMaid:Give(timerConnection)
	end

	toastMaid:Give(playTween(toast, POP_TWEEN_INFO, {
		GroupTransparency = 0,
		Position = UDim2.fromOffset(0, 0),
	}))
	toastMaid:Give(playTween(toastScale, POP_TWEEN_INFO, { Scale = 1 }))

	return api
end

function WindowMethods:Close(instant)
	if self._destroyed or self._closing then
		return self
	end
	if self._closeBehavior == "Hide" then
		self:SetVisible(false, instant)
		return self
	end

	self._closing = true
	self._destroyOnClose = true
	if not self._visible or not self._animationsEnabled or instant == true then
		self:SetVisible(false, true)
		self:Destroy()
		return self
	end

	self:SetVisible(false, false)
	if not self._visibilityAnimating and not self._destroyed then
		self:Destroy()
	end
	return self
end

function WindowMethods:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._closing = true
	self._destroyOnClose = false

	self._cameraMaid:Cleanup()
	if self._modeMaid then
		self._modeMaid:Cleanup()
	end
	if self._settingsPanelConnection then
		self._settingsPanelConnection:Disconnect()
		self._settingsPanelConnection = nil
	end
	self._maid:Cleanup()

	if self._screenGui then
		self._screenGui:Destroy()
	end

	Library._windows[self] = nil
	if Library._lastWindow == self then
		Library._lastWindow = nil
		for remainingWindow in pairs(Library._windows) do
			Library._lastWindow = remainingWindow
			break
		end
	end

	local sharedEnv = (type(getgenv) == "function" and getgenv()) or _G
	local active = sharedEnv and sharedEnv.__SpotifyUI_ActiveInstance
	if active and active.Window == self then
		if Library._lastWindow then
			active.Window = Library._lastWindow
		else
			sharedEnv.__SpotifyUI_ActiveInstance = nil
		end
	end
end

function Library:SetLucideLibrary(lucide)
	if lucide ~= nil then
		assert(isLucideLibrary(lucide), "SetLucideLibrary expects the table returned by lucide-roblox")
	end
	LucideState.Library = lucide
	LucideState.Attempted = true
	clearLucideCache()
	return self
end

function Library:GetLucideLibrary()
	return getLucideLibrary()
end

function Library:GetLucideAsset(iconName, iconSize)
	local asset = getLucideAsset(iconName, iconSize)
	return asset
end

function Library:ReloadLucide(sourceUrl)
	LucideState.Library = nil
	LucideState.Attempted = false
	clearLucideCache()
	return loadLucideLibrary(sourceUrl or LucideState.SourceUrl)
end

function Library:SetIconProvider(provider)
	return self:SetLucideLibrary(provider)
end

function Library:GetIconProvider()
	return self:GetLucideLibrary()
end

function Library:CreateWindow(config)
	config = config or {}
	if config.Lucide ~= nil then
		self:SetLucideLibrary(config.Lucide)
	elseif config.IconProvider ~= nil then
		self:SetLucideLibrary(config.IconProvider)
	elseif config.LucideUrl ~= nil then
		self:ReloadLucide(config.LucideUrl)
	elseif config.LoadLucide == false then
		self:SetLucideLibrary(nil)
	else
		getLucideLibrary()
	end
	self._windowCounter += 1

	local parent = getPlayerGui(config.Parent)

	-- Single-instance protection: close/destroy any previously running Spotify UI before creating a new one
	if config.AllowMultiple ~= true then
		local sharedEnv = (type(getgenv) == "function" and getgenv()) or _G
		local previous = sharedEnv and sharedEnv.__SpotifyUI_ActiveInstance
		if type(previous) == "table" then
			sharedEnv.__SpotifyUI_ActiveInstance = nil
			if type(previous.DestroyAll) == "function" then
				pcall(previous.DestroyAll)
			elseif type(previous.Destroy) == "function" then
				pcall(previous.Destroy)
			end
		end
		self:DestroyAll()
		if parent then
			for _, child in ipairs(parent:GetChildren()) do
				if child:IsA("ScreenGui") and child:GetAttribute("SpotifyUI_Managed") == true then
					pcall(function()
						child:Destroy()
					end)
				end
			end
		end
	end

	local maid = Maid.new()
	local cameraMaid = Maid.new()
	local minScale = tonumber(config.MinScale) or 0.65
	local maxScale = tonumber(config.MaxScale) or 1.5
	if maxScale < minScale then
		minScale, maxScale = maxScale, minScale
	end
	minScale = math.max(minScale, 0.25)
	maxScale = math.max(maxScale, minScale)

	local baseSize = config.Size or Vector2.new(940, 590)
	if typeof(baseSize) ~= "Vector2" then
		baseSize = Vector2.new(940, 590)
	end
	baseSize = Vector2.new(math.clamp(baseSize.X, 720, 1280), math.clamp(baseSize.Y, 460, 820))

	local sessionTimerVisible = config.ShowSessionTimer ~= false
	local sessionTimerDuration
	if config.SessionTimerDuration == false then
		sessionTimerDuration = nil
	else
		sessionTimerDuration = math.max(tonumber(config.SessionTimerDuration) or 3600, 1)
	end
	local initialNowPlayingHeight = 0
	if config.ShowNowPlaying ~= false then
		initialNowPlayingHeight = sessionTimerVisible and NOW_PLAYING_HEIGHT or NOW_PLAYING_COMPACT_HEIGHT
	end

	local initialKeybind
	if config.Keybind == nil then
		initialKeybind = Enum.KeyCode.RightShift
	else
		initialKeybind = normalizeKeyCode(config.Keybind)
		if config.Keybind ~= false and config.Keybind ~= Enum.KeyCode.Unknown and initialKeybind == nil then
			warn("[SpotifyUI] Invalid initial keybind; falling back to RightShift.")
			initialKeybind = Enum.KeyCode.RightShift
		end
	end

	local screenGui = create("ScreenGui", {
		Name = config.Name or ("SpotifyUI_%d"):format(self._windowCounter),
		IgnoreGuiInset = false,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 50,
		Parent = parent,
	})
	screenGui:SetAttribute("SpotifyUI_Managed", true)

	-- Subtle 1px outer frame hairline separating the #000000 canvas from dark game backgrounds
	local outline = create("Frame", {
		Name = "WindowOutline",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(baseSize.X, baseSize.Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 90,
		Parent = screenGui,
	})
	addCorner(outline, RADIUS_LG)
	local outlineStroke = addStroke(outline, Theme.Outline, 1, 1)

	-- True Spotify Encore outer canvas: pure #000000 with 8px gutters around floating #121212 panels
	local main = create("CanvasGroup", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(baseSize.X, baseSize.Y),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 1,
		ZIndex = 3,
		Parent = screenGui,
	})
	addCorner(main, RADIUS_LG)

	local uiScale = create("UIScale", { Scale = 1, Parent = main })
	local outlineScale = create("UIScale", { Scale = 1, Parent = outline })

	-- =====================================================================
	-- FULL-WIDTH TOPBAR (transparent over Main's rounded #000000 canvas -> zero corner bleed)
	-- =====================================================================
	local topbar = create("Frame", {
		Name = "Topbar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = main,
	})

	local dragHandle = create("Frame", {
		Name = "DragHandle",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 15,
		Parent = topbar,
	})

	-- Clean monochrome left brand title (authentic Spotify Desktop restraint)
	local initialSubtitle = config.Subtitle ~= nil and tostring(config.Subtitle) or ""
	local hasSubtitle = initialSubtitle ~= ""
	local titleLabel = makeTextLabel(topbar, {
		Name = "WindowTitle",
		Position = UDim2.fromOffset(16, hasSubtitle and 9 or 0),
		Size = hasSubtitle and UDim2.fromOffset(200, 19) or UDim2.fromOffset(200, TOPBAR_HEIGHT),
		Font = Enum.Font.GothamBold,
		Text = tostring(config.Title or "Spotify UI"),
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 17,
	})

	local subtitleLabel = makeTextLabel(topbar, {
		Name = "WindowSubtitle",
		Position = UDim2.fromOffset(16, 29),
		Size = UDim2.fromOffset(200, 15),
		Font = Enum.Font.Gotham,
		Text = initialSubtitle,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = hasSubtitle,
		ZIndex = 17,
	})

	-- Centered Spotify Encore Home circle + Search Pill group
	local initialSearchWidth = math.clamp(math.floor(baseSize.X * 0.36), 210, 360)
	local searchGroup = create("Frame", {
		Name = "SearchGroup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(initialSearchWidth + 44, SEARCH_BAR_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = topbar,
	})

	local homeButton = makeTextButton(searchGroup, {
		Name = "HomeButton",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Text = "",
		ZIndex = 18,
	})
	addCorner(homeButton, RADIUS_PILL)
	local homeButtonIcon = makeIcon(homeButton, {
		Icon = "home",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(17, 17),
		Color = Theme.Text,
		ZIndex = 19,
	})

	local searchContainer = create("Frame", {
		Name = "SearchBar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 44, 0.5, 0),
		Size = UDim2.fromOffset(initialSearchWidth, SEARCH_BAR_HEIGHT),
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = config.ShowSearch ~= false,
		ZIndex = 18,
		Parent = searchGroup,
	})
	addCorner(searchContainer, RADIUS_PILL)
	local searchStroke = addStroke(searchContainer, Theme.Stroke, 0.72, 1)

	local searchIcon = makeIcon(searchContainer, {
		Icon = "search",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 13, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		Color = Theme.Subtext,
		ZIndex = 19,
	})

	local searchBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.GothamMedium,
		PlaceholderColor3 = Theme.Subtext,
		PlaceholderText = tostring(config.SearchPlaceholder or "What do you want to find?"),
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 19,
		Parent = searchContainer,
	})

	local searchClearButton = makeTextButton(searchContainer, {
		Name = "ClearSearch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 20,
	})
	local searchClearIcon = makeIcon(searchClearButton, {
		Icon = "x",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 21,
	})

	-- Search results popover parented to Main so it never clips against Sidebar or Content
	local searchResults = create("Frame", {
		Name = "SearchResults",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 22, 0, TOPBAR_HEIGHT - 2),
		Size = UDim2.fromOffset(initialSearchWidth, 0),
		BackgroundColor3 = Theme.Popover,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 75,
		Parent = main,
	})
	addCorner(searchResults, RADIUS_MD)
	addStroke(searchResults, Color3.fromRGB(64, 64, 64), 0.22, 1)

	local searchResultsList = create("ScrollingFrame", {
		Name = "Results",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Theme.Muted,
		ScrollBarImageTransparency = 0.45,
		ScrollBarThickness = 3,
		ZIndex = 76,
		Parent = searchResults,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = searchResultsList,
	})

	-- Right window controls (quiet borderless circular icon buttons)
	local minimizeButton = makeTextButton(topbar, {
		Name = "MinimizeButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -48, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 18,
	})
	addCorner(minimizeButton, RADIUS_PILL)
	local minimizeIcon = makeIcon(minimizeButton, {
		Icon = "minus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(15, 15),
		Color = Theme.Subtext,
		ZIndex = 19,
	})

	local closeButton = makeTextButton(topbar, {
		Name = "CloseButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Theme.Danger,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 18,
	})
	addCorner(closeButton, RADIUS_PILL)
	local windowCloseIcon = makeIcon(closeButton, {
		Icon = "x",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(15, 15),
		Color = Theme.Subtext,
		ZIndex = 19,
	})

	-- =====================================================================
	-- BODY CONTAINER (Floating #121212 rounded panels with 8px #000000 gutters)
	-- =====================================================================
	local bodyBottomPad = config.ShowNowPlaying ~= false and initialNowPlayingHeight or GUTTER
	local body = create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(GUTTER, TOPBAR_HEIGHT),
		Size = UDim2.new(1, -GUTTER * 2, 1, -(TOPBAR_HEIGHT + bodyBottomPad)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = main,
	})

	local initialSidebarWidth = math.clamp(math.floor(baseSize.X * 0.215), 192, 218)

	-- LEFT SIDEBAR PANEL (#121212, rounded 8px)
	local sidebar = create("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, initialSidebarWidth, 1, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = body,
	})
	addCorner(sidebar, RADIUS_MD)

	local tabsContainer = create("ScrollingFrame", {
		Name = "Tabs",
		Position = UDim2.fromOffset(8, 10),
		Size = UDim2.new(1, -16, 1, -108),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Theme.Muted,
		ScrollBarImageTransparency = 0.55,
		ScrollBarThickness = 2,
		ZIndex = 6,
		Parent = sidebar,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tabsContainer,
	})

	create("Frame", {
		Name = "SettingsDivider",
		Position = UDim2.new(0, 12, 1, -94),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = Theme.Divider,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})

	local profileTabsContainer = create("Frame", {
		Name = "ProfileTab",
		Position = UDim2.new(0, 8, 1, -86),
		Size = UDim2.new(1, -16, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = profileTabsContainer,
	})

	local settingsTabsContainer = create("Frame", {
		Name = "SettingsTab",
		Position = UDim2.new(0, 8, 1, -46),
		Size = UDim2.new(1, -16, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = settingsTabsContainer,
	})

	-- CENTER CONTENT PANEL (#121212, rounded 8px)
	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(initialSidebarWidth + GUTTER, 0),
		Size = UDim2.new(1, -(initialSidebarWidth + GUTTER), 1, 0),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = body,
	})
	addCorner(content, RADIUS_MD)

	-- Authentic Spotify neutral charcoal ambient wash (rounded corners prevent square bleed)
	local ambientWash = create("Frame", {
		Name = "AmbientWash",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 128),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = content,
	})
	addCorner(ambientWash, RADIUS_MD)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)),
			ColorSequenceKeypoint.new(1, Theme.Panel),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.64),
			NumberSequenceKeypoint.new(0.65, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
		Parent = ambientWash,
	})

	local contentHeader = create("Frame", {
		Name = "PageHeader",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = content,
	})

	local currentTabLabel = makeTextLabel(contentHeader, {
		Name = "CurrentTab",
		Position = UDim2.fromOffset(22, 16),
		Size = UDim2.new(1, -44, 0, 28),
		Font = Enum.Font.GothamBold,
		Text = "",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 22,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 10,
	})

	local pageContainer = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = content,
	})

	-- =====================================================================
	-- DOCKED RIGHT SETTINGS PANEL (#121212, rounded 8px, Spotify Now Playing View)
	-- =====================================================================
	local settingsBackdrop = makeTextButton(body, {
		Name = "SettingsBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 28,
	})

	local initialSettingsWidth =
		math.clamp(math.floor(baseSize.X * 0.295), SETTINGS_PANEL_MIN_WIDTH, SETTINGS_PANEL_MAX_WIDTH)
	local settingsPanel = create("Frame", {
		Name = "SettingsPanel",
		Position = UDim2.new(1, GUTTER, 0, 0),
		Size = UDim2.new(0, initialSettingsWidth, 1, 0),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = false,
		ZIndex = 30,
		Parent = body,
	})
	addCorner(settingsPanel, RADIUS_MD)

	local settingsHeader = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 32,
		Parent = settingsPanel,
	})

	makeTextLabel(settingsHeader, {
		Name = "HeaderTitle",
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -56, 1, 0),
		Font = Enum.Font.GothamBold,
		Text = "Settings",
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 33,
	})

	local settingsCloseButton = makeTextButton(settingsHeader, {
		Name = "CloseSettings",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 34,
	})
	addCorner(settingsCloseButton, RADIUS_PILL)
	local settingsCloseIcon = makeIcon(settingsCloseButton, {
		Icon = "x",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 35,
	})

	local defaultIcon = ""
	if game.GameId > 0 then
		defaultIcon = string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", game.GameId)
	end

	-- Unobstructed Experience Artwork Card (matching real Spotify right panel: text sits BELOW art)
	local settingsHero = create("Frame", {
		Name = "GameHero",
		Position = UDim2.fromOffset(14, 44),
		Size = UDim2.new(1, -28, 0, 84),
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 32,
		Parent = settingsPanel,
	})
	addCorner(settingsHero, RADIUS_MD)

	makeIcon(settingsHero, {
		Icon = "gamepad-2",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(24, 24),
		Color = Theme.Muted,
		ZIndex = 32,
	})

	local settingsGameIcon = create("ImageLabel", {
		Name = "GameImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = tostring(config.GameIcon or defaultIcon),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 33,
		Parent = settingsHero,
	})
	addCorner(settingsGameIcon, RADIUS_MD)

	-- Clean Spotify-style title + creator + green check directly BELOW artwork on #121212
	local settingsGameNameLabel = makeTextLabel(settingsPanel, {
		Name = "GameName",
		Position = UDim2.fromOffset(14, 136),
		Size = UDim2.new(1, -56, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = tostring(config.GameName or game.Name or "Roblox Experience"),
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 33,
	})
	local settingsGameCreatorLabel = makeTextLabel(settingsPanel, {
		Name = "GameCreator",
		Position = UDim2.fromOffset(14, 156),
		Size = UDim2.new(1, -56, 0, 16),
		Font = Enum.Font.Gotham,
		Text = tostring(config.GameCreator or "Experience"),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 33,
	})

	makeIcon(settingsPanel, {
		Icon = "circle-check",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0, 154),
		Size = UDim2.fromOffset(18, 18),
		Color = Theme.AccentHover,
		ZIndex = 33,
	})

	create("Frame", {
		Name = "HeroDivider",
		Position = UDim2.fromOffset(14, 179),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = Theme.Divider,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 33,
		Parent = settingsPanel,
	})

	local settingsPageContainer = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, 184),
		Size = UDim2.new(1, 0, 1, -188),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 33,
		Parent = settingsPanel,
	})

	-- =====================================================================
	-- BOTTOM NOW PLAYING BAR (transparent over Main's rounded #000000 canvas)
	-- =====================================================================
	local nowPlaying = create("Frame", {
		Name = "NowPlaying",
		Position = UDim2.new(0, 0, 1, -initialNowPlayingHeight),
		Size = UDim2.new(1, 0, 0, initialNowPlayingHeight),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = config.ShowNowPlaying ~= false,
		ZIndex = 20,
		Parent = main,
	})

	-- Left: Artwork + Title + Creator + Spotify green verified check
	local gameIconHolder = create("Frame", {
		Name = "GameIconHolder",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 21,
		Parent = nowPlaying,
	})
	addCorner(gameIconHolder, RADIUS_SM)

	makeIcon(gameIconHolder, {
		Icon = "gamepad-2",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		Color = Theme.Muted,
		ZIndex = 21,
	})

	local gameIcon = create("ImageLabel", {
		Name = "GameIcon",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = tostring(config.GameIcon or defaultIcon),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 22,
		Parent = gameIconHolder,
	})
	addCorner(gameIcon, RADIUS_SM)

	local gameNameLabel = makeTextLabel(nowPlaying, {
		Name = "GameName",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 74, 0.5, -9),
		Size = UDim2.fromOffset(200, 20),
		Font = Enum.Font.GothamBold,
		Text = tostring(config.GameName or game.Name or "Roblox Experience"),
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 22,
	})

	makeIcon(nowPlaying, {
		Icon = "circle-check",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 74, 0.5, 10),
		Size = UDim2.fromOffset(13, 13),
		Color = Theme.AccentHover,
		ZIndex = 22,
	})

	local gameCreatorLabel = makeTextLabel(nowPlaying, {
		Name = "GameCreator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 91, 0.5, 10),
		Size = UDim2.fromOffset(182, 16),
		Font = Enum.Font.Gotham,
		Text = tostring(config.GameCreator or "Experience"),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 22,
	})

	-- Center: Authentic Spotify Session Timeline
	local initialTimelineWidth = math.clamp(math.floor(baseSize.X * 0.36), 210, 380)
	local sessionTimerContainer = create("Frame", {
		Name = "SessionTimer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(initialTimelineWidth, 42),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = sessionTimerVisible,
		ZIndex = 22,
		Parent = nowPlaying,
	})

	makeTextLabel(sessionTimerContainer, {
		Name = "Caption",
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 15),
		Font = Enum.Font.GothamMedium,
		Text = tostring(config.SessionTimerText or "Session time"),
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
	})

	local sessionElapsedLabel = makeTextLabel(sessionTimerContainer, {
		Name = "Elapsed",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0, 30),
		Size = UDim2.fromOffset(42, 16),
		Font = Enum.Font.GothamMedium,
		Text = "0:00",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 11,
		ZIndex = 23,
	})

	local sessionTotalLabel = makeTextLabel(sessionTimerContainer, {
		Name = "Total",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0, 30),
		Size = UDim2.fromOffset(46, 16),
		Font = Enum.Font.GothamMedium,
		Text = sessionTimerDuration and formatElapsedTime(sessionTimerDuration) or "Live",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		ZIndex = 23,
	})

	local sessionTrackHitbox = create("Frame", {
		Name = "TrackHitbox",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -2, 0, 30),
		Size = UDim2.new(1, -104, 0, 18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 22,
		Parent = sessionTimerContainer,
	})

	local sessionTimerTrack = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = Theme.Track,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 22,
		Parent = sessionTrackHitbox,
	})
	addCorner(sessionTimerTrack, RADIUS_PILL)

	local sessionTimerFill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = sessionTimerTrack,
	})
	addCorner(sessionTimerFill, RADIUS_PILL)

	local sessionTimerKnob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Theme.Text,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = sessionTimerTrack,
	})
	addCorner(sessionTimerKnob, RADIUS_PILL)

	maid:Give(sessionTrackHitbox.MouseEnter:Connect(function()
		playTween(sessionTimerFill, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Accent })
		playTween(sessionTimerKnob, FAST_TWEEN_INFO, {
			BackgroundTransparency = 0,
			Size = UDim2.fromOffset(12, 12),
		})
	end))
	maid:Give(sessionTrackHitbox.MouseLeave:Connect(function()
		playTween(sessionTimerFill, FAST_TWEEN_INFO, { BackgroundColor3 = Theme.Text })
		playTween(sessionTimerKnob, FAST_TWEEN_INFO, {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(10, 10),
		})
	end))

	-- Right: Quiet Spotify utility cluster (Right-panel toggle + muted UI scale controls)
	local rightUtility = create("Frame", {
		Name = "UtilityControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(146, 32),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = nowPlaying,
	})

	local bottomSettingsButton = makeTextButton(rightUtility, {
		Name = "SettingsPanelToggle",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 24,
	})
	addCorner(bottomSettingsButton, RADIUS_PILL)
	local bottomSettingsIcon = makeIcon(bottomSettingsButton, {
		Icon = "panel-right",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		Color = Theme.Subtext,
		ZIndex = 25,
	})
	local bottomSettingsDot = create("Frame", {
		Name = "ActiveDot",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -1),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = Theme.AccentHover,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = bottomSettingsButton,
	})
	addCorner(bottomSettingsDot, RADIUS_PILL)

	create("Frame", {
		Name = "UtilityDivider",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 36, 0.5, 0),
		Size = UDim2.fromOffset(1, 16),
		BackgroundColor3 = Theme.Divider,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = rightUtility,
	})

	local scaleControls = create("Frame", {
		Name = "ScaleControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(102, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = rightUtility,
	})

	local scaleMinus = makeTextButton(scaleControls, {
		Name = "ScaleMinus",
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 25,
	})
	addCorner(scaleMinus, RADIUS_PILL)
	local scaleMinusIcon = makeIcon(scaleMinus, {
		Icon = "minus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 26,
	})

	-- Quiet tabular scale readout (click to reset to 100%)
	local scaleLabel = makeTextButton(scaleControls, {
		Name = "ScaleValue",
		Position = UDim2.fromOffset(28, 1),
		Size = UDim2.fromOffset(46, 26),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "100%",
		TextColor3 = Theme.Subtext,
		TextSize = 12,
		ZIndex = 25,
	})
	addCorner(scaleLabel, RADIUS_SM + 2)

	local scalePlus = makeTextButton(scaleControls, {
		Name = "ScalePlus",
		Position = UDim2.fromOffset(76, 1),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 25,
	})
	addCorner(scalePlus, RADIUS_PILL)
	local scalePlusIcon = makeIcon(scalePlus, {
		Icon = "plus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 26,
	})

	-- =====================================================================
	-- COMPACT DRAGGABLE MINI PLAYER (Spotify PiP Card: crisp #181818 surface)
	-- =====================================================================
	local miniPlayer = create("CanvasGroup", {
		Name = "MiniPlayer",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -MINI_PLAYER_MARGIN, 1, -MINI_PLAYER_MARGIN),
		Size = UDim2.fromOffset(MINI_PLAYER_SIZE.X, MINI_PLAYER_SIZE.Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 120,
		Parent = screenGui,
	})
	local miniScale = create("UIScale", { Scale = 1, Parent = miniPlayer })

	local miniSurface = create("Frame", {
		Name = "Surface",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.PanelAlt,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 121,
		Parent = miniPlayer,
	})
	addCorner(miniSurface, RADIUS_LG)
	addStroke(miniSurface, Theme.Outline, 0.2, 1)

	local miniDragHandle = create("Frame", {
		Name = "DragHandle",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 122,
		Parent = miniSurface,
	})

	local miniThumbHolder = create("Frame", {
		Name = "ThumbHolder",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 123,
		Parent = miniSurface,
	})
	addCorner(miniThumbHolder, RADIUS_SM)

	makeIcon(miniThumbHolder, {
		Icon = "gamepad-2",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		Color = Theme.Muted,
		ZIndex = 123,
	})

	local miniGameIcon = create("ImageLabel", {
		Name = "GameIcon",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = tostring(config.GameIcon or defaultIcon),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 124,
		Parent = miniThumbHolder,
	})
	addCorner(miniGameIcon, RADIUS_SM)

	local miniGameNameLabel = makeTextLabel(miniSurface, {
		Name = "GameName",
		Position = UDim2.fromOffset(70, 14),
		Size = UDim2.new(1, -112, 0, 19),
		Font = Enum.Font.GothamBold,
		Text = tostring(config.GameName or game.Name or "Roblox Experience"),
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 125,
	})

	local miniGameCreatorLabel = makeTextLabel(miniSurface, {
		Name = "GameCreator",
		Position = UDim2.fromOffset(70, 35),
		Size = UDim2.new(1, -174, 0, 16),
		Font = Enum.Font.Gotham,
		Text = tostring(config.GameCreator or "Experience"),
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 125,
	})

	local expandButton = makeTextButton(miniSurface, {
		Name = "ExpandButton",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 128,
	})
	addCorner(expandButton, RADIUS_PILL)
	local expandIcon = makeIcon(expandButton, {
		Icon = "maximize-2",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Color = Theme.Subtext,
		ZIndex = 129,
	})

	-- Quiet inline scale controls on right side of MiniPlayer (aligned cleanly with creator row)
	local miniControls = create("Frame", {
		Name = "MiniScaleControls",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 34),
		Size = UDim2.fromOffset(82, 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 127,
		Parent = miniSurface,
	})
	local miniScaleMinus = makeTextButton(miniControls, {
		Name = "MiniScaleMinus",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 128,
	})
	addCorner(miniScaleMinus, RADIUS_PILL)
	local miniScaleMinusIcon = makeIcon(miniScaleMinus, {
		Icon = "minus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		Color = Theme.Subtext,
		ZIndex = 129,
	})

	local miniScaleLabel = makeTextButton(miniControls, {
		Name = "MiniScaleValue",
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "100%",
		TextColor3 = Theme.Subtext,
		TextSize = 11,
		ZIndex = 128,
	})
	addCorner(miniScaleLabel, RADIUS_SM)

	local miniScalePlus = makeTextButton(miniControls, {
		Name = "MiniScalePlus",
		Position = UDim2.fromOffset(60, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Theme.CardHover,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 128,
	})
	addCorner(miniScalePlus, RADIUS_PILL)
	local miniScalePlusIcon = makeIcon(miniScalePlus, {
		Icon = "plus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		Color = Theme.Subtext,
		ZIndex = 129,
	})

	-- Clean bottom session timeline bar in MiniPlayer (symmetric 12px side margins)
	local miniSessionElapsedLabel = makeTextLabel(miniSurface, {
		Name = "MiniElapsed",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 1, -17),
		Size = UDim2.fromOffset(38, 14),
		Font = Enum.Font.GothamMedium,
		Text = "0:00",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 11,
		Visible = sessionTimerVisible,
		ZIndex = 125,
	})

	local miniSessionTotalLabel = makeTextLabel(miniSurface, {
		Name = "MiniTotal",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 1, -17),
		Size = UDim2.fromOffset(44, 14),
		Font = Enum.Font.GothamMedium,
		Text = sessionTimerDuration and formatElapsedTime(sessionTimerDuration) or "Live",
		TextColor3 = Theme.Subtext,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 11,
		Visible = sessionTimerVisible,
		ZIndex = 125,
	})

	local miniSessionTrack = create("Frame", {
		Name = "MiniSessionTrack",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -3, 1, -17),
		Size = UDim2.new(1, -118, 0, 3),
		BackgroundColor3 = Theme.Track,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = sessionTimerVisible,
		ZIndex = 125,
		Parent = miniSurface,
	})
	addCorner(miniSessionTrack, RADIUS_PILL)

	local miniSessionFill = create("Frame", {
		Name = "MiniSessionFill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.AccentHover,
		BorderSizePixel = 0,
		ZIndex = 126,
		Parent = miniSessionTrack,
	})
	addCorner(miniSessionFill, RADIUS_PILL)

	-- =====================================================================
	-- NOTIFICATION CONTAINER (bottom-right upward stack)
	-- =====================================================================
	local notificationContainer = create("Frame", {
		Name = "Notifications",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 200,
		Parent = screenGui,
	})
	local notificationPadding = create("UIPadding", {
		PaddingTop = UDim.new(0, 18),
		PaddingBottom = UDim.new(0, 18),
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
		Parent = notificationContainer,
	})
	local notificationScale = create("UIScale", { Scale = 1, Parent = notificationContainer })
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Parent = notificationContainer,
	})

	local window = setmetatable({
		_maid = maid,
		_cameraMaid = cameraMaid,
		_modeMaid = Maid.new(),
		_modeTransitionId = 0,
		_screenGui = screenGui,
		_outline = outline,
		_outlineStroke = outlineStroke,
		_outlineScale = outlineScale,
		_main = main,
		_uiScale = uiScale,
		_body = body,
		_sidebar = sidebar,
		_sidebarWidth = initialSidebarWidth,
		_content = content,
		_titleLabel = titleLabel,
		_subtitleLabel = subtitleLabel,
		_tabsContainer = tabsContainer,
		_profileTabsContainer = profileTabsContainer,
		_settingsTabsContainer = settingsTabsContainer,
		_currentTabLabel = currentTabLabel,
		_searchGroup = searchGroup,
		_searchContainer = searchContainer,
		_searchStroke = searchStroke,
		_searchIcon = searchIcon,
		_searchBox = searchBox,
		_searchClearButton = searchClearButton,
		_searchResults = searchResults,
		_searchResultsList = searchResultsList,
		_searchResultsMaid = Maid.new(),
		_searchEnabled = config.ShowSearch ~= false,
		_searchController = nil,
		_loadingController = nil,
		_searchBarWidth = initialSearchWidth,
		_maxSearchResults = math.max(tonumber(config.MaxSearchResults) or DEFAULT_SEARCH_RESULTS, 1),
		_pageContainer = pageContainer,
		_settingsPageContainer = settingsPageContainer,
		_settingsBackdrop = settingsBackdrop,
		_settingsPanel = settingsPanel,
		_settingsPanelOpen = false,
		_settingsDocked = true,
		_settingsPanelWidth = initialSettingsWidth,
		_settingsGameIcon = settingsGameIcon,
		_settingsGameNameLabel = settingsGameNameLabel,
		_settingsGameCreatorLabel = settingsGameCreatorLabel,
		_bottomSettingsIcon = bottomSettingsIcon,
		_bottomSettingsDot = bottomSettingsDot,
		_scaleLabel = scaleLabel,
		_scaleControls = scaleControls,
		_nowPlaying = nowPlaying,
		_gameIcon = gameIcon,
		_gameNameLabel = gameNameLabel,
		_gameCreatorLabel = gameCreatorLabel,
		_sessionTimerContainer = sessionTimerContainer,
		_sessionTimerFill = sessionTimerFill,
		_sessionTimerKnob = sessionTimerKnob,
		_sessionElapsedLabel = sessionElapsedLabel,
		_sessionTotalLabel = sessionTotalLabel,
		_miniPlayer = miniPlayer,
		_miniScale = miniScale,
		_miniGameIcon = miniGameIcon,
		_miniGameNameLabel = miniGameNameLabel,
		_miniGameCreatorLabel = miniGameCreatorLabel,
		_miniSessionTrack = miniSessionTrack,
		_miniSessionFill = miniSessionFill,
		_miniSessionElapsedLabel = miniSessionElapsedLabel,
		_miniSessionTotalLabel = miniSessionTotalLabel,
		_miniScaleLabel = miniScaleLabel,
		_miniWasDragged = false,
		_sessionStartedAt = os.clock(),
		_sessionTimerDuration = sessionTimerDuration,
		_sessionTimerVisible = sessionTimerVisible,
		_sessionLastDisplayedSecond = -1,
		_nowPlayingVisible = config.ShowNowPlaying ~= false,
		_notificationContainer = notificationContainer,
		_notificationPadding = notificationPadding,
		_notificationScale = notificationScale,
		_notificationCounter = 0,
		_tabs = {},
		_currentTab = nil,
		_profileTab = nil,
		_settingsTab = nil,
		_configManager = nil,
		_keybind = initialKeybind,
		_keybindListeners = {},
		_activeKeybindPicker = nil,
		_capturedKeybindInput = nil,
		_baseSize = baseSize,
		_userScale = math.clamp(tonumber(config.Scale) or 1, minScale, maxScale),
		_minScale = minScale,
		_maxScale = maxScale,
		_autoScale = config.AutoScale ~= false,
		_maxAutoScale = math.max(tonumber(config.MaxAutoScale) or 1.2, 0.25),
		_viewportMargin = tonumber(config.ViewportMargin) or 20,
		_closeBehavior = config.CloseBehavior == "Hide" and "Hide" or "Destroy",
		_closing = false,
		_destroyOnClose = false,
		_animationsEnabled = config.Animations ~= false,
		_visible = false,
		_minimized = config.Minimized == true,
		_visibilityAnimating = false,
		_visibilityTweens = {},
		_visibilityConnection = nil,
		_effectiveScale = 1,
		_miniEffectiveScale = 1,
		_destroyed = false,
	}, WindowMethods)

	-- Keep components added inside SettingsPanel above its surface ZIndex
	local function elevateSettingsDescendant(descendant)
		if descendant:IsA("GuiObject") and descendant.ZIndex < 30 then
			descendant.ZIndex += 30
		end
	end
	for _, descendant in ipairs(settingsPanel:GetDescendants()) do
		elevateSettingsDescendant(descendant)
	end
	maid:Give(settingsPanel.DescendantAdded:Connect(elevateSettingsDescendant))

	maid:Give(main:GetPropertyChangedSignal("Position"):Connect(function()
		window:_syncWindowLayers()
	end))
	maid:Give(main:GetPropertyChangedSignal("Size"):Connect(function()
		window:_syncWindowLayers()
	end))
	maid:Give(function()
		window:_cancelVisibilityTweens()
		window:_cancelResponsiveTweens()
		if window._modeMaid then
			window._modeMaid:Cleanup()
		end
		if window._searchResultsMaid then
			window._searchResultsMaid:Cleanup()
		end
		if window._settingsPanelConnection then
			window._settingsPanelConnection:Disconnect()
			window._settingsPanelConnection = nil
		end
		for _, key in ipairs({ "_settingsPanelTween", "_settingsBackdropTween", "_settingsContentTween" }) do
			if window[key] then
				window[key]:Cancel()
				window[key] = nil
			end
		end
	end)

	local loadingController = LoadingController.new(window, screenGui, config)
	window._loadingController = loadingController
	maid:Give(loadingController)

	local searchController = SearchController.new(window, {
		Container = searchContainer,
		Stroke = searchStroke,
		Icon = searchIcon,
		Input = searchBox,
		ClearButton = searchClearButton,
		ClearIcon = searchClearIcon,
	}, config)
	window._searchController = searchController
	maid:Give(searchController)

	window:_updateSessionTimer(0)
	maid:Give(RunService.Heartbeat:Connect(function()
		if not window._destroyed and window._sessionTimerVisible then
			window:_updateSessionTimer(window:GetSessionElapsed())
		end
	end))

	-- Interactive states for chrome buttons
	bindIconButton(homeButton, maid, homeButtonIcon, {
		NormalBg = Color3.fromRGB(31, 31, 31),
		NormalBgTransparency = 0,
		HoverBg = Theme.InputHover,
		HoverBgTransparency = 0,
		PressedBg = Theme.CardPressed,
		NormalIcon = Theme.Text,
		HoverIcon = Theme.Text,
	})
	maid:Give(homeButton.MouseButton1Click:Connect(function()
		for _, candidate in ipairs(window._tabs) do
			if not candidate._destroyed and not candidate._isSettings then
				window:SelectTab(candidate)
				break
			end
		end
	end))
	bindIconButton(minimizeButton, maid, minimizeIcon)
	bindIconButton(closeButton, maid, windowCloseIcon, {
		HoverBg = Theme.Danger,
		PressedBg = Color3.fromRGB(196, 16, 35),
		NormalIcon = Theme.Subtext,
		HoverIcon = Theme.Text,
	})
	bindIconButton(settingsCloseButton, maid, settingsCloseIcon)
	bindIconButton(scaleMinus, maid, scaleMinusIcon)
	bindIconButton(scalePlus, maid, scalePlusIcon)
	bindIconButton(miniScaleMinus, maid, miniScaleMinusIcon)
	bindIconButton(miniScalePlus, maid, miniScalePlusIcon)
	bindIconButton(expandButton, maid, expandIcon)

	maid:Give(bottomSettingsButton.MouseEnter:Connect(function()
		playTween(bottomSettingsButton, FAST_TWEEN_INFO, { BackgroundTransparency = 0 })
		if not window._settingsPanelOpen then
			setIconColor(bottomSettingsIcon, Theme.Text, FAST_TWEEN_INFO)
		end
	end))
	maid:Give(bottomSettingsButton.MouseLeave:Connect(function()
		playTween(bottomSettingsButton, FAST_TWEEN_INFO, { BackgroundTransparency = 1 })
		if not window._settingsPanelOpen then
			setIconColor(bottomSettingsIcon, Theme.Subtext, FAST_TWEEN_INFO)
		end
	end))
	maid:Give(bottomSettingsButton.MouseButton1Click:Connect(function()
		window:ToggleSettingsPanel()
	end))

	for _, scaleBtn in ipairs({ scaleLabel, miniScaleLabel }) do
		maid:Give(scaleBtn.MouseEnter:Connect(function()
			playTween(scaleBtn, FAST_TWEEN_INFO, {
				BackgroundTransparency = 0,
				TextColor3 = Theme.Text,
			})
		end))
		maid:Give(scaleBtn.MouseLeave:Connect(function()
			playTween(scaleBtn, FAST_TWEEN_INFO, {
				BackgroundTransparency = 1,
				TextColor3 = Theme.Subtext,
			})
		end))
		maid:Give(scaleBtn.MouseButton1Click:Connect(function()
			window:SetScale(1)
		end))
	end

	local function changeScale(delta)
		window:SetScale(window:GetScale() + delta)
	end

	maid:Give(scaleMinus.MouseButton1Click:Connect(function()
		changeScale(-0.1)
	end))
	maid:Give(scalePlus.MouseButton1Click:Connect(function()
		changeScale(0.1)
	end))
	maid:Give(miniScaleMinus.MouseButton1Click:Connect(function()
		changeScale(-0.1)
	end))
	maid:Give(miniScalePlus.MouseButton1Click:Connect(function()
		changeScale(0.1)
	end))
	maid:Give(minimizeButton.MouseButton1Click:Connect(function()
		window:SetMinimized(true)
	end))
	maid:Give(expandButton.MouseButton1Click:Connect(function()
		window:SetMinimized(false)
	end))
	maid:Give(settingsCloseButton.MouseButton1Click:Connect(function()
		window:SetSettingsPanelVisible(false)
	end))
	maid:Give(settingsBackdrop.MouseButton1Click:Connect(function()
		window:SetSettingsPanelVisible(false)
	end))
	maid:Give(closeButton.MouseButton1Click:Connect(function()
		window:Close()
	end))

	-- Window Dragging (Topbar)
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.new()
	local startCenter = Vector2.new()

	maid:Give(dragHandle.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragInput = input
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startCenter = main.AbsolutePosition + main.AbsoluteSize / 2
		end
	end))

	maid:Give(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
		local isTrackedTouch = dragInput and dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
		if not isMouseMovement and not isTrackedTouch then
			return
		end

		local camera = Workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local currentPosition = Vector2.new(input.Position.X, input.Position.Y)
		local desiredCenter = startCenter + (currentPosition - dragStart)

		main.Position =
			UDim2.fromScale(desiredCenter.X / math.max(viewport.X, 1), desiredCenter.Y / math.max(viewport.Y, 1))
		window:_clampToViewport(viewport, window:GetEffectiveScale())
	end))

	maid:Give(UserInputService.InputEnded:Connect(function(input)
		local endedMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local endedTouch = dragInput and dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
		if dragging and (endedMouse or endedTouch) then
			dragging = false
			dragInput = nil
		end
	end))

	-- Mini Player Dragging
	local miniDragging = false
	local miniDragInput = nil
	local miniDragStart = Vector2.new()
	local miniStartAnchor = Vector2.new()

	maid:Give(miniDragHandle.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			miniDragging = true
			miniDragInput = input
			miniDragStart = Vector2.new(input.Position.X, input.Position.Y)
			local camera = Workspace.CurrentCamera
			local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
			local position = miniPlayer.Position
			miniStartAnchor = Vector2.new(
				viewport.X * position.X.Scale + position.X.Offset,
				viewport.Y * position.Y.Scale + position.Y.Offset
			)
		end
	end))

	maid:Give(UserInputService.InputChanged:Connect(function(input)
		if not miniDragging then
			return
		end
		local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
		local isTrackedTouch = miniDragInput
			and miniDragInput.UserInputType == Enum.UserInputType.Touch
			and input == miniDragInput
		if not isMouseMovement and not isTrackedTouch then
			return
		end

		local camera = Workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local currentPosition = Vector2.new(input.Position.X, input.Position.Y)
		local dragDelta = currentPosition - miniDragStart
		if not window._miniWasDragged and dragDelta.Magnitude < 4 then
			return
		end
		local desiredAnchor = miniStartAnchor + dragDelta
		local renderedSize = MINI_PLAYER_SIZE * (window._miniEffectiveScale or 1)

		desiredAnchor = Vector2.new(
			math.clamp(desiredAnchor.X, renderedSize.X + 6, math.max(renderedSize.X + 6, viewport.X - 6)),
			math.clamp(desiredAnchor.Y, renderedSize.Y + 6, math.max(renderedSize.Y + 6, viewport.Y - 6))
		)

		window._miniWasDragged = true
		miniPlayer.AnchorPoint = Vector2.new(1, 1)
		miniPlayer.Position =
			UDim2.fromScale(desiredAnchor.X / math.max(viewport.X, 1), desiredAnchor.Y / math.max(viewport.Y, 1))
	end))

	maid:Give(UserInputService.InputEnded:Connect(function(input)
		local endedMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local endedTouch = miniDragInput
			and miniDragInput.UserInputType == Enum.UserInputType.Touch
			and input == miniDragInput
		if miniDragging and (endedMouse or endedTouch) then
			miniDragging = false
			miniDragInput = nil
		end
	end))

	-- Global Keybind toggle
	maid:Give(UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if window._capturedKeybindInput == input then
			window._capturedKeybindInput = nil
			return
		end

		if
			window._activeKeybindPicker ~= nil
			or (window._loadingController and window._loadingController:IsRunning())
			or gameProcessedEvent
			or UserInputService:GetFocusedTextBox() ~= nil
			or input.UserInputType ~= Enum.UserInputType.Keyboard
			or window._keybind == nil
		then
			return
		end

		if input.KeyCode == window._keybind then
			window:ToggleVisible()
		end
	end))

	maid:Give(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		window:_bindCurrentCamera()
	end))

	-- Automatic experience metadata lookup
	if config.GameCreator == nil or config.GameName == nil then
		local infoTaskId
		infoTaskId = maid:Give(task.spawn(function()
			local ok, productInfo = pcall(function()
				return MarketplaceService:GetProductInfoAsync(game.PlaceId, Enum.InfoType.Asset)
			end)

			if ok and type(productInfo) == "table" and not window._destroyed then
				local update = {}
				if config.GameName == nil and productInfo.Name then
					update.Name = tostring(productInfo.Name)
				end

				if config.GameCreator == nil then
					local creator = productInfo.Creator
					local creatorName
					if type(creator) == "table" then
						creatorName = creator.Name or creator.CreatorName
					elseif type(creator) == "string" then
						creatorName = creator
					end
					update.Creator = creatorName and creatorName ~= "" and tostring(creatorName) or "Unknown creator"
				end
				window:SetGameInfo(update)
			elseif config.GameCreator == nil and not window._destroyed then
				window:SetGameInfo({ Creator = "Unknown creator" })
			end

			maid:Forget(infoTaskId)
		end))
	end

	window._configManager = ConfigManager.new(window, config.ConfigFolder)
	window:_createProfileTab()
	window:_createSettingsTab()
	local initialSelectionTaskId
	initialSelectionTaskId = maid:Give(task.defer(function()
		maid:Forget(initialSelectionTaskId)
		if not window._destroyed and not window._currentTab then
			if window._profileTab then
				window:SelectTab(window._profileTab)
			elseif window._settingsTab then
				window:SelectTab(window._settingsTab)
			end
		end
	end))

	if config.AutoLoad ~= false then
		local autoloadTaskId
		autoloadTaskId = maid:Give(task.delay(0.25, function()
			maid:Forget(autoloadTaskId)
			if not window._destroyed and window._configManager then
				window._configManager:TryAutoload(config.NotifyAutoload ~= false)
			end
		end))
	end

	local initialScaleText = string.format("%d%%", math.floor(window._userScale * 100 + 0.5))
	window._scaleLabel.Text = initialScaleText
	window._miniScaleLabel.Text = initialScaleText
	window:_syncWindowLayers()
	window:_bindCurrentCamera()
	if loadingController:IsEnabled() then
		window:_setLayerVisibility(false)
		loadingController:Play()
	else
		window:SetVisible(true, config.AnimateOnStart == false)
	end

	self._windows[window] = true
	self._lastWindow = window
	if config.AllowMultiple ~= true then
		local sharedEnv = (type(getgenv) == "function" and getgenv()) or _G
		if sharedEnv then
			sharedEnv.__SpotifyUI_ActiveInstance = {
				Library = self,
				Window = window,
				DestroyAll = function()
					self:DestroyAll()
				end,
				Destroy = function()
					window:Destroy()
				end,
			}
		end
	end
	return window
end

function Library:Notify(config)
	assert(
		self._lastWindow and not self._lastWindow._destroyed,
		"[SpotifyUI] Create a window before sending notifications."
	)
	return self._lastWindow:Notify(config)
end

function Library:DestroyAll()
	local windows = {}
	for window in pairs(self._windows) do
		table.insert(windows, window)
	end
	for _, window in ipairs(windows) do
		window:Destroy()
	end
end

Library.Theme = Theme
Library.LucideUrl = LUCIDE_SOURCE_URL
Library.LucideDocumentation = "https://github.com/latte-soft/lucide-roblox"

return Library

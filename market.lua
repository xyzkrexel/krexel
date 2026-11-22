--[[
    Krexel Hub - Grow A Garden: Trade World (Standalone All-in-One Distribution)
    Compiled At: 2026-11-22 12:34:51
    Universal Executor & Device Support
--]]

pcall(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
end)

-- Security Check: Only execute on Grow A Garden Trade World (PlaceId: 129954712878723)
local SUPPORTED_PLACES = {
    [129954712878723] = "Grow A Garden: Trade World",
}

local currentPlaceId = tonumber(game.PlaceId)

if not currentPlaceId or not SUPPORTED_PLACES[currentPlaceId] then
    local currentPlaceStr = tostring(game.PlaceId)
    local currentGameStr = tostring(game.GameId)
    warn("[Krexel Hub] Execution blocked: Unsupported Game / World (GameId: " .. currentGameStr .. ", PlaceId: " .. currentPlaceStr .. "). This script only runs on Grow A Garden: Trade World!")
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Krexel Hub",
            Text = "Unsupported World! This script only runs on Grow A Garden: Trade World.",
            Duration = 7,
        })
    end)
    return
end

local __modules = {}
local __cache = {}

local function __require(name)
    if __cache[name] then
        return __cache[name]
    end
    local factory = __modules[name]
    if not factory then
        error("[Krexel Bundler] Module not found: " .. tostring(name))
    end
    local result = factory()
    __cache[name] = result
    return result
end

-- MODULE: src.core.ui_library
__modules["src.core.ui_library"] = function()
--!strict
--[[
    Krexel UI Library for Roblox Scripts (v4.5 Flagship Edition)
    Design Philosophy:
      - Neutral Obsidian Desktop Aesthetic (Linear / macOS / Maclib inspired)
      - Fluid Quint-Out Height Interpolation on Collapsible Sections, Dropdowns, and Color Pickers
      - Cross-Tab Global Search Bar with Match Badges and Empty State
      - Live Accent / Theme Preset Engine + Bottom-Right Window Resize Grip
      - Complete Roblox Script Feature Set:
          1. Toggle Switch (+ Optional Inline Keybind & Locked State)
          2. Single-Axis Slider + Direct Number Input TextBox (Integer & Float/Decimal)
          3. Dual-Thumb Range Slider (Min-Max Interval + Direct Input)
          4. Number Stepper (- / Value / + Counter)
          5. Segmented Control Pill Bar (Inline 2-4 Mode Selector)
          6. Dropdown Select (Single-Select, Multi-Select with Select All/Clear, Search Filter, Dynamic Refresh)
          7. Live Player Dropdown (Auto-populated from game.Players with Refresh)
          8. Action Button (Standard, Confirm-on-Click Danger Button, & Dual Split Buttons)
          9. Text Input Box & Copyable Read-Only Box (Dedicated Copy Pill + setclipboard)
         10. Keybind Picker (Toggle / Hold / Always modes + Keyboard & Mouse listener)
         11. Color Picker (2D SV Canvas + Hue/Sat/Val Sliders +Preset Swatches + #HEX + Chroma Mode)
         12. Live Telemetry StatGrid (2-4 Column Bento Metrics), KeyValue Row, ProgressBar, Label, Paragraph, & Divider
         13. Built-in Flag & Config System (Save / Load / List / Delete / Reset JSON via writefile/readfile)
         14. Floating Re-Open Pill when Window is hidden + Animated Toast Notification Stack with Progress Bar
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer

local Theme = {
	WindowBg = Color3.fromRGB(16, 16, 19),
	SidebarBg = Color3.fromRGB(19, 19, 23),
	SectionBg = Color3.fromRGB(24, 24, 29),
	SectionHeaderOpen = Color3.fromRGB(28, 28, 35),
	SectionHover = Color3.fromRGB(30, 30, 38),
	RowHover = Color3.fromRGB(31, 31, 39),
	ControlBg = Color3.fromRGB(14, 14, 17),
	ControlFill = Color3.fromRGB(35, 35, 44),
	ControlHover = Color3.fromRGB(44, 44, 55),
	TabActiveBg = Color3.fromRGB(31, 31, 39),
	Hairline = Color3.fromRGB(255, 255, 255),
	Accent = Color3.fromRGB(99, 102, 241),
	AccentSoft = Color3.fromRGB(129, 140, 248),
	Online = Color3.fromRGB(52, 211, 153),
	Warning = Color3.fromRGB(251, 191, 36),
	Danger = Color3.fromRGB(248, 113, 113),
	TextPrimary = Color3.fromRGB(244, 244, 246),
	TextSecondary = Color3.fromRGB(180, 180, 192),
	TextMuted = Color3.fromRGB(138, 138, 150),
}

local ThemePresets: { [string]: { Accent: Color3, AccentSoft: Color3 } } = {
	["Indigo (Default)"] = {
		Accent = Color3.fromRGB(99, 102, 241),
		AccentSoft = Color3.fromRGB(129, 140, 248),
	},
	["Emerald Cyber"] = {
		Accent = Color3.fromRGB(16, 185, 129),
		AccentSoft = Color3.fromRGB(52, 211, 153),
	},
	["Crimson Rose"] = {
		Accent = Color3.fromRGB(244, 63, 94),
		AccentSoft = Color3.fromRGB(251, 113, 133),
	},
	["Amber Gold"] = {
		Accent = Color3.fromRGB(245, 158, 11),
		AccentSoft = Color3.fromRGB(251, 191, 36),
	},
	["Sky Cyan"] = {
		Accent = Color3.fromRGB(6, 182, 212),
		AccentSoft = Color3.fromRGB(34, 211, 238),
	},
	["Violet Pulse"] = {
		Accent = Color3.fromRGB(139, 92, 246),
		AccentSoft = Color3.fromRGB(167, 139, 250),
	},
}

export type StatGridItem = {
	Title: string,
	Value: string,
}

export type SegmentedOptions = {
	Title: string,
	Description: string?,
	Options: { string },
	Default: string?,
	Flag: string?,
	Callback: ((selected: string) -> ())?,
}

export type KeyValueOptions = {
	Title: string,
	Value: string,
	ValueColor: Color3?,
}

export type WindowOptions = {
	Title: string?,
	Subtitle: string?,
	ToggleKey: Enum.KeyCode?,
	Size: UDim2?,
	ConfigFolder: string?,
	OnUnload: (() -> ())?,
}

export type TabOptions = {
	Title: string,
	Icon: string?, -- "dashboard" | "toggle" | "slider" | "dropdown" | "input" | "color" | "config"
}

export type SectionOptions = {
	Title: string,
	Subtitle: string?,
	Opened: boolean?, -- Default: false (tertutup)
}

export type SliderOptions = {
	Title: string,
	Description: string?,
	Min: number?,
	Max: number?,
	Default: number?,
	Step: number?,
	Suffix: string?,
	Flag: string?,
	Callback: ((value: number) -> ())?,
}

export type RangeSliderOptions = {
	Title: string,
	Description: string?,
	Min: number?,
	Max: number?,
	DefaultMin: number?,
	DefaultMax: number?,
	Step: number?,
	Suffix: string?,
	Flag: string?,
	Callback: ((minVal: number, maxVal: number) -> ())?,
}

export type StepperOptions = {
	Title: string,
	Description: string?,
	Min: number?,
	Max: number?,
	Default: number?,
	Step: number?,
	Suffix: string?,
	Flag: string?,
	Callback: ((value: number) -> ())?,
}

export type DropdownOptions = {
	Title: string,
	Description: string?,
	Options: { string }?,
	Default: (string | { string })?,
	Multi: boolean?,
	Searchable: boolean?,
	Flag: string?,
	Callback: ((selected: any) -> ())?,
}

export type ToggleOptions = {
	Title: string,
	Description: string?,
	Default: boolean?,
	Keybind: Enum.KeyCode?,
	Locked: boolean?,
	Flag: string?,
	Callback: ((state: boolean) -> ())?,
}

export type ButtonOptions = {
	Title: string,
	Description: string?,
	Confirm: boolean?,
	Callback: (() -> ())?,
}

export type DualButtonOptions = {
	LeftTitle: string,
	RightTitle: string,
	LeftCallback: (() -> ())?,
	RightCallback: (() -> ())?,
}

export type InputOptions = {
	Title: string,
	Description: string?,
	Placeholder: string?,
	Default: string?,
	Numeric: boolean?,
	ClearOnFocus: boolean?,
	Flag: string?,
	Callback: ((text: string) -> ())?,
}

export type CopyBoxOptions = {
	Title: string,
	Description: string?,
	Value: string,
}

export type KeybindOptions = {
	Title: string,
	Description: string?,
	Default: Enum.KeyCode?,
	Mode: ("Toggle" | "Hold")?,
	Flag: string?,
	Callback: ((active: boolean) -> ())?,
	ChangedCallback: ((newKey: Enum.KeyCode?) -> ())?,
}

export type ColorPickerOptions = {
	Title: string,
	Description: string?,
	Default: Color3?,
	AllowRainbow: boolean?,
	Flag: string?,
	Callback: ((color: Color3) -> ())?,
}

export type ProgressBarOptions = {
	Title: string,
	Value: number?,
	Max: number?,
	Suffix: string?,
}

export type ParagraphOptions = {
	Title: string,
	Content: string,
}

export type NotifyOptions = {
	Title: string?,
	Content: string?,
	Duration: number?,
	Type: ("Info" | "Success" | "Warning" | "Error")?,
}

export type DialogOptions = {
	Title: string?,
	Content: string?,
	ConfirmText: string?,
	CancelText: string?,
	Danger: boolean?,
	OnConfirm: (() -> ())?,
	OnCancel: (() -> ())?,
}


Theme.Font = Enum.Font.GothamMedium
Theme.FontBold = Enum.Font.GothamBold
Theme.Background = Theme.WindowBg
Theme.Header = Theme.SidebarBg
Theme.Card = Theme.SectionBg
Theme.Border = Theme.Hairline
Theme.Text = Theme.TextPrimary

local UILibrary = {}
UILibrary.Theme = Theme
UILibrary.Toggles = {}
UILibrary.Inputs = {}
UILibrary.Dropdowns = {}
UILibrary.Flags = {}
UILibrary._ActiveWindow = nil

local function elevateThread()
	local genv = (typeof(getgenv) == "function" and getgenv()) or nil
	local g = getfenv and getfenv() or _G
	local setid = (genv and (genv.setthreadidentity or genv.set_thread_identity))
		or (g and ((g :: any).setthreadidentity or (g :: any).set_thread_identity))
		or (type(setthreadidentity) == "function" and setthreadidentity)
		or (type(set_thread_identity) == "function" and set_thread_identity)
		or (_G :: any).setthreadidentity
		or (_G :: any).set_thread_identity
	if type(setid) == "function" then
		local ok = pcall(setid, 8)
		if not ok then
			pcall(setid, 7)
		end
	end
end

local function spawnElevated(fn: any, ...)
	if type(fn) ~= "function" then return end
	local args = { ... }
	local n = select("#", ...)
	task.spawn(function()
		elevateThread()
		fn(unpack(args, 1, n))
	end)
end

function UILibrary:Notify(notifyOpts: any)
	elevateThread()
	if self and self ~= UILibrary and typeof(self.Notify) == "function" then
		return self:Notify(notifyOpts)
	end
	if UILibrary._ActiveWindow and typeof(UILibrary._ActiveWindow.Notify) == "function" then
		local mapped = {
			Title = (type(notifyOpts) == "table" and notifyOpts.Title) or "Notification",
			Content = (type(notifyOpts) == "table" and (notifyOpts.Content or notifyOpts.Description or notifyOpts.Text)) or tostring(notifyOpts or ""),
			Duration = (type(notifyOpts) == "table" and (notifyOpts.Duration or notifyOpts.Time)) or 3.5,
			Type = (type(notifyOpts) == "table" and (notifyOpts.Type or (notifyOpts.Force and "Warning"))) or "Info",
		}
		return UILibrary._ActiveWindow:Notify(mapped)
	end
end
UILibrary.Notify = UILibrary.Notify
UILibrary.__index = UILibrary
UILibrary.Theme = Theme

local function getSafeParent(): Instance
	local g = getfenv and getfenv() or _G
	local gethuiFn = (g and (g :: any).gethui) or (_G :: any).gethui
	if type(gethuiFn) == "function" then
		local ok, res = pcall(gethuiFn)
		if ok and typeof(res) == "Instance" then
			return res
		end
	end

	local okCore, coreRes = pcall(function()
		return CoreGui:FindFirstChild("RobloxGui") or CoreGui
	end)
	if okCore and typeof(coreRes) == "Instance" then
		return coreRes
	end

	if LocalPlayer then
		local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pgui then
			return pgui
		end
	end

	return CoreGui
end

local function getExecutorLabel(): string
	local g = getfenv and getfenv() or _G
	local genv = (typeof(getgenv) == "function" and getgenv()) or nil
	local idFn = (genv and genv.identifyexecutor)
		or (g and (g :: any).identifyexecutor)
		or (_G :: any).identifyexecutor
		or (genv and genv.getexecutorname)
		or (g and (g :: any).getexecutorname)
		or (_G :: any).getexecutorname
	if type(idFn) == "function" then
		local ok, name = pcall(idFn)
		if ok and type(name) == "string" and #name > 0 then
			local cleanName = string.gsub(name, "%s+v?%d+%.%d+.*$", "")
			return if #cleanName > 0 then cleanName else name
		end
	end
	if genv and (genv.DELTA_LOADED or genv.Delta) then return "Delta" end
	if genv and (genv.ARCEUS_LOADED or genv.Arceus) then return "Arceus" end
	if genv and (genv.CODEX_LOADED or genv.Codex) then return "Codex" end
	if genv and (genv.FLUXUS_LOADED or genv.Fluxus) then return "Fluxus" end
	return "Universal"
end

local function copyToClipboard(text: string): boolean
	local g = getfenv and getfenv() or _G
	local clipFn = (g and (g :: any).setclipboard) or (_G :: any).setclipboard or (g and (g :: any).toclipboard)
	if type(clipFn) == "function" then
		local ok = pcall(clipFn, text)
		return ok
	end
	return false
end

local function tween(instance: Instance, duration: number, props: { [string]: any }, style: Enum.EasingStyle?)
	local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local tw = TweenService:Create(instance, info, props)
	tw:Play()
	return tw
end

local function addStroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Hairline
	stroke.Thickness = thickness or 1
	stroke.Transparency = if transparency ~= nil then transparency else 0.92
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function addCorner(parent: Instance, radius: number): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

-- Vector Chevron Icon (Mathematically concentric rounded-cap arms for zero-wobble 0/180 deg rotation)
local function createChevronIcon(parent: Instance, size: number, color: Color3): (Frame, (col: Color3) -> ())
	local holder = Instance.new("Frame")
	holder.Name = "ChevronIcon"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	holder.Parent = parent

	local armLen = math.max(5.5, math.floor(size * 0.45 * 10 + 0.5) / 10)
	local thickness = 2
	local halfSpan = ((armLen - thickness) * 0.5) * 0.70710678

	local leftArm = Instance.new("Frame")
	leftArm.AnchorPoint = Vector2.new(0.5, 0.5)
	leftArm.BackgroundColor3 = color
	leftArm.BorderSizePixel = 0
	leftArm.Position = UDim2.new(0.5, -halfSpan, 0.5, 0)
	leftArm.Size = UDim2.fromOffset(armLen, thickness)
	leftArm.Rotation = 45
	leftArm.Parent = holder
	addCorner(leftArm, 99)

	local rightArm = Instance.new("Frame")
	rightArm.AnchorPoint = Vector2.new(0.5, 0.5)
	rightArm.BackgroundColor3 = color
	rightArm.BorderSizePixel = 0
	rightArm.Position = UDim2.new(0.5, halfSpan, 0.5, 0)
	rightArm.Size = UDim2.fromOffset(armLen, thickness)
	rightArm.Rotation = -45
	rightArm.Parent = holder
	addCorner(rightArm, 99)

	local function setColor(newColor: Color3)
		tween(leftArm, 0.2, { BackgroundColor3 = newColor })
		tween(rightArm, 0.2, { BackgroundColor3 = newColor })
	end

	return holder, setColor
end

-- Vector Arrow Right Icon (Concentric rounded-cap apex)
local function createArrowRightIcon(parent: Instance, color: Color3): Frame
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.new(1, -12, 0.5, 0)
	holder.Size = UDim2.fromOffset(16, 16)
	holder.Parent = parent

	local armLen = 6.6
	local thickness = 2
	local halfSpan = ((armLen - thickness) * 0.5) * 0.70710678

	local topArm = Instance.new("Frame")
	topArm.AnchorPoint = Vector2.new(0.5, 0.5)
	topArm.BackgroundColor3 = color
	topArm.BorderSizePixel = 0
	topArm.Position = UDim2.new(0.5, 0, 0.5, -halfSpan)
	topArm.Size = UDim2.fromOffset(armLen, thickness)
	topArm.Rotation = 45
	topArm.Parent = holder
	addCorner(topArm, 99)

	local botArm = Instance.new("Frame")
	botArm.AnchorPoint = Vector2.new(0.5, 0.5)
	botArm.BackgroundColor3 = color
	botArm.BorderSizePixel = 0
	botArm.Position = UDim2.new(0.5, 0, 0.5, halfSpan)
	botArm.Size = UDim2.fromOffset(armLen, thickness)
	botArm.Rotation = -45
	botArm.Parent = holder
	addCorner(botArm, 99)

	return holder
end

-- Tab icons disabled: clean typography layout
local function createTabIcon(_parent: Instance, _iconType: string?, _color: Color3): (Frame?, (col: Color3) -> ())
	return nil, function(_newCol: Color3) end
end

local function getDecimalPlaces(step: number): number
	local s = tostring(step)
	local dot = string.find(s, ".", 1, true)
	if not dot then
		return 0
	end
	return #s - dot
end

local function roundToStep(value: number, minVal: number, maxVal: number, step: number): number
	local clamped = math.clamp(value, minVal, maxVal)
	if step <= 0 then
		return clamped
	end
	local steps = math.floor((clamped / step) + 0.5)
	local snapped = steps * step
	local decimals = getDecimalPlaces(step)
	local mult = 10 ^ decimals
	snapped = math.floor((snapped * mult) + 0.5) / mult
	return math.clamp(snapped, minVal, maxVal)
end

local function formatNumber(value: number, step: number): string
	local decimals = getDecimalPlaces(step)
	if decimals <= 0 then
		return tostring(math.floor(value + 0.5))
	end
	local str = string.format("%." .. tostring(decimals) .. "f", value)
	if string.find(str, ".", 1, true) then
		str = string.gsub(str, "0+$", "")
		str = string.gsub(str, "%.$", "")
	end
	return str
end

local function colorToHex(c: Color3): string
	local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
	local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
	local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

local function hexToColor(hex: string): Color3?
	local cleaned = string.gsub(hex, "#", "")
	cleaned = string.gsub(cleaned, "%s+", "")
	if #cleaned == 6 then
		local r = tonumber(string.sub(cleaned, 1, 2), 16)
		local g = tonumber(string.sub(cleaned, 3, 4), 16)
		local b = tonumber(string.sub(cleaned, 5, 6), 16)
		if r and g and b then
			return Color3.fromRGB(r, g, b)
		end
	end
	return nil
end

-- Build Account Footer in Sidebar (Clickable to copy UserId)
local function createAccountFooter(sidebar: Frame, onCopyNotify: ((msg: string) -> ())?)
	local footer = Instance.new("TextButton")
	footer.Name = "AccountFooter"
	footer.BackgroundColor3 = Theme.TabActiveBg
	footer.BackgroundTransparency = 1
	footer.Position = UDim2.new(0, 8, 1, -68)
	footer.Size = UDim2.new(1, -16, 0, 60)
	footer.Text = ""
	footer.AutoButtonColor = false
	footer.ZIndex = 2
	footer.Parent = sidebar
	addCorner(footer, 8)

	local topLine = Instance.new("Frame")
	topLine.Name = "TopDivider"
	topLine.BackgroundColor3 = Theme.Hairline
	topLine.BackgroundTransparency = 0.93
	topLine.BorderSizePixel = 0
	topLine.Position = UDim2.fromOffset(6, -6)
	topLine.Size = UDim2.new(1, -12, 0, 1)
	topLine.Parent = footer

	local avatarWrap = Instance.new("Frame")
	avatarWrap.Name = "AvatarWrap"
	avatarWrap.AnchorPoint = Vector2.new(0, 0.5)
	avatarWrap.BackgroundColor3 = Theme.ControlFill
	avatarWrap.Position = UDim2.new(0, 8, 0.5, 0)
	avatarWrap.Size = UDim2.fromOffset(38, 38)
	avatarWrap.BorderSizePixel = 0
	avatarWrap.Parent = footer
	addCorner(avatarWrap, 99)
	addStroke(avatarWrap, Theme.Hairline, 1, 0.88)

	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Name = "Avatar"
	avatarImg.BackgroundTransparency = 1
	avatarImg.Size = UDim2.fromScale(1, 1)
	avatarImg.Image = ""
	avatarImg.Parent = avatarWrap
	addCorner(avatarImg, 99)

	local onlineDot = Instance.new("Frame")
	onlineDot.Name = "OnlineDot"
	onlineDot.AnchorPoint = Vector2.new(1, 1)
	onlineDot.BackgroundColor3 = Theme.Online
	onlineDot.Position = UDim2.new(1, 1, 1, 1)
	onlineDot.Size = UDim2.fromOffset(10, 10)
	onlineDot.BorderSizePixel = 0
	onlineDot.Parent = avatarWrap
	addCorner(onlineDot, 99)
	addStroke(onlineDot, Theme.SidebarBg, 2, 0)

	local displayName = LocalPlayer and LocalPlayer.DisplayName or "Player"
	local userName = LocalPlayer and LocalPlayer.Name or "unknown"
	local userId = LocalPlayer and LocalPlayer.UserId or 0
	local accountAge = LocalPlayer and LocalPlayer.AccountAge or 0

	local dispLbl = Instance.new("TextLabel")
	dispLbl.Name = "DisplayName"
	dispLbl.BackgroundTransparency = 1
	dispLbl.Position = UDim2.fromOffset(54, 8)
	dispLbl.Size = UDim2.new(1, -60, 0, 15)
	dispLbl.Font = Enum.Font.GothamBold
	dispLbl.Text = displayName
	dispLbl.TextColor3 = Theme.TextPrimary
	dispLbl.TextSize = 14
	dispLbl.TextTruncate = Enum.TextTruncate.AtEnd
	dispLbl.TextXAlignment = Enum.TextXAlignment.Left
	dispLbl.Parent = footer

	local userLbl = Instance.new("TextLabel")
	userLbl.Name = "Username"
	userLbl.BackgroundTransparency = 1
	userLbl.Position = UDim2.fromOffset(54, 23)
	userLbl.Size = UDim2.new(1, -60, 0, 14)
	userLbl.Font = Enum.Font.Gotham
	userLbl.Text = "@" .. userName .. " • " .. tostring(accountAge) .. "d"
	userLbl.TextColor3 = Theme.TextSecondary
	userLbl.TextSize = 13
	userLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userLbl.TextXAlignment = Enum.TextXAlignment.Left
	userLbl.Parent = footer

	local metaLbl = Instance.new("TextLabel")
	metaLbl.Name = "MetaTelemetry"
	metaLbl.BackgroundTransparency = 1
	metaLbl.Position = UDim2.fromOffset(54, 38)
	metaLbl.Size = UDim2.new(1, -60, 0, 13)
	metaLbl.Font = Enum.Font.GothamMedium
	metaLbl.Text = string.format("ID %d • %s", userId, getExecutorLabel())
	metaLbl.TextColor3 = Theme.TextMuted
	metaLbl.TextSize = 12
	metaLbl.TextTruncate = Enum.TextTruncate.AtEnd
	metaLbl.TextXAlignment = Enum.TextXAlignment.Left
	metaLbl.Parent = footer

	footer.MouseEnter:Connect(function()
		tween(footer, 0.15, { BackgroundTransparency = 0.5 })
	end)
	footer.MouseLeave:Connect(function()
		tween(footer, 0.15, { BackgroundTransparency = 1 })
	end)
	footer.MouseButton1Click:Connect(function()
		local copied = copyToClipboard(tostring(userId))
		if onCopyNotify then
			onCopyNotify(
				if copied
					then ("User ID (" .. tostring(userId) .. ") copied to clipboard.")
					else ("Account: " .. displayName .. " (@" .. userName .. ") | ID: " .. tostring(userId))
			)
		end
	end)

	if userId > 0 then
		task.spawn(function()
			local ok, content, isReady = pcall(function()
				return Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and isReady and type(content) == "string" and avatarImg.Parent then
				avatarImg.Image = content
			end
		end)
	end

	return footer
end

function UILibrary:CreateWindow(options: WindowOptions?)
	local opts: WindowOptions = options or {}
	local windowTitle = opts.Title or "Krexel Hub"
	local windowSubtitle = opts.Subtitle or opts.SubTitle or "Universal Script Suite"
	local toggleKey = opts.ToggleKey or opts.MinimizeKey or Enum.KeyCode.RightControl
	local windowSize = opts.Size or UDim2.fromOffset(820, 540)
	local configFolder = opts.ConfigFolder or "KrexelHubConfigs"

	local g = getfenv and getfenv() or _G
	local genvFn = (g and (g :: any).getgenv) or (_G :: any).getgenv
	local envTable: { [string]: any } = if type(genvFn) == "function" then genvFn() else (_G :: any)

	if type(envTable.__KrexelUILibCleanup) == "function" then
		pcall(envTable.__KrexelUILibCleanup)
	end

	local connections: { RBXScriptConnection } = {}
	local trackedThreads: { thread } = {}
	local unloadCallbacks: { () -> () } = {}
	local activeToggleShutters: { () -> () } = {}
	local isUnloaded = false
	local Window = {}
	Window.Unloaded = false

	local unloadFn = opts.OnUnload or opts.OnClose
	if type(unloadFn) == "function" then
		table.insert(unloadCallbacks, unloadFn)
	end

	local function trackConnection(conn: RBXScriptConnection): RBXScriptConnection
		table.insert(connections, conn)
		return conn
	end

	local function trackThread(th: thread): thread
		table.insert(trackedThreads, th)
		return th
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "KrexelUILibrary"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = getSafeParent()

	local isTouchDevice = UserInputService.TouchEnabled

	-- Floating Re-Open Circle Orb (44x44 Stealth Transparent + Geometric "K" Monogram)
	local reopenPill = Instance.new("TextButton")
	reopenPill.Name = "ReopenOrb"
	reopenPill.AnchorPoint = Vector2.new(0.5, 0)
	reopenPill.BackgroundColor3 = Theme.SidebarBg
	reopenPill.BackgroundTransparency = 0.42
	reopenPill.Position = UDim2.new(0.5, 0, 0, 14)
	reopenPill.Size = UDim2.fromOffset(44, 44)
	reopenPill.Text = ""
	reopenPill.AutoButtonColor = false
	reopenPill.Visible = false
	reopenPill.ZIndex = 10
	reopenPill.Parent = screenGui
	addCorner(reopenPill, 99)
	local reopenStroke = addStroke(reopenPill, Theme.Accent, 1.5, 0.50)

	local reopenScale = Instance.new("UIScale")
	reopenScale.Scale = 1
	reopenScale.Parent = reopenPill

	local orbCore = Instance.new("Frame")
	orbCore.Name = "OrbCore"
	orbCore.AnchorPoint = Vector2.new(0.5, 0.5)
	orbCore.BackgroundColor3 = Theme.ControlBg
	orbCore.BackgroundTransparency = 0.45
	orbCore.Position = UDim2.fromScale(0.5, 0.5)
	orbCore.Size = UDim2.fromOffset(30, 30)
	orbCore.BorderSizePixel = 0
	orbCore.ZIndex = 11
	orbCore.Parent = reopenPill
	addCorner(orbCore, 99)
	local orbCoreStroke = addStroke(orbCore, Theme.Hairline, 1, 0.88)

	-- Geometric Vector Monogram "K" (Krexel Hub) inside Floating Orb (exact 45-deg geometry, true negative-space gap)
	local kSpine = Instance.new("Frame")
	kSpine.Name = "KSpine"
	kSpine.AnchorPoint = Vector2.new(0.5, 0.5)
	kSpine.BackgroundColor3 = Theme.TextPrimary
	kSpine.BackgroundTransparency = 0.18
	kSpine.Position = UDim2.new(0.5, -5, 0.5, 0)
	kSpine.Size = UDim2.fromOffset(3, 16)
	kSpine.BorderSizePixel = 0
	kSpine.ZIndex = 12
	kSpine.Parent = reopenPill

	local kUpperArm = Instance.new("Frame")
	kUpperArm.Name = "KUpperArm"
	kUpperArm.AnchorPoint = Vector2.new(0.5, 0.5)
	kUpperArm.BackgroundColor3 = Theme.AccentSoft
	kUpperArm.BackgroundTransparency = 0.12
	kUpperArm.Position = UDim2.new(0.5, 4.46, 0.5, -4.46)
	kUpperArm.Size = UDim2.fromOffset(6.6, 3)
	kUpperArm.Rotation = -45
	kUpperArm.BorderSizePixel = 0
	kUpperArm.ZIndex = 12
	kUpperArm.Parent = reopenPill

	local kLowerArm = Instance.new("Frame")
	kLowerArm.Name = "KLowerArm"
	kLowerArm.AnchorPoint = Vector2.new(0.5, 0.5)
	kLowerArm.BackgroundColor3 = Theme.TextPrimary
	kLowerArm.BackgroundTransparency = 0.18
	kLowerArm.Position = UDim2.new(0.5, 4.46, 0.5, 4.46)
	kLowerArm.Size = UDim2.fromOffset(6.6, 3)
	kLowerArm.Rotation = 45
	kLowerArm.BorderSizePixel = 0
	kLowerArm.ZIndex = 12
	kLowerArm.Parent = reopenPill

	local reopenDot = Instance.new("Frame")
	reopenDot.Name = "KNode"
	reopenDot.AnchorPoint = Vector2.new(0.5, 0.5)
	reopenDot.BackgroundColor3 = Theme.Accent
	reopenDot.BackgroundTransparency = 0.08
	reopenDot.Position = UDim2.new(0.5, 0, 0.5, 0)
	reopenDot.Size = UDim2.fromOffset(3.8, 3.8)
	reopenDot.Rotation = 45
	reopenDot.BorderSizePixel = 0
	reopenDot.ZIndex = 14
	reopenDot.Parent = reopenPill

	-- Toast Notification Stack
	local notifyHolder = Instance.new("Frame")
	notifyHolder.Name = "Notifications"
	notifyHolder.AnchorPoint = Vector2.new(1, 1)
	notifyHolder.BackgroundTransparency = 1
	notifyHolder.Position = UDim2.new(1, -20, 1, -20)
	notifyHolder.Size = UDim2.fromOffset(280, 360)
	notifyHolder.Parent = screenGui

	local notifyLayout = Instance.new("UIListLayout")
	notifyLayout.Padding = UDim.new(0, 8)
	notifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifyLayout.Parent = notifyHolder

	local function cleanup()
		if isUnloaded then
			return
		end
		isUnloaded = true
		Window.Unloaded = true

		-- 1. Matikan seluruh Toggle, Hold Keybind, dan Chroma yang sedang aktif agar automation langsung berhenti
		for _, shutFn in ipairs(activeToggleShutters) do
			pcall(shutFn)
		end
		table.clear(activeToggleShutters)

		-- 2. Batalkan seluruh background thread / loop yang terdaftar
		for _, th in ipairs(trackedThreads) do
			pcall(task.cancel, th)
		end
		table.clear(trackedThreads)

		-- 3. Jalankan seluruh callback OnUnload kustom
		for _, cb in ipairs(unloadCallbacks) do
			pcall(cb)
		end
		table.clear(unloadCallbacks)

		-- 4. Putuskan seluruh RBXScriptConnection (UI & automation)
		for _, conn in ipairs(connections) do
			if conn.Connected then
				conn:Disconnect()
			end
		end
		table.clear(connections)

		-- 5. Hancurkan seluruh ScreenGui
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end
	end

	envTable.__KrexelUILibCleanup = cleanup

	local stateObj = (g and (g :: any).STATE) or (_G :: any).STATE
	if type(stateObj) == "table" and type(stateObj.onCleanup) == "function" then
		pcall(function()
			stateObj.onCleanup(cleanup)
		end)
	end

	-- Main Window Shell
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainWindow"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = Theme.WindowBg
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.Size = windowSize
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	addCorner(mainFrame, 12)
	addStroke(mainFrame, Theme.Hairline, 1, 0.88)

	local windowUIScale = Instance.new("UIScale")
	windowUIScale.Name = "ResponsiveScale"
	windowUIScale.Scale = 1
	windowUIScale.Parent = mainFrame

	-- Left Sidebar (Adaptive width: 215px Desktop, 190px Tablet, 168px Compact/Mobile)
	local SIDEBAR_WIDTH = 215
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.BackgroundColor3 = Theme.SidebarBg
	sidebar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0)
	sidebar.BorderSizePixel = 0
	sidebar.ClipsDescendants = true
	sidebar.Parent = mainFrame
	addCorner(sidebar, 12)

	-- Patch right corners of Sidebar so top-left & bottom-left stay 12px rounded while the right seam is straight
	local sidebarRightPatch = Instance.new("Frame")
	sidebarRightPatch.Name = "RightCornerPatch"
	sidebarRightPatch.AnchorPoint = Vector2.new(1, 0)
	sidebarRightPatch.BackgroundColor3 = Theme.SidebarBg
	sidebarRightPatch.BorderSizePixel = 0
	sidebarRightPatch.Position = UDim2.new(1, 0, 0, 0)
	sidebarRightPatch.Size = UDim2.new(0, 14, 1, 0)
	sidebarRightPatch.ZIndex = 1
	sidebarRightPatch.Parent = sidebar

	local sidebarDivider = Instance.new("Frame")
	sidebarDivider.Name = "Divider"
	sidebarDivider.BackgroundColor3 = Theme.Hairline
	sidebarDivider.BackgroundTransparency = 0.93
	sidebarDivider.BorderSizePixel = 0
	sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
	sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
	sidebarDivider.ZIndex = 2
	sidebarDivider.Parent = sidebar

	-- Sidebar Header (Brand Title + Subtitle + Global Search Bar)
	local sidebarHeader = Instance.new("Frame")
	sidebarHeader.Name = "SidebarHeader"
	sidebarHeader.BackgroundTransparency = 1
	sidebarHeader.Size = UDim2.new(1, 0, 0, 96)
	sidebarHeader.ZIndex = 2
	sidebarHeader.Parent = sidebar

	local brandDot = Instance.new("Frame")
	brandDot.Name = "BrandEmblem"
	brandDot.AnchorPoint = Vector2.new(0, 0.5)
	brandDot.BackgroundColor3 = Theme.ControlBg
	brandDot.Position = UDim2.fromOffset(14, 25)
	brandDot.Size = UDim2.fromOffset(20, 20)
	brandDot.BorderSizePixel = 0
	brandDot.Parent = sidebarHeader
	addCorner(brandDot, 6)
	local brandEmblemStroke = addStroke(brandDot, Theme.Accent, 1, 0.35)

	local brandKSpine = Instance.new("Frame")
	brandKSpine.AnchorPoint = Vector2.new(0.5, 0.5)
	brandKSpine.BackgroundColor3 = Theme.TextPrimary
	brandKSpine.Position = UDim2.new(0.5, -3.5, 0.5, 0)
	brandKSpine.Size = UDim2.fromOffset(2, 11)
	brandKSpine.BorderSizePixel = 0
	brandKSpine.Parent = brandDot

	local brandKUpper = Instance.new("Frame")
	brandKUpper.AnchorPoint = Vector2.new(0.5, 0.5)
	brandKUpper.BackgroundColor3 = Theme.AccentSoft
	brandKUpper.Position = UDim2.new(0.5, 0.5, 0.5, -2.5)
	brandKUpper.Size = UDim2.fromOffset(7.5, 2)
	brandKUpper.Rotation = -45
	brandKUpper.BorderSizePixel = 0
	brandKUpper.Parent = brandDot

	local brandKLower = Instance.new("Frame")
	brandKLower.AnchorPoint = Vector2.new(0.5, 0.5)
	brandKLower.BackgroundColor3 = Theme.TextPrimary
	brandKLower.Position = UDim2.new(0.5, 0.5, 0.5, 2.5)
	brandKLower.Size = UDim2.fromOffset(7.5, 2)
	brandKLower.Rotation = 45
	brandKLower.BorderSizePixel = 0
	brandKLower.Parent = brandDot

	local brandTitle = Instance.new("TextLabel")
	brandTitle.Name = "BrandTitle"
	brandTitle.BackgroundTransparency = 1
	brandTitle.Position = UDim2.fromOffset(40, 16)
	brandTitle.Size = UDim2.new(1, -48, 0, 18)
	brandTitle.Font = Enum.Font.GothamBold
	brandTitle.Text = windowTitle
	brandTitle.TextColor3 = Theme.TextPrimary
	brandTitle.TextSize = 17
	brandTitle.TextTruncate = Enum.TextTruncate.AtEnd
	brandTitle.TextXAlignment = Enum.TextXAlignment.Left
	brandTitle.Parent = sidebarHeader

	local brandSub = Instance.new("TextLabel")
	brandSub.Name = "BrandSubtitle"
	brandSub.BackgroundTransparency = 1
	brandSub.Position = UDim2.fromOffset(14, 38)
	brandSub.Size = UDim2.new(1, -26, 0, 14)
	brandSub.Font = Enum.Font.Gotham
	brandSub.Text = windowSubtitle
	brandSub.TextColor3 = Theme.TextMuted
	brandSub.TextSize = 13
	brandSub.TextTruncate = Enum.TextTruncate.AtEnd
	brandSub.TextXAlignment = Enum.TextXAlignment.Left
	brandSub.Parent = sidebarHeader

	-- Global Feature Search Box inside Sidebar (with Vector Search Icon & Clear Button)
	local searchWrap = Instance.new("Frame")
	searchWrap.Name = "GlobalSearchWrap"
	searchWrap.BackgroundColor3 = Theme.ControlBg
	searchWrap.Position = UDim2.fromOffset(12, 58)
	searchWrap.Size = UDim2.new(1, -24, 0, 28)
	searchWrap.BorderSizePixel = 0
	searchWrap.Parent = sidebarHeader
	addCorner(searchWrap, 8)
	local globalSearchStroke = addStroke(searchWrap, Theme.Hairline, 1, 0.90)

	local searchIconHolder = Instance.new("Frame")
	searchIconHolder.Name = "SearchIcon"
	searchIconHolder.AnchorPoint = Vector2.new(0, 0.5)
	searchIconHolder.BackgroundTransparency = 1
	searchIconHolder.Position = UDim2.new(0, 9, 0.5, 0)
	searchIconHolder.Size = UDim2.fromOffset(12, 12)
	searchIconHolder.Parent = searchWrap

	local searchLens = Instance.new("Frame")
	searchLens.BackgroundTransparency = 1
	searchLens.Position = UDim2.fromOffset(1.5, 1.5)
	searchLens.Size = UDim2.fromOffset(7, 7)
	searchLens.Parent = searchIconHolder
	addCorner(searchLens, 99)
	local searchLensStroke = addStroke(searchLens, Theme.TextMuted, 1.4, 0)

	local searchHandle = Instance.new("Frame")
	searchHandle.AnchorPoint = Vector2.new(0.5, 0.5)
	searchHandle.BackgroundColor3 = Theme.TextMuted
	searchHandle.BorderSizePixel = 0
	searchHandle.Position = UDim2.fromOffset(9.4, 9.4)
	searchHandle.Size = UDim2.fromOffset(4.4, 1.6)
	searchHandle.Rotation = 45
	searchHandle.Parent = searchIconHolder
	addCorner(searchHandle, 99)

	local globalSearch = Instance.new("TextBox")
	globalSearch.Name = "GlobalSearch"
	globalSearch.BackgroundTransparency = 1
	globalSearch.Position = UDim2.fromOffset(26, 0)
	globalSearch.Size = UDim2.new(1, -48, 1, 0)
	globalSearch.Font = Enum.Font.Gotham
	globalSearch.Text = ""
	globalSearch.PlaceholderText = "Search section or feature..."
	globalSearch.PlaceholderColor3 = Theme.TextMuted
	globalSearch.TextColor3 = Theme.TextPrimary
	globalSearch.TextSize = 13
	globalSearch.ClearTextOnFocus = false
	globalSearch.TextTruncate = Enum.TextTruncate.AtEnd
	globalSearch.TextXAlignment = Enum.TextXAlignment.Left
	globalSearch.Parent = searchWrap

	local clearSearchBtn = Instance.new("TextButton")
	clearSearchBtn.Name = "ClearSearch"
	clearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
	clearSearchBtn.BackgroundColor3 = Theme.ControlFill
	clearSearchBtn.BackgroundTransparency = 0.2
	clearSearchBtn.Position = UDim2.new(1, -6, 0.5, 0)
	clearSearchBtn.Size = UDim2.fromOffset(16, 16)
	clearSearchBtn.Font = Enum.Font.GothamBold
	clearSearchBtn.Text = "×"
	clearSearchBtn.TextColor3 = Theme.TextSecondary
	clearSearchBtn.TextSize = 14
	clearSearchBtn.AutoButtonColor = false
	clearSearchBtn.Visible = false
	clearSearchBtn.Parent = searchWrap
	addCorner(clearSearchBtn, 99)

	-- Sidebar Navigation Tabs
	local tabList = Instance.new("ScrollingFrame")
	tabList.Name = "TabList"
	tabList.BackgroundTransparency = 1
	tabList.BorderSizePixel = 0
	tabList.Position = UDim2.fromOffset(10, 96)
	tabList.Size = UDim2.new(1, -20, 1, -172)
	tabList.ScrollBarThickness = 0
	tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabList.ZIndex = 2
	tabList.Parent = sidebar

	local tabListLayout = Instance.new("UIListLayout")
	tabListLayout.Padding = UDim.new(0, 3)
	tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabListLayout.Parent = tabList

	-- Right Main Viewport
	local rightArea = Instance.new("Frame")
	rightArea.Name = "RightArea"
	rightArea.BackgroundTransparency = 1
	rightArea.Position = UDim2.fromOffset(SIDEBAR_WIDTH, 0)
	rightArea.Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, 0)
	rightArea.Parent = mainFrame

	local contentTopbar = Instance.new("Frame")
	contentTopbar.Name = "ContentTopbar"
	contentTopbar.BackgroundTransparency = 1
	contentTopbar.Size = UDim2.new(1, 0, 0, 52)
	contentTopbar.Parent = rightArea

	local topbarDivider = Instance.new("Frame")
	topbarDivider.BackgroundColor3 = Theme.Hairline
	topbarDivider.BackgroundTransparency = 0.93
	topbarDivider.BorderSizePixel = 0
	topbarDivider.Position = UDim2.new(0, 0, 1, -1)
	topbarDivider.Size = UDim2.new(1, 0, 0, 1)
	topbarDivider.Parent = contentTopbar

	local activeTabHeading = Instance.new("TextLabel")
	activeTabHeading.Name = "ActiveTabHeading"
	activeTabHeading.BackgroundTransparency = 1
	activeTabHeading.Position = UDim2.fromOffset(20, 0)
	activeTabHeading.Size = UDim2.new(1, -104, 1, 0)
	activeTabHeading.Font = Enum.Font.GothamBold
	activeTabHeading.Text = "Overview"
	activeTabHeading.TextColor3 = Theme.TextPrimary
	activeTabHeading.TextSize = 17
	activeTabHeading.TextTruncate = Enum.TextTruncate.AtEnd
	activeTabHeading.TextXAlignment = Enum.TextXAlignment.Left
	activeTabHeading.Parent = contentTopbar

	-- Top-Right Window Controls: Minimize (-) + Close (x)
	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeButton"
	minimizeBtn.AnchorPoint = Vector2.new(1, 0.5)
	minimizeBtn.BackgroundColor3 = Theme.SectionBg
	minimizeBtn.Position = UDim2.new(1, -50, 0.5, 0)
	minimizeBtn.Size = UDim2.fromOffset(28, 28)
	minimizeBtn.Text = ""
	minimizeBtn.AutoButtonColor = false
	minimizeBtn.Parent = contentTopbar
	addCorner(minimizeBtn, 7)
	local minStroke = addStroke(minimizeBtn, Theme.Hairline, 1, 0.90)

	local minHorizBar = Instance.new("Frame")
	minHorizBar.Name = "HorizBar"
	minHorizBar.AnchorPoint = Vector2.new(0.5, 0.5)
	minHorizBar.BackgroundColor3 = Theme.TextSecondary
	minHorizBar.BorderSizePixel = 0
	minHorizBar.Position = UDim2.fromScale(0.5, 0.5)
	minHorizBar.Size = UDim2.fromOffset(11, 1.8)
	minHorizBar.Parent = minimizeBtn
	addCorner(minHorizBar, 99)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.BackgroundColor3 = Theme.SectionBg
	closeBtn.Position = UDim2.new(1, -16, 0.5, 0)
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = false
	closeBtn.Parent = contentTopbar
	addCorner(closeBtn, 7)
	local closeStroke = addStroke(closeBtn, Theme.Hairline, 1, 0.90)

	local closeArmA = Instance.new("Frame")
	closeArmA.Name = "ArmA"
	closeArmA.AnchorPoint = Vector2.new(0.5, 0.5)
	closeArmA.BackgroundColor3 = Theme.TextSecondary
	closeArmA.BorderSizePixel = 0
	closeArmA.Position = UDim2.fromScale(0.5, 0.5)
	closeArmA.Size = UDim2.fromOffset(11.5, 1.8)
	closeArmA.Rotation = 45
	closeArmA.Parent = closeBtn
	addCorner(closeArmA, 99)

	local closeArmB = Instance.new("Frame")
	closeArmB.Name = "ArmB"
	closeArmB.AnchorPoint = Vector2.new(0.5, 0.5)
	closeArmB.BackgroundColor3 = Theme.TextSecondary
	closeArmB.BorderSizePixel = 0
	closeArmB.Position = UDim2.fromScale(0.5, 0.5)
	closeArmB.Size = UDim2.fromOffset(11.5, 1.8)
	closeArmB.Rotation = -45
	closeArmB.Parent = closeBtn
	addCorner(closeArmB, 99)

	local pagesHolder = Instance.new("Frame")
	pagesHolder.Name = "Pages"
	pagesHolder.BackgroundTransparency = 1
	pagesHolder.Position = UDim2.fromOffset(0, 52)
	pagesHolder.Size = UDim2.new(1, 0, 1, -52)
	pagesHolder.Parent = rightArea

	-- Empty Search State Card inside pagesHolder (antislop R-27 compliance)
	local emptySearchCard = Instance.new("Frame")
	emptySearchCard.Name = "EmptySearchState"
	emptySearchCard.AnchorPoint = Vector2.new(0.5, 0.5)
	emptySearchCard.BackgroundColor3 = Theme.SectionBg
	emptySearchCard.Position = UDim2.fromScale(0.5, 0.45)
	emptySearchCard.Size = UDim2.fromOffset(340, 118)
	emptySearchCard.BorderSizePixel = 0
	emptySearchCard.Visible = false
	emptySearchCard.ZIndex = 4
	emptySearchCard.Parent = pagesHolder
	addCorner(emptySearchCard, 10)
	addStroke(emptySearchCard, Theme.Hairline, 1, 0.90)

	local emptyTitle = Instance.new("TextLabel")
	emptyTitle.BackgroundTransparency = 1
	emptyTitle.Position = UDim2.fromOffset(16, 16)
	emptyTitle.Size = UDim2.new(1, -32, 0, 18)
	emptyTitle.Font = Enum.Font.GothamBold
	emptyTitle.Text = "No Matching Features Found"
	emptyTitle.TextColor3 = Theme.TextPrimary
	emptyTitle.TextSize = 15
	emptyTitle.TextXAlignment = Enum.TextXAlignment.Center
	emptyTitle.ZIndex = 4
	emptyTitle.Parent = emptySearchCard

	local emptySub = Instance.new("TextLabel")
	emptySub.BackgroundTransparency = 1
	emptySub.Position = UDim2.fromOffset(16, 38)
	emptySub.Size = UDim2.new(1, -32, 0, 30)
	emptySub.Font = Enum.Font.Gotham
	emptySub.Text = "No sections or controls match this keyword in the current tab."
	emptySub.TextColor3 = Theme.TextMuted
	emptySub.TextSize = 13
	emptySub.TextWrapped = true
	emptySub.TextXAlignment = Enum.TextXAlignment.Center
	emptySub.ZIndex = 4
	emptySub.Parent = emptySearchCard

	local emptyActionBtn = Instance.new("TextButton")
	emptyActionBtn.AnchorPoint = Vector2.new(0.5, 1)
	emptyActionBtn.BackgroundColor3 = Theme.ControlBg
	emptyActionBtn.Position = UDim2.new(0.5, 0, 1, -14)
	emptyActionBtn.Size = UDim2.fromOffset(164, 26)
	emptyActionBtn.Font = Enum.Font.GothamMedium
	emptyActionBtn.Text = "Reset Search"
	emptyActionBtn.TextColor3 = Theme.TextPrimary
	emptyActionBtn.TextSize = 13
	emptyActionBtn.AutoButtonColor = false
	emptyActionBtn.ZIndex = 4
	emptyActionBtn.Parent = emptySearchCard
	addCorner(emptyActionBtn, 6)
	addStroke(emptyActionBtn, Theme.Hairline, 1, 0.88)

	-- Bottom-Right Window Resize Grip (28x28 hit area on Touch/Mobile for easy thumb grab)
	local resizeGrip = Instance.new("TextButton")
	resizeGrip.Name = "ResizeGrip"
	resizeGrip.AnchorPoint = Vector2.new(1, 1)
	resizeGrip.BackgroundTransparency = 1
	resizeGrip.Position = UDim2.new(1, -2, 1, -2)
	resizeGrip.Size = if isTouchDevice then UDim2.fromOffset(28, 28) else UDim2.fromOffset(18, 18)
	resizeGrip.Text = ""
	resizeGrip.AutoButtonColor = false
	resizeGrip.ZIndex = 5
	resizeGrip.Parent = mainFrame

	local gripLine1 = Instance.new("Frame")
	gripLine1.AnchorPoint = Vector2.new(0.5, 0.5)
	gripLine1.BackgroundColor3 = Theme.TextMuted
	gripLine1.BackgroundTransparency = 0.45
	gripLine1.BorderSizePixel = 0
	gripLine1.Position = UDim2.new(1, -8.5, 1, -8.5)
	gripLine1.Size = UDim2.fromOffset(10, 1.5)
	gripLine1.Rotation = -45
	gripLine1.ZIndex = 5
	gripLine1.Parent = resizeGrip
	addCorner(gripLine1, 99)

	local gripLine2 = Instance.new("Frame")
	gripLine2.AnchorPoint = Vector2.new(0.5, 0.5)
	gripLine2.BackgroundColor3 = Theme.TextMuted
	gripLine2.BackgroundTransparency = 0.45
	gripLine2.BorderSizePixel = 0
	gripLine2.Position = UDim2.new(1, -5, 1, -5)
	gripLine2.Size = UDim2.fromOffset(5.5, 1.5)
	gripLine2.Rotation = -45
	gripLine2.ZIndex = 5
	gripLine2.Parent = resizeGrip
	addCorner(gripLine2, 99)

	-- Smooth Window Dragging, Resizing & Multi-Device Viewport Adaptation
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = mainFrame.Position

	local pillDragging = false
	local pillMoved = false
	local pillDragStart = Vector2.zero
	local pillStartPos = reopenPill.Position

	local resizing = false
	local resizeStart = Vector2.zero
	local desiredSize = Vector2.new(windowSize.X.Offset, windowSize.Y.Offset)
	local startSize = desiredSize
	local currentWindowSize = windowSize
	local isMinimized = false
	local isVisible = true
	local savedExpandedPos = UDim2.fromScale(0.5, 0.5)
	local accountFooter: TextButton? = nil
	local userScaleMultiplier = 1.0

	local function getViewportSize(): Vector2
		local cam = Workspace.CurrentCamera
		if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
			return cam.ViewportSize
		end
		return Vector2.new(1280, 720)
	end

	local function clampWindowPosition()
		local vp = getViewportSize()
		local scale = windowUIScale.Scale
		local effW = currentWindowSize.X.Offset * scale
		local effH = (if isMinimized then 52 else currentWindowSize.Y.Offset) * scale
		local centerX = (vp.X * mainFrame.Position.X.Scale) + mainFrame.Position.X.Offset
		local centerY = (vp.Y * mainFrame.Position.Y.Scale) + mainFrame.Position.Y.Offset
		local halfW = effW * 0.5
		local halfH = effH * 0.5
		local clampedX = math.clamp(centerX, math.min(halfW + 6, vp.X * 0.5), math.max(vp.X - halfW - 6, vp.X * 0.5))
		local clampedY = math.clamp(centerY, math.min(halfH + 6, vp.Y * 0.5), math.max(vp.Y - halfH - 6, vp.Y * 0.5))
		mainFrame.Position = UDim2.new(0.5, math.floor(clampedX - (vp.X * 0.5)), 0.5, math.floor(clampedY - (vp.Y * 0.5)))
	end

	local function applyResponsiveViewport()
		local vp = getViewportSize()
		-- 3-Tier Breakpoint Reflow (Phone/Mobile < 700px, Tablet/Small Laptop < 920px, Desktop >= 920px)
		if vp.X < 700 or vp.Y < 460 then
			SIDEBAR_WIDTH = 176
		elseif vp.X < 920 or vp.Y < 580 then
			SIDEBAR_WIDTH = 200
		else
			SIDEBAR_WIDTH = 228
		end
		local effSidebarW = if isMinimized then 156 else SIDEBAR_WIDTH
		sidebar.Size = UDim2.new(0, effSidebarW, 1, 0)
		rightArea.Position = UDim2.fromOffset(effSidebarW, 0)
		rightArea.Size = UDim2.new(1, -effSidebarW, 1, 0)

		-- Calculate adaptive UIScale if the device screen is smaller than the window
		local availW = math.max(320, vp.X - 16)
		local availH = math.max(240, vp.Y - 16)
		local targetW = math.clamp(desiredSize.X, 540, 1100)
		local targetH = math.clamp(desiredSize.Y, 360, 760)

		local scaleX = availW / targetW
		local scaleY = availH / targetH
		local fitScale = math.clamp(math.min(scaleX, scaleY, 1.35), 0.58, 1.35)
		local newScale = math.clamp(math.min(fitScale, userScaleMultiplier), 0.58, 1.35)
		windowUIScale.Scale = newScale

		local maxUnscaledW = math.floor(availW / newScale)
		local maxUnscaledH = math.floor(availH / newScale)
		local finalW = math.clamp(targetW, math.min(540, maxUnscaledW), math.min(1100, maxUnscaledW))
		local finalH = math.clamp(targetH, math.min(360, maxUnscaledH), math.min(760, maxUnscaledH))

		currentWindowSize = UDim2.fromOffset(finalW, finalH)
		if isMinimized then
			mainFrame.Size = UDim2.fromOffset(finalW, 52)
		else
			mainFrame.Size = currentWindowSize
		end

		-- Adapt Toast Notification width on narrow screens
		notifyHolder.Size = UDim2.fromOffset(math.min(280, math.floor(vp.X * 0.45)), math.min(360, vp.Y - 32))
		clampWindowPosition()
	end

	function Window:SetScale(scaleVal: number)
		local mult = if scaleVal > 5 then (scaleVal / 100) else scaleVal
		userScaleMultiplier = math.clamp(mult, 0.75, 1.35)
		applyResponsiveViewport()
	end

	local camViewportConn: RBXScriptConnection? = nil
	local function bindCameraViewport()
		if camViewportConn and camViewportConn.Connected then
			camViewportConn:Disconnect()
		end
		local cam = Workspace.CurrentCamera
		if cam then
			camViewportConn = trackConnection(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				applyResponsiveViewport()
			end))
		end
	end
	bindCameraViewport()
	trackConnection(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		bindCameraViewport()
		applyResponsiveViewport()
	end))

	local function bindDragHandle(handle: GuiObject)
		trackConnection(handle.InputBegan:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				dragStart = Vector2.new(input.Position.X, input.Position.Y)
				startPos = mainFrame.Position
			end
		end))

		trackConnection(handle.InputEnded:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end))
	end

	bindDragHandle(sidebarHeader)
	bindDragHandle(contentTopbar)

	-- Stealth Floating Orb Hover, Touch & Drag (44x44 Circle Orb)
	local function setOrbGlow(active: boolean)
		if active then
			tween(reopenPill, 0.18, { BackgroundTransparency = 0.04, BackgroundColor3 = Theme.SectionHover })
			tween(reopenStroke, 0.18, { Transparency = 0, Thickness = 2 })
			tween(orbCore, 0.18, { BackgroundTransparency = 0.14 })
			tween(orbCoreStroke, 0.18, { Color = Theme.Accent, Transparency = 0.40 })
			tween(kSpine, 0.18, { BackgroundTransparency = 0 })
			tween(kUpperArm, 0.18, { BackgroundTransparency = 0 })
			tween(kLowerArm, 0.18, { BackgroundTransparency = 0 })
			tween(reopenDot, 0.18, { BackgroundTransparency = 0 })
			tween(reopenScale, 0.18, { Scale = 1.08 })
		else
			tween(reopenPill, 0.22, { BackgroundTransparency = 0.42, BackgroundColor3 = Theme.SidebarBg })
			tween(reopenStroke, 0.22, { Transparency = 0.50, Thickness = 1.5 })
			tween(orbCore, 0.22, { BackgroundTransparency = 0.45 })
			tween(orbCoreStroke, 0.22, { Color = Theme.Hairline, Transparency = 0.88 })
			tween(kSpine, 0.22, { BackgroundTransparency = 0.18 })
			tween(kUpperArm, 0.22, { BackgroundTransparency = 0.12 })
			tween(kLowerArm, 0.22, { BackgroundTransparency = 0.18 })
			tween(reopenDot, 0.22, { BackgroundTransparency = 0.08 })
			tween(reopenScale, 0.22, { Scale = 1.0 })
		end
	end

	trackConnection(reopenPill.MouseEnter:Connect(function()
		setOrbGlow(true)
	end))
	trackConnection(reopenPill.MouseLeave:Connect(function()
		if not pillDragging then
			setOrbGlow(false)
		end
	end))
	trackConnection(reopenPill.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pillDragging = true
			pillMoved = false
			pillDragStart = Vector2.new(input.Position.X, input.Position.Y)
			pillStartPos = reopenPill.Position
			setOrbGlow(true)
		end
	end))
	trackConnection(reopenPill.InputEnded:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pillDragging = false
			setOrbGlow(false)
		end
	end))

	trackConnection(resizeGrip.MouseEnter:Connect(function()
		tween(gripLine1, 0.15, { BackgroundColor3 = Theme.TextPrimary, BackgroundTransparency = 0.1 })
		tween(gripLine2, 0.15, { BackgroundColor3 = Theme.TextPrimary, BackgroundTransparency = 0.1 })
	end))
	trackConnection(resizeGrip.MouseLeave:Connect(function()
		tween(gripLine1, 0.15, { BackgroundColor3 = Theme.TextMuted, BackgroundTransparency = 0.45 })
		tween(gripLine2, 0.15, { BackgroundColor3 = Theme.TextMuted, BackgroundTransparency = 0.45 })
	end))
	trackConnection(resizeGrip.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			resizing = true
			resizeStart = Vector2.new(input.Position.X, input.Position.Y)
			startSize = Vector2.new(currentWindowSize.X.Offset, currentWindowSize.Y.Offset)
		end
	end))
	trackConnection(resizeGrip.InputEnded:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			resizing = false
		end
	end))

	trackConnection(UserInputService.InputChanged:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if resizing then
				local scale = math.max(windowUIScale.Scale, 0.5)
				local delta = (Vector2.new(input.Position.X, input.Position.Y) - resizeStart) / scale
				desiredSize = Vector2.new(
					math.clamp(startSize.X + delta.X, 540, 1100),
					math.clamp(startSize.Y + delta.Y, 360, 760)
				)
				applyResponsiveViewport()
			elseif dragging then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
				mainFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
				clampWindowPosition()
				if not isMinimized then
					savedExpandedPos = mainFrame.Position
				end
			elseif pillDragging then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - pillDragStart
				if delta.Magnitude > 5 then
					pillMoved = true
					local vp = getViewportSize()
					local rawX = (vp.X * pillStartPos.X.Scale) + pillStartPos.X.Offset + delta.X
					local rawY = (vp.Y * pillStartPos.Y.Scale) + pillStartPos.Y.Offset + delta.Y
					local clampedX = math.clamp(rawX, 28, vp.X - 28)
					local clampedY = math.clamp(rawY, 8, vp.Y - 52)
					reopenPill.Position = UDim2.new(0.5, math.floor(clampedX - (vp.X * 0.5)), 0, math.floor(clampedY))
				end
			end
		end
	end))

	local function setWindowVisible(vis: boolean)
		isVisible = vis
		isMinimized = not vis
		mainFrame.Visible = vis
		reopenPill.Visible = not vis
	end

	function Window:SetMinimized(minState: boolean)
		setWindowVisible(not minState)
	end

	-- Apply initial viewport sizing & scale
	applyResponsiveViewport()

	-- Close Button (×) Hover & Click
	trackConnection(closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(220, 58, 58) })
		tween(closeStroke, 0.15, { Color = Theme.Danger, Transparency = 0.4 })
		tween(closeArmA, 0.15, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
		tween(closeArmB, 0.15, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
	end))
	trackConnection(closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, 0.15, { BackgroundColor3 = Theme.SectionBg })
		tween(closeStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.90 })
		tween(closeArmA, 0.15, { BackgroundColor3 = Theme.TextSecondary })
		tween(closeArmB, 0.15, { BackgroundColor3 = Theme.TextSecondary })
	end))
	trackConnection(closeBtn.MouseButton1Click:Connect(function()
		cleanup()
	end))

	-- Minimize Button (-) Hover & Click -> Collapses Window directly into Floating Krexel Hub Orb
	trackConnection(minimizeBtn.MouseEnter:Connect(function()
		tween(minimizeBtn, 0.15, { BackgroundColor3 = Theme.SectionHover })
		tween(minStroke, 0.15, { Transparency = 0.78 })
		tween(minHorizBar, 0.15, { BackgroundColor3 = Theme.TextPrimary })
	end))
	trackConnection(minimizeBtn.MouseLeave:Connect(function()
		tween(minimizeBtn, 0.15, { BackgroundColor3 = Theme.SectionBg })
		tween(minStroke, 0.15, { Transparency = 0.90 })
		tween(minHorizBar, 0.15, { BackgroundColor3 = Theme.TextSecondary })
	end))
	trackConnection(minimizeBtn.MouseButton1Click:Connect(function()
		setWindowVisible(false)
	end))

	trackConnection(reopenPill.MouseButton1Click:Connect(function()
		if not pillMoved then
			setWindowVisible(true)
		end
	end))

	trackConnection(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == toggleKey then
			setWindowVisible(not isVisible)
		end
	end))

	Window.Flags = {} :: { [string]: any }
	local defaultFlags: { [string]: any } = {}
	local flagControllers: { [string]: any } = {}
	local accentListeners: { (accent: Color3, soft: Color3) -> () } = {}
	local tabs: { any } = {}
	Window.Tabs = tabs
	local activeTabRef: any = nil
	local defaultMainTab: any = nil

	local function registerAccentListener(fn: (accent: Color3, soft: Color3) -> ())
		table.insert(accentListeners, fn)
	end

	registerAccentListener(function(acc: Color3, soft: Color3)
		tween(brandEmblemStroke, 0.25, { Color = acc })
		tween(brandKUpper, 0.25, { BackgroundColor3 = soft })
		tween(reopenDot, 0.25, { BackgroundColor3 = acc })
		tween(kUpperArm, 0.25, { BackgroundColor3 = soft })
		tween(reopenStroke, 0.25, { Color = acc })
	end)

	function Window:SetAccent(newAccent: Color3, newSoft: Color3?)
		local h, s, v = newAccent:ToHSV()
		local computedSoft = newSoft or Color3.fromHSV(h, math.clamp(s * 0.78, 0, 1), math.clamp(v * 1.08, 0, 1))
		Theme.Accent = newAccent
		Theme.AccentSoft = computedSoft
		for _, fn in ipairs(accentListeners) do
			pcall(fn, newAccent, computedSoft)
		end
	end

	function Window:SetThemePreset(presetName: string)
		local preset = ThemePresets[presetName]
		if preset then
			Window:SetAccent(preset.Accent, preset.AccentSoft)
		end
	end

	function Window:GetThemePresets(): { string }
		return {
			"Indigo (Default)",
			"Emerald Cyber",
			"Crimson Rose",
			"Amber Gold",
			"Sky Cyan",
			"Violet Pulse",
		}
	end

	local function syncToggleAllButton() end

	function Window:OnUnload(cb: () -> ())
		if type(cb) == "function" then
			table.insert(unloadCallbacks, cb)
		end
	end

	function Window:TrackConnection(conn: RBXScriptConnection): RBXScriptConnection
		return trackConnection(conn)
	end

	function Window:TrackThread(th: thread): thread
		return trackThread(th)
	end

	function Window:Unload()
		cleanup()
	end

	function Window:SetToggleKey(newKey: Enum.KeyCode)
		toggleKey = newKey
	end

	function Window:SelectTab(indexOrTitle: number | string)
		for idx, t in ipairs(tabs) do
			if idx == indexOrTitle or string.lower(t.Title) == string.lower(tostring(indexOrTitle)) then
				if type(t.Activate) == "function" then
					t.Activate()
				end
				return
			end
		end
	end

	function Window:Notify(notifyOpts: NotifyOptions)
		elevateThread()
		local ok, err = pcall(function()
			if isUnloaded or not notifyHolder or not notifyHolder.Parent then
				return
			end
			local nTitle = notifyOpts.Title or "Notifikasi"
			local nContent = notifyOpts.Content or ""
			local duration = notifyOpts.Duration or 3.5
			local nType = notifyOpts.Type or "Info"

			local indicatorColor = Theme.Accent
			if nType == "Success" then
				indicatorColor = Theme.Online
			elseif nType == "Warning" then
				indicatorColor = Theme.Warning
			elseif nType == "Error" then
				indicatorColor = Theme.Danger
			end

			local toast = Instance.new("TextButton")
			toast.Name = "Toast"
			toast.BackgroundColor3 = Theme.SectionBg
			toast.BackgroundTransparency = 0.25
			toast.Size = UDim2.fromOffset(270, 0)
			toast.BorderSizePixel = 0
			toast.ClipsDescendants = true
			toast.AutoButtonColor = false
			toast.Text = ""
			toast.Parent = notifyHolder
			addCorner(toast, 10)
			addStroke(toast, Theme.Hairline, 1, 0.86)

			tween(toast, 0.24, { BackgroundTransparency = 0, Size = UDim2.fromOffset(270, 62) }, Enum.EasingStyle.Quint)

			local dot = Instance.new("Frame")
			dot.BackgroundColor3 = indicatorColor
			dot.Position = UDim2.fromOffset(14, 14)
			dot.Size = UDim2.fromOffset(7, 7)
			dot.BorderSizePixel = 0
			dot.Parent = toast
			addCorner(dot, 99)

			local tLbl = Instance.new("TextLabel")
			tLbl.BackgroundTransparency = 1
			tLbl.Position = UDim2.fromOffset(28, 9)
			tLbl.Size = UDim2.new(1, -38, 0, 16)
			tLbl.Font = Enum.Font.GothamBold
			tLbl.Text = nTitle
			tLbl.TextColor3 = Theme.TextPrimary
			tLbl.TextSize = 14
			tLbl.TextXAlignment = Enum.TextXAlignment.Left
			tLbl.Parent = toast

			local cLbl = Instance.new("TextLabel")
			cLbl.BackgroundTransparency = 1
			cLbl.Position = UDim2.fromOffset(28, 26)
			cLbl.Size = UDim2.new(1, -38, 0, 26)
			cLbl.Font = Enum.Font.Gotham
			cLbl.Text = nContent
			cLbl.TextColor3 = Theme.TextSecondary
			cLbl.TextSize = 13
			cLbl.TextWrapped = true
			cLbl.TextXAlignment = Enum.TextXAlignment.Left
			cLbl.TextYAlignment = Enum.TextYAlignment.Top
			cLbl.Parent = toast

			local progTrack = Instance.new("Frame")
			progTrack.BackgroundColor3 = Theme.ControlBg
			progTrack.Position = UDim2.new(0, 0, 1, -2)
			progTrack.Size = UDim2.new(1, 0, 0, 2)
			progTrack.BorderSizePixel = 0
			progTrack.Parent = toast

			local progFill = Instance.new("Frame")
			progFill.BackgroundColor3 = indicatorColor
			progFill.Size = UDim2.fromScale(1, 1)
			progFill.BorderSizePixel = 0
			progFill.Parent = progTrack

			tween(progFill, duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)

			local dismissed = false
			local function dismissToast()
				if dismissed or not toast.Parent then
					return
				end
				dismissed = true
				tween(toast, 0.22, { BackgroundTransparency = 1, Size = UDim2.fromOffset(270, 0) })
				task.delay(0.24, function()
					pcall(function()
						if toast.Parent then
							toast:Destroy()
						end
					end)
				end)
			end

			trackConnection(toast.MouseButton1Click:Connect(dismissToast))
			task.delay(duration, dismissToast)
		end)
		if not ok then
			print("[Krexel Hub]", notifyOpts.Title or "Notification", "-", notifyOpts.Content or "")
		end
	end

	-- Modal Confirmation / Prompt Dialog Overlay inside MainWindow
	local activeModalOverlay: TextButton? = nil

	function Window:Dialog(dialogOpts: DialogOptions)
		if isUnloaded or not mainFrame.Parent then
			return
		end
		if activeModalOverlay and activeModalOverlay.Parent then
			activeModalOverlay:Destroy()
			activeModalOverlay = nil
		end

		local dTitle = dialogOpts.Title or "Confirm Action"
		local dContent = dialogOpts.Content or "Are you sure you want to proceed with this action?"
		local confirmText = dialogOpts.ConfirmText or "Confirm"
		local cancelText = dialogOpts.CancelText or "Cancel"
		local isDanger = if dialogOpts.Danger ~= nil then dialogOpts.Danger else false

		local overlay = Instance.new("TextButton")
		overlay.Name = "DialogOverlay"
		overlay.BackgroundColor3 = Color3.fromRGB(8, 8, 11)
		overlay.BackgroundTransparency = 1
		overlay.Size = UDim2.fromScale(1, 1)
		overlay.BorderSizePixel = 0
		overlay.Text = ""
		overlay.AutoButtonColor = false
		overlay.ZIndex = 30
		overlay.Parent = mainFrame
		activeModalOverlay = overlay

		local card = Instance.new("Frame")
		card.Name = "DialogCard"
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.BackgroundColor3 = Theme.SectionBg
		card.Position = UDim2.fromScale(0.5, 0.5)
		card.Size = UDim2.fromOffset(340, 158)
		card.BorderSizePixel = 0
		card.ZIndex = 31
		card.Parent = overlay
		addCorner(card, 12)
		addStroke(card, if isDanger then Theme.Danger else Theme.Accent, 1, 0.45)

		local cardScale = Instance.new("UIScale")
		cardScale.Scale = 0.90
		cardScale.Parent = card

		local titleLbl = Instance.new("TextLabel")
		titleLbl.BackgroundTransparency = 1
		titleLbl.Position = UDim2.fromOffset(18, 16)
		titleLbl.Size = UDim2.new(1, -36, 0, 18)
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.Text = dTitle
		titleLbl.TextColor3 = if isDanger then Theme.Danger else Theme.TextPrimary
		titleLbl.TextSize = 16
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.ZIndex = 32
		titleLbl.Parent = card

		local bodyLbl = Instance.new("TextLabel")
		bodyLbl.BackgroundTransparency = 1
		bodyLbl.Position = UDim2.fromOffset(18, 40)
		bodyLbl.Size = UDim2.new(1, -36, 0, 56)
		bodyLbl.Font = Enum.Font.Gotham
		bodyLbl.Text = dContent
		bodyLbl.TextColor3 = Theme.TextSecondary
		bodyLbl.TextSize = 14
		bodyLbl.TextWrapped = true
		bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
		bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
		bodyLbl.ZIndex = 32
		bodyLbl.Parent = card

		local cancelBtn = Instance.new("TextButton")
		cancelBtn.AnchorPoint = Vector2.new(0, 1)
		cancelBtn.BackgroundColor3 = Theme.ControlBg
		cancelBtn.Position = UDim2.new(0, 18, 1, -16)
		cancelBtn.Size = UDim2.new(0.5, -23, 0, 32)
		cancelBtn.Font = Enum.Font.GothamMedium
		cancelBtn.Text = cancelText
		cancelBtn.TextColor3 = Theme.TextSecondary
		cancelBtn.TextSize = 14
		cancelBtn.AutoButtonColor = false
		cancelBtn.ZIndex = 32
		cancelBtn.Parent = card
		addCorner(cancelBtn, 7)
		addStroke(cancelBtn, Theme.Hairline, 1, 0.88)

		local confirmBtn = Instance.new("TextButton")
		confirmBtn.AnchorPoint = Vector2.new(1, 1)
		confirmBtn.BackgroundColor3 = if isDanger then Color3.fromRGB(220, 58, 58) else Theme.Accent
		confirmBtn.Position = UDim2.new(1, -18, 1, -16)
		confirmBtn.Size = UDim2.new(0.5, -23, 0, 32)
		confirmBtn.Font = Enum.Font.GothamBold
		confirmBtn.Text = confirmText
		confirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		confirmBtn.TextSize = 14
		confirmBtn.AutoButtonColor = false
		confirmBtn.ZIndex = 32
		confirmBtn.Parent = card
		addCorner(confirmBtn, 7)

		tween(overlay, 0.18, { BackgroundTransparency = 0.38 })
		tween(cardScale, 0.22, { Scale = 1.0 }, Enum.EasingStyle.Quint)

		local closed = false
		local function closeDialog(confirmed: boolean)
			if closed then
				return
			end
			closed = true
			tween(overlay, 0.16, { BackgroundTransparency = 1 })
			tween(cardScale, 0.16, { Scale = 0.92 })
			task.delay(0.17, function()
				if overlay.Parent then
					overlay:Destroy()
				end
				if activeModalOverlay == overlay then
					activeModalOverlay = nil
				end
			end)
			if confirmed then
				if type(dialogOpts.OnConfirm) == "function" then
					task.spawn(dialogOpts.OnConfirm)
				end
			else
				if type(dialogOpts.OnCancel) == "function" then
					task.spawn(dialogOpts.OnCancel)
				end
			end
		end

		trackConnection(cancelBtn.MouseEnter:Connect(function()
			tween(cancelBtn, 0.15, { BackgroundColor3 = Theme.ControlFill, TextColor3 = Theme.TextPrimary })
		end))
		trackConnection(cancelBtn.MouseLeave:Connect(function()
			tween(cancelBtn, 0.15, { BackgroundColor3 = Theme.ControlBg, TextColor3 = Theme.TextSecondary })
		end))
		trackConnection(cancelBtn.MouseButton1Click:Connect(function()
			closeDialog(false)
		end))
		trackConnection(confirmBtn.MouseButton1Click:Connect(function()
			closeDialog(true)
		end))
	end

	accountFooter = createAccountFooter(sidebar, function(msg: string)
		Window:Notify({
			Title = "Account Information",
			Content = msg,
			Duration = 2.5,
			Type = "Info",
		})
	end)

	-- Cross-Tab Global Search Filter Logic
	local firstMatchingTabDuringSearch: any = nil

	local function applyGlobalSearchFilter()
		local rawText = globalSearch.Text
		local q = string.lower(string.gsub(rawText, "^%s*(.-)%s*$", "%1"))
		clearSearchBtn.Visible = (#q > 0)
		firstMatchingTabDuringSearch = nil

		for _, t in ipairs(tabs) do
			local tabMatchCount = 0
			for _, sec in ipairs(t.Sections) do
				local matchedInSec = sec:ApplyFilter(q)
				tabMatchCount += matchedInSec
			end
			if t.MatchBadge then
				if #q > 0 and tabMatchCount > 0 then
					t.MatchBadge.Text = tostring(tabMatchCount)
					t.MatchBadge.Visible = true
				else
					t.MatchBadge.Visible = false
				end
			end
			if #q > 0 and tabMatchCount > 0 and not firstMatchingTabDuringSearch then
				firstMatchingTabDuringSearch = t
			end
		end

		if #q > 0 and activeTabRef then
			local activeMatches = 0
			for _, sec in ipairs(activeTabRef.Sections) do
				if sec:IsVisible() then
					activeMatches += 1
				end
			end
			if activeMatches == 0 then
				emptySearchCard.Visible = true
				if firstMatchingTabDuringSearch and firstMatchingTabDuringSearch ~= activeTabRef then
					emptySub.Text = string.format(
						"No results found in '%s'. Found matching results in '%s'.",
						activeTabRef.Title,
						firstMatchingTabDuringSearch.Title
					)
					emptyActionBtn.Text = "Switch to " .. firstMatchingTabDuringSearch.Title
				else
					emptySub.Text = "No sections or features match '" .. rawText .. "'."
					emptyActionBtn.Text = "Reset Search"
				end
			else
				emptySearchCard.Visible = false
			end
		else
			emptySearchCard.Visible = false
		end

		syncToggleAllButton()
	end

	trackConnection(clearSearchBtn.MouseButton1Click:Connect(function()
		globalSearch.Text = ""
	end))

	trackConnection(emptyActionBtn.MouseButton1Click:Connect(function()
		if firstMatchingTabDuringSearch and firstMatchingTabDuringSearch ~= activeTabRef then
			firstMatchingTabDuringSearch.Activate()
		else
			globalSearch.Text = ""
		end
	end))

	trackConnection(globalSearch.Focused:Connect(function()
		tween(globalSearchStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.35 })
		tween(searchLensStroke, 0.15, { Color = Theme.AccentSoft })
		tween(searchHandle, 0.15, { BackgroundColor3 = Theme.AccentSoft })
	end))
	trackConnection(globalSearch.FocusLost:Connect(function()
		tween(globalSearchStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.90 })
		tween(searchLensStroke, 0.15, { Color = Theme.TextMuted })
		tween(searchHandle, 0.15, { BackgroundColor3 = Theme.TextMuted })
	end))
	trackConnection(globalSearch:GetPropertyChangedSignal("Text"):Connect(applyGlobalSearchFilter))

	-- Built-in Config Save / Load / List / Delete / Reset Methods
	function Window:ListConfigs(): { string }
		local listfilesFn = (g and (g :: any).listfiles) or (_G :: any).listfiles
		local isfolderFn = (g and (g :: any).isfolder) or (_G :: any).isfolder
		local result: { string } = {}
		if type(listfilesFn) == "function" then
			if type(isfolderFn) == "function" then
				local okF, ex = pcall(isfolderFn, configFolder)
				if not okF or not ex then
					return { "default_profile" }
				end
			end
			local okList, files = pcall(listfilesFn, configFolder)
			if okList and type(files) == "table" then
				for _, fPath in ipairs(files) do
					local name = string.match(tostring(fPath), "([^/\\]+)%.json$")
					if name and #name > 0 then
						table.insert(result, name)
					end
				end
			end
		end
		if #result == 0 then
			table.insert(result, "default_profile")
		end
		table.sort(result)
		return result
	end

	function Window:DeleteConfig(configName: string): boolean
		local delfileFn = (g and (g :: any).delfile) or (_G :: any).delfile
		local isfileFn = (g and (g :: any).isfile) or (_G :: any).isfile
		if type(delfileFn) ~= "function" then
			Window:Notify({ Title = "Config Error", Content = "delfile is not available on this executor.", Type = "Warning" })
			return false
		end
		local path = configFolder .. "/" .. configName .. ".json"
		if type(isfileFn) == "function" then
			local okEx, ex = pcall(isfileFn, path)
			if okEx and not ex then
				Window:Notify({
					Title = "File Not Found",
					Content = "Profile '" .. configName .. "' has not been saved yet.",
					Type = "Warning",
				})
				return false
			end
		end
		local okDel = pcall(delfileFn, path)
		if okDel then
			Window:Notify({
				Title = "Config Deleted",
				Content = "Profile '" .. configName .. "' was successfully deleted.",
				Type = "Info",
			})
		end
		return okDel
	end

	function Window:ResetFlags()
		for k, defVal in pairs(defaultFlags) do
			local ctrl = flagControllers[k]
			if ctrl then
				if typeof(defVal) == "Color3" and ctrl.SetColor then
					ctrl:SetColor(defVal, true)
				elseif typeof(defVal) == "EnumItem" and ctrl.SetKey then
					ctrl:SetKey(defVal)
				elseif type(defVal) == "table" and ctrl.IsRange and ctrl.SetValue then
					ctrl:SetValue(defVal[1], defVal[2], true)
				elseif ctrl.SetValue then
					ctrl:SetValue(defVal, true)
				end
			end
		end
		Window:Notify({
			Title = "Reset Default",
			Content = "All settings have been restored to defaults.",
			Type = "Info",
		})
	end

	function Window:SaveConfig(configName: string): boolean
		local writeFn = (g and (g :: any).writefile) or (_G :: any).writefile
		local makefolderFn = (g and (g :: any).makefolder) or (_G :: any).makefolder
		local isfolderFn = (g and (g :: any).isfolder) or (_G :: any).isfolder
		if type(writeFn) ~= "function" then
			Window:Notify({ Title = "Config Error", Content = "writefile is not available.", Type = "Error" })
			return false
		end
		if type(isfolderFn) == "function" and type(makefolderFn) == "function" then
			local okFolder, exists = pcall(isfolderFn, configFolder)
			if okFolder and not exists then
				pcall(makefolderFn, configFolder)
			end
		end

		local serializable: { [string]: any } = {}
		for k, v in pairs(Window.Flags) do
			if typeof(v) == "Color3" then
				serializable[k] = { __type = "Color3", hex = colorToHex(v) }
			elseif typeof(v) == "EnumItem" then
				serializable[k] = { __type = "KeyCode", name = v.Name }
			else
				serializable[k] = v
			end
		end

		local okJson, encoded = pcall(function()
			return HttpService:JSONEncode(serializable)
		end)
		if not okJson then
			return false
		end

		local path = configFolder .. "/" .. configName .. ".json"
		local okWrite = pcall(writeFn, path, encoded)
		if okWrite then
			Window:Notify({
				Title = "Config Saved",
				Content = "Successfully saved '" .. configName .. "'.",
				Type = "Success",
			})
		end
		return okWrite
	end

	function Window:LoadConfig(configName: string): boolean
		local readFn = (g and (g :: any).readfile) or (_G :: any).readfile
		local isfileFn = (g and (g :: any).isfile) or (_G :: any).isfile
		if type(readFn) ~= "function" then
			return false
		end
		local path = configFolder .. "/" .. configName .. ".json"
		if type(isfileFn) == "function" then
			local okEx, ex = pcall(isfileFn, path)
			if okEx and not ex then
				Window:Notify({
					Title = "Config Not Found",
					Content = "File '" .. configName .. "' does not exist.",
					Type = "Warning",
				})
				return false
			end
		end

		local okRead, raw = pcall(readFn, path)
		if not okRead or type(raw) ~= "string" then
			return false
		end

		local okDec, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not okDec or type(decoded) ~= "table" then
			return false
		end

		for k, val in pairs(decoded) do
			local ctrl = flagControllers[k]
			if ctrl then
				if type(val) == "table" and val.__type == "Color3" and type(val.hex) == "string" then
					local col = hexToColor(val.hex)
					if col and ctrl.SetColor then
						ctrl:SetColor(col, true)
					end
				elseif type(val) == "table" and val.__type == "KeyCode" and type(val.name) == "string" then
					local kc = (Enum.KeyCode :: any)[val.name]
					if kc and ctrl.SetKey then
						ctrl:SetKey(kc)
					end
				elseif type(val) == "table" and ctrl.IsRange and ctrl.SetValue then
					ctrl:SetValue(val[1] or 0, val[2] or 100, true)
				elseif ctrl.SetValue then
					ctrl:SetValue(val, true)
				end
			end
		end

		Window:Notify({
			Title = "Config Loaded",
			Content = "Configuration '" .. configName .. "' applied successfully.",
			Type = "Success",
		})
		return true
	end

	function Window:SetAutoLoadConfig(configName: string?): boolean
		local writeFn = (g and (g :: any).writefile) or (_G :: any).writefile
		local delfileFn = (g and (g :: any).delfile) or (_G :: any).delfile
		local makefolderFn = (g and (g :: any).makefolder) or (_G :: any).makefolder
		local isfolderFn = (g and (g :: any).isfolder) or (_G :: any).isfolder
		local autoPath = configFolder .. "/autoload.txt"

		if not configName or #configName == 0 or configName == "Disabled" or configName == "Nonaktif" then
			if type(delfileFn) == "function" then
				pcall(delfileFn, autoPath)
			end
			Window:Notify({
				Title = "Auto-Load Disabled",
				Content = "No profile will be automatically loaded upon startup.",
				Type = "Info",
			})
			return true
		end

		if type(writeFn) ~= "function" then
			return false
		end
		if type(isfolderFn) == "function" and type(makefolderFn) == "function" then
			local okF, ex = pcall(isfolderFn, configFolder)
			if okF and not ex then
				pcall(makefolderFn, configFolder)
			end
		end
		local okW = pcall(writeFn, autoPath, configName)
		if okW then
			Window:Notify({
				Title = "Auto-Load Saved",
				Content = "Profile '" .. configName .. "' will load automatically upon startup.",
				Type = "Success",
			})
		end
		return okW
	end

	function Window:GetAutoLoadConfig(): string?
		local readFn = (g and (g :: any).readfile) or (_G :: any).readfile
		local isfileFn = (g and (g :: any).isfile) or (_G :: any).isfile
		local autoPath = configFolder .. "/autoload.txt"
		if type(readFn) == "function" then
			if type(isfileFn) == "function" then
				local okE, ex = pcall(isfileFn, autoPath)
				if okE and not ex then
					return nil
				end
			end
			local okR, raw = pcall(readFn, autoPath)
			if okR and type(raw) == "string" then
				local trimmed = string.gsub(raw, "^%s*(.-)%s*$", "%1")
				if #trimmed > 0 then
					return trimmed
				end
			end
		end
		return nil
	end

	function Window:CheckAutoLoad(): boolean
		local autoName = Window:GetAutoLoadConfig()
		if autoName and #autoName > 0 then
			return Window:LoadConfig(autoName)
		end
		return false
	end

	function Window:CreateTab(tabOptions: (string | TabOptions)?)
		elevateThread()
		local tabTitle = "Menu Utama"
		local tabIcon = "dashboard"

		if type(tabOptions) == "string" then
			tabTitle = tabOptions
		elseif type(tabOptions) == "table" then
			tabTitle = tabOptions.Title or "Menu Utama"
			tabIcon = tabOptions.Icon or "dashboard"
		end

		local tabIndex = #tabs + 1

		local tabBtn = Instance.new("TextButton")
		tabBtn.Name = "Tab_" .. tabTitle
		tabBtn.BackgroundColor3 = Theme.TabActiveBg
		tabBtn.BackgroundTransparency = 1
		tabBtn.Size = UDim2.new(1, 0, 0, 36)
		tabBtn.AutoButtonColor = false
		tabBtn.Text = ""
		tabBtn.LayoutOrder = tabIndex
		elevateThread()
		tabBtn.Parent = tabList
		addCorner(tabBtn, 8)
		local tabStroke = addStroke(tabBtn, Theme.Hairline, 1, 1)

		local setTabIconColor = function(_col: Color3) end

		local tabLabel = Instance.new("TextLabel")
		tabLabel.Name = "TabLabel"
		tabLabel.BackgroundTransparency = 1
		tabLabel.Position = UDim2.fromOffset(14, 0)
		tabLabel.Size = UDim2.new(1, -38, 1, 0)
		tabLabel.Font = Enum.Font.GothamMedium
		tabLabel.Text = tabTitle
		tabLabel.TextColor3 = Theme.TextSecondary
		tabLabel.TextSize = 15
		tabLabel.TextTruncate = Enum.TextTruncate.AtEnd
		tabLabel.TextXAlignment = Enum.TextXAlignment.Left
		tabLabel.Parent = tabBtn

		local matchBadge = Instance.new("TextLabel")
		matchBadge.Name = "MatchBadge"
		matchBadge.AnchorPoint = Vector2.new(1, 0.5)
		matchBadge.BackgroundColor3 = Theme.ControlBg
		matchBadge.Position = UDim2.new(1, -8, 0.5, 0)
		matchBadge.Size = UDim2.fromOffset(20, 16)
		matchBadge.Font = Enum.Font.GothamBold
		matchBadge.Text = "0"
		matchBadge.TextColor3 = Theme.AccentSoft
		matchBadge.TextSize = 12
		matchBadge.Visible = false
		matchBadge.Parent = tabBtn
		addCorner(matchBadge, 99)

		local page = Instance.new("ScrollingFrame")
		page.Name = "Page_" .. tabTitle
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.Size = UDim2.fromScale(1, 1)
		page.ScrollBarThickness = 2
		page.ScrollBarImageColor3 = Theme.TextMuted
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = pagesHolder

		local pagePadding = Instance.new("UIPadding")
		pagePadding.PaddingTop = UDim.new(0, 14)
		pagePadding.PaddingBottom = UDim.new(0, 20)
		pagePadding.PaddingLeft = UDim.new(0, 18)
		pagePadding.PaddingRight = UDim.new(0, 18)
		pagePadding.Parent = page

		local pageLayout = Instance.new("UIListLayout")
		pageLayout.Padding = UDim.new(0, 10)
		pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
		pageLayout.Parent = page

		local tabObj = {
			Title = tabTitle,
			Button = tabBtn,
			Page = page,
			Label = tabLabel,
			MatchBadge = matchBadge,
			SetIconColor = setTabIconColor,
			Stroke = tabStroke,
			Active = false,
			Sections = {},
		}

		local function activateTab()
			for _, t in ipairs(tabs) do
				t.Active = false
				t.Page.Visible = false
				tween(t.Button, 0.2, { BackgroundTransparency = 1 })
				tween(t.Label, 0.2, { TextColor3 = Theme.TextSecondary })
				t.SetIconColor(Theme.TextMuted)
				tween(t.Stroke, 0.2, { Transparency = 1 })
			end

			tabObj.Active = true
			activeTabRef = tabObj
			page.Visible = true
			activeTabHeading.Text = tabTitle
			tween(tabBtn, 0.22, { BackgroundTransparency = 0, BackgroundColor3 = Theme.TabActiveBg })
			tween(tabLabel, 0.22, { TextColor3 = Theme.TextPrimary })
			setTabIconColor(Theme.AccentSoft)
			tween(tabStroke, 0.22, { Transparency = 0.91 })
			applyGlobalSearchFilter()
			for _, sec in ipairs(tabObj.Sections) do
				if sec.IsOpened and sec:IsOpened() and sec.RefreshHeight then
					sec.RefreshHeight(false)
				end
			end
		end

		tabObj.Activate = activateTab

		registerAccentListener(function(_, softCol: Color3)
			matchBadge.TextColor3 = softCol
			if tabObj.Active then
				setTabIconColor(softCol)
			end
		end)

		trackConnection(tabBtn.MouseEnter:Connect(function()
			if not tabObj.Active then
				tween(tabBtn, 0.15, { BackgroundTransparency = 0.5, BackgroundColor3 = Theme.TabActiveBg })
				tween(tabLabel, 0.15, { TextColor3 = Theme.TextPrimary })
				setTabIconColor(Theme.TextSecondary)
			end
		end))

		trackConnection(tabBtn.MouseLeave:Connect(function()
			if not tabObj.Active then
				tween(tabBtn, 0.15, { BackgroundTransparency = 1 })
				tween(tabLabel, 0.15, { TextColor3 = Theme.TextSecondary })
				setTabIconColor(Theme.TextMuted)
			end
		end))

		trackConnection(tabBtn.MouseButton1Click:Connect(activateTab))

		table.insert(tabs, tabObj)
		if #tabs == 1 then
			activateTab()
			defaultMainTab = tabObj
		end

		local sectionCount = 0

		function tabObj:CreateSection(sectionOptions: any?, extraOptions: any?)
			sectionCount += 1
			local secTitle = "Section"
			local secSubtitle: string? = nil
			local isOpened = false

			if type(sectionOptions) == "string" then
				secTitle = sectionOptions
				if type(extraOptions) == "table" then
					secSubtitle = extraOptions.Subtitle or extraOptions.SubTitle
					if extraOptions.Opened ~= nil then
						isOpened = extraOptions.Opened
					elseif extraOptions.DefaultOpen ~= nil then
						isOpened = extraOptions.DefaultOpen
					end
				end
			elseif type(sectionOptions) == "table" then
				secTitle = sectionOptions.Title or "Section"
				secSubtitle = sectionOptions.Subtitle or sectionOptions.SubTitle
				if sectionOptions.Opened ~= nil then
					isOpened = sectionOptions.Opened
				elseif sectionOptions.DefaultOpen ~= nil then
					isOpened = sectionOptions.DefaultOpen
				end
			end

			local userSavedOpened = isOpened
			local isSearching = false

			local HEADER_HEIGHT = 48

			local sectionCard = Instance.new("Frame")
			sectionCard.Name = "Section_" .. secTitle
			sectionCard.BackgroundColor3 = Theme.SectionBg
			sectionCard.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
			sectionCard.BorderSizePixel = 0
			sectionCard.ClipsDescendants = true
			sectionCard.LayoutOrder = sectionCount
			sectionCard.Parent = page
			addCorner(sectionCard, 10)
			local secStroke = addStroke(sectionCard, Theme.Hairline, 1, 0.92)

			local secHeader = Instance.new("TextButton")
			secHeader.Name = "Header"
			secHeader.BackgroundColor3 = if isOpened then Theme.SectionHeaderOpen else Theme.SectionHover
			secHeader.BackgroundTransparency = if isOpened then 0.35 else 1
			secHeader.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
			secHeader.Text = ""
			secHeader.AutoButtonColor = false
			secHeader.Parent = sectionCard
			addCorner(secHeader, 10)

			local secTitleLbl = Instance.new("TextLabel")
			secTitleLbl.Name = "Title"
			secTitleLbl.BackgroundTransparency = 1
			secTitleLbl.Position = UDim2.fromOffset(16, 0)
			secTitleLbl.Size = UDim2.new(0.56, -20, 1, 0)
			secTitleLbl.Font = Enum.Font.GothamMedium
			secTitleLbl.Text = secTitle
			secTitleLbl.TextColor3 = Theme.TextPrimary
			secTitleLbl.TextSize = 15
			secTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			secTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
			secTitleLbl.Parent = secHeader

			local secMetaLbl = Instance.new("TextLabel")
			secMetaLbl.Name = "Meta"
			secMetaLbl.AnchorPoint = Vector2.new(1, 0)
			secMetaLbl.BackgroundTransparency = 1
			secMetaLbl.Position = UDim2.new(1, -38, 0, 0)
			secMetaLbl.Size = UDim2.new(0.44, -46, 1, 0)
			secMetaLbl.Font = Enum.Font.Gotham
			secMetaLbl.Text = secSubtitle or ""
			secMetaLbl.TextColor3 = Theme.TextMuted
			secMetaLbl.TextSize = 13
			secMetaLbl.TextTruncate = Enum.TextTruncate.AtEnd
			secMetaLbl.TextXAlignment = Enum.TextXAlignment.Right
			secMetaLbl.Parent = secHeader

			local chevronHolder, setChevronColor = createChevronIcon(secHeader, 16, Theme.TextSecondary)
			chevronHolder.AnchorPoint = Vector2.new(1, 0.5)
			chevronHolder.Position = UDim2.new(1, -14, 0.5, 0)
			chevronHolder.Rotation = if isOpened then 180 else 0

			local headerDivider = Instance.new("Frame")
			headerDivider.Name = "Divider"
			headerDivider.BackgroundColor3 = Theme.Hairline
			headerDivider.BackgroundTransparency = 0.93
			headerDivider.BorderSizePixel = 0
			headerDivider.Position = UDim2.new(0, 16, 1, -1)
			headerDivider.Size = UDim2.new(1, -32, 0, 1)
			headerDivider.Visible = isOpened
			headerDivider.Parent = secHeader

			local itemsContainer = Instance.new("Frame")
			itemsContainer.Name = "Items"
			itemsContainer.BackgroundTransparency = 1
			itemsContainer.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
			itemsContainer.Size = UDim2.new(1, 0, 0, 0)
			itemsContainer.AutomaticSize = Enum.AutomaticSize.Y
			itemsContainer.Parent = sectionCard

			local itemsPadding = Instance.new("UIPadding")
			itemsPadding.PaddingTop = UDim.new(0, 6)
			itemsPadding.PaddingBottom = UDim.new(0, 10)
			itemsPadding.PaddingLeft = UDim.new(0, 12)
			itemsPadding.PaddingRight = UDim.new(0, 12)
			itemsPadding.Parent = itemsContainer

			local itemsLayout = Instance.new("UIListLayout")
			itemsLayout.Padding = UDim.new(0, 3)
			itemsLayout.SortOrder = Enum.SortOrder.LayoutOrder
			itemsLayout.Parent = itemsContainer

			local Section = {}
			local itemOrder = 0
			local searchableRows: { { Frame: GuiObject, Keywords: string } } = {}

			local function refreshSectionHeight(animate: boolean?)
				local uiScale = (windowUIScale and windowUIScale.Scale > 0) and windowUIScale.Scale or 1
				local contentH = math.ceil(itemsLayout.AbsoluteContentSize.Y / uiScale) + 16
				local targetH = if isOpened then (HEADER_HEIGHT + contentH) else HEADER_HEIGHT
				headerDivider.Visible = isOpened
				if animate == false then
					sectionCard.Size = UDim2.new(1, 0, 0, targetH)
				else
					tween(sectionCard, 0.28, { Size = UDim2.new(1, 0, 0, targetH) }, Enum.EasingStyle.Quint)
				end
			end

			trackConnection(itemsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				if isOpened then
					refreshSectionHeight(true)
				end
			end))

			local function setSectionOpened(openState: boolean, fromSearch: boolean?)
				isOpened = openState
				if not fromSearch and not isSearching then
					userSavedOpened = openState
				end
				tween(chevronHolder, 0.26, { Rotation = if isOpened then 180 else 0 }, Enum.EasingStyle.Quint)
				setChevronColor(if isOpened then Theme.TextPrimary else Theme.TextSecondary)
				tween(secStroke, 0.22, { Transparency = if isOpened then 0.84 else 0.92 })
				tween(secHeader, 0.2, {
					BackgroundColor3 = if isOpened then Theme.SectionHeaderOpen else Theme.SectionHover,
					BackgroundTransparency = if isOpened then 0.35 else 1,
				})
				refreshSectionHeight(true)
			end

			trackConnection(secHeader.MouseEnter:Connect(function()
				tween(secHeader, 0.15, { BackgroundTransparency = if isOpened then 0.15 else 0.5 })
			end))
			trackConnection(secHeader.MouseLeave:Connect(function()
				tween(secHeader, 0.15, { BackgroundTransparency = if isOpened then 0.35 else 1 })
			end))
			trackConnection(secHeader.MouseButton1Click:Connect(function()
				setSectionOpened(not isOpened, false)
				syncToggleAllButton()
			end))

			if isOpened then
				task.defer(function()
					refreshSectionHeight(false)
					syncToggleAllButton()
				end)
			end

			Section.Title = secTitle
			function Section:SetOpened(openState: boolean)
				setSectionOpened(openState, false)
			end
			Section.RefreshHeight = refreshSectionHeight
			function Section:IsOpened(): boolean
				return isOpened
			end
			function Section:IsVisible(): boolean
				return sectionCard.Visible
			end
			function Section:ApplyFilter(query: string): number
				if #query == 0 then
					isSearching = false
					sectionCard.Visible = true
					for _, entry in ipairs(searchableRows) do
						entry.Frame.Visible = true
					end
					if isOpened ~= userSavedOpened then
						setSectionOpened(userSavedOpened, true)
					else
						refreshSectionHeight(false)
					end
					return #searchableRows
				end

				isSearching = true
				local secMatch = string.find(string.lower(secTitle .. " " .. (secSubtitle or "")), query, 1, true) ~= nil
				local matchedCount = 0
				for _, entry in ipairs(searchableRows) do
					local matched = secMatch or (string.find(entry.Keywords, query, 1, true) ~= nil)
					entry.Frame.Visible = matched
					if matched then
						matchedCount += 1
					end
				end

				local visible = secMatch or (matchedCount > 0)
				sectionCard.Visible = visible
				if visible then
					if not isOpened then
						setSectionOpened(true, true)
					else
						refreshSectionHeight(false)
					end
				end
				return matchedCount
			end

			table.insert(tabObj.Sections, Section)

			local function createRowBase(name: string, height: number, keywords: string?): Frame
				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local row = Instance.new("Frame")
				row.Name = name
				row.BackgroundColor3 = Theme.RowHover
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, height)
				row.BorderSizePixel = 0
				row.LayoutOrder = itemOrder
				row.Parent = itemsContainer
				addCorner(row, 7)

				table.insert(searchableRows, {
					Frame = row,
					Keywords = string.lower(keywords or name),
				})

				trackConnection(row.MouseEnter:Connect(function()
					tween(row, 0.15, { BackgroundTransparency = 0.45 })
				end))
				trackConnection(row.MouseLeave:Connect(function()
					tween(row, 0.15, { BackgroundTransparency = 1 })
				end))

				return row
			end

			-- 0.0 Unified Full-Width Experience & Server Hero Banner (Complements Sidebar Account Footer)
			function Section:AddAccountGamePanel()
				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local execName = getExecutorLabel()
				local placeIdStr = tostring(game.PlaceId)
				local gameIdStr = tostring(game.GameId)
				local jobIdStr = if #game.JobId > 0 then game.JobId else "Local-Server"
				local shortJobId = if #jobIdStr > 14 then string.sub(jobIdStr, 1, 10) .. "..." else jobIdStr

				local gameCard = Instance.new("Frame")
				gameCard.Name = "GameServerHeroCard"
				gameCard.BackgroundColor3 = Theme.ControlBg
				gameCard.Size = UDim2.new(1, 0, 0, 96)
				gameCard.BorderSizePixel = 0
				gameCard.LayoutOrder = itemOrder
				gameCard.Parent = itemsContainer
				addCorner(gameCard, 8)
				addStroke(gameCard, Theme.Hairline, 1, 0.90)

				local gameIconHolder = Instance.new("Frame")
				gameIconHolder.BackgroundColor3 = Theme.SectionBg
				gameIconHolder.Position = UDim2.fromOffset(12, 12)
				gameIconHolder.Size = UDim2.fromOffset(44, 44)
				gameIconHolder.BorderSizePixel = 0
				gameIconHolder.Parent = gameCard
				addCorner(gameIconHolder, 9)
				local iconStroke = addStroke(gameIconHolder, Theme.Accent, 1.2, 0.45)

				local gameIconImg = Instance.new("ImageLabel")
				gameIconImg.BackgroundTransparency = 1
				gameIconImg.Size = UDim2.fromScale(1, 1)
				gameIconImg.Image = "rbxthumb://type=GameIcon&id=" .. gameIdStr .. "&w=150&h=150"
				gameIconImg.Parent = gameIconHolder
				addCorner(gameIconImg, 9)

				local gameTag = Instance.new("TextLabel")
				gameTag.BackgroundTransparency = 1
				gameTag.Position = UDim2.fromOffset(66, 11)
				gameTag.Size = UDim2.new(1, -236, 0, 12)
				gameTag.Font = Enum.Font.GothamBold
				gameTag.Text = "ACTIVE EXPERIENCE & SERVER"
				gameTag.TextColor3 = Theme.AccentSoft
				gameTag.TextSize = 11
				gameTag.TextXAlignment = Enum.TextXAlignment.Left
				gameTag.Parent = gameCard

				local gameNameLbl = Instance.new("TextLabel")
				gameNameLbl.BackgroundTransparency = 1
				gameNameLbl.Position = UDim2.fromOffset(66, 24)
				gameNameLbl.Size = UDim2.new(1, -236, 0, 17)
				gameNameLbl.Font = Enum.Font.GothamBold
				gameNameLbl.Text = "Loading Experience Name..."
				gameNameLbl.TextColor3 = Theme.TextPrimary
				gameNameLbl.TextSize = 16
				gameNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
				gameNameLbl.TextXAlignment = Enum.TextXAlignment.Left
				gameNameLbl.Parent = gameCard

				local creatorLbl = Instance.new("TextLabel")
				creatorLbl.BackgroundTransparency = 1
				creatorLbl.Position = UDim2.fromOffset(66, 42)
				creatorLbl.Size = UDim2.new(1, -236, 0, 14)
				creatorLbl.Font = Enum.Font.Gotham
				creatorLbl.Text = "Place ID: " .. placeIdStr .. " • Executor: " .. execName
				creatorLbl.TextColor3 = Theme.TextSecondary
				creatorLbl.TextSize = 13
				creatorLbl.TextTruncate = Enum.TextTruncate.AtEnd
				creatorLbl.TextXAlignment = Enum.TextXAlignment.Left
				creatorLbl.Parent = gameCard

				task.spawn(function()
					local ok, info = pcall(function()
						return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
					end)
					if ok and type(info) == "table" and type(info.Name) == "string" and gameNameLbl.Parent then
						gameNameLbl.Text = info.Name
						if info.Creator and type(info.Creator.Name) == "string" and creatorLbl.Parent then
							creatorLbl.Text = "By " .. info.Creator.Name .. " • Executor: " .. execName
						end
					elseif gameNameLbl.Parent then
						gameNameLbl.Text = "Place " .. placeIdStr
					end
				end)

				local copyPlaceBtn = Instance.new("TextButton")
				copyPlaceBtn.AnchorPoint = Vector2.new(1, 0)
				copyPlaceBtn.BackgroundColor3 = Theme.ControlFill
				copyPlaceBtn.Position = UDim2.new(1, -86, 0, 18)
				copyPlaceBtn.Size = UDim2.fromOffset(72, 24)
				copyPlaceBtn.Font = Enum.Font.GothamMedium
				copyPlaceBtn.Text = "Copy PlaceId"
				copyPlaceBtn.TextColor3 = Theme.TextSecondary
				copyPlaceBtn.TextSize = 12
				copyPlaceBtn.AutoButtonColor = false
				copyPlaceBtn.Parent = gameCard
				addCorner(copyPlaceBtn, 6)
				addStroke(copyPlaceBtn, Theme.Hairline, 1, 0.90)

				trackConnection(copyPlaceBtn.MouseButton1Click:Connect(function()
					copyToClipboard(placeIdStr)
					copyPlaceBtn.Text = "Copied"
					copyPlaceBtn.TextColor3 = Theme.Online
					task.delay(1.2, function()
						if copyPlaceBtn.Parent then
							copyPlaceBtn.Text = "Copy PlaceId"
							copyPlaceBtn.TextColor3 = Theme.TextSecondary
						end
					end)
				end))

				local copyJobBtn = Instance.new("TextButton")
				copyJobBtn.AnchorPoint = Vector2.new(1, 0)
				copyJobBtn.BackgroundColor3 = Theme.ControlFill
				copyJobBtn.Position = UDim2.new(1, -10, 0, 18)
				copyJobBtn.Size = UDim2.fromOffset(70, 24)
				copyJobBtn.Font = Enum.Font.GothamMedium
				copyJobBtn.Text = "Copy JobId"
				copyJobBtn.TextColor3 = Theme.TextSecondary
				copyJobBtn.TextSize = 12
				copyJobBtn.AutoButtonColor = false
				copyJobBtn.Parent = gameCard
				addCorner(copyJobBtn, 6)
				addStroke(copyJobBtn, Theme.Hairline, 1, 0.90)

				trackConnection(copyJobBtn.MouseButton1Click:Connect(function()
					copyToClipboard(jobIdStr)
					copyJobBtn.Text = "Copied"
					copyJobBtn.TextColor3 = Theme.Online
					task.delay(1.2, function()
						if copyJobBtn.Parent then
							copyJobBtn.Text = "Copy JobId"
							copyJobBtn.TextColor3 = Theme.TextSecondary
						end
					end)
				end))

				local gameDiv = Instance.new("Frame")
				gameDiv.BackgroundColor3 = Theme.Hairline
				gameDiv.BackgroundTransparency = 0.93
				gameDiv.BorderSizePixel = 0
				gameDiv.Position = UDim2.fromOffset(12, 66)
				gameDiv.Size = UDim2.new(1, -24, 0, 1)
				gameDiv.Parent = gameCard

				local placeMeta = Instance.new("TextLabel")
				placeMeta.BackgroundTransparency = 1
				placeMeta.Position = UDim2.new(0, 12, 0, 73)
				placeMeta.Size = UDim2.new(0.24, -6, 0, 14)
				placeMeta.Font = Enum.Font.GothamMedium
				placeMeta.Text = "Place: " .. placeIdStr
				placeMeta.TextColor3 = Theme.TextSecondary
				placeMeta.TextSize = 12
				placeMeta.TextTruncate = Enum.TextTruncate.AtEnd
				placeMeta.TextXAlignment = Enum.TextXAlignment.Left
				placeMeta.Parent = gameCard

				local jobMeta = Instance.new("TextLabel")
				jobMeta.BackgroundTransparency = 1
				jobMeta.Position = UDim2.new(0.24, 6, 0, 73)
				jobMeta.Size = UDim2.new(0.26, -6, 0, 14)
				jobMeta.Font = Enum.Font.GothamMedium
				jobMeta.Text = "JobId: " .. shortJobId
				jobMeta.TextColor3 = Theme.TextSecondary
				jobMeta.TextSize = 12
				jobMeta.TextTruncate = Enum.TextTruncate.AtEnd
				jobMeta.TextXAlignment = Enum.TextXAlignment.Left
				jobMeta.Parent = gameCard

				local popMeta = Instance.new("TextLabel")
				popMeta.BackgroundTransparency = 1
				popMeta.Position = UDim2.new(0.50, 6, 0, 73)
				popMeta.Size = UDim2.new(0.24, -6, 0, 14)
				popMeta.Font = Enum.Font.GothamMedium
				popMeta.Text = string.format("Server: %d/%d (v%s)", #Players:GetPlayers(), Players.MaxPlayers, tostring(game.PlaceVersion))
				popMeta.TextColor3 = Color3.fromRGB(56, 189, 248)
				popMeta.TextSize = 12
				popMeta.TextTruncate = Enum.TextTruncate.AtEnd
				popMeta.TextXAlignment = Enum.TextXAlignment.Left
				popMeta.Parent = gameCard

				local fpsMeta = Instance.new("TextLabel")
				fpsMeta.AnchorPoint = Vector2.new(1, 0)
				fpsMeta.BackgroundTransparency = 1
				fpsMeta.Position = UDim2.new(1, -12, 0, 73)
				fpsMeta.Size = UDim2.new(0.26, -6, 0, 14)
				fpsMeta.Font = Enum.Font.GothamMedium
				fpsMeta.RichText = true
				fpsMeta.Text = "<font color='#10B981'>●</font> <font color='#F8FAFC'><b>60 FPS</b></font> <font color='#64748B'>•</font> <font color='#94A3B8'>0ms</font>"
				fpsMeta.TextColor3 = Theme.TextSecondary
				fpsMeta.TextSize = 12
				fpsMeta.TextTruncate = Enum.TextTruncate.AtEnd
				fpsMeta.TextXAlignment = Enum.TextXAlignment.Right
				fpsMeta.Parent = gameCard

				task.spawn(function()
					local statsService = game:GetService("Stats")
					local lastPing = 0
					while gameCard and gameCard.Parent do
						local fps = 60
						if typeof(workspace.GetRealPhysicsFPS) == "function" then
							pcall(function()
								fps = math.max(1, math.floor(workspace:GetRealPhysicsFPS() + 0.5))
							end)
						end
						pcall(function()
							local pingItem = statsService.Network.ServerStatsItem["Data Ping"]
							if pingItem then
								lastPing = math.floor(pingItem:GetValue())
							end
						end)

						local dotCol = if fps >= 45 then "#10B981" elseif fps >= 25 then "#F59E0B" else "#EF4444"
						local newMetaText = string.format("<font color='%s'>●</font> <font color='#F8FAFC'><b>%d FPS</b></font> <font color='#64748B'>•</font> <font color='#94A3B8'>%dms</font>", dotCol, fps, lastPing)
						if fpsMeta.Text ~= newMetaText then
							fpsMeta.Text = newMetaText
						end
						task.wait(1)
					end
				end)

				registerAccentListener(function(acc, soft)
					gameTag.TextColor3 = soft
					iconStroke.Color = acc
				end)

				local function refreshPlayerCount()
					if popMeta.Parent then
						popMeta.Text = string.format("Server: %d/%d", #Players:GetPlayers(), Players.MaxPlayers)
					end
				end
				trackConnection(Players.PlayerAdded:Connect(refreshPlayerCount))
				trackConnection(Players.PlayerRemoving:Connect(function()
					task.defer(refreshPlayerCount)
				end))

				table.insert(searchableRows, {
					Frame = gameCard,
					Keywords = string.lower("experience data game server placeid jobid " .. placeIdStr),
				})

				return gameCard
			end

			function Section:AddGamePanel()
				return Section:AddAccountGamePanel()
			end

			-- 0.A Live Telemetry StatGrid (2x2 Bento Metrics with Subtext & Status Dot)
			function Section:AddStatGrid(items: { StatGridItem })
				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local count = math.clamp(#items, 1, 8)
				local rows = math.ceil(count / 2)
				local cardH = 56
				local gap = 6
				local totalH = rows * cardH + (rows - 1) * gap

				local gridFrame = Instance.new("Frame")
				gridFrame.Name = "StatGrid"
				gridFrame.BackgroundTransparency = 1
				gridFrame.Size = UDim2.new(1, 0, 0, totalH)
				gridFrame.LayoutOrder = itemOrder
				gridFrame.Parent = itemsContainer

				local kw = "stat telemetry "
				local valueLabels: { [number]: TextLabel } = {}
				local subLabels: { [number]: TextLabel } = {}
				local titleMap: { [string]: number } = {}

				for i = 1, count do
					local item = items[i] :: any
					kw = kw .. (item.Title or "") .. " " .. (item.Value or "") .. " " .. (item.Subtext or "") .. " "
					local colIdx = (i - 1) % 2
					local rowIdx = math.floor((i - 1) / 2)
					local isFullWidthSingle = (count % 2 ~= 0 and i == count)

					local cell = Instance.new("Frame")
					cell.Name = "Card_" .. tostring(i)
					cell.BackgroundColor3 = Theme.ControlBg
					if isFullWidthSingle then
						cell.Position = UDim2.new(0, 0, 0, rowIdx * (cardH + gap))
						cell.Size = UDim2.new(1, 0, 0, cardH)
					else
						cell.Position = UDim2.new(colIdx * 0.5, if colIdx == 0 then 0 else 3, 0, rowIdx * (cardH + gap))
						cell.Size = UDim2.new(0.5, -3, 0, cardH)
					end
					cell.BorderSizePixel = 0
					cell.Parent = gridFrame
					addCorner(cell, 7)
					addStroke(cell, Theme.Hairline, 1, 0.91)

					local dotCol = item.Color or Theme.Accent
					local statusDot = Instance.new("Frame")
					statusDot.AnchorPoint = Vector2.new(1, 0)
					statusDot.BackgroundColor3 = dotCol
					statusDot.Position = UDim2.new(1, -10, 0, 9)
					statusDot.Size = UDim2.fromOffset(6, 6)
					statusDot.BorderSizePixel = 0
					statusDot.Parent = cell
					addCorner(statusDot, 99)

					local kLbl = Instance.new("TextLabel")
					kLbl.BackgroundTransparency = 1
					kLbl.Position = UDim2.fromOffset(10, 6)
					kLbl.Size = UDim2.new(1, -26, 0, 12)
					kLbl.Font = Enum.Font.GothamMedium
					kLbl.Text = item.Title or "Metric"
					kLbl.TextColor3 = Theme.TextSecondary
					kLbl.TextSize = 12
					kLbl.TextTruncate = Enum.TextTruncate.AtEnd
					kLbl.TextXAlignment = Enum.TextXAlignment.Left
					kLbl.Parent = cell

					local vLbl = Instance.new("TextLabel")
					vLbl.BackgroundTransparency = 1
					vLbl.Position = UDim2.fromOffset(10, 19)
					vLbl.Size = UDim2.new(1, -20, 0, 18)
					vLbl.Font = Enum.Font.GothamBold
					vLbl.Text = item.Value or "-"
					vLbl.TextColor3 = Theme.TextPrimary
					vLbl.TextSize = 16
					vLbl.TextTruncate = Enum.TextTruncate.AtEnd
					vLbl.TextXAlignment = Enum.TextXAlignment.Left
					vLbl.Parent = cell

					local sLbl = Instance.new("TextLabel")
					sLbl.BackgroundTransparency = 1
					sLbl.Position = UDim2.fromOffset(10, 38)
					sLbl.Size = UDim2.new(1, -20, 0, 12)
					sLbl.Font = Enum.Font.Gotham
					sLbl.Text = item.Subtext or "Real-time"
					sLbl.TextColor3 = Theme.TextMuted
					sLbl.TextSize = 12
					sLbl.TextTruncate = Enum.TextTruncate.AtEnd
					sLbl.TextXAlignment = Enum.TextXAlignment.Left
					sLbl.Parent = cell

					valueLabels[i] = vLbl
					subLabels[i] = sLbl
					titleMap[string.lower(item.Title or "")] = i
				end

				table.insert(searchableRows, {
					Frame = gridFrame,
					Keywords = string.lower(kw),
				})

				local StatGridController = {}
				function StatGridController:UpdateCard(
					indexOrTitle: number | string,
					newValue: string,
					newSubtext: string?,
					color: Color3?
				)
					local idx: number? = if type(indexOrTitle) == "number"
						then indexOrTitle
						else titleMap[string.lower(tostring(indexOrTitle))]
					if idx and valueLabels[idx] then
						if valueLabels[idx].Text ~= newValue then
							valueLabels[idx].Text = newValue
						end
						if color and valueLabels[idx].TextColor3 ~= color then
							valueLabels[idx].TextColor3 = color
						end
						if newSubtext and subLabels[idx] and subLabels[idx].Text ~= newSubtext then
							subLabels[idx].Text = newSubtext
						end
					end
				end
				function StatGridController:SetStat(indexOrTitle: number | string, newValue: string, color: Color3?)
					StatGridController:UpdateCard(indexOrTitle, newValue, nil, color)
				end
				return StatGridController
			end

			-- 0.B Segmented Control Pill Bar (Inline 2 to 4 Mode Selector)
			function Section:AddSegmented(segOpts: SegmentedOptions)
				local sgTitle = segOpts.Title or "Mode"
				local sgDesc = segOpts.Description
				local options = if segOpts.Options and #segOpts.Options > 0 then segOpts.Options else { "A", "B" }
				local selected = segOpts.Default or options[1]
				local flag = segOpts.Flag
				local callback = segOpts.Callback

				local rowHeight = if sgDesc and #sgDesc > 0 then 48 else 38
				local row = createRowBase(
					"Segmented_" .. sgTitle,
					rowHeight,
					sgTitle .. " " .. (sgDesc or "") .. " " .. table.concat(options, " ")
				)

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if sgDesc and #sgDesc > 0 then 7 else 0)
				titleLbl.Size = UDim2.new(1, -220, 0, if sgDesc and #sgDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = sgTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if sgDesc and #sgDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 25)
					descLbl.Size = UDim2.new(1, -220, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = sgDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local count = math.clamp(#options, 1, 4)
				local trackWidth = math.clamp(count * 56, 136, 204)
				local track = Instance.new("Frame")
				track.AnchorPoint = Vector2.new(1, 0.5)
				track.BackgroundColor3 = Theme.ControlBg
				track.Position = UDim2.new(1, -8, 0.5, 0)
				track.Size = UDim2.fromOffset(trackWidth, 26)
				track.BorderSizePixel = 0
				track.Parent = row
				addCorner(track, 6)
				addStroke(track, Theme.Hairline, 1, 0.90)

				local activePill = Instance.new("Frame")
				activePill.BackgroundColor3 = Theme.Accent
				activePill.Position = UDim2.new(0, 2, 0, 2)
				activePill.Size = UDim2.new(1 / count, -4, 1, -4)
				activePill.BorderSizePixel = 0
				activePill.ZIndex = 2
				activePill.Parent = track
				addCorner(activePill, 5)

				registerAccentListener(function(acc: Color3)
					tween(activePill, 0.2, { BackgroundColor3 = acc })
				end)

				local optButtons: { TextButton } = {}

				local function selectOption(optName: string, fireCb: boolean?)
					local foundIdx = 1
					for idx, name in ipairs(options) do
						if name == optName then
							foundIdx = idx
							break
						end
					end
					selected = options[foundIdx] or options[1]
					if flag then
						Window.Flags[flag] = selected
					end
					tween(
						activePill,
						0.22,
						{ Position = UDim2.new((foundIdx - 1) / count, 2, 0, 2) },
						Enum.EasingStyle.Quint
					)
					for idx, btn in ipairs(optButtons) do
						tween(btn, 0.18, {
							TextColor3 = if idx == foundIdx then Color3.fromRGB(255, 255, 255) else Theme.TextSecondary,
						})
					end
					if fireCb ~= false and type(callback) == "function" then
						spawnElevated(callback, selected)
					end
				end

				for i = 1, count do
					local optName = options[i]
					local b = Instance.new("TextButton")
					b.BackgroundTransparency = 1
					b.Position = UDim2.fromScale((i - 1) / count, 0)
					b.Size = UDim2.fromScale(1 / count, 1)
					b.Font = Enum.Font.GothamMedium
					b.Text = optName
					b.TextColor3 = Theme.TextSecondary
					b.TextSize = 13
					b.TextTruncate = Enum.TextTruncate.AtEnd
					b.AutoButtonColor = false
					b.ZIndex = 3
					b.Parent = track
					table.insert(optButtons, b)

					trackConnection(b.MouseButton1Click:Connect(function()
						selectOption(optName, true)
					end))
				end

				if flag then
					defaultFlags[flag] = selected
				end
				selectOption(selected, false)

				local SegmentedController = {}
				function SegmentedController:SetValue(val: string, triggerCb: boolean?)
					selectOption(tostring(val), triggerCb)
				end
				function SegmentedController:GetValue(): string
					return selected
				end
				if flag then
					flagControllers[flag] = SegmentedController
				end
				return SegmentedController
			end

			-- 0.C Key-Value Read-Only Status Row
			function Section:AddKeyValue(kvOpts: KeyValueOptions)
				local kTitle = kvOpts.Title or (kvOpts :: any).Key or "Status"
				local kVal = kvOpts.Value or "-"
				local row = createRowBase("KeyValue_" .. kTitle, 34, kTitle .. " " .. kVal)

				local tLbl = Instance.new("TextLabel")
				tLbl.BackgroundTransparency = 1
				tLbl.Position = UDim2.fromOffset(10, 0)
				tLbl.Size = UDim2.new(0.55, -14, 1, 0)
				tLbl.Font = Enum.Font.GothamMedium
				tLbl.Text = kTitle
				tLbl.TextColor3 = Theme.TextSecondary
				tLbl.TextSize = 14
				tLbl.TextTruncate = Enum.TextTruncate.AtEnd
				tLbl.TextXAlignment = Enum.TextXAlignment.Left
				tLbl.Parent = row

				local vLbl = Instance.new("TextLabel")
				vLbl.AnchorPoint = Vector2.new(1, 0)
				vLbl.BackgroundTransparency = 1
				vLbl.Position = UDim2.new(1, -10, 0, 0)
				vLbl.Size = UDim2.new(0.45, -14, 1, 0)
				vLbl.Font = Enum.Font.GothamBold
				vLbl.Text = kVal
				vLbl.TextColor3 = kvOpts.ValueColor or Theme.TextPrimary
				vLbl.TextSize = 14
				vLbl.TextTruncate = Enum.TextTruncate.AtEnd
				vLbl.TextXAlignment = Enum.TextXAlignment.Right
				vLbl.Parent = row

				local KVController = {}
				function KVController:SetValue(newVal: string, newColor: Color3?)
					vLbl.Text = newVal
					if newColor then
						vLbl.TextColor3 = newColor
					end
				end
				return KVController
			end

			-- 1. Single-Axis Slider + Direct Number Input TextBox
			function Section:AddSlider(arg1: any, arg2: any)
				local sliderOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local sTitle = sliderOpts.Title or (if type(arg1) == "string" then arg1 else "Slider")
				local flag = sliderOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local sDesc = sliderOpts.Description
				local minVal = if sliderOpts.Min ~= nil then sliderOpts.Min else 0
				local maxVal = if sliderOpts.Max ~= nil then sliderOpts.Max else 100
				local stepVal = if sliderOpts.Step ~= nil and sliderOpts.Step > 0 then sliderOpts.Step else 1
				local suffix = sliderOpts.Suffix or ""
				local callback = sliderOpts.Callback

				if maxVal <= minVal then
					maxVal = minVal + 100
				end

				local defaultVal = if sliderOpts.Default ~= nil then sliderOpts.Default else minVal
				local currentValue = roundToStep(defaultVal, minVal, maxVal, stepVal)

				local rowHeight = if sDesc and #sDesc > 0 then 48 else 38
				local row = createRowBase("Slider_" .. sTitle, rowHeight, sTitle .. " " .. (sDesc or ""))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if sDesc and #sDesc > 0 then 7 else 0)
				titleLbl.Size = UDim2.new(1, -210, 0, if sDesc and #sDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = sTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if sDesc and #sDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 25)
					descLbl.Size = UDim2.new(1, -210, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = sDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local function formatDisplayValue(val: number): string
					local numStr = formatNumber(val, stepVal)
					if #suffix > 0 then
						return numStr .. " " .. suffix
					end
					return numStr
				end

				local initialDisplay = formatDisplayValue(currentValue)

				local valueInput = Instance.new("TextBox")
				valueInput.Name = "ValueInput"
				valueInput.AnchorPoint = Vector2.new(1, 0.5)
				valueInput.BackgroundColor3 = Theme.ControlBg
				valueInput.Position = UDim2.new(1, -8, 0.5, 0)
				valueInput.Size = UDim2.fromOffset(58, 24)
				valueInput.Font = Enum.Font.GothamMedium
				valueInput.Text = initialDisplay
				valueInput.PlaceholderText = formatNumber(minVal, stepVal)
				valueInput.PlaceholderColor3 = Theme.TextMuted
				valueInput.TextColor3 = Theme.TextPrimary
				valueInput.TextSize = 13
				valueInput.ClearTextOnFocus = false
				valueInput.ClipsDescendants = true
				valueInput.TextTruncate = Enum.TextTruncate.None
				valueInput.Parent = row
				addCorner(valueInput, 6)
				local inputStroke = addStroke(valueInput, Theme.Hairline, 1, 0.9)

				local vPad = Instance.new("UIPadding")
				vPad.PaddingLeft = UDim.new(0, 6)
				vPad.PaddingRight = UDim.new(0, 6)
				vPad.Parent = valueInput

				local trackHitbox = Instance.new("TextButton")
				trackHitbox.Name = "TrackHitbox"
				trackHitbox.AnchorPoint = Vector2.new(1, 0.5)
				trackHitbox.BackgroundTransparency = 1
				trackHitbox.Position = UDim2.new(1, -76, 0.5, 0)
				trackHitbox.Size = UDim2.fromOffset(122, 22)
				trackHitbox.Text = ""
				trackHitbox.AutoButtonColor = false
				trackHitbox.Parent = row

				local function updateBoxWidth(txt: string)
					local str = txt or valueInput.Text
					local szX = 58
					pcall(function()
						local measured = TextService:GetTextSize(str, 13, Enum.Font.GothamMedium, Vector2.new(1000, 24))
						szX = math.max(58, math.ceil(measured.X) + 16)
					end)
					local boxW = math.clamp(szX, 58, 135)
					valueInput.Size = UDim2.fromOffset(boxW, 24)
					trackHitbox.Position = UDim2.new(1, -(boxW + 14), 0.5, 0)
					local leftLimit = boxW + 14 + 122 + 10
					titleLbl.Size = UDim2.new(1, -leftLimit, 0, if sDesc and #sDesc > 0 then 17 else rowHeight)
					if descLbl then
						descLbl.Size = UDim2.new(1, -leftLimit, 0, 14)
					end
				end

				updateBoxWidth(initialDisplay)

				local trackBar = Instance.new("Frame")
				trackBar.Name = "TrackBar"
				trackBar.AnchorPoint = Vector2.new(0, 0.5)
				trackBar.BackgroundColor3 = Theme.ControlFill
				trackBar.Position = UDim2.new(0, 0, 0.5, 0)
				trackBar.Size = UDim2.new(1, 0, 0, 4)
				trackBar.BorderSizePixel = 0
				trackBar.Parent = trackHitbox
				addCorner(trackBar, 99)

				local initialAlpha = math.clamp((currentValue - minVal) / (maxVal - minVal), 0, 1)

				local fillBar = Instance.new("Frame")
				fillBar.Name = "FillBar"
				fillBar.BackgroundColor3 = Theme.Accent
				fillBar.Size = UDim2.fromScale(initialAlpha, 1)
				fillBar.BorderSizePixel = 0
				fillBar.Parent = trackBar
				addCorner(fillBar, 99)

				registerAccentListener(function(acc: Color3)
					tween(fillBar, 0.2, { BackgroundColor3 = acc })
				end)

				local knob = Instance.new("Frame")
				knob.Name = "Knob"
				knob.AnchorPoint = Vector2.new(0.5, 0.5)
				knob.BackgroundColor3 = Theme.TextPrimary
				knob.Position = UDim2.fromScale(initialAlpha, 0.5)
				knob.Size = UDim2.fromOffset(12, 12)
				knob.BorderSizePixel = 0
				knob.Parent = trackBar
				addCorner(knob, 99)

				local function setValue(newValue: number, fireCallback: boolean?)
					if newValue > maxVal then
						maxVal = newValue
					end
					local snapped = roundToStep(newValue, minVal, maxVal, stepVal)
					currentValue = snapped
					if flag then
						Window.Flags[flag] = snapped
					end
					local span = math.max(1e-4, maxVal - minVal)
					local alpha = math.clamp((snapped - minVal) / span, 0, 1)

					tween(fillBar, 0.1, { Size = UDim2.fromScale(alpha, 1) })
					tween(knob, 0.1, { Position = UDim2.fromScale(alpha, 0.5) })
					if not valueInput:IsFocused() then
						local disp = formatDisplayValue(snapped)
						valueInput.Text = disp
						updateBoxWidth(disp)
					end

					if fireCallback ~= false and type(callback) == "function" then
						spawnElevated(callback, snapped)
					end
				end

				if flag then
					Window.Flags[flag] = currentValue
					defaultFlags[flag] = currentValue
				end

				local isSliding = false

				local function updateFromPointer(screenX: number)
					local absPos = trackBar.AbsolutePosition.X
					local absSize = trackBar.AbsoluteSize.X
					if absSize <= 0 then
						return
					end
					local ratio = math.clamp((screenX - absPos) / absSize, 0, 1)
					local rawValue = minVal + (ratio * (maxVal - minVal))
					setValue(rawValue, true)
				end

				trackConnection(trackHitbox.InputBegan:Connect(function(input: InputObject)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						isSliding = true
						tween(knob, 0.15, { Size = UDim2.fromOffset(15, 15) })
						updateFromPointer(input.Position.X)
					end
				end))

				trackConnection(UserInputService.InputChanged:Connect(function(input: InputObject)
					if
						isSliding
						and (
							input.UserInputType == Enum.UserInputType.MouseMovement
							or input.UserInputType == Enum.UserInputType.Touch
						)
					then
						updateFromPointer(input.Position.X)
					end
				end))

				trackConnection(UserInputService.InputEnded:Connect(function(input: InputObject)
					if
						isSliding
						and (
							input.UserInputType == Enum.UserInputType.MouseButton1
							or input.UserInputType == Enum.UserInputType.Touch
						)
					then
						isSliding = false
						tween(knob, 0.15, { Size = UDim2.fromOffset(12, 12) })
					end
				end))

				trackConnection(valueInput.Focused:Connect(function()
					local rawNum = formatNumber(currentValue, stepVal)
					valueInput.Text = rawNum
					updateBoxWidth(rawNum)
					tween(inputStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.25 })
				end))

				trackConnection(valueInput.FocusLost:Connect(function()
					tween(inputStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
					local cleaned = string.gsub(valueInput.Text, ",", ".")
					cleaned = string.match(cleaned, "[-+]?%d*%.?%d+") or ""
					local parsed = tonumber(cleaned)
					if parsed ~= nil then
						setValue(parsed, true)
					end
					local disp = formatDisplayValue(currentValue)
					valueInput.Text = disp
					updateBoxWidth(disp)
				end))

				local SliderController = {}
				function SliderController:SetValue(val: number, triggerCallback: boolean?)
					setValue(val, triggerCallback)
				end
				function SliderController:GetValue(): number
					return currentValue
				end
				SliderController.Set = SliderController.SetValue
				SliderController.Get = SliderController.GetValue
				SliderController.InputBox = valueInput

				if flag then
					flagControllers[flag] = SliderController
				end

				return SliderController
			end

			-- 2. Dual-Thumb Range Slider (Min - Max Interval + Direct Input)
			function Section:AddRangeSlider(rangeOpts: RangeSliderOptions)
				local rTitle = rangeOpts.Title or "Range Slider"
				local rDesc = rangeOpts.Description
				local minBound = if rangeOpts.Min ~= nil then rangeOpts.Min else 0
				local maxBound = if rangeOpts.Max ~= nil then rangeOpts.Max else 100
				local stepVal = if rangeOpts.Step ~= nil and rangeOpts.Step > 0 then rangeOpts.Step else 1
				local suffix = rangeOpts.Suffix or ""
				local flag = rangeOpts.Flag
				local callback = rangeOpts.Callback

				local curMin = roundToStep(rangeOpts.DefaultMin or minBound, minBound, maxBound, stepVal)
				local curMax = roundToStep(rangeOpts.DefaultMax or maxBound, minBound, maxBound, stepVal)
				if curMin > curMax then
					curMin, curMax = curMax, curMin
				end

				local rowHeight = if rDesc and #rDesc > 0 then 48 else 38
				local row = createRowBase("RangeSlider_" .. rTitle, rowHeight, rTitle .. " " .. (rDesc or ""))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if rDesc and #rDesc > 0 then 7 else 0)
				titleLbl.Size = UDim2.new(1, -218, 0, if rDesc and #rDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = rTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if rDesc and #rDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 25)
					descLbl.Size = UDim2.new(1, -218, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = rDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local initialRangeStr = string.format("%s - %s%s", formatNumber(curMin, stepVal), formatNumber(curMax, stepVal), suffix)

				local rangeInput = Instance.new("TextBox")
				rangeInput.AnchorPoint = Vector2.new(1, 0.5)
				rangeInput.BackgroundColor3 = Theme.ControlBg
				rangeInput.Position = UDim2.new(1, -8, 0.5, 0)
				rangeInput.Size = UDim2.fromOffset(72, 24)
				rangeInput.Font = Enum.Font.GothamMedium
				rangeInput.Text = initialRangeStr
				rangeInput.TextColor3 = Theme.TextPrimary
				rangeInput.TextSize = 13
				rangeInput.ClearTextOnFocus = false
				rangeInput.ClipsDescendants = true
				rangeInput.TextTruncate = Enum.TextTruncate.None
				rangeInput.Parent = row
				addCorner(rangeInput, 6)
				local rInputStroke = addStroke(rangeInput, Theme.Hairline, 1, 0.9)

				local rPad = Instance.new("UIPadding")
				rPad.PaddingLeft = UDim.new(0, 6)
				rPad.PaddingRight = UDim.new(0, 6)
				rPad.Parent = rangeInput

				local trackHit = Instance.new("TextButton")
				trackHit.AnchorPoint = Vector2.new(1, 0.5)
				trackHit.BackgroundTransparency = 1
				trackHit.Position = UDim2.new(1, -88, 0.5, 0)
				trackHit.Size = UDim2.fromOffset(114, 22)
				trackHit.Text = ""
				trackHit.AutoButtonColor = false
				trackHit.Parent = row

				local function updateRangeBoxWidth(txt: string)
					local str = txt or rangeInput.Text
					local szX = 72
					pcall(function()
						local measured = TextService:GetTextSize(str, 13, Enum.Font.GothamMedium, Vector2.new(1000, 24))
						szX = math.max(72, math.ceil(measured.X) + 16)
					end)
					local boxW = math.clamp(szX, 72, 140)
					rangeInput.Size = UDim2.fromOffset(boxW, 24)
					trackHit.Position = UDim2.new(1, -(boxW + 14), 0.5, 0)
					local leftLimit = boxW + 14 + 114 + 10
					titleLbl.Size = UDim2.new(1, -leftLimit, 0, if rDesc and #rDesc > 0 then 17 else rowHeight)
					if descLbl then
						descLbl.Size = UDim2.new(1, -leftLimit, 0, 14)
					end
				end

				updateRangeBoxWidth(initialRangeStr)

				local trackBar = Instance.new("Frame")
				trackBar.AnchorPoint = Vector2.new(0, 0.5)
				trackBar.BackgroundColor3 = Theme.ControlFill
				trackBar.Position = UDim2.new(0, 0, 0.5, 0)
				trackBar.Size = UDim2.new(1, 0, 0, 4)
				trackBar.BorderSizePixel = 0
				trackBar.Parent = trackHit
				addCorner(trackBar, 99)

				local a1 = (curMin - minBound) / (maxBound - minBound)
				local a2 = (curMax - minBound) / (maxBound - minBound)

				local fillBar = Instance.new("Frame")
				fillBar.BackgroundColor3 = Theme.Accent
				fillBar.Position = UDim2.fromScale(a1, 0)
				fillBar.Size = UDim2.fromScale(a2 - a1, 1)
				fillBar.BorderSizePixel = 0
				fillBar.Parent = trackBar
				addCorner(fillBar, 99)

				registerAccentListener(function(acc: Color3)
					tween(fillBar, 0.2, { BackgroundColor3 = acc })
				end)

				local knobMin = Instance.new("Frame")
				knobMin.AnchorPoint = Vector2.new(0.5, 0.5)
				knobMin.BackgroundColor3 = Theme.TextPrimary
				knobMin.Position = UDim2.fromScale(a1, 0.5)
				knobMin.Size = UDim2.fromOffset(11, 11)
				knobMin.BorderSizePixel = 0
				knobMin.Parent = trackBar
				addCorner(knobMin, 99)

				local knobMax = Instance.new("Frame")
				knobMax.AnchorPoint = Vector2.new(0.5, 0.5)
				knobMax.BackgroundColor3 = Theme.TextPrimary
				knobMax.Position = UDim2.fromScale(a2, 0.5)
				knobMax.Size = UDim2.fromOffset(11, 11)
				knobMax.BorderSizePixel = 0
				knobMax.Parent = trackBar
				addCorner(knobMax, 99)

				if flag then
					Window.Flags[flag] = { curMin, curMax }
					defaultFlags[flag] = { curMin, curMax }
				end

				local function syncRange(newMin: number, newMax: number, fireCb: boolean?)
					local bigger = math.max(newMin, newMax)
					if bigger > maxBound then
						maxBound = bigger
					end
					curMin = roundToStep(math.min(newMin, newMax), minBound, maxBound, stepVal)
					curMax = roundToStep(bigger, minBound, maxBound, stepVal)
					if flag then
						Window.Flags[flag] = { curMin, curMax }
					end
					local span = math.max(1e-4, maxBound - minBound)
					local alphaMin = math.clamp((curMin - minBound) / span, 0, 1)
					local alphaMax = math.clamp((curMax - minBound) / span, 0, 1)
					tween(fillBar, 0.1, {
						Position = UDim2.fromScale(alphaMin, 0),
						Size = UDim2.fromScale(math.max(0, alphaMax - alphaMin), 1),
					})
					tween(knobMin, 0.1, { Position = UDim2.fromScale(alphaMin, 0.5) })
					tween(knobMax, 0.1, { Position = UDim2.fromScale(alphaMax, 0.5) })
					if not rangeInput:IsFocused() then
						local rStr = string.format("%s - %s%s", formatNumber(curMin, stepVal), formatNumber(curMax, stepVal), suffix)
						rangeInput.Text = rStr
						updateRangeBoxWidth(rStr)
					end
					if fireCb ~= false and type(callback) == "function" then
						task.spawn(callback, curMin, curMax)
					end
				end

				local activeThumb: ("min" | "max")? = nil
				local function updateThumbFromX(x: number)
					local w = trackBar.AbsoluteSize.X
					if w <= 0 then
						return
					end
					local ratio = math.clamp((x - trackBar.AbsolutePosition.X) / w, 0, 1)
					local val = minBound + ratio * (maxBound - minBound)
					if activeThumb == "min" then
						syncRange(math.min(val, curMax), curMax, true)
					elseif activeThumb == "max" then
						syncRange(curMin, math.max(val, curMin), true)
					end
				end

				trackConnection(trackHit.InputBegan:Connect(function(inp: InputObject)
					if
						inp.UserInputType == Enum.UserInputType.MouseButton1
						or inp.UserInputType == Enum.UserInputType.Touch
					then
						local w = trackBar.AbsoluteSize.X
						if w <= 0 then
							return
						end
						local ratio = math.clamp((inp.Position.X - trackBar.AbsolutePosition.X) / w, 0, 1)
						local val = minBound + ratio * (maxBound - minBound)
						if math.abs(val - curMin) <= math.abs(val - curMax) then
							activeThumb = "min"
							tween(knobMin, 0.15, { Size = UDim2.fromOffset(14, 14) })
						else
							activeThumb = "max"
							tween(knobMax, 0.15, { Size = UDim2.fromOffset(14, 14) })
						end
						updateThumbFromX(inp.Position.X)
					end
				end))

				trackConnection(UserInputService.InputChanged:Connect(function(inp: InputObject)
					if
						activeThumb
						and (
							inp.UserInputType == Enum.UserInputType.MouseMovement
							or inp.UserInputType == Enum.UserInputType.Touch
						)
					then
						updateThumbFromX(inp.Position.X)
					end
				end))

				trackConnection(UserInputService.InputEnded:Connect(function(inp: InputObject)
					if
						activeThumb
						and (
							inp.UserInputType == Enum.UserInputType.MouseButton1
							or inp.UserInputType == Enum.UserInputType.Touch
						)
					then
						activeThumb = nil
						tween(knobMin, 0.15, { Size = UDim2.fromOffset(11, 11) })
						tween(knobMax, 0.15, { Size = UDim2.fromOffset(11, 11) })
					end
				end))

				trackConnection(rangeInput.Focused:Connect(function()
					tween(rInputStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.25 })
				end))

				trackConnection(rangeInput.FocusLost:Connect(function()
					tween(rInputStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
					local nums: { number } = {}
					for m in string.gmatch(string.gsub(rangeInput.Text, ",", "."), "[-+]?%d*%.?%d+") do
						local n = tonumber(m)
						if n then
							table.insert(nums, n)
						end
					end
					if #nums >= 2 then
						syncRange(nums[1], nums[2], true)
					elseif #nums == 1 then
						local val = nums[1]
						local targetMax = if curMax > val then curMax else math.max(maxBound, val)
						syncRange(val, targetMax, true)
					else
						syncRange(curMin, curMax, false)
					end
					local rStr = string.format("%s - %s%s", formatNumber(curMin, stepVal), formatNumber(curMax, stepVal), suffix)
					rangeInput.Text = rStr
					updateRangeBoxWidth(rStr)
				end))

				local RangeController = { IsRange = true }
				function RangeController:SetValue(vMin: any, vMax: any, triggerCb: boolean?)
					if type(vMin) == "table" then
						syncRange(tonumber(vMin[1]) or curMin, tonumber(vMin[2]) or curMax, vMax)
					else
						syncRange(tonumber(vMin) or curMin, tonumber(vMax) or curMax, triggerCb)
					end
				end
				function RangeController:GetValue(): (number, number)
					return curMin, curMax
				end
				if flag then
					flagControllers[flag] = RangeController
				end
				return RangeController
			end

			-- 3. Number Stepper (- / Input / +)
			function Section:AddStepper(stepOpts: StepperOptions)
				local stTitle = stepOpts.Title or "Stepper"
				local stDesc = stepOpts.Description
				local minVal = if stepOpts.Min ~= nil then stepOpts.Min else 1
				local maxVal = if stepOpts.Max ~= nil then stepOpts.Max else 100
				local stepVal = if stepOpts.Step ~= nil and stepOpts.Step > 0 then stepOpts.Step else 1
				local flag = stepOpts.Flag
				local callback = stepOpts.Callback

				local currentValue = roundToStep(stepOpts.Default or minVal, minVal, maxVal, stepVal)
				local rowHeight = if stDesc and #stDesc > 0 then 46 else 36
				local row = createRowBase("Stepper_" .. stTitle, rowHeight, stTitle .. " " .. (stDesc or ""))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if stDesc and #stDesc > 0 then 6 else 0)
				titleLbl.Size = UDim2.new(1, -130, 0, if stDesc and #stDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = stTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if stDesc and #stDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 24)
					descLbl.Size = UDim2.new(1, -130, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = stDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local wrap = Instance.new("Frame")
				wrap.AnchorPoint = Vector2.new(1, 0.5)
				wrap.BackgroundColor3 = Theme.ControlBg
				wrap.Position = UDim2.new(1, -8, 0.5, 0)
				wrap.Size = UDim2.fromOffset(104, 24)
				wrap.BorderSizePixel = 0
				wrap.Parent = row
				addCorner(wrap, 6)
				local stepStroke = addStroke(wrap, Theme.Hairline, 1, 0.9)

				local minusBtn = Instance.new("TextButton")
				minusBtn.BackgroundColor3 = Theme.ControlFill
				minusBtn.BackgroundTransparency = 1
				minusBtn.Size = UDim2.fromOffset(26, 24)
				minusBtn.Font = Enum.Font.GothamBold
				minusBtn.Text = "-"
				minusBtn.TextColor3 = Theme.TextSecondary
				minusBtn.TextSize = 16
				minusBtn.AutoButtonColor = false
				minusBtn.Parent = wrap
				addCorner(minusBtn, 6)

				local valBox = Instance.new("TextBox")
				valBox.BackgroundTransparency = 1
				valBox.Position = UDim2.fromOffset(26, 0)
				valBox.Size = UDim2.fromOffset(52, 24)
				valBox.Font = Enum.Font.GothamMedium
				valBox.Text = formatNumber(currentValue, stepVal)
				valBox.TextColor3 = Theme.TextPrimary
				valBox.TextSize = 14
				valBox.ClearTextOnFocus = false
				valBox.Parent = wrap

				local plusBtn = Instance.new("TextButton")
				plusBtn.AnchorPoint = Vector2.new(1, 0)
				plusBtn.BackgroundColor3 = Theme.ControlFill
				plusBtn.BackgroundTransparency = 1
				plusBtn.Position = UDim2.new(1, 0, 0, 0)
				plusBtn.Size = UDim2.fromOffset(26, 24)
				plusBtn.Font = Enum.Font.GothamBold
				plusBtn.Text = "+"
				plusBtn.TextColor3 = Theme.TextSecondary
				plusBtn.TextSize = 16
				plusBtn.AutoButtonColor = false
				plusBtn.Parent = wrap
				addCorner(plusBtn, 6)

				if flag then
					Window.Flags[flag] = currentValue
					defaultFlags[flag] = currentValue
				end

				trackConnection(minusBtn.MouseEnter:Connect(function()
					tween(minusBtn, 0.15, { BackgroundTransparency = 0.35, TextColor3 = Theme.TextPrimary })
				end))
				trackConnection(minusBtn.MouseLeave:Connect(function()
					tween(minusBtn, 0.15, { BackgroundTransparency = 1, TextColor3 = Theme.TextSecondary })
				end))
				trackConnection(plusBtn.MouseEnter:Connect(function()
					tween(plusBtn, 0.15, { BackgroundTransparency = 0.35, TextColor3 = Theme.TextPrimary })
				end))
				trackConnection(plusBtn.MouseLeave:Connect(function()
					tween(plusBtn, 0.15, { BackgroundTransparency = 1, TextColor3 = Theme.TextSecondary })
				end))

				local function setVal(v: number, fireCb: boolean?)
					currentValue = roundToStep(v, minVal, maxVal, stepVal)
					if flag then
						Window.Flags[flag] = currentValue
					end
					valBox.Text = formatNumber(currentValue, stepVal)
					if fireCb ~= false and type(callback) == "function" then
						task.spawn(callback, currentValue)
					end
				end

				trackConnection(minusBtn.MouseButton1Click:Connect(function()
					setVal(currentValue - stepVal, true)
				end))
				trackConnection(plusBtn.MouseButton1Click:Connect(function()
					setVal(currentValue + stepVal, true)
				end))
				trackConnection(valBox.Focused:Connect(function()
					tween(stepStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.3 })
				end))
				trackConnection(valBox.FocusLost:Connect(function()
					tween(stepStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
					local n = tonumber(valBox.Text)
					if n then
						setVal(n, true)
					else
						valBox.Text = formatNumber(currentValue, stepVal)
					end
				end))

				local StepperController = {}
				function StepperController:SetValue(v: number, fireCb: boolean?)
					setVal(v, fireCb)
				end
				function StepperController:GetValue(): number
					return currentValue
				end
				if flag then
					flagControllers[flag] = StepperController
				end
				return StepperController
			end

			-- 4. Fluid Dropdown Select (Single & Multi-Select + Search + Select All/Clear)
			function Section:AddDropdown(arg1: any, arg2: any)
				local dropOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local dTitle = dropOpts.Title or (if type(arg1) == "string" then arg1 else "Dropdown")
				local flag = dropOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local dDesc = dropOpts.Description
				local rawList = dropOpts.Options or dropOpts.Values or dropOpts.Items or {}
				local optionList: { string } = table.clone(rawList)
				local isMulti = if dropOpts.Multi ~= nil then dropOpts.Multi elseif dropOpts.MultiSelect ~= nil then dropOpts.MultiSelect else false
				local isSearchable = if dropOpts.Searchable ~= nil then dropOpts.Searchable else true
				local callback = dropOpts.Callback

				local selectedSingle: string = ""
				local selectedMulti: { [string]: boolean } = {}

				if isMulti then
					if type(dropOpts.Default) == "table" then
						for k, v in pairs(dropOpts.Default) do
							if v == true then
								selectedMulti[tostring(k)] = true
							elseif type(v) == "string" and #v > 0 then
								selectedMulti[tostring(v)] = true
							end
						end
					elseif type(dropOpts.Default) == "string" and #dropOpts.Default > 0 then
						selectedMulti[dropOpts.Default] = true
					end
				else
					if type(dropOpts.Default) == "string" then
						selectedSingle = dropOpts.Default
					elseif #optionList > 0 then
						selectedSingle = optionList[1]
					end
				end

				local topHeight = if dDesc and #dDesc > 0 then 48 else 38
				local dropdownOpen = false

				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local dropWrap = Instance.new("Frame")
				dropWrap.Name = "Dropdown_" .. dTitle
				dropWrap.BackgroundColor3 = Theme.RowHover
				dropWrap.BackgroundTransparency = 1
				dropWrap.Size = UDim2.new(1, 0, 0, topHeight)
				dropWrap.ClipsDescendants = true
				dropWrap.BorderSizePixel = 0
				dropWrap.LayoutOrder = itemOrder
				dropWrap.Parent = itemsContainer
				addCorner(dropWrap, 7)

				table.insert(searchableRows, {
					Frame = dropWrap,
					Keywords = string.lower(dTitle .. " " .. (dDesc or "")),
				})

				local headerBtn = Instance.new("TextButton")
				headerBtn.BackgroundTransparency = 1
				headerBtn.Size = UDim2.new(1, 0, 0, topHeight)
				headerBtn.Text = ""
				headerBtn.AutoButtonColor = false
				headerBtn.Parent = dropWrap
				addCorner(headerBtn, 7)

				trackConnection(dropWrap.MouseEnter:Connect(function()
					tween(dropWrap, 0.15, { BackgroundTransparency = 0.45 })
				end))
				trackConnection(dropWrap.MouseLeave:Connect(function()
					tween(dropWrap, 0.15, { BackgroundTransparency = 1 })
				end))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if dDesc and #dDesc > 0 then 7 else 0)
				titleLbl.Size = UDim2.new(1, -196, 0, if dDesc and #dDesc > 0 then 17 else topHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = dTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = headerBtn

				if dDesc and #dDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 25)
					descLbl.Size = UDim2.new(1, -196, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = dDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = headerBtn
				end

				local selectPill = Instance.new("Frame")
				selectPill.AnchorPoint = Vector2.new(1, 0.5)
				selectPill.BackgroundColor3 = Theme.ControlBg
				selectPill.Position = UDim2.new(1, -8, 0.5, 0)
				selectPill.Size = UDim2.fromOffset(168, 26)
				selectPill.BorderSizePixel = 0
				selectPill.Parent = headerBtn
				addCorner(selectPill, 6)
				local pillStroke = addStroke(selectPill, Theme.Hairline, 1, 0.9)

				local selectedTextLbl = Instance.new("TextLabel")
				selectedTextLbl.BackgroundTransparency = 1
				selectedTextLbl.Position = UDim2.fromOffset(10, 0)
				selectedTextLbl.Size = UDim2.new(1, -30, 1, 0)
				selectedTextLbl.Font = Enum.Font.GothamMedium
				selectedTextLbl.Text = "-"
				selectedTextLbl.TextColor3 = Theme.TextSecondary
				selectedTextLbl.TextSize = 13
				selectedTextLbl.TextTruncate = Enum.TextTruncate.AtEnd
				selectedTextLbl.TextXAlignment = Enum.TextXAlignment.Left
				selectedTextLbl.Parent = selectPill

				local dropChevron, setDropChevronColor = createChevronIcon(selectPill, 14, Theme.TextMuted)
				dropChevron.AnchorPoint = Vector2.new(1, 0.5)
				dropChevron.Position = UDim2.new(1, -7, 0.5, 0)

				local drawer = Instance.new("Frame")
				drawer.Name = "Drawer"
				drawer.BackgroundColor3 = Theme.ControlBg
				drawer.Position = UDim2.fromOffset(8, topHeight + 2)
				drawer.Size = UDim2.new(1, -16, 0, 0)
				drawer.AutomaticSize = Enum.AutomaticSize.Y
				drawer.BorderSizePixel = 0
				drawer.Parent = dropWrap
				addCorner(drawer, 8)
				addStroke(drawer, Theme.Hairline, 1, 0.91)

				local drawerPad = Instance.new("UIPadding")
				drawerPad.PaddingTop = UDim.new(0, 6)
				drawerPad.PaddingBottom = UDim.new(0, 6)
				drawerPad.PaddingLeft = UDim.new(0, 6)
				drawerPad.PaddingRight = UDim.new(0, 6)
				drawerPad.Parent = drawer

				local drawerLayout = Instance.new("UIListLayout")
				drawerLayout.Padding = UDim.new(0, 5)
				drawerLayout.SortOrder = Enum.SortOrder.LayoutOrder
				drawerLayout.Parent = drawer

				local searchBox: TextBox? = nil
				if isSearchable then
					local sBox = Instance.new("TextBox")
					sBox.BackgroundColor3 = Theme.SectionBg
					sBox.Size = UDim2.new(1, 0, 0, 26)
					sBox.Font = Enum.Font.Gotham
					sBox.Text = ""
					sBox.PlaceholderText = "Filter opsi..."
					sBox.PlaceholderColor3 = Theme.TextMuted
					sBox.TextColor3 = Theme.TextPrimary
					sBox.TextSize = 13
					sBox.ClearTextOnFocus = false
					sBox.TextXAlignment = Enum.TextXAlignment.Left
					sBox.LayoutOrder = 1
					sBox.Parent = drawer
					addCorner(sBox, 6)

					local sPad = Instance.new("UIPadding")
					sPad.PaddingLeft = UDim.new(0, 9)
					sPad.PaddingRight = UDim.new(0, 9)
					sPad.Parent = sBox

					searchBox = sBox
				end

				local optionsScroll = Instance.new("ScrollingFrame")
				optionsScroll.BackgroundTransparency = 1
				optionsScroll.BorderSizePixel = 0
				optionsScroll.Size = UDim2.new(1, 0, 0, 108)
				optionsScroll.ScrollBarThickness = 2
				optionsScroll.ScrollBarImageColor3 = Theme.TextMuted
				optionsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				optionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				optionsScroll.LayoutOrder = 2
				optionsScroll.Parent = drawer

				local optLayout = Instance.new("UIListLayout")
				optLayout.Padding = UDim.new(0, 2)
				optLayout.SortOrder = Enum.SortOrder.LayoutOrder
				optLayout.Parent = optionsScroll

				local function syncDropdownHeight()
					local uiScale = (windowUIScale and windowUIScale.Scale > 0) and windowUIScale.Scale or 1
					local drawerH = math.ceil(drawerLayout.AbsoluteContentSize.Y / uiScale) + 12
					local target = if dropdownOpen then (topHeight + drawerH + 8) else topHeight
					tween(dropWrap, 0.25, { Size = UDim2.new(1, 0, 0, target) }, Enum.EasingStyle.Quint)
					task.delay(0.05, function()
						if isOpened then
							refreshSectionHeight(true)
						end
					end)
				end

				local function getMultiArray(): any
					local arr = {}
					for _, optName in ipairs(optionList) do
						if selectedMulti[optName] == true then
							table.insert(arr, optName)
							arr[optName] = true
						end
					end
					for optName, isSel in pairs(selectedMulti) do
						if isSel == true and arr[optName] == nil then
							table.insert(arr, optName)
							arr[optName] = true
						end
					end
					return arr
				end

				local function updateSelectedSummary()
					if isMulti then
						local arr = getMultiArray()
						if flag then
							Window.Flags[flag] = arr
						end
						if #arr == 0 then
							selectedTextLbl.Text = "None"
							selectedTextLbl.TextColor3 = Theme.TextMuted
						else
							selectedTextLbl.Text = table.concat(arr, ", ")
							selectedTextLbl.TextColor3 = Theme.TextPrimary
						end
					else
						if flag then
							Window.Flags[flag] = selectedSingle
						end
						selectedTextLbl.Text = if #selectedSingle > 0 then selectedSingle else "Select..."
						selectedTextLbl.TextColor3 = if #selectedSingle > 0 then Theme.TextPrimary else Theme.TextMuted
					end
				end

				if flag then
					defaultFlags[flag] = if isMulti then getMultiArray() else selectedSingle
				end

				local function rebuildOptions(filterQuery: string?)
					for _, child in ipairs(optionsScroll:GetChildren()) do
						if child:IsA("GuiObject") then
							child:Destroy()
						end
					end

					local q = string.lower(filterQuery or "")
					local visibleCount = 0

					for idx, optName in ipairs(optionList) do
						if #q == 0 or string.find(string.lower(optName), q, 1, true) ~= nil then
							visibleCount += 1
							local isSelected = if isMulti then (selectedMulti[optName] == true) else (selectedSingle == optName)

							local optBtn = Instance.new("TextButton")
							optBtn.BackgroundColor3 = Theme.TabActiveBg
							optBtn.BackgroundTransparency = if isSelected then 0 else 1
							optBtn.Size = UDim2.new(1, 0, 0, 26)
							optBtn.Text = ""
							optBtn.AutoButtonColor = false
							optBtn.LayoutOrder = idx
							optBtn.Parent = optionsScroll
							addCorner(optBtn, 5)

							local optLbl = Instance.new("TextLabel")
							optLbl.BackgroundTransparency = 1
							optLbl.Position = UDim2.fromOffset(10, 0)
							optLbl.Size = UDim2.new(1, -28, 1, 0)
							optLbl.Font = if isSelected then Enum.Font.GothamMedium else Enum.Font.Gotham
							optLbl.Text = optName
							optLbl.TextColor3 = if isSelected then Theme.TextPrimary else Theme.TextSecondary
							optLbl.TextSize = 14
							optLbl.TextTruncate = Enum.TextTruncate.AtEnd
							optLbl.TextXAlignment = Enum.TextXAlignment.Left
							optLbl.Parent = optBtn

							local checkDot = Instance.new("Frame")
							checkDot.AnchorPoint = Vector2.new(1, 0.5)
							checkDot.BackgroundColor3 = Theme.AccentSoft
							checkDot.BackgroundTransparency = if isSelected then 0 else 1
							checkDot.Position = UDim2.new(1, -10, 0.5, 0)
							checkDot.Size = UDim2.fromOffset(6, 6)
							checkDot.BorderSizePixel = 0
							checkDot.Parent = optBtn
							addCorner(checkDot, 99)

							trackConnection(optBtn.MouseEnter:Connect(function()
								local currentlySelected = if isMulti then (selectedMulti[optName] == true) else (selectedSingle == optName)
								if not currentlySelected then
									tween(optBtn, 0.12, { BackgroundTransparency = 0.55 })
									tween(optLbl, 0.12, { TextColor3 = Theme.TextPrimary })
								end
							end))
							trackConnection(optBtn.MouseLeave:Connect(function()
								local currentlySelected = if isMulti then (selectedMulti[optName] == true) else (selectedSingle == optName)
								if not currentlySelected then
									tween(optBtn, 0.12, { BackgroundTransparency = 1 })
									tween(optLbl, 0.12, { TextColor3 = Theme.TextSecondary })
								end
							end))

							trackConnection(optBtn.MouseButton1Click:Connect(function()
								if isMulti then
									if selectedMulti[optName] then
										selectedMulti[optName] = nil
									else
										selectedMulti[optName] = true
									end
									local newSelected = (selectedMulti[optName] == true)
									optBtn.BackgroundTransparency = if newSelected then 0 else 1
									optLbl.Font = if newSelected then Enum.Font.GothamMedium else Enum.Font.Gotham
									optLbl.TextColor3 = if newSelected then Theme.TextPrimary else Theme.TextSecondary
									checkDot.BackgroundTransparency = if newSelected then 0 else 1

									updateSelectedSummary()
									if type(callback) == "function" then
										spawnElevated(callback, getMultiArray())
									end
								else
									selectedSingle = optName
									updateSelectedSummary()
									dropdownOpen = false
									tween(dropChevron, 0.22, { Rotation = 0 })
									setDropChevronColor(Theme.TextMuted)
									tween(pillStroke, 0.2, { Transparency = 0.9 })
									rebuildOptions(if searchBox then searchBox.Text else "")
									syncDropdownHeight()
									if type(callback) == "function" then
										spawnElevated(callback, selectedSingle)
									end
								end
							end))
						end
					end

					if visibleCount == 0 then
						local emptyOpt = Instance.new("TextLabel")
						emptyOpt.BackgroundTransparency = 1
						emptyOpt.Size = UDim2.new(1, 0, 0, 28)
						emptyOpt.Font = Enum.Font.Gotham
						emptyOpt.Text = "No matching options"
						emptyOpt.TextColor3 = Theme.TextMuted
						emptyOpt.TextSize = 13
						emptyOpt.TextXAlignment = Enum.TextXAlignment.Center
						emptyOpt.Parent = optionsScroll
						visibleCount = 1
					end

					optionsScroll.Size = UDim2.new(1, 0, 0, math.clamp(visibleCount * 28, 28, 116))
					if dropdownOpen then
						task.defer(syncDropdownHeight)
					end
				end

				updateSelectedSummary()
				rebuildOptions("")

				if isMulti then
					local multiBar = Instance.new("Frame")
					multiBar.BackgroundTransparency = 1
					multiBar.Size = UDim2.new(1, 0, 0, 22)
					multiBar.LayoutOrder = 3
					multiBar.Parent = drawer

					local selectAllBtn = Instance.new("TextButton")
					selectAllBtn.BackgroundColor3 = Theme.SectionBg
					selectAllBtn.Size = UDim2.new(0.5, -3, 1, 0)
					selectAllBtn.Font = Enum.Font.GothamMedium
					selectAllBtn.Text = "Select All"
					selectAllBtn.TextColor3 = Theme.TextSecondary
					selectAllBtn.TextSize = 13
					selectAllBtn.AutoButtonColor = false
					selectAllBtn.Parent = multiBar
					addCorner(selectAllBtn, 5)

					local clearAllBtn = Instance.new("TextButton")
					clearAllBtn.AnchorPoint = Vector2.new(1, 0)
					clearAllBtn.BackgroundColor3 = Theme.SectionBg
					clearAllBtn.Position = UDim2.new(1, 0, 0, 0)
					clearAllBtn.Size = UDim2.new(0.5, -3, 1, 0)
					clearAllBtn.Font = Enum.Font.GothamMedium
					clearAllBtn.Text = "Clear Selection"
					clearAllBtn.TextColor3 = Theme.TextSecondary
					clearAllBtn.TextSize = 13
					clearAllBtn.AutoButtonColor = false
					clearAllBtn.Parent = multiBar
					addCorner(clearAllBtn, 5)

					trackConnection(selectAllBtn.MouseButton1Click:Connect(function()
						for _, optName in ipairs(optionList) do
							selectedMulti[optName] = true
						end
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if type(callback) == "function" then
							spawnElevated(callback, getMultiArray())
						end
					end))

					trackConnection(clearAllBtn.MouseButton1Click:Connect(function()
						table.clear(selectedMulti)
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if type(callback) == "function" then
							spawnElevated(callback, getMultiArray())
						end
					end))
				end

				if searchBox then
					trackConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
						rebuildOptions(searchBox.Text)
					end))
				end

				trackConnection(headerBtn.MouseButton1Click:Connect(function()
					dropdownOpen = not dropdownOpen
					tween(dropChevron, 0.22, { Rotation = if dropdownOpen then 180 else 0 })
					setDropChevronColor(if dropdownOpen then Theme.TextPrimary else Theme.TextMuted)
					tween(pillStroke, 0.2, { Transparency = if dropdownOpen then 0.7 else 0.9 })
					syncDropdownHeight()
				end))

				local DropdownController = {}
				function DropdownController:SetValue(val: any, triggerCallback: boolean?)
					if isMulti then
						table.clear(selectedMulti)
						if type(val) == "table" then
							for k, v in pairs(val) do
								if v == true then
									selectedMulti[tostring(k)] = true
								elseif type(v) == "string" and #v > 0 then
									selectedMulti[tostring(v)] = true
								end
							end
						elseif type(val) == "string" and #val > 0 then
							selectedMulti[val] = true
						end
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if triggerCallback ~= false and type(callback) == "function" then
							spawnElevated(callback, getMultiArray())
						end
					else
						selectedSingle = tostring(val or "")
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if triggerCallback ~= false and type(callback) == "function" then
							spawnElevated(callback, selectedSingle)
						end
					end
				end

				function DropdownController:GetValue(): any
					return if isMulti then getMultiArray() else selectedSingle
				end

				function DropdownController:Refresh(newOptions: { string }, newDefault: any?)
					optionList = table.clone(newOptions)
					if newDefault ~= nil then
						DropdownController:SetValue(newDefault, false)
					else
						if not isMulti and #optionList > 0 and not table.find(optionList, selectedSingle) then
							selectedSingle = optionList[1]
						end
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
					end
				end

				function DropdownController:Set(val: any)
					self:SetValue(val, false)
				end
				function DropdownController:SetValues(newOptions: { string }, newDefault: any?)
					self:Refresh(newOptions, newDefault)
				end
				function DropdownController:SetItems(newOptions: { string }, newDefault: any?)
					self:Refresh(newOptions, newDefault)
				end
				function DropdownController:SetOptions(newOptions: { string }, newDefault: any?)
					self:Refresh(newOptions, newDefault)
				end
				function DropdownController:Clear(triggerCallback: boolean?)
					if isMulti then
						table.clear(selectedMulti)
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if triggerCallback and type(callback) == "function" then
							spawnElevated(callback, getMultiArray())
						end
					else
						selectedSingle = ""
						updateSelectedSummary()
						rebuildOptions(if searchBox then searchBox.Text else "")
						if triggerCallback and type(callback) == "function" then
							spawnElevated(callback, "")
						end
					end
				end
				function DropdownController:SetVisible(visible: boolean)
					dropWrap.Visible = visible
					refreshSectionHeight(false)
				end
				if flag then
					flagControllers[flag] = DropdownController
					UILibrary.Dropdowns[flag] = DropdownController
					Window.Dropdowns[flag] = DropdownController
				end
				if dTitle then
					UILibrary.Dropdowns[dTitle] = DropdownController
					Window.Dropdowns[dTitle] = DropdownController
				end

				return DropdownController
			end

			-- 5. Live Server Player Dropdown (Auto-Updates on Player Join/Leave)
			function Section:AddPlayerDropdown(dropOpts: { Title: string?, Description: string?, Callback: ((playerName: string) -> ())? })
				local function collectPlayers(): { string }
					local names: { string } = {}
					for _, p in ipairs(Players:GetPlayers()) do
						table.insert(names, p.Name)
					end
					if #names == 0 then
						table.insert(names, "No players found")
					end
					return names
				end

				local initial = collectPlayers()
				local ctrl = Section:AddDropdown({
					Title = dropOpts.Title or "Target Player",
					Description = dropOpts.Description or "Automatically updates as players join or leave",
					Options = initial,
					Default = LocalPlayer and LocalPlayer.Name or initial[1],
					Multi = false,
					Searchable = true,
					Callback = dropOpts.Callback,
				})

				trackConnection(Players.PlayerAdded:Connect(function()
					ctrl:Refresh(collectPlayers())
				end))
				trackConnection(Players.PlayerRemoving:Connect(function()
					task.defer(function()
						ctrl:Refresh(collectPlayers())
					end)
				end))

				return ctrl
			end

			-- 6. Toggle Switch (+ Optional Inline Keybind Pill & Locked State)
			function Section:AddToggle(arg1: any, arg2: any)
				local toggleOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local tTitle = toggleOpts.Title or (if type(arg1) == "string" then arg1 else "Toggle")
				local flag = toggleOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local tDesc = toggleOpts.Description
				local state = if toggleOpts.Default ~= nil then toggleOpts.Default else false
				local boundKey: Enum.KeyCode? = toggleOpts.Keybind
				local isLocked = if toggleOpts.Locked ~= nil then toggleOpts.Locked else false
				local callback = toggleOpts.Callback

				local rowHeight = if tDesc and #tDesc > 0 then 46 else 36
				local row = createRowBase("Toggle_" .. tTitle, rowHeight, tTitle .. " " .. (tDesc or ""))

				local hitBtn = Instance.new("TextButton")
				hitBtn.BackgroundTransparency = 1
				hitBtn.Size = UDim2.fromScale(1, 1)
				hitBtn.Text = ""
				hitBtn.AutoButtonColor = false
				hitBtn.Parent = row

				local rightMargin = if boundKey ~= nil then -132 else -64

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if tDesc and #tDesc > 0 then 6 else 0)
				titleLbl.Size = UDim2.new(1, rightMargin, 0, if tDesc and #tDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = tTitle
				titleLbl.TextColor3 = if isLocked then Theme.TextMuted else Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = hitBtn

				if tDesc and #tDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 24)
					descLbl.Size = UDim2.new(1, rightMargin, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = tDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = hitBtn
				end

				local switchTrack = Instance.new("Frame")
				switchTrack.AnchorPoint = Vector2.new(1, 0.5)
				switchTrack.BackgroundColor3 = if state then Theme.Accent else Theme.ControlFill
				switchTrack.Position = UDim2.new(1, -8, 0.5, 0)
				switchTrack.Size = UDim2.fromOffset(36, 20)
				switchTrack.BorderSizePixel = 0
				switchTrack.Parent = hitBtn
				addCorner(switchTrack, 99)

				registerAccentListener(function(acc: Color3)
					if state then
						tween(switchTrack, 0.2, { BackgroundColor3 = acc })
					end
				end)

				local switchKnob = Instance.new("Frame")
				switchKnob.AnchorPoint = Vector2.new(0, 0.5)
				switchKnob.BackgroundColor3 = Theme.TextPrimary
				switchKnob.Position = if state then UDim2.new(1, -17, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
				switchKnob.Size = UDim2.fromOffset(14, 14)
				switchKnob.BorderSizePixel = 0
				switchKnob.Parent = switchTrack
				addCorner(switchKnob, 99)

				local function setState(newState: boolean, fireCallback: boolean?)
					if isLocked then
						return
					end
					state = newState
					if flag then
						Window.Flags[flag] = state
					end
					tween(switchTrack, 0.2, {
						BackgroundColor3 = if state then Theme.Accent else Theme.ControlFill,
					})
					tween(switchKnob, 0.2, {
						Position = if state then UDim2.new(1, -17, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
					})
					if fireCallback ~= false and type(callback) == "function" then
						spawnElevated(callback, state)
					end
				end

				if flag then
					Window.Flags[flag] = state
					defaultFlags[flag] = state
				end

				-- Optional Inline Keybind Pill next to Toggle Switch
				if boundKey ~= nil then
					local listeningKey = false
					local kbPill = Instance.new("TextButton")
					kbPill.AnchorPoint = Vector2.new(1, 0.5)
					kbPill.BackgroundColor3 = Theme.ControlBg
					kbPill.Position = UDim2.new(1, -52, 0.5, 0)
					kbPill.Size = UDim2.fromOffset(48, 20)
					kbPill.Font = Enum.Font.GothamMedium
					kbPill.Text = if boundKey then boundKey.Name else "None"
					kbPill.TextColor3 = Theme.TextSecondary
					kbPill.TextSize = 12
					kbPill.AutoButtonColor = false
					kbPill.Parent = row
					addCorner(kbPill, 5)
					addStroke(kbPill, Theme.Hairline, 1, 0.9)

					trackConnection(kbPill.MouseButton1Click:Connect(function()
						listeningKey = true
						kbPill.Text = "..."
					end))

					trackConnection(UserInputService.InputBegan:Connect(function(inp: InputObject, gp: boolean)
						if listeningKey and inp.UserInputType == Enum.UserInputType.Keyboard then
							listeningKey = false
							if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Escape then
								boundKey = nil
								kbPill.Text = "None"
							else
								boundKey = inp.KeyCode
								kbPill.Text = inp.KeyCode.Name
							end
						elseif not gp and boundKey and inp.KeyCode == boundKey then
							setState(not state, true)
						end
					end))
				end

				trackConnection(hitBtn.MouseButton1Click:Connect(function()
					setState(not state, true)
				end))

				local ToggleController = {}
				function ToggleController:SetValue(val: boolean, triggerCallback: boolean?)
					setState(val, triggerCallback)
				end
				function ToggleController:GetValue(): boolean
					return state
				end
				function ToggleController:SetLocked(locked: boolean)
					isLocked = locked
					titleLbl.TextColor3 = if isLocked then Theme.TextMuted else Theme.TextPrimary
				end
				if flag then
					flagControllers[flag] = ToggleController
				end
				return ToggleController
			end

			-- 7. Text Input & Copyable Box
			function Section:AddInput(arg1: any, arg2: any)
				local inputOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local iTitle = inputOpts.Title or (if type(arg1) == "string" then arg1 else "Input")
				local flag = inputOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local iDesc = inputOpts.Description
				local placeholder = inputOpts.Placeholder or "Ketik..."
				local currentText = inputOpts.Default or ""
				local isNumeric = if inputOpts.Numeric ~= nil then inputOpts.Numeric else false
				local clearOnFocus = if inputOpts.ClearOnFocus ~= nil then inputOpts.ClearOnFocus else false
				local callback = inputOpts.Callback

				local rowHeight = if iDesc and #iDesc > 0 then 48 else 38
				local row = createRowBase("Input_" .. iTitle, rowHeight, iTitle .. " " .. (iDesc or ""))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if iDesc and #iDesc > 0 then 7 else 0)
				titleLbl.Size = UDim2.new(1, -196, 0, if iDesc and #iDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = iTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if iDesc and #iDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 25)
					descLbl.Size = UDim2.new(1, -196, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = iDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local box = Instance.new("TextBox")
				box.AnchorPoint = Vector2.new(1, 0.5)
				box.BackgroundColor3 = Theme.ControlBg
				box.Position = UDim2.new(1, -8, 0.5, 0)
				box.Size = UDim2.fromOffset(168, 26)
				box.Font = Enum.Font.Gotham
				box.Text = currentText
				box.PlaceholderText = placeholder
				box.PlaceholderColor3 = Theme.TextMuted
				box.TextColor3 = Theme.TextPrimary
				box.TextSize = 13
				box.ClearTextOnFocus = clearOnFocus
				box.TextTruncate = Enum.TextTruncate.AtEnd
				box.TextXAlignment = Enum.TextXAlignment.Left
				box.Parent = row
				addCorner(box, 6)
				local boxStroke = addStroke(box, Theme.Hairline, 1, 0.9)

				local boxPad = Instance.new("UIPadding")
				boxPad.PaddingLeft = UDim.new(0, 9)
				boxPad.PaddingRight = UDim.new(0, 9)
				boxPad.Parent = box

				if flag then
					Window.Flags[flag] = currentText
					defaultFlags[flag] = currentText
				end

				local editDebounceId = 0
				trackConnection(box:GetPropertyChangedSignal("Text"):Connect(function()
					if inputOpts.Finished then return end
					editDebounceId += 1
					local myId = editDebounceId
					task.delay(0.5, function()
						if editDebounceId ~= myId or not box.Parent then return end
						local val = box.Text
						if isNumeric then
							val = string.match(string.gsub(val, ",", "."), "[-+]?%d*%.?%d+") or "0"
						end
						currentText = val
						if flag then
							Window.Flags[flag] = currentText
						end
						if type(callback) == "function" then
							task.spawn(callback, currentText)
						end
					end)
				end))

				trackConnection(box.Focused:Connect(function()
					tween(boxStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.3 })
				end))
				trackConnection(box.FocusLost:Connect(function()
					editDebounceId += 1
					tween(boxStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
					if isNumeric then
						local cleaned = string.match(string.gsub(box.Text, ",", "."), "[-+]?%d*%.?%d+") or "0"
						box.Text = cleaned
					end
					currentText = box.Text
					if flag then
						Window.Flags[flag] = currentText
					end
					if type(callback) == "function" then
						task.spawn(callback, currentText)
					end
				end))

				local InputController = {}
				function InputController:SetValue(val: string, triggerCallback: boolean?)
					currentText = tostring(val)
					box.Text = currentText
					if flag then
						Window.Flags[flag] = currentText
					end
					if triggerCallback ~= false and type(callback) == "function" then
						task.spawn(callback, currentText)
					end
				end
				function InputController:GetValue(): string
					return currentText
				end
				function InputController:Set(val: string)
					self:SetValue(val, false)
				end
				function InputController:SetText(val: string)
					self:SetValue(val, false)
				end
				if flag then
					flagControllers[flag] = InputController
					UILibrary.Inputs[flag] = InputController
					Window.Inputs[flag] = InputController
				end
				if iTitle then
					UILibrary.Inputs[iTitle] = InputController
					Window.Inputs[iTitle] = InputController
				end
				return InputController
			end

			function Section:AddCopyBox(copyOpts: CopyBoxOptions)
				local cTitle = copyOpts.Title or "Data"
				local cVal = copyOpts.Value or ""
				local row = createRowBase("CopyBox_" .. cTitle, 38, cTitle .. " " .. cVal)

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, 0)
				titleLbl.Size = UDim2.new(1, -220, 1, 0)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = cTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				local copyBtn = Instance.new("TextButton")
				copyBtn.AnchorPoint = Vector2.new(1, 0.5)
				copyBtn.BackgroundColor3 = Theme.ControlBg
				copyBtn.Position = UDim2.new(1, -8, 0.5, 0)
				copyBtn.Size = UDim2.fromOffset(198, 26)
				copyBtn.Text = ""
				copyBtn.AutoButtonColor = false
				copyBtn.Parent = row
				addCorner(copyBtn, 6)
				local copyStroke = addStroke(copyBtn, Theme.Hairline, 1, 0.9)

				local valPreview = Instance.new("TextLabel")
				valPreview.BackgroundTransparency = 1
				valPreview.Position = UDim2.fromOffset(9, 0)
				valPreview.Size = UDim2.new(1, -64, 1, 0)
				valPreview.Font = Enum.Font.Gotham
				valPreview.Text = cVal
				valPreview.TextColor3 = Theme.TextSecondary
				valPreview.TextSize = 13
				valPreview.TextTruncate = Enum.TextTruncate.AtEnd
				valPreview.TextXAlignment = Enum.TextXAlignment.Left
				valPreview.Parent = copyBtn

				local actionPill = Instance.new("TextLabel")
				actionPill.AnchorPoint = Vector2.new(1, 0.5)
				actionPill.BackgroundColor3 = Theme.ControlFill
				actionPill.Position = UDim2.new(1, -4, 0.5, 0)
				actionPill.Size = UDim2.fromOffset(48, 18)
				actionPill.Font = Enum.Font.GothamMedium
				actionPill.Text = "Copy"
				actionPill.TextColor3 = Theme.TextPrimary
				actionPill.TextSize = 12
				actionPill.Parent = copyBtn
				addCorner(actionPill, 4)

				trackConnection(copyBtn.MouseEnter:Connect(function()
					tween(copyStroke, 0.15, { Transparency = 0.78 })
					tween(actionPill, 0.15, { BackgroundColor3 = Theme.ControlHover })
				end))
				trackConnection(copyBtn.MouseLeave:Connect(function()
					tween(copyStroke, 0.15, { Transparency = 0.9 })
					tween(actionPill, 0.15, { BackgroundColor3 = Theme.ControlFill })
				end))

				trackConnection(copyBtn.MouseButton1Click:Connect(function()
					copyToClipboard(cVal)
					actionPill.Text = "OK!"
					actionPill.TextColor3 = Theme.Online
					valPreview.TextColor3 = Theme.Online
					task.delay(1.3, function()
						if copyBtn.Parent then
							actionPill.Text = "Copy"
							actionPill.TextColor3 = Theme.TextPrimary
							valPreview.TextColor3 = Theme.TextSecondary
						end
					end)
				end))

				local CopyController = {}
				function CopyController:SetValue(newVal: string)
					cVal = tostring(newVal)
					valPreview.Text = cVal
				end
				return CopyController
			end

			-- 8. Keybind Picker (Supports Toggle, Hold & Always Modes)
			function Section:AddKeybind(arg1: any, arg2: any)
				local kbOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local kTitle = kbOpts.Title or (if type(arg1) == "string" then arg1 else "Keybind")
				local flag = kbOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local kDesc = kbOpts.Description
				local currentKey: Enum.KeyCode? = kbOpts.Default or Enum.KeyCode.E
				local mode: string = kbOpts.Mode or "Toggle"
				local callback = kbOpts.Callback
				local changedCallback = kbOpts.ChangedCallback
				local listening = false
				local toggleState = (mode == "Always")

				local rowHeight = if kDesc and #kDesc > 0 then 46 else 36
				local row = createRowBase("Keybind_" .. kTitle, rowHeight, kTitle .. " " .. (kDesc or ""))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if kDesc and #kDesc > 0 then 6 else 0)
				titleLbl.Size = UDim2.new(1, -158, 0, if kDesc and #kDesc > 0 then 17 else rowHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = kTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = row

				if kDesc and #kDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 24)
					descLbl.Size = UDim2.new(1, -158, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = kDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row
				end

				local modeBtn = Instance.new("TextButton")
				modeBtn.AnchorPoint = Vector2.new(1, 0.5)
				modeBtn.BackgroundColor3 = Theme.ControlBg
				modeBtn.Position = UDim2.new(1, -86, 0.5, 0)
				modeBtn.Size = UDim2.fromOffset(56, 24)
				modeBtn.Font = Enum.Font.Gotham
				modeBtn.Text = mode
				modeBtn.TextColor3 = Theme.TextSecondary
				modeBtn.TextSize = 13
				modeBtn.AutoButtonColor = false
				modeBtn.Parent = row
				addCorner(modeBtn, 6)
				addStroke(modeBtn, Theme.Hairline, 1, 0.91)

				local keyBtn = Instance.new("TextButton")
				keyBtn.AnchorPoint = Vector2.new(1, 0.5)
				keyBtn.BackgroundColor3 = Theme.ControlBg
				keyBtn.Position = UDim2.new(1, -8, 0.5, 0)
				keyBtn.Size = UDim2.fromOffset(72, 24)
				keyBtn.Font = Enum.Font.GothamMedium
				keyBtn.Text = if currentKey then currentKey.Name else "None"
				keyBtn.TextColor3 = Theme.TextPrimary
				keyBtn.TextSize = 13
				keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
				keyBtn.AutoButtonColor = false
				keyBtn.Parent = row
				addCorner(keyBtn, 6)
				local keyStroke = addStroke(keyBtn, Theme.Hairline, 1, 0.9)

				if flag then
					Window.Flags[flag] = currentKey
					defaultFlags[flag] = currentKey
				end

				trackConnection(modeBtn.MouseButton1Click:Connect(function()
					if mode == "Toggle" then
						mode = "Hold"
						toggleState = false
					elseif mode == "Hold" then
						mode = "Always"
						toggleState = true
						if type(callback) == "function" then
							spawnElevated(callback, true)
						end
					else
						mode = "Toggle"
						toggleState = false
						if type(callback) == "function" then
							spawnElevated(callback, false)
						end
					end
					modeBtn.Text = mode
				end))

				trackConnection(keyBtn.MouseButton1Click:Connect(function()
					listening = true
					keyBtn.Text = "..."
					tween(keyStroke, 0.15, { Color = Theme.AccentSoft, Transparency = 0.3 })
				end))

				trackConnection(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
					if listening then
						if input.UserInputType == Enum.UserInputType.Keyboard then
							listening = false
							if
								input.KeyCode == Enum.KeyCode.Backspace
								or input.KeyCode == Enum.KeyCode.Escape
							then
								currentKey = nil
								keyBtn.Text = "None"
							else
								currentKey = input.KeyCode
								keyBtn.Text = input.KeyCode.Name
							end
							if flag then
								Window.Flags[flag] = currentKey
							end
							tween(keyStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
							if type(changedCallback) == "function" then
								spawnElevated(changedCallback, currentKey)
							end
						end
					elseif not gameProcessed and currentKey and input.KeyCode == currentKey then
						if mode == "Toggle" then
							toggleState = not toggleState
							if type(callback) == "function" then
								spawnElevated(callback, toggleState)
							end
						elseif mode == "Hold" then
							toggleState = true
							if type(callback) == "function" then
								spawnElevated(callback, true)
							end
						end
					end
				end))

				trackConnection(UserInputService.InputEnded:Connect(function(input: InputObject)
					if not listening and mode == "Hold" and currentKey and input.KeyCode == currentKey then
						toggleState = false
						if type(callback) == "function" then
							spawnElevated(callback, false)
						end
					end
				end))

				local KeybindController = {}
				function KeybindController:SetKey(newKey: Enum.KeyCode?)
					currentKey = newKey
					if flag then
						Window.Flags[flag] = currentKey
					end
					keyBtn.Text = if currentKey then currentKey.Name else "None"
				end
				function KeybindController:GetKey(): Enum.KeyCode?
					return currentKey
				end
				if flag then
					flagControllers[flag] = KeybindController
				end
				return KeybindController
			end

			-- 9. Fluid Color Picker (2D SV Box + Hue Spectrum Bar + Quick Swatches + Direct #HEX + Chroma)
			function Section:AddColorPicker(arg1: any, arg2: any)
				local cpOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local cTitle = cpOpts.Title or (if type(arg1) == "string" then arg1 else "Color Picker")
				local flag = cpOpts.Flag or (if type(arg1) == "string" then arg1 else nil)
				local cDesc = cpOpts.Description
				local currentColor = cpOpts.Default or Theme.Accent
				local allowRainbow = if cpOpts.AllowRainbow ~= nil then cpOpts.AllowRainbow else true
				local callback = cpOpts.Callback

				if flag then
					defaultFlags[flag] = currentColor
					Window.Flags[flag] = currentColor
				end

				local hVal, sVal, vVal = currentColor:ToHSV()
				local pickerOpen = false
				local rainbowActive = false
				local topHeight = if cDesc and #cDesc > 0 then 46 else 36

				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local cpWrap = Instance.new("Frame")
				cpWrap.Name = "ColorPicker_" .. cTitle
				cpWrap.BackgroundColor3 = Theme.RowHover
				cpWrap.BackgroundTransparency = 1
				cpWrap.Size = UDim2.new(1, 0, 0, topHeight)
				cpWrap.ClipsDescendants = true
				cpWrap.BorderSizePixel = 0
				cpWrap.LayoutOrder = itemOrder
				cpWrap.Parent = itemsContainer
				addCorner(cpWrap, 7)

				table.insert(searchableRows, {
					Frame = cpWrap,
					Keywords = string.lower(cTitle .. " " .. (cDesc or "")),
				})

				local topBtn = Instance.new("TextButton")
				topBtn.BackgroundTransparency = 1
				topBtn.Size = UDim2.new(1, 0, 0, topHeight)
				topBtn.Text = ""
				topBtn.AutoButtonColor = false
				topBtn.Parent = cpWrap
				addCorner(topBtn, 7)

				trackConnection(cpWrap.MouseEnter:Connect(function()
					tween(cpWrap, 0.15, { BackgroundTransparency = 0.45 })
				end))
				trackConnection(cpWrap.MouseLeave:Connect(function()
					tween(cpWrap, 0.15, { BackgroundTransparency = 1 })
				end))

				local titleLbl = Instance.new("TextLabel")
				titleLbl.BackgroundTransparency = 1
				titleLbl.Position = UDim2.fromOffset(10, if cDesc and #cDesc > 0 then 6 else 0)
				titleLbl.Size = UDim2.new(1, -142, 0, if cDesc and #cDesc > 0 then 17 else topHeight)
				titleLbl.Font = Enum.Font.GothamMedium
				titleLbl.Text = cTitle
				titleLbl.TextColor3 = Theme.TextPrimary
				titleLbl.TextSize = 15
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Parent = topBtn

				if cDesc and #cDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 24)
					descLbl.Size = UDim2.new(1, -142, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = cDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = topBtn
				end

				local hexInput = Instance.new("TextBox")
				hexInput.AnchorPoint = Vector2.new(1, 0.5)
				hexInput.BackgroundColor3 = Theme.ControlBg
				hexInput.Position = UDim2.new(1, -56, 0, math.floor(topHeight * 0.5))
				hexInput.Size = UDim2.fromOffset(68, 22)
				hexInput.Font = Enum.Font.GothamMedium
				hexInput.Text = colorToHex(currentColor)
				hexInput.TextColor3 = Theme.TextSecondary
				hexInput.TextSize = 13
				hexInput.ClearTextOnFocus = false
				hexInput.ZIndex = 2
				hexInput.Parent = cpWrap
				addCorner(hexInput, 5)
				local hexStroke = addStroke(hexInput, Theme.Hairline, 1, 0.9)

				trackConnection(hexInput.Focused:Connect(function()
					tween(hexStroke, 0.15, { Color = Theme.Accent, Transparency = 0.25 })
				end))

				local swatch = Instance.new("Frame")
				swatch.AnchorPoint = Vector2.new(1, 0.5)
				swatch.BackgroundColor3 = currentColor
				swatch.Position = UDim2.new(1, -28, 0, math.floor(topHeight * 0.5))
				swatch.Size = UDim2.fromOffset(22, 22)
				swatch.BorderSizePixel = 0
				swatch.ZIndex = 2
				swatch.Parent = cpWrap
				addCorner(swatch, 6)
				addStroke(swatch, Theme.Hairline, 1, 0.82)

				local cpChevron, setCpChevronColor = createChevronIcon(topBtn, 14, Theme.TextMuted)
				cpChevron.AnchorPoint = Vector2.new(1, 0.5)
				cpChevron.Position = UDim2.new(1, -8, 0, math.floor(topHeight * 0.5))

				local drawerHeight = if allowRainbow then 166 else 138
				local drawer = Instance.new("Frame")
				drawer.BackgroundColor3 = Theme.ControlBg
				drawer.Position = UDim2.fromOffset(8, topHeight + 2)
				drawer.Size = UDim2.new(1, -16, 0, drawerHeight)
				drawer.BorderSizePixel = 0
				drawer.Parent = cpWrap
				addCorner(drawer, 8)
				addStroke(drawer, Theme.Hairline, 1, 0.9)

				-- 2D Saturation-Value Canvas
				local svBox = Instance.new("TextButton")
				svBox.Name = "SVCanvas"
				svBox.BackgroundColor3 = Color3.fromHSV(hVal, 1, 1)
				svBox.Position = UDim2.fromOffset(10, 10)
				svBox.Size = UDim2.new(1, -20, 0, 82)
				svBox.Text = ""
				svBox.AutoButtonColor = false
				svBox.ClipsDescendants = true
				svBox.Parent = drawer
				addCorner(svBox, 6)
				addStroke(svBox, Theme.Hairline, 1, 0.88)

				local satOverlay = Instance.new("Frame")
				satOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				satOverlay.Size = UDim2.fromScale(1, 1)
				satOverlay.BorderSizePixel = 0
				satOverlay.Parent = svBox
				addCorner(satOverlay, 6)
				local satGrad = Instance.new("UIGradient")
				satGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				})
				satGrad.Parent = satOverlay

				local valOverlay = Instance.new("Frame")
				valOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
				valOverlay.Size = UDim2.fromScale(1, 1)
				valOverlay.BorderSizePixel = 0
				valOverlay.ZIndex = 2
				valOverlay.Parent = svBox
				addCorner(valOverlay, 6)
				local valGrad = Instance.new("UIGradient")
				valGrad.Rotation = 90
				valGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				})
				valGrad.Parent = valOverlay

				local svCursor = Instance.new("Frame")
				svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
				svCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				svCursor.Position = UDim2.fromScale(sVal, 1 - vVal)
				svCursor.Size = UDim2.fromOffset(12, 12)
				svCursor.BorderSizePixel = 0
				svCursor.ZIndex = 4
				svCursor.Parent = svBox
				addCorner(svCursor, 99)
				addStroke(svCursor, Color3.fromRGB(15, 15, 18), 1.5, 0.1)

				-- Spectrum Hue Bar
				local hueHit = Instance.new("TextButton")
				hueHit.Name = "HueBar"
				hueHit.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueHit.Position = UDim2.fromOffset(10, 100)
				hueHit.Size = UDim2.new(1, -20, 0, 10)
				hueHit.Text = ""
				hueHit.AutoButtonColor = false
				hueHit.Parent = drawer
				addCorner(hueHit, 99)

				local hueGrad = Instance.new("UIGradient")
				hueGrad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
					ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
					ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
					ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
					ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
					ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
				})
				hueGrad.Parent = hueHit

				local hueKnob = Instance.new("Frame")
				hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
				hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueKnob.Position = UDim2.fromScale(hVal, 0.5)
				hueKnob.Size = UDim2.fromOffset(12, 12)
				hueKnob.BorderSizePixel = 0
				hueKnob.Parent = hueHit
				addCorner(hueKnob, 99)
				addStroke(hueKnob, Color3.fromRGB(15, 15, 18), 1.5, 0.15)

				-- Quick Preset Color Swatches
				local presetRow = Instance.new("Frame")
				presetRow.BackgroundTransparency = 1
				presetRow.Position = UDim2.fromOffset(10, 116)
				presetRow.Size = UDim2.new(1, -20, 0, 16)
				presetRow.Parent = drawer

				local presetLayout = Instance.new("UIListLayout")
				presetLayout.FillDirection = Enum.FillDirection.Horizontal
				presetLayout.Padding = UDim.new(0, 5)
				presetLayout.VerticalAlignment = Enum.VerticalAlignment.Center
				presetLayout.Parent = presetRow

				local quickPresets = {
					Color3.fromRGB(94, 106, 210),
					Color3.fromRGB(16, 185, 129),
					Color3.fromRGB(244, 63, 94),
					Color3.fromRGB(245, 158, 11),
					Color3.fromRGB(6, 182, 212),
					Color3.fromRGB(139, 92, 246),
					Color3.fromRGB(236, 72, 153),
					Color3.fromRGB(244, 244, 245),
				}

				local function syncColorFromHSV(fireCb: boolean?)
					currentColor = Color3.fromHSV(hVal, sVal, vVal)
					if flag then
						Window.Flags[flag] = currentColor
					end
					swatch.BackgroundColor3 = currentColor
					svBox.BackgroundColor3 = Color3.fromHSV(hVal, 1, 1)
					svCursor.Position = UDim2.fromScale(sVal, 1 - vVal)
					hueKnob.Position = UDim2.fromScale(hVal, 0.5)
					if not hexInput:IsFocused() then
						hexInput.Text = colorToHex(currentColor)
					end
					if fireCb ~= false and type(callback) == "function" then
						task.spawn(callback, currentColor)
					end
				end

				for _, pCol in ipairs(quickPresets) do
					local pBtn = Instance.new("TextButton")
					pBtn.BackgroundColor3 = pCol
					pBtn.Size = UDim2.fromOffset(16, 14)
					pBtn.Text = ""
					pBtn.AutoButtonColor = false
					pBtn.Parent = presetRow
					addCorner(pBtn, 4)
					addStroke(pBtn, Theme.Hairline, 1, 0.85)

					trackConnection(pBtn.MouseButton1Click:Connect(function()
						rainbowActive = false
						hVal, sVal, vVal = pCol:ToHSV()
						syncColorFromHSV(true)
					end))
				end

				local draggingSV = false
				local draggingHue = false

				local function updateSVFromInput(pos: Vector3)
					local w = svBox.AbsoluteSize.X
					local h = svBox.AbsoluteSize.Y
					if w <= 0 or h <= 0 then
						return
					end
					sVal = math.clamp((pos.X - svBox.AbsolutePosition.X) / w, 0, 1)
					vVal = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / h, 0, 1)
					syncColorFromHSV(true)
				end

				local function updateHueFromInput(pos: Vector3)
					local w = hueHit.AbsoluteSize.X
					if w <= 0 then
						return
					end
					hVal = math.clamp((pos.X - hueHit.AbsolutePosition.X) / w, 0, 1)
					syncColorFromHSV(true)
				end

				trackConnection(svBox.InputBegan:Connect(function(inp: InputObject)
					if
						inp.UserInputType == Enum.UserInputType.MouseButton1
						or inp.UserInputType == Enum.UserInputType.Touch
					then
						draggingSV = true
						updateSVFromInput(inp.Position)
					end
				end))

				trackConnection(hueHit.InputBegan:Connect(function(inp: InputObject)
					if
						inp.UserInputType == Enum.UserInputType.MouseButton1
						or inp.UserInputType == Enum.UserInputType.Touch
					then
						draggingHue = true
						updateHueFromInput(inp.Position)
					end
				end))

				trackConnection(UserInputService.InputChanged:Connect(function(inp: InputObject)
					if
						inp.UserInputType == Enum.UserInputType.MouseMovement
						or inp.UserInputType == Enum.UserInputType.Touch
					then
						if draggingSV then
							updateSVFromInput(inp.Position)
						elseif draggingHue then
							updateHueFromInput(inp.Position)
						end
					end
				end))

				trackConnection(UserInputService.InputEnded:Connect(function(inp: InputObject)
					if
						inp.UserInputType == Enum.UserInputType.MouseButton1
						or inp.UserInputType == Enum.UserInputType.Touch
					then
						draggingSV = false
						draggingHue = false
					end
				end))

				if allowRainbow then
					local rbBtn = Instance.new("TextButton")
					rbBtn.BackgroundColor3 = Theme.SectionBg
					rbBtn.Position = UDim2.fromOffset(10, 138)
					rbBtn.Size = UDim2.new(1, -20, 0, 22)
					rbBtn.Font = Enum.Font.GothamMedium
					rbBtn.Text = "Mode Chroma / Rainbow: OFF"
					rbBtn.TextColor3 = Theme.TextSecondary
					rbBtn.TextSize = 13
					rbBtn.AutoButtonColor = false
					rbBtn.Parent = drawer
					addCorner(rbBtn, 5)
					addStroke(rbBtn, Theme.Hairline, 1, 0.9)

					local rainbowConn: RBXScriptConnection? = nil
					local function stopRainbow()
						rainbowActive = false
						if rainbowConn then
							rainbowConn:Disconnect()
							rainbowConn = nil
						end
					end

					trackConnection(rbBtn.MouseButton1Click:Connect(function()
						if rainbowActive then
							stopRainbow()
						else
							rainbowActive = true
							rainbowConn = trackConnection(RunService.RenderStepped:Connect(function()
								if not rainbowActive then
									stopRainbow()
									return
								end
								hVal = (os.clock() * 0.25) % 1
								syncColorFromHSV(true)
							end))
						end
						rbBtn.Text = if rainbowActive then "Mode Chroma / Rainbow: ON" else "Mode Chroma / Rainbow: OFF"
						rbBtn.TextColor3 = if rainbowActive then Theme.Online else Theme.TextSecondary
					end))

					table.insert(activeToggleShutters, stopRainbow)
				end

				trackConnection(hexInput.FocusLost:Connect(function()
					tween(hexStroke, 0.15, { Color = Theme.Hairline, Transparency = 0.9 })
					local parsed = hexToColor(hexInput.Text)
					if parsed then
						hVal, sVal, vVal = parsed:ToHSV()
						syncColorFromHSV(true)
					else
						hexInput.Text = colorToHex(currentColor)
					end
				end))

				trackConnection(topBtn.MouseButton1Click:Connect(function()
					pickerOpen = not pickerOpen
					tween(cpChevron, 0.22, { Rotation = if pickerOpen then 180 else 0 }, Enum.EasingStyle.Quint)
					setCpChevronColor(if pickerOpen then Theme.TextPrimary else Theme.TextMuted)
					local targetH = if pickerOpen then (topHeight + drawerHeight + 8) else topHeight
					tween(cpWrap, 0.25, { Size = UDim2.new(1, 0, 0, targetH) }, Enum.EasingStyle.Quint)
					task.delay(0.05, function()
						if isOpened then
							refreshSectionHeight(true)
						end
					end)
				end))

				local ColorController = {}
				function ColorController:SetColor(col: Color3, triggerCallback: boolean?)
					hVal, sVal, vVal = col:ToHSV()
					syncColorFromHSV(triggerCallback)
				end
				function ColorController:SetValue(col: Color3, triggerCallback: boolean?)
					ColorController:SetColor(col, triggerCallback)
				end
				function ColorController:GetColor(): Color3
					return currentColor
				end
				if flag then
					flagControllers[flag] = ColorController
				end
				return ColorController
			end

			-- 10. Action Button (Supports Confirm-on-Click Mode) & Dual Split Buttons
			function Section:AddButton(arg1: any, arg2: any)
				local btnOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local bTitle = btnOpts.Title or (if type(arg1) == "string" then arg1 else "Button")
				local bDesc = btnOpts.Description
				local needConfirm = if btnOpts.Confirm ~= nil then btnOpts.Confirm else false
				local callback = btnOpts.Callback
				local awaitingConfirm = false

				local rowHeight = if bDesc and #bDesc > 0 then 46 else 36
				local row = createRowBase("Button_" .. bTitle, rowHeight, bTitle .. " " .. (bDesc or ""))

				local btn = Instance.new("TextButton")
				btn.BackgroundTransparency = 1
				btn.Size = UDim2.fromScale(1, 1)
				btn.AutoButtonColor = false
				btn.Text = ""
				btn.Parent = row

				local lbl = Instance.new("TextLabel")
				lbl.BackgroundTransparency = 1
				lbl.Position = UDim2.fromOffset(10, if bDesc and #bDesc > 0 then 6 else 0)
				lbl.Size = UDim2.new(1, -42, 0, if bDesc and #bDesc > 0 then 17 else rowHeight)
				lbl.Font = Enum.Font.GothamMedium
				lbl.Text = bTitle
				lbl.TextColor3 = Theme.TextPrimary
				lbl.TextSize = 15
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Parent = btn

				if bDesc and #bDesc > 0 then
					local descLbl = Instance.new("TextLabel")
					descLbl.BackgroundTransparency = 1
					descLbl.Position = UDim2.fromOffset(10, 24)
					descLbl.Size = UDim2.new(1, -42, 0, 14)
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = bDesc
					descLbl.TextColor3 = Theme.TextMuted
					descLbl.TextSize = 13
					descLbl.TextTruncate = Enum.TextTruncate.AtEnd
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = btn
				end

				local arrow = createArrowRightIcon(btn, Theme.TextMuted)

				trackConnection(btn.MouseButton1Click:Connect(function()
					if needConfirm and not awaitingConfirm then
						awaitingConfirm = true
						lbl.Text = "Klik sekali lagi untuk konfirmasi: " .. bTitle
						lbl.TextColor3 = Theme.Warning
						task.delay(2.5, function()
							if awaitingConfirm and lbl.Parent then
								awaitingConfirm = false
								lbl.Text = bTitle
								lbl.TextColor3 = Theme.TextPrimary
							end
						end)
						return
					end

					if awaitingConfirm then
						awaitingConfirm = false
						lbl.Text = bTitle
						lbl.TextColor3 = Theme.TextPrimary
					end

					tween(row, 0.08, { BackgroundTransparency = 0.2 })
					tween(arrow, 0.12, { Position = UDim2.new(1, -8, 0.5, 0) })
					task.delay(0.14, function()
						if arrow.Parent then
							tween(row, 0.18, { BackgroundTransparency = 0.45 })
							tween(arrow, 0.18, { Position = UDim2.new(1, -12, 0.5, 0) })
						end
					end)
					if type(callback) == "function" then
						spawnElevated(callback)
					end
				end))

				return btn
			end

			function Section:AddDualButton(dualOpts: DualButtonOptions)
				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local row = Instance.new("Frame")
				row.Name = "DualButton"
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 34)
				row.LayoutOrder = itemOrder
				row.Parent = itemsContainer

				table.insert(searchableRows, {
					Frame = row,
					Keywords = string.lower(dualOpts.LeftTitle .. " " .. dualOpts.RightTitle),
				})

				local function makeHalfBtn(title: string, posScale: number, anchorX: number, cb: (() -> ())?)
					local b = Instance.new("TextButton")
					b.AnchorPoint = Vector2.new(anchorX, 0)
					b.BackgroundColor3 = Theme.ControlBg
					b.Position = UDim2.fromScale(posScale, 0)
					b.Size = UDim2.new(0.5, -4, 1, 0)
					b.Font = Enum.Font.GothamMedium
					b.Text = title
					b.TextColor3 = Theme.TextPrimary
					b.TextSize = 14
					b.AutoButtonColor = false
					b.Parent = row
					addCorner(b, 7)
					local bStroke = addStroke(b, Theme.Hairline, 1, 0.9)

					trackConnection(b.MouseEnter:Connect(function()
						tween(b, 0.15, { BackgroundColor3 = Theme.ControlFill })
						tween(bStroke, 0.15, { Transparency = 0.78 })
					end))
					trackConnection(b.MouseLeave:Connect(function()
						tween(b, 0.15, { BackgroundColor3 = Theme.ControlBg })
						tween(bStroke, 0.15, { Transparency = 0.9 })
					end))
					trackConnection(b.MouseButton1Click:Connect(function()
						tween(b, 0.08, { BackgroundColor3 = Theme.Accent })
						task.delay(0.14, function()
							if b.Parent then
								tween(b, 0.18, { BackgroundColor3 = Theme.ControlBg })
							end
						end)
						if type(cb) == "function" then
							spawnElevated(cb)
						end
					end))
				end

				makeHalfBtn(dualOpts.LeftTitle, 0, 0, dualOpts.LeftCallback)
				makeHalfBtn(dualOpts.RightTitle, 1, 1, dualOpts.RightCallback)
			end

			-- 11. Progress / Stat Bar, Label, Paragraph & Divider
			function Section:AddProgressBar(pbOpts: ProgressBarOptions)
				local pTitle = pbOpts.Title or "Progress"
				local maxV = pbOpts.Max or 100
				local curV = math.clamp(pbOpts.Value or 0, 0, maxV)
				local suffix = pbOpts.Suffix or "%"

				local row = createRowBase("Progress_" .. pTitle, 42, pTitle)

				local tLbl = Instance.new("TextLabel")
				tLbl.BackgroundTransparency = 1
				tLbl.Position = UDim2.fromOffset(10, 5)
				tLbl.Size = UDim2.new(0.64, -14, 0, 16)
				tLbl.Font = Enum.Font.GothamMedium
				tLbl.Text = pTitle
				tLbl.TextColor3 = Theme.TextPrimary
				tLbl.TextSize = 14
				tLbl.TextTruncate = Enum.TextTruncate.AtEnd
				tLbl.TextXAlignment = Enum.TextXAlignment.Left
				tLbl.Parent = row

				local vLbl = Instance.new("TextLabel")
				vLbl.AnchorPoint = Vector2.new(1, 0)
				vLbl.BackgroundTransparency = 1
				vLbl.Position = UDim2.new(1, -10, 0, 5)
				vLbl.Size = UDim2.new(0.34, -14, 0, 16)
				vLbl.Font = Enum.Font.GothamMedium
				vLbl.Text = tostring(math.floor(curV + 0.5)) .. suffix
				vLbl.TextColor3 = Theme.TextSecondary
				vLbl.TextSize = 13
				vLbl.TextTruncate = Enum.TextTruncate.AtEnd
				vLbl.TextXAlignment = Enum.TextXAlignment.Right
				vLbl.Parent = row

				local track = Instance.new("Frame")
				track.BackgroundColor3 = Theme.ControlFill
				track.Position = UDim2.fromOffset(10, 27)
				track.Size = UDim2.new(1, -20, 0, 5)
				track.BorderSizePixel = 0
				track.Parent = row
				addCorner(track, 99)

				local fill = Instance.new("Frame")
				fill.BackgroundColor3 = Theme.Accent
				fill.Size = UDim2.fromScale(math.clamp(curV / maxV, 0, 1), 1)
				fill.BorderSizePixel = 0
				fill.Parent = track
				addCorner(fill, 99)

				registerAccentListener(function(accent)
					fill.BackgroundColor3 = accent
				end)

				local ProgressController = {}
				function ProgressController:SetValue(newVal: number, newLabel: string?)
					curV = math.clamp(newVal, 0, maxV)
					tween(fill, 0.2, { Size = UDim2.fromScale(math.clamp(curV / maxV, 0, 1), 1) })
					vLbl.Text = newLabel or (tostring(math.floor(curV + 0.5)) .. suffix)
				end
				return ProgressController
			end

			function Section:AddLabel(arg: any)
				local text = (type(arg) == "table" and (arg.Content or arg.Text or arg.Title)) or tostring(arg or "")
				local row = createRowBase("Label", 28, text)
				local lbl = Instance.new("TextLabel")
				lbl.BackgroundTransparency = 1
				lbl.Position = UDim2.fromOffset(10, 0)
				lbl.Size = UDim2.new(1, -20, 1, 0)
				lbl.Font = Enum.Font.Gotham
				lbl.Text = text
				lbl.TextColor3 = Theme.TextSecondary
				lbl.TextSize = 14
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Parent = row

				local LabelController = {}
				function LabelController:SetText(newText: string)
					lbl.Text = tostring(newText or "")
				end
				function LabelController:SetContent(newText: string)
					lbl.Text = tostring(newText or "")
				end
				return LabelController
			end

			function Section:AddParagraph(arg1: any, arg2: any)
				local pOpts: any = if type(arg1) == "table" then arg1 else (if type(arg2) == "table" then arg2 else {})
				local pTitleText = pOpts.Title or (if type(arg1) == "string" then arg1 else "Information")
				itemOrder += 1
				if not secSubtitle then
					secMetaLbl.Text = tostring(itemOrder) .. (itemOrder == 1 and " item" or " items")
				end

				local pCard = Instance.new("Frame")
				pCard.Name = "Paragraph"
				pCard.BackgroundColor3 = Theme.ControlBg
				pCard.BackgroundTransparency = 0.35
				pCard.Size = UDim2.new(1, 0, 0, 0)
				pCard.AutomaticSize = Enum.AutomaticSize.Y
				pCard.BorderSizePixel = 0
				pCard.LayoutOrder = itemOrder
				pCard.Parent = itemsContainer
				addCorner(pCard, 7)

				table.insert(searchableRows, {
					Frame = pCard,
					Keywords = string.lower(pTitleText .. " " .. (pOpts.Content or "")),
				})

				local pad = Instance.new("UIPadding")
				pad.PaddingTop = UDim.new(0, 8)
				pad.PaddingBottom = UDim.new(0, 8)
				pad.PaddingLeft = UDim.new(0, 10)
				pad.PaddingRight = UDim.new(0, 10)
				pad.Parent = pCard

				local layout = Instance.new("UIListLayout")
				layout.Padding = UDim.new(0, 3)
				layout.SortOrder = Enum.SortOrder.LayoutOrder
				layout.Parent = pCard

				local pTitle = Instance.new("TextLabel")
				pTitle.BackgroundTransparency = 1
				pTitle.Size = UDim2.new(1, 0, 0, 15)
				pTitle.Font = Enum.Font.GothamMedium
				pTitle.Text = pTitleText
				pTitle.TextColor3 = Theme.TextPrimary
				pTitle.TextSize = 14
				pTitle.TextXAlignment = Enum.TextXAlignment.Left
				pTitle.RichText = true
				pTitle.LayoutOrder = 1
				pTitle.Parent = pCard

				local pBody = Instance.new("TextLabel")
				pBody.BackgroundTransparency = 1
				pBody.Size = UDim2.new(1, 0, 0, 0)
				pBody.AutomaticSize = Enum.AutomaticSize.Y
				pBody.Font = Enum.Font.Gotham
				pBody.Text = pOpts.Content or ""
				pBody.TextColor3 = Theme.TextMuted
				pBody.TextSize = 13
				pBody.TextWrapped = true
				pBody.TextXAlignment = Enum.TextXAlignment.Left
				pBody.RichText = true
				pBody.LayoutOrder = 2
				pBody.Parent = pCard

				local ParagraphController = {}
				ParagraphController.Frame = pCard
				function ParagraphController:Set(newTitle: string, newContent: string)
					pTitle.Text = newTitle
					pBody.Text = newContent
				end
				function ParagraphController:SetText(newContent: string)
					pBody.Text = tostring(newContent or "")
				end
				function ParagraphController:SetContent(newContent: string)
					pBody.Text = tostring(newContent or "")
				end
				function ParagraphController:SetTitle(newTitle: string)
					pTitle.Text = tostring(newTitle or "")
				end
				return ParagraphController
			end

			function Section:AddDivider(labelText: string?)
				itemOrder += 1
				local divFrame = Instance.new("Frame")
				divFrame.Name = "Divider"
				divFrame.BackgroundTransparency = 1
				divFrame.Size = UDim2.new(1, 0, 0, if labelText and #labelText > 0 then 20 else 8)
				divFrame.LayoutOrder = itemOrder
				divFrame.Parent = itemsContainer

				if labelText and #labelText > 0 then
					local dLbl = Instance.new("TextLabel")
					dLbl.BackgroundTransparency = 1
					dLbl.Position = UDim2.fromOffset(10, 2)
					dLbl.Size = UDim2.new(1, -20, 1, -2)
					dLbl.Font = Enum.Font.GothamMedium
					dLbl.Text = labelText
					dLbl.TextColor3 = Theme.TextMuted
					dLbl.TextSize = 13
					dLbl.TextXAlignment = Enum.TextXAlignment.Left
					dLbl.Parent = divFrame
				else
					local line = Instance.new("Frame")
					line.AnchorPoint = Vector2.new(0, 0.5)
					line.BackgroundColor3 = Theme.Hairline
					line.BackgroundTransparency = 0.94
					line.BorderSizePixel = 0
					line.Position = UDim2.new(0, 10, 0.5, 0)
					line.Size = UDim2.new(1, -20, 0, 1)
					line.Parent = divFrame
				end
			end

			Section.RefreshHeight = refreshSectionHeight
			if isOpened then
				task.defer(function()
					refreshSectionHeight(false)
				end)
				task.delay(0.08, function()
					if isOpened then
						refreshSectionHeight(false)
					end
				end)
			end

			return Section
		end

		tabObj.AddSection = tabObj.CreateSection
		function tabObj:AddParagraph(pOpts: any)
			local sec = tabObj:CreateSection({
				Title = (type(pOpts) == "table" and pOpts.Title) or "Overview",
				Opened = false,
			})
			return sec:AddParagraph(pOpts)
		end

		return tabObj
	end

	function Window:CreateSection(sectionOptions: (string | SectionOptions)?)
		if not defaultMainTab then
			defaultMainTab = Window:CreateTab({ Title = "Overview", Icon = "dashboard" })
		end
		return defaultMainTab:CreateSection(sectionOptions)
	end

	function Window:Destroy()
		cleanup()
	end

	UILibrary._ActiveWindow = Window
	Window.ScreenGui = screenGui
	Window.Gui = screenGui
	Window.Toggles = UILibrary.Toggles
	Window.Inputs = UILibrary.Inputs
	Window.Dropdowns = UILibrary.Dropdowns
	Window.AddTab = Window.CreateTab
	Window.Minimize = Window.SetMinimized
	Window.Toggle = Window.SetMinimized
	Window.Close = Window.Destroy

	if type(envTable) == "table" then
		envTable.KrexelWindow = Window
	end
	(_G :: any).KrexelWindow = Window

	return Window
end

do
	local g = getfenv and getfenv() or _G
	local genvFn = (g and (g :: any).getgenv) or (_G :: any).getgenv
	if type(genvFn) == "function" then
		local ok, env = pcall(genvFn)
		if ok and type(env) == "table" then
			env.KrexelUILibrary = UILibrary
		end
	end
	(_G :: any).KrexelUILibrary = UILibrary
end

return UILibrary

end

-- MODULE: ui_library
__modules["ui_library"] = __modules["src.core.ui_library"]

-- MODULE: src.config
__modules["src.config"] = function()
--[[
    Grow A Garden: Trade World - Configuration & State Manager
    Fluid Obsidian Architecture • Professional State & Settings Store
--]]

local Config = {
    -- 1. Dashboard & General
    MinimizeKey = Enum.KeyCode.RightControl,
    ShowFloatingBubble = true,
    ThemePreset = "Indigo (Default)",
    UIScalePercent = 100,
    CustomAccentRGB = false,
    AutoSaveConfig = true,
    AutoSkipLoading = true,
    AntiAFK = true,

    -- 2. Booth Management
    AutoClaimBooth = false,
    AutoApplyBoothSkin = false,
    SelectedBoothSkin = "Default",
    AutoTeleportToClaimedBooth = false,
    AutoServerHop = false,
    BoothStayDuration = 5, -- Stay duration in minutes
    MinHopPlayers = 10,    -- Minimum players required in server to claim booth / stay
    BoothESP = false,
    PlazaCenterMarker = false,

    -- 3. Pet Listing & Sales
    AutoListPets = false,
    ListingRules = {},
    ListingDelay = 5.5,
    AutoRelistSold = true,
    IgnoreNonMatching = true,
    DraftRulePetType = "",
    DraftRulePetTypes = {},
    DraftRuleMutations = {},
    DraftRuleMinWeight = 0,
    DraftRuleMaxWeight = 0,
    DraftRuleMinLevel = 0,
    DraftRuleMaxLevel = 0,
    DraftRulePrice = 1000,

    -- 4. Pet Sniping & Market
    AutoSnipePets = false,
    SnipeRules = {},
    SnipeScanDelay = 1.5,
    SnipeMaxTokenCap = 10000,
    SnipeSafetyCap = 10000,
    SnipeSafetyLimit = 0,
    AutoHopNoSnipe = false,
    DraftSnipePetTypes = {},
    DraftSnipeMutations = {},
    DraftSnipeMaxPrice = 2500,
    DraftSnipeMinWeight = 0,
    DraftSnipeMaxWeight = 0,
    DraftSnipeMinLevel = 0,
    DraftSnipeMaxLevel = 0,
    TotalSniped = 0,
    TotalSnipeTokensSpent = 0,

    -- 5. System & Utility (Movement, Physics, ESP & Optimization)
    EnableWalkSpeed = false,
    WalkSpeed = 32,
    EnableJumpPower = false,
    JumpPower = 100,
    InfiniteJump = false,
    AutoJump = false,
    AutoJumpInterval = 1.5,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    LowGravity = false,
    AntiSit = false,
    PlayerESP = false,
    FPSBooster = false,
    SuperPotatoMode = false,
    FullBright = false,
    TargetFPSCap = 60,
    Disable3DRendering = false,

    -- 6. Discord Webhook & Alerts
    WebhookEnabled = false,
    WebhookUrl = "",
    WebhookURL = "",
    WebhookMentionID = "",
    WebhookPingUserId = "",
    WebhookSelectedNotifications = { "Pet Sold", "Pet Listed", "Pet Sniped", "Booth Claimed" },
    WebhookNotifyClaim = true,
    WebhookNotifyListing = true,
    WebhookNotifySale = true,
    WebhookNotifySnipe = true,
    WebhookOnSale = true,
    WebhookOnList = true,
    WebhookOnSnipe = true,
    WebhookHourlySummary = false,

    -- 7. Trade World Futures
    AutoAcceptTrades = false,
    BlockIncomingTrades = false,
    TradeWhitelist = {},
    TradeBlacklist = {}
}

local function getFS()
    local genv = (typeof(getgenv) == "function" and getgenv()) or _G
    return {
        writefile = (typeof(writefile) == "function" and writefile) or (typeof(write_file) == "function" and write_file) or (typeof(genv.writefile) == "function" and genv.writefile),
        readfile = (typeof(readfile) == "function" and readfile) or (typeof(read_file) == "function" and read_file) or (typeof(genv.readfile) == "function" and genv.readfile),
        isfile = (typeof(isfile) == "function" and isfile) or (typeof(is_file) == "function" and is_file) or (typeof(genv.isfile) == "function" and genv.isfile),
        isfolder = (typeof(isfolder) == "function" and isfolder) or (typeof(is_folder) == "function" and is_folder) or (typeof(genv.isfolder) == "function" and genv.isfolder),
        makefolder = (typeof(makefolder) == "function" and makefolder) or (typeof(make_folder) == "function" and make_folder) or (typeof(genv.makefolder) == "function" and genv.makefolder),
    }
end

function Config.GetPaths()
    local username = "Default"
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        if lp and lp.Name and lp.Name ~= "" then
            username = tostring(lp.Name):gsub("[^%w_%-]", "_")
        end
    end)

    local baseFolder = "Krexel"
    local primaryConfigFile = baseFolder .. "/Krexel_GAG_TradeWorld_" .. username .. ".json"
    local backupConfigFile = "Krexel_GAG_TradeWorld_" .. username .. ".json"

    return baseFolder, primaryConfigFile, backupConfigFile, username
end

local function sanitizeForJSON(val, depth)
    depth = depth or 0
    if depth > 8 then return nil end
    local t = typeof(val)
    if t == "string" or t == "number" or t == "boolean" then
        return val
    elseif t == "EnumItem" then
        return val.Name
    elseif t == "table" then
        local hasArray = (#val > 0)
        local hasStringKeys = false
        for k in pairs(val) do
            if type(k) ~= "number" then
                hasStringKeys = true
                break
            end
        end
        if hasArray and hasStringKeys then
            -- Mixed table (e.g. from MultiSelect dropdown): preserve pure array part so JSONEncode never errors
            local arr = {}
            for i = 1, #val do
                local item = sanitizeForJSON(val[i], depth + 1)
                if item ~= nil then
                    table.insert(arr, item)
                end
            end
            return arr
        elseif hasArray then
            local arr = {}
            for i = 1, #val do
                local item = sanitizeForJSON(val[i], depth + 1)
                if item ~= nil then
                    table.insert(arr, item)
                end
            end
            return arr
        else
            local dict = {}
            for k, v in pairs(val) do
                if type(k) == "string" then
                    local item = sanitizeForJSON(v, depth + 1)
                    if item ~= nil then
                        dict[k] = item
                    end
                end
            end
            return dict
        end
    end
    return nil
end

function Config.Save()
    local okSave, errSave = pcall(function()
        local fs = getFS()
        if not fs.writefile then return end

        local http = game:GetService("HttpService")
        local baseFolder, primaryConfigFile, backupConfigFile, username = Config.GetPaths()
        if not username or username == "" or username == "Default" then return end

        local data = {}
        for k, v in pairs(Config) do
            if type(v) ~= "function" then
                local clean = sanitizeForJSON(v, 0)
                if clean ~= nil then
                    data[k] = clean
                end
            end
        end

        local encoded = http:JSONEncode(data)

        -- GAG 1 pattern: single-level folder "Krexel" + flat backup in workspace root
        if fs.isfolder and fs.makefolder then
            pcall(function()
                if not fs.isfolder(baseFolder) then
                    fs.makefolder(baseFolder)
                end
            end)
        end

        pcall(fs.writefile, primaryConfigFile, encoded)
        pcall(fs.writefile, backupConfigFile, encoded)
    end)
    if not okSave then
        warn("[Krexel Config.Save Error]:", errSave)
    end
end

function Config.Load()
    pcall(function()
        local fs = getFS()
        if not fs.readfile then return end

        local http = game:GetService("HttpService")
        local _, primaryConfigFile, backupConfigFile, username = Config.GetPaths()
        if not username or username == "" or username == "Default" then return end

        local targetFile = nil
        local candidates = {
            primaryConfigFile,
            backupConfigFile
        }

        if fs.isfile then
            for _, path in ipairs(candidates) do
                local ok, exists = pcall(fs.isfile, path)
                if ok and exists then
                    targetFile = path
                    break
                end
            end
        else
            for _, path in ipairs(candidates) do
                local ok, raw = pcall(fs.readfile, path)
                if ok and type(raw) == "string" and raw ~= "" then
                    targetFile = path
                    break
                end
            end
        end

        if targetFile then
            local okRead, raw = pcall(fs.readfile, targetFile)
            if not okRead or type(raw) ~= "string" or raw == "" then return end
            local okDec, data = pcall(function() return http:JSONDecode(raw) end)
            if okDec and type(data) == "table" then
                for k, v in pairs(data) do
                    if k == "MinimizeKey" then
                        if type(v) == "string" and Enum.KeyCode[v] then
                            Config.MinimizeKey = Enum.KeyCode[v]
                        elseif typeof(v) == "EnumItem" then
                            Config.MinimizeKey = v
                        end
                    elseif type(Config[k]) ~= "function" and v ~= nil then
                        Config[k] = v
                    end
                end
                -- Sync alias fields so old/new keys stay consistent
                if (not Config.WebhookURL or Config.WebhookURL == "") and Config.WebhookUrl and Config.WebhookUrl ~= "" then
                    Config.WebhookURL = Config.WebhookUrl
                elseif (not Config.WebhookUrl or Config.WebhookUrl == "") and Config.WebhookURL and Config.WebhookURL ~= "" then
                    Config.WebhookUrl = Config.WebhookURL
                end
                if (not Config.WebhookMentionID or Config.WebhookMentionID == "") and Config.WebhookPingUserId and Config.WebhookPingUserId ~= "" then
                    Config.WebhookMentionID = Config.WebhookPingUserId
                elseif (not Config.WebhookPingUserId or Config.WebhookPingUserId == "") and Config.WebhookMentionID and Config.WebhookMentionID ~= "" then
                    Config.WebhookPingUserId = Config.WebhookMentionID
                end
            end
        end
    end)
end

function Config.ExportJSON()
    local ok, res = pcall(function()
        local http = game:GetService("HttpService")
        local data = {}
        for k, v in pairs(Config) do
            if type(v) ~= "function" then
                local clean = sanitizeForJSON(v, 0)
                if clean ~= nil then
                    data[k] = clean
                end
            end
        end
        return http:JSONEncode(data)
    end)
    if ok then
        return res
    end
    return nil, tostring(res)
end

function Config.ImportJSON(rawJson)
    local ok, res = pcall(function()
        local http = game:GetService("HttpService")
        local data = http:JSONDecode(rawJson)
        if type(data) == "table" then
            for k, v in pairs(data) do
                if k ~= "MinimizeKey" and type(Config[k]) ~= "function" and v ~= nil then
                    Config[k] = v
                end
            end
            Config.Save()
            return true
        end
        return false, "Decoded JSON is not a valid table"
    end)
    return ok and res, not ok and tostring(res) or nil
end

function Config.Reset()
    -- 1. General
    Config.MinimizeKey = Enum.KeyCode.RightControl
    Config.ShowFloatingBubble = true
    Config.ThemePreset = "Indigo (Default)"

    -- 2. Booth
    Config.AutoClaimBooth = false
    Config.SelectedBoothSkin = "Default"
    Config.AutoTeleportToClaimedBooth = false
    Config.AutoServerHop = false
    Config.BoothStayDuration = 5
    Config.MinHopPlayers = 10
    Config.BoothESP = false
    Config.PlazaCenterMarker = false

    -- 3. Listing
    Config.AutoListPets = false
    Config.ListingRules = {}
    Config.ListingDelay = 5.5
    Config.AutoRelistSold = true
    Config.IgnoreNonMatching = true
    Config.DraftRulePetTypes = { "All" }
    Config.DraftRuleMinWeight = 0.0
    Config.DraftRuleMaxWeight = 100.0
    Config.DraftRulePrice = 1000

    -- 4. Snipe
    Config.AutoSnipePets = false
    Config.SnipeRules = {}
    Config.SnipeScanDelay = 1.5
    Config.SnipeMaxTokenCap = 10000
    Config.SnipeSafetyCap = 10000
    Config.SnipeSafetyLimit = 0
    Config.AutoHopNoSnipe = false
    Config.DraftSnipePetTypes = { "All Pets" }
    Config.DraftSnipeMaxPrice = 2500
    Config.DraftSnipeMinWeight = 0.0
    Config.DraftSnipeMaxWeight = 999999
    Config.TotalSniped = 0
    Config.TotalSnipeTokensSpent = 0

    -- 5. System & Utility
    Config.EnableWalkSpeed = false
    Config.WalkSpeed = 32
    Config.EnableJumpPower = false
    Config.JumpPower = 100
    Config.InfiniteJump = false
    Config.AutoJump = false
    Config.AutoJumpInterval = 1.5
    Config.Fly = false
    Config.FlySpeed = 50
    Config.Noclip = false
    Config.LowGravity = false
    Config.AntiSit = false
    Config.PlayerESP = false
    Config.FPSBooster = false
    Config.Disable3DRendering = false

    -- 6. Discord Webhook
    Config.WebhookEnabled = false
    Config.WebhookUrl = ""
    Config.WebhookNotifyClaim = true
    Config.WebhookNotifyListing = true
    Config.WebhookNotifySale = true
    Config.WebhookNotifySnipe = true
    Config.WebhookOnSale = true
    Config.WebhookOnList = true
    Config.WebhookOnSnipe = true
    Config.WebhookHourlySummary = false

    Config.Save()
end

return Config

end

-- MODULE: src.core.services
__modules["src.core.services"] = function()
--[[
    Grow A Garden: Trade World - Roblox Services & Environment Safe References
--]]

local Services = {}

Services.Players = game:GetService("Players")
Services.Workspace = game:GetService("Workspace")
Services.ReplicatedStorage = game:GetService("ReplicatedStorage")
Services.TweenService = game:GetService("TweenService")
Services.UserInputService = game:GetService("UserInputService")
Services.RunService = game:GetService("RunService")
Services.HttpService = game:GetService("HttpService")
Services.TeleportService = game:GetService("TeleportService")
Services.VirtualUser = game:GetService("VirtualUser")

local function getLocalPlayer()
    local lp = Services.Players.LocalPlayer
    if not lp then
        pcall(function()
            Services.Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
            lp = Services.Players.LocalPlayer
        end)
    end
    return lp or Services.Players:FindFirstChildWhichIsA("Player")
end

Services.LocalPlayer = getLocalPlayer()

function Services.GetCharacter()
    local lp = Services.LocalPlayer or getLocalPlayer()
    if lp then
        return lp.Character or (lp.CharacterAdded and lp.CharacterAdded:Wait())
    end
    return nil
end

function Services.GetHumanoidRootPart()
    local char = Services.GetCharacter()
    if char then
        return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    end
    return nil
end

function Services.GetHumanoid()
    local char = Services.GetCharacter()
    if char then
        return char:FindFirstChildOfClass("Humanoid")
    end
    return nil
end

return Services

end

-- MODULE: src.core.live_data
__modules["src.core.live_data"] = function()
--[[
    Grow A Garden: Trade World - Core Live Data & Reactive State Stream
--]]

local Services = __require("src.core.services")
local Utils = __require("src.core.utils")

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local LiveData = {
    State = {
        JobId = tostring(game.JobId or "Unknown"),
        PlaceVersion = tonumber(game.PlaceVersion) or 0,
        Ping = 0,
        Server = "v0 (Ping: 0ms)",
        Balance = "0",
        RawBalance = 0,
        Tokens = "0",
        RawTokens = 0,
        PetCount = 0,
        MaxPetCapacity = 0,
        PetInventory = "0/0",
        PlayerCount = 1,
        MaxPlayers = 12,
        LastUpdated = os.time()
    },
    _listeners = {},
    _connections = {},
    _syncThread = nil,
    _initialized = false
}

local function emitUpdate()
    LiveData.State.LastUpdated = os.time()
    for _, callback in ipairs(LiveData._listeners) do
        task.spawn(function()
            pcall(callback, LiveData.State)
        end)
    end
end

function LiveData.CalculatePing()
    local ping = 0
    pcall(function()
        local stats = game:GetService("Stats")
        local net = stats and stats:FindFirstChild("Network")
        local ssi = net and net:FindFirstChild("ServerStatsItem")
        local pingItem = ssi and ssi:FindFirstChild("Data Ping")
        if pingItem then
            ping = math.floor(pingItem:GetValue())
        end
    end)
    return ping
end

function LiveData.Refresh()
    local lp = Services.LocalPlayer
    local rs = Services.ReplicatedStorage

    -- 1. Server info & Ping
    local ping = LiveData.CalculatePing()
    local placeVer = tonumber(game.PlaceVersion) or 0
    LiveData.State.JobId = tostring(game.JobId ~= "" and game.JobId or "Local/Studio")
    LiveData.State.PlaceVersion = placeVer
    LiveData.State.Ping = ping
    LiveData.State.Server = string.format("v%d (Ping: %dms)", placeVer, ping)

    -- 2. Player Count
    pcall(function()
        local players = Services.Players:GetPlayers()
        LiveData.State.PlayerCount = #players
        LiveData.State.MaxPlayers = Services.Players.MaxPlayers or 12
    end)

    -- 3. Balance, Tokens & Inventory from DataService or Leaderstats
    local balanceStr = "0"
    local rawBal = 0
    local tokensStr = "0"
    local rawTokens = 0
    local petCount = 0
    local maxPetCapacity = 0

    pcall(function()
        local dataServiceMod = rs:FindFirstChild("Modules") and rs.Modules:FindFirstChild("DataService")
        if dataServiceMod then
            local dataService = require(dataServiceMod)
            if dataService and typeof(dataService.GetData) == "function" then
                local profile = dataService:GetData()
                elevateThread()
                if profile then
                    -- Sheckles
                    if profile.Sheckles ~= nil then
                        rawBal = tonumber(profile.Sheckles) or 0
                    elseif profile.Coins ~= nil then
                        rawBal = tonumber(profile.Coins) or 0
                    end

                    -- Trade Tokens
                    if profile.TradeData and profile.TradeData.Tokens ~= nil then
                        rawTokens = tonumber(profile.TradeData.Tokens) or 0
                    end

                    -- Pets
                    if profile.PetsData and type(profile.PetsData) == "table" then
                        local pd = profile.PetsData
                        if pd.Pets and type(pd.Pets) == "table" then
                            for _ in pairs(pd.Pets) do
                                petCount = petCount + 1
                            end
                        end
                        if pd.MutableStats and pd.MutableStats.MaxPetsInInventory then
                            maxPetCapacity = tonumber(pd.MutableStats.MaxPetsInInventory) or 0
                        end
                    end
                end
            end
        end
    end)

    -- 1. Exact game-formatted balance from leaderstats (e.g. "14.9M🌸 597.9T¢")
    if lp and lp:FindFirstChild("leaderstats") then
        local ls = lp.leaderstats
        if ls:FindFirstChild("Sheckles") and tostring(ls.Sheckles.Value) ~= "" then
            balanceStr = tostring(ls.Sheckles.Value)
        elseif ls:FindFirstChild("Coins") and tostring(ls.Coins.Value) ~= "" then
            balanceStr = tostring(ls.Coins.Value)
        end
    end

    -- 2. Fallback to PlayerGui CurrencyUI
    if (balanceStr == "0" or balanceStr == "") and lp then
        pcall(function()
            local pgui = lp:FindFirstChild("PlayerGui")
            local lbl = pgui and pgui:FindFirstChild("CurrencyUI")
                and pgui.CurrencyUI:FindFirstChild("CurrencyHolder")
                and pgui.CurrencyUI.CurrencyHolder:FindFirstChild("Sheckles")
                and pgui.CurrencyUI.CurrencyHolder.Sheckles:FindFirstChild("TextLabel1")
            if lbl and lbl.Text ~= "" then
                balanceStr = lbl.Text
            end
        end)
    end

    -- 3. Fallback to numeric formatting if no pre-formatted text found
    if (balanceStr == "0" or balanceStr == "") and rawBal > 0 then
        balanceStr = Utils.FormatNumber(rawBal)
    end

    -- Fallback for Trade Tokens from PlayerGui
    if rawTokens == 0 and lp then
        pcall(function()
            local pgui = lp:FindFirstChild("PlayerGui")
            local val = pgui and pgui:FindFirstChild("CurrencyUI")
                and pgui.CurrencyUI:FindFirstChild("CurrencyHolder")
                and pgui.CurrencyUI.CurrencyHolder:FindFirstChild("TradeTokens")
                and pgui.CurrencyUI.CurrencyHolder.TradeTokens:FindFirstChild("TextLabel1")
                and pgui.CurrencyUI.CurrencyHolder.TradeTokens.TextLabel1:FindFirstChild("val")
            if val and tonumber(val.Value) then
                rawTokens = tonumber(val.Value)
            end
        end)
    end

    if rawTokens == 0 and lp then
        pcall(function()
            local pgui = lp:FindFirstChild("PlayerGui")
            local lbl = pgui and pgui:FindFirstChild("TradeBooth")
                and pgui.TradeBooth:FindFirstChild("Frame")
                and pgui.TradeBooth.Frame:FindFirstChild("TokenCounter")
                and pgui.TradeBooth.Frame.TokenCounter:FindFirstChild("Label")
            if lbl and lbl.Text then
                local num = lbl.Text:match("%d[%d,]*")
                if num then
                    rawTokens = tonumber(num:gsub(",", "")) or 0
                end
            end
        end)
    end

    if rawTokens > 0 then
        tokensStr = Utils.FormatWithCommas(rawTokens)
    end

    LiveData.State.Balance = balanceStr
    LiveData.State.RawBalance = rawBal
    LiveData.State.Tokens = tokensStr
    LiveData.State.RawTokens = rawTokens
    LiveData.State.PetCount = petCount
    LiveData.State.MaxPetCapacity = maxPetCapacity
    LiveData.State.PetInventory = string.format("%d/%d", petCount, maxPetCapacity)

    emitUpdate()
    return LiveData.State
end

function LiveData.Init()
    if LiveData._initialized then return end
    LiveData._initialized = true

    -- Listen for direct DataService signals if available
    pcall(function()
        local rs = Services.ReplicatedStorage
        local dsMod = rs:FindFirstChild("Modules") and rs.Modules:FindFirstChild("DataService")
        if dsMod then
            local ds = require(dsMod)
            if ds and typeof(ds.GetPathSignal) == "function" then
                local sigTokens = ds:GetPathSignal("TradeData.Tokens")
                if sigTokens and typeof(sigTokens.Connect) == "function" then
                    local conn = sigTokens:Connect(function()
                        LiveData.Refresh()
                    end)
                    table.insert(LiveData._connections, conn)
                end
                local sigSheckles = ds:GetPathSignal("Sheckles")
                if sigSheckles and typeof(sigSheckles.Connect) == "function" then
                    local conn = sigSheckles:Connect(function()
                        LiveData.Refresh()
                    end)
                    table.insert(LiveData._connections, conn)
                end
            end
        end
    end)

    -- Listen for leaderstats Sheckles changes directly
    pcall(function()
        local lp = Services.LocalPlayer
        if lp and lp:FindFirstChild("leaderstats") and lp.leaderstats:FindFirstChild("Sheckles") then
            local conn = lp.leaderstats.Sheckles:GetPropertyChangedSignal("Value"):Connect(function()
                LiveData.Refresh()
            end)
            table.insert(LiveData._connections, conn)
        end
    end)

    -- Initial load
    LiveData.Refresh()

    -- Start recurring live sync loop
    LiveData._syncThread = task.spawn(function()
        while LiveData._initialized do
            pcall(LiveData.Refresh)
            task.wait(1.5)
        end
    end)
end

function LiveData.Get()
    if not LiveData._initialized then
        LiveData.Init()
    end
    return LiveData.State
end

function LiveData.OnUpdate(callback)
    if type(callback) == "function" then
        table.insert(LiveData._listeners, callback)
        pcall(callback, LiveData.State)
        return {
            Disconnect = function()
                for i, cb in ipairs(LiveData._listeners) do
                    if cb == callback then
                        table.remove(LiveData._listeners, i)
                        break
                    end
                end
            end
        }
    end
    return nil
end

function LiveData.Destroy()
    LiveData._initialized = false
    if LiveData._syncThread then
        pcall(task.cancel, LiveData._syncThread)
        LiveData._syncThread = nil
    end
    for _, conn in ipairs(LiveData._connections) do
        pcall(function()
            if typeof(conn) == "RBXScriptConnection" or (typeof(conn) == "table" and type(conn.Disconnect) == "function") then
                conn:Disconnect()
            end
        end)
    end
    LiveData._connections = {}
    LiveData._listeners = {}
end

return LiveData

end

-- MODULE: src.core.utils
__modules["src.core.utils"] = function()
--[[
    Grow A Garden: Trade World - Utility & Helper Functions
--]]

local Services = __require("src.core.services")

local Utils = {}
local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if not genv._GAG_TW_ActiveThreads then
    genv._GAG_TW_ActiveThreads = {}
end
if not genv._GAG_TW_ThreadHandles then
    genv._GAG_TW_ThreadHandles = {}
end
if not genv._GAG_TW_Connections then
    genv._GAG_TW_Connections = {}
end

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

function Utils.SafeThread(name, fn)
    -- Stop and cancel any existing running coroutine for this thread name
    Utils.StopThread(name)
    genv._GAG_TW_ActiveThreads[name] = true

    local th
    th = task.spawn(function()
        while genv._GAG_TW_ActiveThreads[name] do
            elevateThread()
            local ok, err = pcall(fn)
            if not ok then
                warn("[Trade World Error in " .. tostring(name) .. "]:", err)
                task.wait(1)
            else
                -- Graceful yield so single-execution or loop functions don't lock CPU
                task.wait(0.1)
            end
        end
    end)

    genv._GAG_TW_ThreadHandles[name] = th
    return th
end

function Utils.StopThread(name)
    if genv._GAG_TW_ActiveThreads then
        genv._GAG_TW_ActiveThreads[name] = false
    end
    if genv._GAG_TW_ThreadHandles and genv._GAG_TW_ThreadHandles[name] then
        local th = genv._GAG_TW_ThreadHandles[name]
        genv._GAG_TW_ThreadHandles[name] = nil
        if th then
            pcall(task.cancel, th)
        end
    end
end

function Utils.StopAllThreads()
    if genv._GAG_TW_ActiveThreads then
        for k in pairs(genv._GAG_TW_ActiveThreads) do
            genv._GAG_TW_ActiveThreads[k] = false
        end
    end
    if genv._GAG_TW_ThreadHandles then
        for k, th in pairs(genv._GAG_TW_ThreadHandles) do
            if th then
                pcall(task.cancel, th)
            end
        end
        table.clear(genv._GAG_TW_ThreadHandles)
    end
    if genv._GAG_TW_Connections then
        for _, conn in ipairs(genv._GAG_TW_Connections) do
            pcall(function()
                if typeof(conn) == "RBXScriptConnection" then
                    conn:Disconnect()
                elseif typeof(conn) == "table" and typeof(conn.Disconnect) == "function" then
                    conn:Disconnect()
                end
            end)
        end
        table.clear(genv._GAG_TW_Connections)
    end
end

function Utils.TrackConnection(conn)
    if conn then
        table.insert(genv._GAG_TW_Connections, conn)
    end
    return conn
end

function Utils.GetDistance(pos1, pos2)
    if typeof(pos1) == "Instance" then
        if pos1:IsA("BasePart") or pos1:IsA("Attachment") then
            pos1 = pos1.Position
        elseif pos1:IsA("Model") then
            pos1 = pos1:GetPivot().Position
        else
            local ok, p = pcall(function() return pos1.Position end)
            if ok and typeof(p) == "Vector3" then pos1 = p end
        end
    end
    if typeof(pos2) == "Instance" then
        if pos2:IsA("BasePart") or pos2:IsA("Attachment") then
            pos2 = pos2.Position
        elseif pos2:IsA("Model") then
            pos2 = pos2:GetPivot().Position
        else
            local ok, p = pcall(function() return pos2.Position end)
            if ok and typeof(p) == "Vector3" then pos2 = p end
        end
    end
    if typeof(pos1) == "Vector3" and typeof(pos2) == "Vector3" then
        return (pos1 - pos2).Magnitude
    end
    return 999999
end

function Utils.FireProximityPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    pcall(function()
        if typeof(fireproximityprompt) == "function" then
            fireproximityprompt(prompt)
        else
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration or 0.1)
            prompt:InputHoldEnd()
        end
    end)
    return true
end

function Utils.FireTouch(part1, part2)
    if not part1 or not part2 then return end
    pcall(function()
        if typeof(firetouchinterest) == "function" then
            firetouchinterest(part1, part2, 0)
            task.wait(0.05)
            firetouchinterest(part1, part2, 1)
        end
    end)
end

function Utils.FormatNumber(n)
    n = tonumber(n) or 0
    local suffixes = {
        { 1e18, "Qi" },
        { 1e15, "Q" },
        { 1e12, "T" },
        { 1e9, "B" },
        { 1e6, "M" },
        { 1e3, "K" }
    }

    for _, s in ipairs(suffixes) do
        if n >= s[1] then
            local formatted = string.format("%.2f", n / s[1]):gsub("%.00$", ""):gsub("(%..-)0+$", "%1")
            return formatted .. s[2]
        end
    end

    return tostring(math.floor(n))
end

function Utils.FormatWithCommas(n)
    local formatted = tostring(math.floor(tonumber(n) or 0))
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return formatted
end

--------------------------------------------------------------------------------
-- PET WEIGHT CALCULATORS & SCALERS (AGENT 1: WEIGHT MATH ENGINE)
--------------------------------------------------------------------------------
-- Given current total weight and current level, calculate what this pet weighs at Level 1:
-- Scale ratio: Level 1 has scale 1.10; Level L has scale (1 + 0.1 * L)
function Utils.CalculateLevel1Weight(currentWeight, level)
    local total = tonumber(currentWeight) or 1.0
    local lv = math.max(1, tonumber(level) or 1)
    local roundFn = math.round or function(x) return math.floor(x + 0.5) end
    if lv == 1 then
        return roundFn(total * 100) / 100
    end
    local lv1Weight = total * (1.10 / (1 + 0.1 * lv))
    return roundFn(lv1Weight * 100) / 100
end

-- Backwards compatibility alias
Utils.CalculateBaseWeight = Utils.CalculateLevel1Weight

-- Given Level 1 base weight and target level, calculate pet's scaled total weight at that level:
function Utils.CalculateTotalWeight(level1Weight, level)
    local baseLv1 = tonumber(level1Weight) or 1.0
    local lv = math.max(1, tonumber(level) or 1)
    local roundFn = math.round or function(x) return math.floor(x + 0.5) end
    if lv == 1 then
        return roundFn(baseLv1 * 100) / 100
    end
    local total = baseLv1 * ((1 + 0.1 * lv) / 1.10)
    return roundFn(total * 100) / 100
end

-- Dual-Weight Resolution:
-- Returns:
-- 1. baseLv1Weight: Authoritative weight of pet when it is at Level 1
-- 2. currentTotalWeight: Live current weight of pet at its current level
-- 3. rawBase0: Intrinsic Level 0 base weight in game internal code
function Utils.ResolvePetWeights(rawBase, rawTotal, level)
    local lv = math.max(1, tonumber(level) or 1)
    local roundFn = math.round or function(x) return math.floor(x + 0.5) end

    local totalW = tonumber(rawTotal)
    local rawB = tonumber(rawBase)

    local baseLv1W = 1.0
    local currentTotalW = 1.0

    if totalW and totalW > 0 then
        currentTotalW = roundFn(totalW * 100) / 100
        if lv == 1 then
            baseLv1W = currentTotalW
        else
            baseLv1W = roundFn((currentTotalW * (1.10 / (1 + 0.1 * lv))) * 100) / 100
        end
    elseif rawB and rawB > 0 then
        baseLv1W = roundFn((rawB * 1.10) * 100) / 100
        currentTotalW = roundFn((rawB * (1 + 0.1 * lv)) * 100) / 100
    else
        baseLv1W = 1.0
        currentTotalW = roundFn((1.0 * ((1 + 0.1 * lv) / 1.10)) * 100) / 100
    end

    local rawBase0 = roundFn((baseLv1W / 1.10) * 100) / 100
    return baseLv1W, currentTotalW, rawBase0
end

local _cachedEnumToMutation = nil
local _cachedAllMutations = nil

local function ensureMutationRegistry()
    if _cachedEnumToMutation then return _cachedEnumToMutation end
    local map = {}
    pcall(function()
        local rs = Services.ReplicatedStorage
        local dataFolder = rs and rs:FindFirstChild("Data")
        local petRegMod = dataFolder and dataFolder:FindFirstChild("PetRegistry")
        if petRegMod and petRegMod:IsA("ModuleScript") then
            local reg = require(petRegMod)
            if type(reg) == "table" and type(reg.PetMutationRegistry) == "table" and type(reg.PetMutationRegistry.EnumToPetMutation) == "table" then
                for k, v in pairs(reg.PetMutationRegistry.EnumToPetMutation) do
                    map[tostring(k)] = tostring(v)
                end
            end
        end
    end)
    _cachedEnumToMutation = map
    return map
end

function Utils.ResolveMutationName(mutEnum)
    if mutEnum == nil or mutEnum == "" or tostring(mutEnum) == "m" or tostring(mutEnum):lower() == "normal" or tostring(mutEnum):lower() == "none" then
        return "Normal"
    end
    local map = ensureMutationRegistry()
    local key = tostring(mutEnum)
    if map[key] then
        return map[key]
    end
    return key
end

function Utils.GetAllGameMutations()
    if _cachedAllMutations and #_cachedAllMutations > 1 then
        return _cachedAllMutations
    end
    local map = ensureMutationRegistry()
    local seen = { ["Normal"] = true }
    local list = {}
    for _, name in pairs(map) do
        local str = tostring(name)
        if str ~= "" and not seen[str] then
            seen[str] = true
            table.insert(list, str)
        end
    end
    table.sort(list)
    table.insert(list, 1, "Normal")
    _cachedAllMutations = list
    return list
end

function Utils.NormalizeMultiSelection(input, allLabel)
    local out = {}
    local seen = {}
    local function addVal(v)
        local s = tostring(v or "")
        local lower = s:lower()
        if s ~= "" and not seen[s] then
            if not allLabel and (lower == "all" or lower == "all pets" or lower == "all mutations") then
                return
            end
            seen[s] = true
            table.insert(out, s)
        end
    end
    if type(input) == "table" then
        for k, v in pairs(input) do
            if v == true and type(k) == "string" then
                addVal(k)
            elseif type(v) == "string" then
                addVal(v)
            end
        end
    elseif type(input) == "string" and input ~= "" then
        addVal(input)
    end
    if #out == 0 and allLabel then
        table.insert(out, allLabel)
    end
    return out
end

function Utils.MatchesPetCriteria(pet, rule)
    if not pet or not rule then return false end

    -- 1. Species check
    local petSpeciesLower = tostring(pet.petType or ""):lower()
    if type(rule.petTypes) == "table" and #rule.petTypes > 0 then
        local matched = false
        for _, sp in ipairs(rule.petTypes) do
            local s = tostring(sp):lower()
            if s == "all" or s == "all pets" or s == petSpeciesLower then
                matched = true
                break
            end
        end
        if not matched then return false end
    elseif rule.petType and rule.petType ~= "All" and rule.petType ~= "All Pets" and rule.petType ~= "" then
        if petSpeciesLower ~= tostring(rule.petType):lower() then
            return false
        end
    end

    -- 2. Mutation check
    local petMutLower = tostring(pet.mutation or "Normal"):lower()
    if type(rule.mutations) == "table" and #rule.mutations > 0 then
        local matched = false
        for _, m in ipairs(rule.mutations) do
            local ms = tostring(m):lower()
            if ms == "all" or ms == "all mutations" or ms == petMutLower then
                matched = true
                break
            end
        end
        if not matched then return false end
    end

    -- 3. Weight (KG) check (current live weight)
    local checkWeight = tonumber(pet.weight) or 0
    local minW = tonumber(rule.minWeight) or 0
    local maxW = tonumber(rule.maxWeight) or 0
    if maxW <= 0 then maxW = 999999999 end
    if (checkWeight + 0.001) < minW or (checkWeight - 0.001) > maxW then
        return false
    end

    -- 4. Level check
    local checkLevel = tonumber(pet.level) or 1
    local minLv = tonumber(rule.minLevel) or 0
    local maxLv = tonumber(rule.maxLevel) or 0
    if maxLv <= 0 then maxLv = 999999999 end
    if checkLevel < minLv or checkLevel > maxLv then
        return false
    end

    return true, checkWeight
end

function Utils.ShouldRefreshTab(window, tabObj)
    if not window then return false end
    local sg = window.ScreenGui or window.Gui
    if not (sg and sg.Parent) then return false end
    local mainWin = sg:FindFirstChild("MainWindow")
    if mainWin and not mainWin.Visible then return false end
    if tabObj and tabObj.Active == false then return false end
    return true
end

return Utils

end

-- MODULE: src.modules.player
__modules["src.modules.player"] = function()
--[[
    Grow A Garden: Trade World - Player & Movement Utilities Engine
--]]

local Services = __require("src.core.services")
local Config = __require("src.config")
local Utils = __require("src.core.utils")
local genv = (typeof(getgenv) == "function" and getgenv()) or _G

local PlayerModule = {
    AntiAFKConnection = nil,
    InfJumpConnection = nil,
    NoclipConnection = nil,
    FlyConnection = nil,
    WalkSpeedConnection = nil,
    DefaultGravity = workspace.Gravity,
    FlyBodyVelocity = nil,
    FlyBodyGyro = nil,
    TeleportInitFailedConn = nil,
    FailedServers = {},
    LastAttemptedJobId = nil,
    IsRetryingHop = false
}

--------------------------------------------------------------------------------
-- 0. AUTO SKIP START / LOADING SCREEN
--------------------------------------------------------------------------------

function PlayerModule.AutoSkipLoadingScreen()
    if Config.AutoSkipLoading == false then return end
    task.spawn(function()
        local sawLoadingGui = false
        local clicksSent = 0
        for _ = 1, 60 do
            local lp = Services.LocalPlayer
            local pgui = lp and lp:FindFirstChild("PlayerGui")
            local loadingGui = pgui and pgui:FindFirstChild("LoadingGui")

            if loadingGui and loadingGui.Enabled then
                sawLoadingGui = true
                clicksSent = clicksSent + 1

                pcall(function()
                    local vim = game:GetService("VirtualInputManager")
                    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 600)
                    local cx, cy = vp.X / 2, vp.Y / 2
                    vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                    task.wait(0.05)
                    vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                end)

                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton1(Vector2.new(400, 300))
                end)

                if clicksSent >= 2 then
                    pcall(function()
                        local rs = Services.ReplicatedStorage
                        local ge = rs and rs:FindFirstChild("GameEvents")
                        local fin = ge and ge:FindFirstChild("Finish_Loading")
                        if fin and fin:IsA("RemoteEvent") then
                            fin:FireServer()
                        end
                    end)
                end
            elseif sawLoadingGui then
                -- LoadingGui was active and is now dismissed
                break
            end
            task.wait(0.5)
        end
    end)
end

function PlayerModule.QueueReExecute()
    pcall(function() Config.Save() end)
    if PlayerModule._queuedReExecute then return end
    local qot = (typeof(queue_on_teleport) == "function" and queue_on_teleport)
        or (typeof(queueonteleport) == "function" and queueonteleport)
        or (syn and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (fluxus and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
    if qot then
        PlayerModule._queuedReExecute = true
        pcall(qot, 'loadstring(game:HttpGet("https://krexel-hub-api.xkrexel.workers.dev/tradeworld"))()')
    end
end

function PlayerModule.InitAutoReExecute()
    if PlayerModule._teleportQueueConn then return end
    local lp = Services.LocalPlayer
    if lp and lp.OnTeleport then
        PlayerModule._teleportQueueConn = Utils.TrackConnection(lp.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Started then
                PlayerModule.QueueReExecute()
            end
        end))
    end
end

--------------------------------------------------------------------------------
-- 1. MOVEMENT & SPEED
--------------------------------------------------------------------------------

function PlayerModule.SetWalkSpeed(speed, enabled)
    Config.WalkSpeed = tonumber(speed) or 32
    if enabled ~= nil then Config.EnableWalkSpeed = enabled end

    pcall(function()
        local hum = Services.GetHumanoid()
        if hum then
            hum.WalkSpeed = Config.EnableWalkSpeed and Config.WalkSpeed or 16
        end
    end)
    PlayerModule.StartMovementLoop()
end

function PlayerModule.SetJumpPower(power, enabled)
    Config.JumpPower = tonumber(power) or 100
    if enabled ~= nil then Config.EnableJumpPower = enabled end

    pcall(function()
        local hum = Services.GetHumanoid()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = Config.EnableJumpPower and Config.JumpPower or 50
        end
    end)
    PlayerModule.StartMovementLoop()
end

function PlayerModule.StartMovementLoop()
    if PlayerModule.WalkSpeedConnection then
        PlayerModule.WalkSpeedConnection:Disconnect()
        PlayerModule.WalkSpeedConnection = nil
    end

    if not Config.EnableWalkSpeed and not Config.EnableJumpPower then
        return
    end

    PlayerModule.WalkSpeedConnection = Services.RunService.Heartbeat:Connect(function()
        if not Config.EnableWalkSpeed and not Config.EnableJumpPower then return end
        local hum = Services.GetHumanoid()
        if hum then
            if Config.EnableWalkSpeed and hum.WalkSpeed ~= Config.WalkSpeed then
                hum.WalkSpeed = Config.WalkSpeed
            end
            if Config.EnableJumpPower and hum.JumpPower ~= Config.JumpPower then
                hum.UseJumpPower = true
                hum.JumpPower = Config.JumpPower
            end
        end
    end)
end

function PlayerModule.SetInfiniteJump(enabled)
    Config.InfiniteJump = enabled

    if PlayerModule.InfJumpConnection then
        PlayerModule.InfJumpConnection:Disconnect()
        PlayerModule.InfJumpConnection = nil
    end

    if enabled then
        PlayerModule.InfJumpConnection = Services.UserInputService.JumpRequest:Connect(function()
            if Config.InfiniteJump then
                pcall(function()
                    local hum = Services.GetHumanoid()
                    if hum then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        end)
    end
end

function PlayerModule.SetAutoJump(enabled, interval)
    Config.AutoJump = (enabled == true)
    if interval then
        Config.AutoJumpInterval = math.max(5, tonumber(interval) or 300)
    end

    Utils.StopThread("GAG_TW_AutoJump_Loop")
    if enabled then
        Utils.SafeThread("GAG_TW_AutoJump_Loop", function()
            local genv = (typeof(getgenv) == "function" and getgenv()) or _G
            while genv._GAG_ActiveThreads and genv._GAG_ActiveThreads["GAG_TW_AutoJump_Loop"] do
                local baseInterval = Config.AutoJumpInterval or 300
                local jitter = math.random(-2, 2)
                local waitSecs = math.max(5, baseInterval + jitter)
                task.wait(waitSecs)
                pcall(function()
                    local hum = Services.GetHumanoid()
                    if hum then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        end)
    end
end

function PlayerModule.SetFly(enabled, speed)
    Config.Fly = enabled
    if speed then Config.FlySpeed = tonumber(speed) or 50 end

    if PlayerModule.FlyConnection then
        PlayerModule.FlyConnection:Disconnect()
        PlayerModule.FlyConnection = nil
    end

    local root = Services.GetHumanoidRootPart()
    local hum = Services.GetHumanoid()

    if PlayerModule.FlyBodyVelocity and PlayerModule.FlyBodyVelocity.Parent then
        PlayerModule.FlyBodyVelocity:Destroy()
        PlayerModule.FlyBodyVelocity = nil
    end
    if PlayerModule.FlyBodyGyro and PlayerModule.FlyBodyGyro.Parent then
        PlayerModule.FlyBodyGyro:Destroy()
        PlayerModule.FlyBodyGyro = nil
    end

    if hum then
        hum.PlatformStand = false
    end

    if not enabled or not root or not hum then return end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "Krexel_Fly_Velocity"
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Parent = root
    PlayerModule.FlyBodyVelocity = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "Krexel_Fly_Gyro"
    bg.CFrame = root.CFrame
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 9e4
    bg.Parent = root
    PlayerModule.FlyBodyGyro = bg

    local uis = Services.UserInputService
    PlayerModule.FlyConnection = Services.RunService.RenderStepped:Connect(function()
        if not Config.Fly or not root or not root.Parent or not hum or hum.Health <= 0 then
            PlayerModule.SetFly(false)
            return
        end

        hum.PlatformStand = true
        local cam = workspace.CurrentCamera
        if not cam then return end

        local moveDir = Vector3.zero

        if uis:IsKeyDown(Enum.KeyCode.W) then
            moveDir = moveDir + cam.CFrame.LookVector
        end
        if uis:IsKeyDown(Enum.KeyCode.S) then
            moveDir = moveDir - cam.CFrame.LookVector
        end
        if uis:IsKeyDown(Enum.KeyCode.A) then
            moveDir = moveDir - cam.CFrame.RightVector
        end
        if uis:IsKeyDown(Enum.KeyCode.D) then
            moveDir = moveDir + cam.CFrame.RightVector
        end
        if uis:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if uis:IsKeyDown(Enum.KeyCode.LeftShift) or uis:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end

        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit * (Config.FlySpeed or 50)
        end

        bv.Velocity = moveDir
        bg.CFrame = cam.CFrame
    end)
end

--------------------------------------------------------------------------------
-- 2. COLLISION & PHYSICS
--------------------------------------------------------------------------------

function PlayerModule.SetNoclip(enabled)
    Config.Noclip = enabled

    if PlayerModule.NoclipConnection then
        PlayerModule.NoclipConnection:Disconnect()
        PlayerModule.NoclipConnection = nil
    end

    if enabled then
        PlayerModule.NoclipConnection = Services.RunService.Stepped:Connect(function()
            if Config.Noclip then
                pcall(function()
                    local char = Services.GetCharacter()
                    if char then
                        for _, part in ipairs(char:GetDescendants()) do
                            if part:IsA("BasePart") and part.CanCollide then
                                part.CanCollide = false
                            end
                        end
                    end
                end)
            end
        end)
    end
end

function PlayerModule.SetLowGravity(enabled)
    Config.LowGravity = enabled
    pcall(function()
        if enabled then
            workspace.Gravity = 45
        else
            workspace.Gravity = PlayerModule.DefaultGravity or 196.2
        end
    end)
end

function PlayerModule.SetAntiSit(enabled)
    Config.AntiSit = enabled
    pcall(function()
        local hum = Services.GetHumanoid()
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not enabled)
            if enabled and hum.Sit then
                hum.Sit = false
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- 3. SAFETY, UTILITIES & OPTIMIZATION
--------------------------------------------------------------------------------

function PlayerModule.InitAntiAFK()
    if PlayerModule.AntiAFKConnection then
        PlayerModule.AntiAFKConnection:Disconnect()
        PlayerModule.AntiAFKConnection = nil
    end

    local lp = Services.LocalPlayer
    if not lp then return end

    PlayerModule.AntiAFKConnection = lp.Idled:Connect(function()
        pcall(function()
            if Services.VirtualUser then
                Services.VirtualUser:CaptureController()
                Services.VirtualUser:ClickButton2(Vector2.new(0, 0))
            end
        end)
    end)
end

function PlayerModule.Set3DRendering(disable)
    Config.Disable3DRendering = disable
    pcall(function()
        local runService = game:GetService("RunService")
        local env = (typeof(getgenv) == "function" and getgenv()) or getfenv()
        local set3d = rawget(env, "set3drendering")
        if typeof(runService.Set3dRenderingEnabled) == "function" then
            runService:Set3dRenderingEnabled(not disable)
        elseif typeof(set3d) == "function" then
            set3d(not disable)
        end
    end)
end

function PlayerModule.SetFPSBooster(enabled)
    Config.FPSBooster = enabled
    pcall(function()
        local lighting = game:GetService("Lighting")
        if enabled then
            lighting.GlobalShadows = false
            lighting.FogEnd = 9e9
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            for _, v in ipairs(Services.Workspace:GetDescendants()) do
                if v:IsA("BasePart") and not v:IsA("MeshPart") then
                    v.Material = Enum.Material.SmoothPlastic
                    v.CastShadow = false
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    v.Transparency = 1
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                    v.Enabled = false
                end
            end
        else
            lighting.GlobalShadows = true
            lighting.FogEnd = 1000
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        end
    end)
end

function PlayerModule.SetSuperPotatoMode(enabled)
    Config.SuperPotatoMode = enabled
    pcall(function()
        local lighting = game:GetService("Lighting")
        local terrain = workspace:FindFirstChildOfClass("Terrain")

        if enabled then
            lighting.GlobalShadows = false
            lighting.FogEnd = 9e9
            lighting.Brightness = 1
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

            if terrain then
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
                pcall(function() terrain.Decoration = false end)
            end

            for _, v in ipairs(lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") or v:IsA("BlurEffect") then
                    v.Enabled = false
                end
            end

            for _, v in ipairs(Services.Workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Material = Enum.Material.SmoothPlastic
                    v.CastShadow = false
                    v.Reflectance = 0
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    v.Transparency = 1
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") then
                    v.Enabled = false
                elseif v:IsA("Explosion") then
                    v.Visible = false
                end
            end
        else
            lighting.GlobalShadows = true
            lighting.FogEnd = 1000
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic

            for _, v in ipairs(lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") or v:IsA("BlurEffect") then
                    v.Enabled = true
                end
            end
        end
    end)
end

function PlayerModule.SetFullBright(enabled)
    Config.FullBright = enabled
    pcall(function()
        local lighting = game:GetService("Lighting")
        if enabled then
            lighting.Brightness = 2
            lighting.ClockTime = 14
            lighting.FogEnd = 9e9
            lighting.GlobalShadows = false
            lighting.Ambient = Color3.fromRGB(180, 180, 180)
            lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
        else
            lighting.Brightness = 1
            lighting.FogEnd = 1000
            lighting.GlobalShadows = true
            lighting.Ambient = Color3.fromRGB(128, 128, 128)
            lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        end
    end)
end

PlayerModule.SetFullbright = PlayerModule.SetFullBright

function PlayerModule.SetFPSCap(cap)
    local num = tonumber(cap) or 165
    Config.TargetFPSCap = num
    pcall(function()
        if typeof(setfpscap) == "function" then
            setfpscap(num)
        end
    end)
end

function PlayerModule.InitPerformance()
    pcall(function()
        if Config.FPSBooster then
            PlayerModule.SetFPSBooster(true)
        end
        if Config.SuperPotatoMode then
            PlayerModule.SetSuperPotatoMode(true)
        end
        if Config.FullBright then
            PlayerModule.SetFullBright(true)
        end
        if Config.Disable3DRendering then
            PlayerModule.Set3DRendering(true)
        end
        if Config.TargetFPSCap and Config.TargetFPSCap ~= 60 then
            PlayerModule.SetFPSCap(Config.TargetFPSCap)
        end
    end)
end

--------------------------------------------------------------------------------
-- 4. SERVER CONTROLS & TELEPORTATION
--------------------------------------------------------------------------------

PlayerModule.IsRejoining = false
PlayerModule.IsHopping = false
PlayerModule.IsManualHop = false
PlayerModule.RetryCount = 0

function PlayerModule.RejoinServer()
    if PlayerModule.IsRejoining then return end
    PlayerModule.IsRejoining = true
    PlayerModule.IsManualHop = false
    PlayerModule.RetryCount = 0
    PlayerModule.QueueReExecute()
    local ok, err = pcall(function()
        local ts = Services.TeleportService
        local placeId = game.PlaceId
        local jobId = game.JobId
        if #Services.Players:GetPlayers() <= 1 or not jobId or jobId == "" then
            ts:Teleport(placeId, Services.LocalPlayer)
        else
            ts:TeleportToPlaceInstance(placeId, jobId, Services.LocalPlayer)
        end
    end)
    if not ok then
        PlayerModule.IsRejoining = false
        warn("[Krexel Hub] Rejoin failed:", err)
    end
    task.delay(8, function()
        PlayerModule.IsRejoining = false
    end)
end

function PlayerModule.CopyJobId()
    local jobId = tostring(game.JobId or "")
    local ok = false
    pcall(function()
        if typeof(setclipboard) == "function" then
            setclipboard(jobId)
            ok = true
        elseif typeof(toclipboard) == "function" then
            toclipboard(jobId)
            ok = true
        end
    end)
    return ok, jobId
end

function PlayerModule.JoinJobId(targetJobId)
    if not targetJobId or targetJobId == "" then
        return false, "Job ID cannot be empty!"
    end
    PlayerModule.IsRejoining = true
    PlayerModule.QueueReExecute()
    targetJobId = tostring(targetJobId):gsub("%s+", "")
    local ok, err = pcall(function()
        local ts = Services.TeleportService
        local placeId = game.PlaceId
        ts:TeleportToPlaceInstance(placeId, targetJobId, Services.LocalPlayer)
    end)
    if not ok then
        PlayerModule.IsRejoining = false
    end
    task.delay(8, function()
        PlayerModule.IsRejoining = false
    end)
    return ok, err
end

--------------------------------------------------------------------------------
-- TELEPORT ERROR DISMISSAL & AUTO-RETRY HANDLER (ERROR CODE 772 / FULL SERVER)
--------------------------------------------------------------------------------

function PlayerModule.DismissTeleportPrompt()
    -- 1. GuiService ClearError (closes modal prompt on client)
    pcall(function()
        local gs = game:GetService("GuiService")
        if gs and typeof(gs.ClearError) == "function" then
            gs:ClearError()
        end
    end)

    -- 2. Click OK Button on RobloxPromptGui in CoreGui
    pcall(function()
        local coreGui = game:GetService("CoreGui")
        local promptGui = coreGui:FindFirstChild("RobloxPromptGui")
        if promptGui then
            local promptOverlay = promptGui:FindFirstChild("promptOverlay")
            if promptOverlay then
                for _, desc in ipairs(promptOverlay:GetDescendants()) do
                    if desc:IsA("TextButton") or desc:IsA("ImageButton") then
                        local name = desc.Name:lower()
                        local text = (desc:IsA("TextButton") and desc.Text:lower()) or ""
                        if name:find("button") or name:find("ok") or name:find("confirm") or text:find("ok") then
                            if typeof(firesignal) == "function" then
                                pcall(function() firesignal(desc.MouseButton1Click) end)
                                pcall(function() firesignal(desc.Activated) end)
                            end
                            if typeof(getconnections) == "function" then
                                pcall(function()
                                    for _, c in ipairs(getconnections(desc.MouseButton1Click)) do c:Fire() end
                                    for _, c in ipairs(getconnections(desc.Activated)) do c:Fire() end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end)

    -- 3. VirtualInputManager KeyCode.Return / Enter key
    pcall(function()
        local vim = game:GetService("VirtualInputManager")
        if vim then
            vim:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
            task.wait(0.05)
            vim:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
        end
    end)
end

function PlayerModule.HandleTeleportFailure(reason, details)
    -- Do NOT auto-hop loop if user clicked Rejoin Server or Join Job ID
    if PlayerModule.IsRejoining then
        PlayerModule.IsRejoining = false
        PlayerModule.DismissTeleportPrompt()
        warn(string.format("[Krexel Hub] Rejoin failed (%s: %s).", tostring(reason), tostring(details)))
        return
    end

    -- If a teleport is already in progress, do NOT treat it as a failure or queue a second hop
    local reasonLower = tostring(reason or ""):lower()
    local detailsLower = tostring(details or ""):lower()
    if reasonLower:find("isteleporting") or detailsLower:find("already in progress") or detailsLower:find("previous teleport") then
        return
    end

    if PlayerModule.LastAttemptedJobId then
        PlayerModule.FailedServers[PlayerModule.LastAttemptedJobId] = true
    end

    PlayerModule.RetryCount = (PlayerModule.RetryCount or 0) + 1
    if PlayerModule.RetryCount > 3 then
        PlayerModule.DismissTeleportPrompt()
        warn("[Krexel Hub] Teleport retry limit reached (3). Stopping auto-retry.")
        return
    end

    warn(string.format("[Krexel Hub] Teleport failed (%s: %s). Auto-retrying hop (%d/3)...", tostring(reason), tostring(details), PlayerModule.RetryCount))

    -- 1. Auto dismiss the Roblox error modal immediately so player screen is not stuck
    PlayerModule.DismissTeleportPrompt()

    -- 2. Unlock BoothModule hopping state if locked
    pcall(function()
        local BoothModule = __require("src.modules.booth")
        if BoothModule then
            BoothModule.IsServerHopping = false
        end
    end)

    -- 3. Notify player
    pcall(function()
        Services.StarterGui:SetCore("SendNotification", {
            Title = "Server Full (Error 772)",
            Text = string.format("Server was full. Retrying hop (%d/3)...", PlayerModule.RetryCount),
            Duration = 3.5
        })
    end)

    -- 4. Debounced auto-retry hop to another candidate
    if not PlayerModule.IsRetryingHop then
        PlayerModule.IsRetryingHop = true
        task.spawn(function()
            task.wait(2.5)
            PlayerModule.DismissTeleportPrompt()
            PlayerModule.ServerHop()
            task.wait(4.0)
            PlayerModule.IsRetryingHop = false
        end)
    end
end

function PlayerModule.InitTeleportFailureHandler()
    if PlayerModule.TeleportInitFailedConn then
        pcall(function() PlayerModule.TeleportInitFailedConn:Disconnect() end)
        PlayerModule.TeleportInitFailedConn = nil
    end

    local ts = Services.TeleportService
    if ts and ts.TeleportInitFailed then
        PlayerModule.TeleportInitFailedConn = ts.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage, targetPlaceId, teleportOptions)
            if player and player ~= Services.LocalPlayer then return end
            PlayerModule.HandleTeleportFailure(tostring(teleportResult), tostring(errorMessage))
        end)
    end

    -- Background Watcher: Checks screen for ErrorPrompt (Error Code 772 / Server is Full)
    Utils.SafeThread("GAG_TW_TeleportErrorWatcher", function()
        task.wait(2.0)
        pcall(function()
            local coreGui = game:GetService("CoreGui")
            local promptGui = coreGui:FindFirstChild("RobloxPromptGui")
            if not promptGui then return end
            local promptOverlay = promptGui:FindFirstChild("promptOverlay")
            if not promptOverlay then return end
            local errorPrompt = promptOverlay:FindFirstChild("ErrorPrompt")
            if errorPrompt and errorPrompt.Visible then
                local fullText = ""
                for _, desc in ipairs(errorPrompt:GetDescendants()) do
                    if desc:IsA("TextLabel") and desc.Text and desc.Text ~= "" then
                        fullText = fullText .. " " .. desc.Text
                    end
                end

                if fullText:find("772") or fullText:lower():find("full") or fullText:find("773") or fullText:lower():find("teleport failed") then
                    PlayerModule.HandleTeleportFailure("ErrorModal772", fullText:sub(1, 80))
                end
            end
        end)
    end)
end

function PlayerModule.ServerHop()
    if PlayerModule.IsHopping then
        return false, "Server hop already in progress"
    end
    PlayerModule.IsHopping = true
    pcall(function()
        local BoothModule = __require("src.modules.booth")
        if BoothModule then BoothModule.IsServerHopping = true end
    end)

    PlayerModule.QueueReExecute()
    local ok, err = pcall(function()
        local http = Services.HttpService
        local ts = Services.TeleportService
        local placeId = game.PlaceId
        local currentJobId = game.JobId
        local minPlayers = tonumber(Config.MinHopPlayers) or 10

        local serversUrl = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Desc&limit=100", tostring(placeId))
        local response = game:HttpGet(serversUrl)
        local data = http:JSONDecode(response)

        if data and data.data then
            local idealCandidates = {}     -- Populated (>= minPlayers) & at least 2 open slots (<= maxPlayers - 2)
            local filledCandidates = {}    -- Populated (>= minPlayers) & at least 1 open slot (< maxPlayers)
            local fallbackCandidates = {}  -- Any server with at least 1 open slot (< maxPlayers)

            for _, server in ipairs(data.data) do
                if type(server) == "table" and server.id ~= currentJobId and not PlayerModule.FailedServers[server.id] and server.playing and server.maxPlayers then
                    local freeSlots = server.maxPlayers - server.playing
                    if freeSlots >= 2 and server.playing >= minPlayers then
                        table.insert(idealCandidates, server)
                    elseif freeSlots >= 1 and server.playing >= minPlayers then
                        table.insert(filledCandidates, server)
                    elseif freeSlots >= 1 then
                        table.insert(fallbackCandidates, server)
                    end
                end
            end

            -- Priority order: Ideal (>= 2 open slots) -> Filled (1 open slot) -> Fallback
            local pool = (#idealCandidates > 0) and idealCandidates or ((#filledCandidates > 0) and filledCandidates or fallbackCandidates)

            -- If all servers in candidate pool previously failed or became full, reset the failed servers blacklist
            if #pool == 0 then
                PlayerModule.FailedServers = {}
                for _, server in ipairs(data.data) do
                    if type(server) == "table" and server.id ~= currentJobId and server.playing and server.maxPlayers then
                        local freeSlots = server.maxPlayers - server.playing
                        if freeSlots >= 1 then
                            table.insert(pool, server)
                        end
                    end
                end
            end

            if #pool > 0 then
                -- Randomly select among the best candidates (top 5) to prevent multiple accounts colliding into the same instance
                local chosen = pool[math.random(1, math.min(5, #pool))]
                PlayerModule.LastAttemptedJobId = chosen.id
                ts:TeleportToPlaceInstance(placeId, chosen.id, Services.LocalPlayer)
                return
            end
        end
        ts:Teleport(placeId, Services.LocalPlayer)
    end)
    if not ok then
        PlayerModule.IsHopping = false
        pcall(function()
            local BoothModule = __require("src.modules.booth")
            if BoothModule then BoothModule.IsServerHopping = false end
        end)
        PlayerModule.HandleTeleportFailure("ScriptError", tostring(err))
    else
        task.delay(10, function()
            PlayerModule.IsHopping = false
            pcall(function()
                local BoothModule = __require("src.modules.booth")
                if BoothModule then BoothModule.IsServerHopping = false end
            end)
        end)
    end
    return ok, err
end

function PlayerModule.ServerHopLowestPlayers(callback)
    local ok, err = pcall(function()
        local http = Services.HttpService
        local ts = Services.TeleportService
        local placeId = game.PlaceId
        local currentJobId = game.JobId

        local serversUrl = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100", tostring(placeId))
        local response = game:HttpGet(serversUrl)
        local data = http:JSONDecode(response)

        if data and data.data then
            local validServers = {}
            for _, server in ipairs(data.data) do
                if type(server) == "table" and server.id ~= currentJobId and not PlayerModule.FailedServers[server.id] and server.playing and server.maxPlayers and server.playing < server.maxPlayers then
                    table.insert(validServers, server)
                end
            end

            if #validServers > 0 then
                table.sort(validServers, function(a, b)
                    return (a.playing or 0) < (b.playing or 0)
                end)

                local chosen = validServers[1]
                if chosen and chosen.id then
                    PlayerModule.LastAttemptedJobId = chosen.id
                    if type(callback) == "function" then
                        pcall(callback, chosen)
                    end
                    ts:TeleportToPlaceInstance(placeId, chosen.id, Services.LocalPlayer)
                    return
                end
            end
        end

        -- Fallback to standard hop
        PlayerModule.ServerHop()
    end)
    if not ok then
        PlayerModule.HandleTeleportFailure("LowestHopError", tostring(err))
    end
    return ok, err
end

function PlayerModule.TeleportToMainServer()
    local ok, err = pcall(function()
        local ts = Services.TeleportService or game:GetService("TeleportService")
        local lp = Services.LocalPlayer or game:GetService("Players").LocalPlayer
        local mainGardenPlaceId = 126884695634066
        ts:Teleport(mainGardenPlaceId, lp)
    end)
    return ok, err
end

function PlayerModule.TeleportToTradeWorld()
    local ok, err = pcall(function()
        local ts = Services.TeleportService or game:GetService("TeleportService")
        local lp = Services.LocalPlayer or game:GetService("Players").LocalPlayer
        local tradeWorldPlaceId = 129954712878723
        ts:Teleport(tradeWorldPlaceId, lp)
    end)
    return ok, err
end

function PlayerModule.CleanUp()
    if PlayerModule.TeleportInitFailedConn then 
        pcall(function() PlayerModule.TeleportInitFailedConn:Disconnect() end)
        PlayerModule.TeleportInitFailedConn = nil 
    end
    Utils.StopThread("GAG_TW_TeleportErrorWatcher")
    Utils.StopThread("GAG_TW_AutoJump_Loop")

    if PlayerModule.AntiAFKConnection then 
        pcall(function() PlayerModule.AntiAFKConnection:Disconnect() end)
        PlayerModule.AntiAFKConnection = nil 
    end
    if PlayerModule.InfJumpConnection then 
        pcall(function() PlayerModule.InfJumpConnection:Disconnect() end)
        PlayerModule.InfJumpConnection = nil 
    end
    if PlayerModule.NoclipConnection then 
        pcall(function() PlayerModule.NoclipConnection:Disconnect() end)
        PlayerModule.NoclipConnection = nil 
    end
    if PlayerModule.FlyConnection then 
        pcall(function() PlayerModule.FlyConnection:Disconnect() end)
        PlayerModule.FlyConnection = nil 
    end
    if PlayerModule.WalkSpeedConnection then 
        pcall(function() PlayerModule.WalkSpeedConnection:Disconnect() end)
        PlayerModule.WalkSpeedConnection = nil 
    end

    if PlayerModule.FlyBodyVelocity and PlayerModule.FlyBodyVelocity.Parent then
        pcall(function() PlayerModule.FlyBodyVelocity:Destroy() end)
        PlayerModule.FlyBodyVelocity = nil
    end
    if PlayerModule.FlyBodyGyro and PlayerModule.FlyBodyGyro.Parent then
        pcall(function() PlayerModule.FlyBodyGyro:Destroy() end)
        PlayerModule.FlyBodyGyro = nil
    end

    pcall(function()
        local hum = Services.GetHumanoid()
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
            hum.PlatformStand = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        end
        workspace.Gravity = PlayerModule.DefaultGravity or 196.2
    end)
end

return PlayerModule

end

-- MODULE: src.modules.booth
__modules["src.modules.booth"] = function()
--[[
    Grow A Garden: Trade World - Module: Booth Management & Automation
    Direct Server Remote Architecture (100% Zero GUI Dependency)
    
    Verified Game Mechanisms:
    - Claim Remote: ReplicatedStorage.GameEvents.TradeEvents.Booths.ClaimBooth:FireServer(boothModel)
    - Unclaim Remote: ReplicatedStorage.GameEvents.TradeEvents.Booths.RemoveBooth:FireServer()
    - Apply Skin Remote: ReplicatedStorage.GameEvents.TradeEvents.Booths.ApplySkin:FireServer(skinName)
    - Equip Skin Remote: ReplicatedStorage.GameEvents.TradeBoothSkinService.Equip:FireServer(skinName)
    - Native Player Booth: TradeBoothController:GetPlayerBoothData(LocalPlayer)
    - Native Teleport: TradeBoothController:TeleportToBooth()
    - Plaza Center: Vector3.new(-9115, 1, -23) / Ring Pivot
--]]

local Services = __require("src.core.services")
local Utils = __require("src.core.utils")
local Config = __require("src.config")
local Webhook = __require("src.core.webhook")

local BoothModule = {}
BoothModule.ClaimedBoothUUID = nil
BoothModule.LastClaimAttempt = 0
BoothModule.StayTimerStart = nil
BoothModule.IsServerHopping = false
BoothModule.OnStayTimerUpdate = nil
BoothModule.LastNotifiedBoothUUID = nil

--------------------------------------------------------------------------------
-- 1. PLAZA GEOMETRY & ZONE DETECTION (ACCURATE COORDINATE RESOLVER)
--------------------------------------------------------------------------------

-- Calculates exact center of Trade World plaza (-9115, 1, -23 or ring pivot)
function BoothModule.GetPlazaCenter()
    local tw = Services.Workspace:FindFirstChild("TradeWorld")
    if tw then
        local ring = tw:FindFirstChild("Ring") or tw:FindFirstChild("PortalPetePlatform")
        if ring then
            local ok, p = pcall(function() return ring:GetPivot().Position end)
            if ok and p then
                return Vector3.new(p.X, 1, p.Z)
            end
        end
    end
    return Vector3.new(-9115, 1, -23)
end

-- Calculates horizontal distance in studs to Plaza Center
function BoothModule.GetDistanceToPlazaCenter(position)
    local center = BoothModule.GetPlazaCenter()
    local pos = position
    if not pos then
        local hrp = Services.GetHumanoidRootPart()
        pos = hrp and hrp.Position or center
    end
    local dist = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(center.X, 0, center.Z)).Magnitude
    return math.floor(dist + 0.5)
end

-- Returns zone name and semantic theme color based on distance to plaza center
function BoothModule.GetBoothLocationZone(dist)
    dist = tonumber(dist) or 0
    if dist < 65 then
        return "Prime Center (Center Plaza)", Color3.fromRGB(52, 211, 153), "Prime Center"
    elseif dist <= 110 then
        return "Inner Plaza (Near Center)", Color3.fromRGB(96, 165, 250), "Inner Plaza"
    elseif dist <= 155 then
        return "Mid Plaza (Moderate Distance)", Color3.fromRGB(251, 191, 36), "Mid Plaza"
    else
        return "Outer Ring (Far from Center)", Color3.fromRGB(244, 63, 94), "Outer Ring"
    end
end

-- Instantly teleports player character to Plaza Center
function BoothModule.TeleportToPlazaCenter()
    local hrp = Services.GetHumanoidRootPart()
    if not hrp then
        return false, "Character HumanoidRootPart not found!"
    end

    local center = BoothModule.GetPlazaCenter()
    local targetPos = Vector3.new(center.X, 3.8, center.Z)
    hrp.CFrame = CFrame.new(targetPos)

    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)

    return true, "Teleported to Plaza Center!"
end

--------------------------------------------------------------------------------
-- 2. LIVE GAME REGISTRY & DATA RESOLVERS (ZERO DUMMY DATA)
--------------------------------------------------------------------------------

-- Fetches live catalog from game's canonical TradeBoothSkinRegistry
function BoothModule.GetSkinRegistry()
    local rep = Services.ReplicatedStorage
    if not rep then return {} end

    local ok, reg = pcall(function()
        local dataFolder = rep:FindFirstChild("Data")
        local mod = dataFolder and dataFolder:FindFirstChild("TradeBoothSkinRegistry")
        if mod and mod:IsA("ModuleScript") then
            return require(mod)
        end
        return nil
    end)
    if ok and type(reg) == "table" then
        return reg
    end
    return {}
end

-- Fetches player's live TradeBoothSkinData from DataService
function BoothModule.GetPlayerSkinData()
    local rep = Services.ReplicatedStorage
    if not rep then return {} end

    local ok, d = pcall(function()
        local modFolder = rep:FindFirstChild("Modules")
        local ds = modFolder and modFolder:FindFirstChild("DataService")
        if ds and ds:IsA("ModuleScript") then
            local dataService = require(ds)
            return dataService:GetData()
        end
        return nil
    end)
    if ok and type(d) == "table" and d.TradeBoothSkinData then
        return d.TradeBoothSkinData
    end
    return {}
end

-- Returns player's owned skin IDs live from DataService
function BoothModule.GetOwnedSkins()
    local skinData = BoothModule.GetPlayerSkinData()
    local owned = {"Default"}
    if skinData and skinData.OwnedSkins then
        for name, val in pairs(skinData.OwnedSkins) do
            if val and (type(val) ~= "number" or val > 0) then
                if not table.find(owned, name) then
                    table.insert(owned, name)
                end
            end
        end
    end
    return owned
end

-- Returns player's currently equipped skin from DataService
function BoothModule.GetCurrentSkin()
    local skinData = BoothModule.GetPlayerSkinData()
    return (skinData and skinData.CurrentSkin) or "Default"
end

-- Resolves live skin metadata (DisplayName, Rarity, Icon, Description)
function BoothModule.GetSkinInfo(skinName)
    local registry = BoothModule.GetSkinRegistry()
    return registry[skinName] or {
        DisplayName = skinName,
        Rarity = "Common",
        Description = ""
    }
end

-- Reads the physical 3D model skin currently rendered inside a booth model
local function getActiveSkinFromModel(boothModel)
    if not boothModel then return "Default" end
    for _, child in ipairs(boothModel:GetChildren()) do
        if child:IsA("Model") and child.Name ~= "DynamicInstances" then
            return child.Name
        end
    end
    return "Default"
end

--------------------------------------------------------------------------------
-- 3. GAME SERVICE & CONTROLLER RESOLVERS
--------------------------------------------------------------------------------

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local function getTradeBoothController()
    local ok, ctrl = pcall(function()
        return require(Services.ReplicatedStorage.Modules.TradeBoothControllers.TradeBoothController)
    end)
    elevateThread()
    return ok and ctrl or nil
end

local function getClaimRemote()
    local rep = Services.ReplicatedStorage
    if not rep then return nil end

    -- 1. Canonical: GameEvents.TradeEvents.Booths.ClaimBooth
    local ok, rem = pcall(function()
        return rep.GameEvents.TradeEvents.Booths.ClaimBooth
    end)
    if ok and rem and (rem:IsA("RemoteEvent") or rem:IsA("RemoteFunction")) then
        return rem
    end

    -- 2. TradeBoothService.ClaimBooth
    local ok2, rem2 = pcall(function()
        return rep.GameEvents.TradeBoothService.ClaimBooth
    end)
    if ok2 and rem2 and (rem2:IsA("RemoteEvent") or rem2:IsA("RemoteFunction")) then
        return rem2
    end

    -- 3. Search under GameEvents
    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        local found = ge:FindFirstChild("ClaimBooth", true)
        if found and (found:IsA("RemoteEvent") or found:IsA("RemoteFunction")) then
            return found
        end
        local foundTrade = ge:FindFirstChild("TradeEvents", true)
        if foundTrade then
            local bFolder = foundTrade:FindFirstChild("Booths", true)
            if bFolder and bFolder:FindFirstChild("ClaimBooth") then
                return bFolder.ClaimBooth
            end
        end
    end

    -- 4. Global fallback search
    local fallback = rep:FindFirstChild("ClaimBooth", true)
    if fallback and (fallback:IsA("RemoteEvent") or fallback:IsA("RemoteFunction")) then
        return fallback
    end

    return nil
end

local function getRemoveBoothRemote()
    local rep = Services.ReplicatedStorage
    if not rep then return nil end

    -- 1. Canonical: GameEvents.TradeEvents.Booths.RemoveBooth
    local ok, rem = pcall(function()
        return rep.GameEvents.TradeEvents.Booths.RemoveBooth
    end)
    if ok and rem and (rem:IsA("RemoteEvent") or rem:IsA("RemoteFunction")) then
        return rem
    end

    -- 2. Search under GameEvents
    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        local found = ge:FindFirstChild("RemoveBooth", true)
        if found and (found:IsA("RemoteEvent") or found:IsA("RemoteFunction")) then
            return found
        end
        local foundUnclaim = ge:FindFirstChild("UnclaimBooth", true)
        if foundUnclaim and (foundUnclaim:IsA("RemoteEvent") or foundUnclaim:IsA("RemoteFunction")) then
            return foundUnclaim
        end
    end

    return rep:FindFirstChild("RemoveBooth", true)
end

-- Resolves all skin applying remotes (ApplySkin & Equip)
local function getSkinRemotes()
    local remotes = {}
    local rep = Services.ReplicatedStorage
    if not rep then return remotes end

    -- 1. GameEvents.TradeEvents.Booths.ApplySkin
    pcall(function()
        local r = rep.GameEvents.TradeEvents.Booths:FindFirstChild("ApplySkin")
        if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
            table.insert(remotes, { remote = r, kind = "ApplySkin" })
        end
    end)

    -- 2. GameEvents.TradeBoothSkinService.Equip
    pcall(function()
        local r = rep.GameEvents.TradeBoothSkinService:FindFirstChild("Equip")
        if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
            table.insert(remotes, { remote = r, kind = "Equip" })
        end
    end)

    -- 3. TradeEvents.Booths (SetSkin / EquipSkin)
    pcall(function()
        local booths = rep.GameEvents.TradeEvents:FindFirstChild("Booths")
        if booths then
            for _, name in ipairs({"ApplySkin", "EquipSkin", "SetSkin", "Equip"}) do
                local r = booths:FindFirstChild(name)
                if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
                    local already = false
                    for _, ex in ipairs(remotes) do
                        if ex.remote == r then already = true break end
                    end
                    if not already then
                        table.insert(remotes, { remote = r, kind = name })
                    end
                end
            end
        end
    end)

    -- 4. Search under GameEvents
    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        for _, name in ipairs({"ApplySkin", "EquipSkin", "TradeBoothSkinService"}) do
            local found = ge:FindFirstChild(name, true)
            if found then
                if found:IsA("RemoteEvent") or found:IsA("RemoteFunction") then
                    local already = false
                    for _, ex in ipairs(remotes) do
                        if ex.remote == found then already = true break end
                    end
                    if not already then
                        table.insert(remotes, { remote = found, kind = name })
                    end
                elseif found:IsA("Folder") or found:IsA("Configuration") then
                    local eq = found:FindFirstChild("Equip") or found:FindFirstChild("ApplySkin")
                    if eq and (eq:IsA("RemoteEvent") or eq:IsA("RemoteFunction")) then
                        local already = false
                        for _, ex in ipairs(remotes) do
                            if ex.remote == eq then already = true break end
                        end
                        if not already then
                            table.insert(remotes, { remote = eq, kind = eq.Name })
                        end
                    end
                end
            end
        end
    end

    return remotes
end

-- Close and suppress any in-game UI popups so player screen stays completely clear
local function suppressGameGuis()
    pcall(function()
        local lp = Services.LocalPlayer
        if not lp then return end
        local pGui = lp:FindFirstChild("PlayerGui")
        if not pGui then return end

        for _, gui in ipairs(pGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                local gName = gui.Name:lower()
                if gName:find("booth") or gName:find("genericconfirmation") or gName:find("skinselector") or gName:find("prompt") then
                    gui.Enabled = false
                end
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- 4. BOOTH DISCOVERY & FILTERING
--------------------------------------------------------------------------------

function BoothModule.GetBoothsFolder()
    local tw = Services.Workspace:FindFirstChild("TradeWorld")
    if tw then
        local booths = tw:FindFirstChild("Booths")
        if booths then return booths end
    end
    return Services.Workspace:FindFirstChild("Booths", true)
end

function BoothModule.GetAllBooths()
    local folder = BoothModule.GetBoothsFolder()
    if not folder then return {} end
    return folder:GetChildren()
end

-- Single-pass booth inspector (reduces GetDescendants overhead by 75%)
local function inspectBooth(booth)
    local claimed = false
    local claimReason = nil
    local claimPrompt = nil
    local signIsUnclaimed = false

    for _, d in ipairs(booth:GetDescendants()) do
        if d:IsA("TextLabel") then
            local txt = d.Text
            if txt then
                if txt:find("'s Booth") then
                    claimed = true
                    claimReason = txt
                elseif txt == "Unclaimed Booth" then
                    signIsUnclaimed = true
                end
            end
        elseif d:IsA("ProximityPrompt") and d.Enabled then
            local act = tostring(d.ActionText or ""):lower()
            if act == "view" or act == "edit" then
                claimed = true
                claimReason = "prompt_" .. act
            elseif act == "claim" and not claimPrompt then
                claimPrompt = d
            end
        end
    end

    return claimed, claimReason, claimPrompt, signIsUnclaimed
end

local function isBoothClaimed(booth)
    local claimed, reason = inspectBooth(booth)
    return claimed, reason
end

-- Strictly returns ONLY truly unclaimed booths in the server
function BoothModule.GetUnclaimedBooths()
    local booths = BoothModule.GetAllBooths()
    local unclaimed = {}

    for _, booth in ipairs(booths) do
        local claimed, _, claimPrompt, signIsUnclaimed = inspectBooth(booth)
        if not claimed then
            if claimPrompt or signIsUnclaimed then
                -- Calculate front-of-booth stand position
                local promptPos = nil
                if claimPrompt and claimPrompt.Parent then
                    if claimPrompt.Parent:IsA("Attachment") then
                        promptPos = claimPrompt.Parent.WorldPosition
                    elseif claimPrompt.Parent:IsA("BasePart") then
                        promptPos = claimPrompt.Parent.Position
                    end
                end

                if not promptPos then
                    local ok, p = pcall(function() return booth:GetPivot().Position end)
                    promptPos = ok and p or Vector3.zero
                end

                local distToCenter = BoothModule.GetDistanceToPlazaCenter(promptPos)
                local zoneName, zoneColor, zoneShort = BoothModule.GetBoothLocationZone(distToCenter)

                table.insert(unclaimed, {
                    model = booth,
                    uuid = booth.Name,
                    prompt = claimPrompt,
                    position = promptPos,
                    distanceToCenter = distToCenter,
                    zone = zoneName,
                    zoneColor = zoneColor,
                    zoneShort = zoneShort
                })
            end
        end
    end

    return unclaimed
end

function BoothModule.GetMyBooth()
    local lp = Services.LocalPlayer
    if not lp then return nil end

    -- 1. Game native check via TradeBoothController:GetPlayerBoothData
    local ctrl = getTradeBoothController()
    if ctrl and typeof(ctrl.GetPlayerBoothData) == "function" then
        local ok, data = pcall(function()
            return ctrl:GetPlayerBoothData(lp)
        end)
        elevateThread()
        if ok and data and data.Booth and tostring(data.Booth) ~= "" then
            local boothsFolder = BoothModule.GetBoothsFolder()
            local bModel = boothsFolder and boothsFolder:FindFirstChild(tostring(data.Booth))
            if bModel then
                BoothModule.ClaimedBoothUUID = bModel.Name
                local pos = bModel:GetPivot().Position
                local dist = BoothModule.GetDistanceToPlazaCenter(pos)
                local zone, zoneCol, zoneShort = BoothModule.GetBoothLocationZone(dist)
                return {
                    model = bModel,
                    uuid = bModel.Name,
                    position = pos,
                    activeSkin = getActiveSkinFromModel(bModel),
                    distanceToCenter = dist,
                    zone = zone,
                    zoneColor = zoneCol,
                    zoneShort = zoneShort
                }
            end
        end
    end

    -- 2. Fallback check by scanning booth sign text for @Username's Booth
    local booths = BoothModule.GetAllBooths()
    local myName = lp.Name:lower()
    local myDisplayName = lp.DisplayName:lower()

    for _, booth in ipairs(booths) do
        for _, desc in ipairs(booth:GetDescendants()) do
            if desc:IsA("TextLabel") and desc.Text and desc.Text ~= "" then
                local txt = desc.Text:lower()
                if (txt:find("@" .. myName, 1, true) or txt:find("@" .. myDisplayName, 1, true)) and txt:find("'s booth", 1, true) then
                    BoothModule.ClaimedBoothUUID = booth.Name
                    local pos = booth:GetPivot().Position
                    local dist = BoothModule.GetDistanceToPlazaCenter(pos)
                    local zone, zoneCol, zoneShort = BoothModule.GetBoothLocationZone(dist)
                    return {
                        model = booth,
                        uuid = booth.Name,
                        position = pos,
                        activeSkin = getActiveSkinFromModel(booth),
                        distanceToCenter = dist,
                        zone = zone,
                        zoneColor = zoneCol,
                        zoneShort = zoneShort
                    }
                end
            end
        end
    end

    return nil
end

function BoothModule.GetServerBoothStats()
    local allBooths = BoothModule.GetAllBooths()
    local unclaimed = BoothModule.GetUnclaimedBooths()
    local myBooth = BoothModule.GetMyBooth()
    local total = #allBooths
    local free = #unclaimed
    local claimed = math.max(0, total - free)

    local plazaDist = 0
    local plazaZone = "Plaza Center"
    local plazaZoneCol = Color3.fromRGB(52, 211, 153)
    local plazaShort = "Center"

    if myBooth and myBooth.position then
        plazaDist = myBooth.distanceToCenter or BoothModule.GetDistanceToPlazaCenter(myBooth.position)
        plazaZone, plazaZoneCol, plazaShort = BoothModule.GetBoothLocationZone(plazaDist)
    else
        local hrp = Services.GetHumanoidRootPart()
        if hrp then
            plazaDist = BoothModule.GetDistanceToPlazaCenter(hrp.Position)
            plazaZone, plazaZoneCol, plazaShort = BoothModule.GetBoothLocationZone(plazaDist)
        end
    end

    return {
        totalBooths = total,
        freeBooths = free,
        claimedBooths = claimed,
        myBooth = myBooth,
        ownedSkins = BoothModule.GetOwnedSkins(),
        currentSkin = BoothModule.GetCurrentSkin(),
        plazaDistance = plazaDist,
        plazaZone = plazaZone,
        plazaZoneColor = plazaZoneCol,
        plazaZoneShort = plazaShort
    }
end

function BoothModule.GetNearestUnclaimedBooth()
    local hrp = Services.GetHumanoidRootPart()
    if not hrp then return nil end

    local charPos = hrp.Position
    local unclaimed = BoothModule.GetUnclaimedBooths()
    if #unclaimed == 0 then return nil end

    local nearest = nil
    local minDistance = math.huge

    for _, item in ipairs(unclaimed) do
        local dist = (charPos - item.position).Magnitude
        if dist < minDistance then
            minDistance = dist
            nearest = item
            nearest.distance = dist
        end
    end

    return nearest
end

--------------------------------------------------------------------------------
-- 5. TELEPORT & DIRECT SERVER REMOTE CLAIMING (100% PURE REMOTE)
--------------------------------------------------------------------------------

--[[
    ClaimNearestBooth:
    - Finds nearest UNCLAIMED booth (strictly verified not owned by any player)
    - Teleports character directly in front of the booth facing it
    - DIRECTLY fires Server Remote: ClaimBooth:FireServer(boothModel)
    - Applies selected booth skin via direct remote: ApplySkin / Equip
    - Zero GUI popups / Zero ProximityPrompt interaction
--]]
function BoothModule.ClaimNearestBooth(customSkinName)
    local hrp = Services.GetHumanoidRootPart()
    if not hrp then
        return false, "Character HumanoidRootPart not found!"
    end

    -- 0. Check minimum server players if AutoServerHop is enabled
    local minPlayers = tonumber(Config.MinHopPlayers) or 10
    if Config.AutoServerHop and minPlayers > 0 then
        local currentCount = #Services.Players:GetPlayers()
        if currentCount < minPlayers then
            return false, string.format("Claim blocked: Server has only %d/%d players. Minimum %d players required!", currentCount, minPlayers, minPlayers)
        end
    end

    -- 1. Check if player already owns a booth
    local existingBooth = BoothModule.GetMyBooth()
    if existingBooth then
        return false, "You already own a booth (" .. tostring(existingBooth.uuid):sub(1, 8) .. "...)"
    end

    -- 2. Find nearest TRULY unclaimed booth
    local nearest = BoothModule.GetNearestUnclaimedBooth()
    if not nearest then
        return false, "No unclaimed booths available in this server!"
    end

    -- 3. Teleport character directly in front of the unclaimed booth
    local targetPos = nearest.position
    local boothCenter = nearest.model:GetPivot().Position
    local standPos = Vector3.new(targetPos.X, 3.8, targetPos.Z)
    local lookCFrame = CFrame.lookAt(standPos, Vector3.new(boothCenter.X, standPos.Y, boothCenter.Z))
    hrp.CFrame = lookCFrame

    -- Reset physics velocities immediately so character stands firmly
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)

    -- 4. PRE-EQUIP SELECTED SKIN ON SERVER FIRST VIA SERVER REMOTES
    local selectedSkin = customSkinName or Config.SelectedBoothSkin or "Default"
    if selectedSkin and selectedSkin ~= "" then
        local skinRemotes = getSkinRemotes()
        for _, entry in ipairs(skinRemotes) do
            local r = entry.remote
            pcall(function()
                if r:IsA("RemoteEvent") then
                    r:FireServer(selectedSkin)
                elseif r:IsA("RemoteFunction") then
                    r:InvokeServer(selectedSkin)
                end
            end)
        end
    end

    -- Yield briefly (0.25s) for server skin preference replication
    task.wait(0.25)

    -- 5. DIRECT SERVER REMOTE CALL (PURE REMOTE - NO GUI)
    local claimRemote = getClaimRemote()
    if not claimRemote then
        return false, "Server remote ClaimBooth not found!"
    end

    -- Server Remote accepts the booth Model Instance directly (fallback to UUID)
    local firedOk = false
    if claimRemote:IsA("RemoteEvent") then
        local ok = pcall(function()
            claimRemote:FireServer(nearest.model)
        end)
        if ok then firedOk = true end

        pcall(function()
            claimRemote:FireServer(nearest.uuid)
        end)
    elseif claimRemote:IsA("RemoteFunction") then
        local ok = pcall(function()
            claimRemote:InvokeServer(nearest.model)
        end)
        if ok then firedOk = true end
    end

    -- Suppress any client GUI modals
    suppressGameGuis()
    task.spawn(function()
        task.wait(0.1)
        suppressGameGuis()
        task.wait(0.3)
        suppressGameGuis()
    end)

    -- Verify on server that booth ownership actually replicated (up to 1.5s)
    local confirmedBooth = nil
    for _ = 1, 6 do
        task.wait(0.25)
        confirmedBooth = BoothModule.GetMyBooth()
        if confirmedBooth then break end
    end

    if not confirmedBooth then
        return false, "Server did not confirm booth claim (retrying...)"
    end

    BoothModule.LastClaimAttempt = os.clock()
    BoothModule.ClaimedBoothUUID = confirmedBooth.uuid

    -- Auto-teleport reinforcement if enabled
    if Config.AutoTeleportToClaimedBooth then
        task.spawn(function()
            task.wait(0.3)
            BoothModule.TeleportToMyBooth()
        end)
    end

    if BoothModule.LastNotifiedBoothUUID ~= confirmedBooth.uuid then
        BoothModule.LastNotifiedBoothUUID = confirmedBooth.uuid
        task.spawn(function()
            local pos = confirmedBooth.position or nearest.position
            local skin = confirmedBooth.activeSkin or selectedSkin
            Webhook.SendBoothClaimNotification(confirmedBooth.uuid, pos, skin)
        end)
    end

    return true, confirmedBooth.uuid
end

function BoothModule.UnclaimBooth()
    local removeRemote = getRemoveBoothRemote()
    if removeRemote then
        pcall(function()
            if removeRemote:IsA("RemoteEvent") then
                removeRemote:FireServer()
            elseif removeRemote:IsA("RemoteFunction") then
                removeRemote:InvokeServer()
            end
        end)
    end

    BoothModule.ClaimedBoothUUID = nil
    BoothModule.LastNotifiedBoothUUID = nil
    suppressGameGuis()
    return true, "Unclaimed current booth via server remote."
end

function BoothModule.TeleportToMyBooth()
    local hrp = Services.GetHumanoidRootPart()
    if not hrp then
        return false, "Character HumanoidRootPart not found!"
    end

    local myBooth = BoothModule.GetMyBooth()
    if not myBooth then
        return false, "You do not own a booth yet! Claim one first."
    end

    -- 1. Try game's native TeleportToBooth function
    local ctrl = getTradeBoothController()
    if ctrl and typeof(ctrl.TeleportToBooth) == "function" then
        local ok = pcall(function()
            ctrl:TeleportToBooth()
        end)
        if ok then
            return true, "Teleported to your claimed booth!"
        end
    end

    -- 2. Fallback teleport in front of booth
    local pos = myBooth.position
    if pos and pos ~= Vector3.zero then
        hrp.CFrame = CFrame.new(pos.X, 3.8, pos.Z)
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        return true, "Teleported to your claimed booth!"
    end

    return false, "Could not resolve booth position."
end

--------------------------------------------------------------------------------
-- 6. SKIN MANAGEMENT VIA DIRECT SERVER REMOTES (APPLY SKIN & EQUIP)
--------------------------------------------------------------------------------

function BoothModule.GetAvailableSkins()
    local registry = BoothModule.GetSkinRegistry()
    local owned = BoothModule.GetOwnedSkins()

    local result = {"Default"}

    -- Add remaining owned skins first
    for _, s in ipairs(owned) do
        if not table.find(result, s) then
            table.insert(result, s)
        end
    end

    -- Collect all other skins from live TradeBoothSkinRegistry (sorted alphabetically)
    local otherKeys = {}
    for k in pairs(registry) do
        if not table.find(result, k) then
            table.insert(otherKeys, k)
        end
    end
    table.sort(otherKeys)

    for _, k in ipairs(otherKeys) do
        table.insert(result, k)
    end

    return result
end

-- Equips skin via both GameEvents.TradeEvents.Booths.ApplySkin and GameEvents.TradeBoothSkinService.Equip
function BoothModule.EquipSkin(skinName)
    if not skinName or skinName == "" then
        skinName = Config.SelectedBoothSkin or "Default"
    end

    local skinRemotes = getSkinRemotes()
    local myBooth = BoothModule.GetMyBooth()

    for _, entry in ipairs(skinRemotes) do
        local r = entry.remote
        if r:IsA("RemoteEvent") then
            -- TradeEvents.Booths.ApplySkin may accept (skinName) or (boothModel, skinName)
            if entry.kind == "ApplySkin" then
                if myBooth and myBooth.model then
                    pcall(function() r:FireServer(myBooth.model, skinName) end)
                end
                pcall(function() r:FireServer(skinName) end)
            else
                pcall(function() r:FireServer(skinName) end)
            end
        elseif r:IsA("RemoteFunction") then
            if entry.kind == "ApplySkin" and myBooth and myBooth.model then
                pcall(function() r:InvokeServer(myBooth.model, skinName) end)
            end
            pcall(function() r:InvokeServer(skinName) end)
        end
    end

    Config.SelectedBoothSkin = skinName
    Config.Save()

    -- If player currently owns a booth in the server, seamlessly refresh it so the 3D model updates
    if myBooth and myBooth.model then
        local removeRemote = getRemoveBoothRemote()
        local claimRemote = getClaimRemote()
        if removeRemote and claimRemote then
            task.spawn(function()
                pcall(function()
                    if removeRemote:IsA("RemoteEvent") then
                        removeRemote:FireServer()
                    elseif removeRemote:IsA("RemoteFunction") then
                        removeRemote:InvokeServer()
                    end
                end)
                task.wait(0.35)
                pcall(function()
                    if claimRemote:IsA("RemoteEvent") then
                        claimRemote:FireServer(myBooth.model)
                    elseif claimRemote:IsA("RemoteFunction") then
                        claimRemote:InvokeServer(myBooth.model)
                    end
                end)
                suppressGameGuis()
            end)
        end
    end

    suppressGameGuis()
    return true, "Equipped booth skin: " .. skinName
end

-- Backward compatibility alias
BoothModule.ApplySkin = BoothModule.EquipSkin

function BoothModule.ResetStayTimer()
    BoothModule.StayTimerStart = tick()
    if BoothModule.OnStayTimerUpdate then
        pcall(function()
            local isActive, hasBooth, rem, elap, totalSec, statusText = BoothModule.GetStayStatus()
            BoothModule.OnStayTimerUpdate(statusText, rem, totalSec)
        end)
    end
end

--------------------------------------------------------------------------------
-- 7. AUTO CLAIM & AUTO TELEPORT BACKGROUND LOOPS
--------------------------------------------------------------------------------

function BoothModule.StartAutoClaimLoop()
    Utils.SafeThread("GAG_TW_AutoClaimBooth", function()
        if not Config.AutoClaimBooth then
            Utils.StopThread("GAG_TW_AutoClaimBooth")
            return
        end

        -- Wait if game LoadingGui is still on screen after server hop/join
        local lp = Services.LocalPlayer
        local pgui = lp and lp:FindFirstChild("PlayerGui")
        local loadingGui = pgui and pgui:FindFirstChild("LoadingGui")
        if loadingGui and loadingGui.Enabled then
            task.wait(0.5)
            return
        end

        local hrp = Services.GetHumanoidRootPart()
        if not hrp then
            task.wait(1)
            return
        end

        if #BoothModule.GetAllBooths() == 0 then
            task.wait(1)
            return
        end

        -- Check minimum server players before auto claiming
        local minPlayers = tonumber(Config.MinHopPlayers) or 10
        if Config.AutoServerHop and minPlayers > 0 then
            local currentCount = #Services.Players:GetPlayers()
            if currentCount < minPlayers then
                task.wait(2)
                return
            end
        end

        -- Check if already owns a booth
        local myBooth = BoothModule.GetMyBooth()
        if myBooth then
            if BoothModule.LastNotifiedBoothUUID ~= myBooth.uuid then
                BoothModule.LastNotifiedBoothUUID = myBooth.uuid
                task.spawn(function()
                    Webhook.SendBoothClaimNotification(myBooth.uuid, myBooth.position, myBooth.activeSkin)
                end)
            end
            task.wait(3)
            return
        end

        -- Teleport & Fire Direct Server Remote to nearest unclaimed booth
        local success, res = BoothModule.ClaimNearestBooth(Config.SelectedBoothSkin)
        if success then
            pcall(function()
                Services.StarterGui:SetCore("SendNotification", {
                    Title = "Krexel Hub",
                    Text = "Claimed nearest unclaimed booth via direct remote: " .. tostring(res):sub(1, 8) .. "!",
                    Duration = 4
                })
            end)
            task.wait(3)
        else
            task.wait(2)
        end
    end)
end

function BoothModule.StopAutoClaimLoop()
    Utils.StopThread("GAG_TW_AutoClaimBooth")
end

function BoothModule.SetAutoClaim(val)
    Config.AutoClaimBooth = (val == true)
    Config.Save()
    if Config.AutoClaimBooth then
        BoothModule.StartAutoClaimLoop()
    else
        BoothModule.StopAutoClaimLoop()
    end
end

-- Auto Teleport to Claimed Booth loop (anchors character in front of owned booth)
function BoothModule.StartAutoTeleportLoop()
    Utils.SafeThread("GAG_TW_AutoTeleportBooth", function()
        if not Config.AutoTeleportToClaimedBooth then
            Utils.StopThread("GAG_TW_AutoTeleportBooth")
            return
        end

        local myBooth = BoothModule.GetMyBooth()
        if myBooth and myBooth.position and myBooth.position ~= Vector3.zero then
            local hrp = Services.GetHumanoidRootPart()
            if hrp then
                local dist = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(myBooth.position.X, 0, myBooth.position.Z)).Magnitude
                if dist > 20 then
                    BoothModule.TeleportToMyBooth()
                end
            end
        end

        task.wait(2.0)
    end)
end

function BoothModule.StopAutoTeleportLoop()
    Utils.StopThread("GAG_TW_AutoTeleportBooth")
end

function BoothModule.SetAutoTeleport(val)
    Config.AutoTeleportToClaimedBooth = (val == true)
    Config.Save()
    if Config.AutoTeleportToClaimedBooth then
        BoothModule.StartAutoTeleportLoop()
        BoothModule.TeleportToMyBooth()
    else
        BoothModule.StopAutoTeleportLoop()
    end
end

--------------------------------------------------------------------------------
-- 8. TIMED BOOTH SERVER HOP ENGINE (AUTO HOP AFTER DURATION OR ON FULL/LOW POP)
--------------------------------------------------------------------------------

function BoothModule.GetStayStatus()
    local durMinutes = tonumber(Config.BoothStayDuration) or 5
    if durMinutes <= 0 then durMinutes = 5 end
    local totalSeconds = math.max(1, math.floor(durMinutes * 60))

    if not Config.AutoServerHop then
        BoothModule.StayTimerStart = nil
        return false, false, 0, 0, totalSeconds, "<font color='#94A3B8'>Auto Server Hop is disabled.</font>", "Disabled"
    end

    local minPlayers = tonumber(Config.MinHopPlayers) or 10
    local currentPlayers = #Services.Players:GetPlayers()

    -- 1. Low Population Check
    if minPlayers > 0 and currentPlayers < minPlayers then
        BoothModule.StayTimerStart = nil
        return true, false, 0, 0, totalSeconds, string.format(
            "<font color='#F43F5E'><b>Low Population (%d/%d Players):</b> Auto-hopping to active server...</font>",
            currentPlayers, minPlayers
        ), "Low Population"
    end

    local myBooth = BoothModule.GetMyBooth()

    -- 2. Plaza Full Check (Player has no booth & zero unclaimed booths exist)
    if not myBooth then
        BoothModule.StayTimerStart = nil
        local stats = BoothModule.GetServerBoothStats()
        if stats.totalBooths > 0 and stats.freeBooths == 0 then
            return true, false, 0, 0, totalSeconds, "<font color='#F43F5E'><b>Plaza Full (0 Free Booths):</b> Auto-hopping to open plaza...</font>", "Plaza Full"
        end
        return true, false, 0, 0, totalSeconds, string.format(
            "<font color='#FBBF24'><b>Waiting for booth:</b> Claim a booth to start stay timer (%d Players).</font>",
            currentPlayers
        ), "Waiting"
    end

    -- 3. Staying with booth timer active
    if not BoothModule.StayTimerStart then
        BoothModule.StayTimerStart = tick()
    end

    local elapsed = tick() - BoothModule.StayTimerStart
    local remaining = math.max(0, totalSeconds - elapsed)

    if remaining <= 0 then
        return true, true, 0, elapsed, totalSeconds, "<font color='#60A5FA'><b>Stay duration reached! Hopping to new server...</b></font>", "Hopping"
    end

    local mins = math.floor(remaining / 60)
    local secs = math.floor(remaining % 60)
    local timeStr = string.format("%02d:%02d", mins, secs)

    return true, true, remaining, elapsed, totalSeconds, string.format(
        "<font color='#34D399'><b>Staying at Booth:</b> Hopping in <font color='#FBBF24'><b>%s</b></font> (Duration: %.1fm | %d Players)</font>",
        timeStr, durMinutes, currentPlayers
    ), timeStr
end

function BoothModule.StartTimedHopLoop()
    local loopStartedAt = os.clock()
    Utils.SafeThread("GAG_TW_TimedBoothServerHop", function()
        if not Config.AutoServerHop then
            BoothModule.StopTimedHopLoop()
            return
        end

        -- Initial grace period (6.0s) on server join / script start to allow players & booths to replicate
        if (os.clock() - loopStartedAt) < 6.0 then
            task.wait(0.5)
            return
        end

        local PlayerModule = __require("src.modules.player")
        if PlayerModule and PlayerModule.IsHopping then
            task.wait(1.0)
            return
        end

        local minPlayers = tonumber(Config.MinHopPlayers) or 10
        local currentPlayers = #Services.Players:GetPlayers()

        -- 1. LOW POPULATION GUARD: If server has fewer players than minPlayers, hop immediately!
        if minPlayers > 0 and currentPlayers < minPlayers then
            if not BoothModule.IsServerHopping then
                BoothModule.IsServerHopping = true
                pcall(function()
                    Services.StarterGui:SetCore("SendNotification", {
                        Title = "Krexel Hub - Low Population",
                        Text = string.format("Server has %d/%d players (below %d min). Auto-hopping to an active server...", currentPlayers, minPlayers, minPlayers),
                        Duration = 4
                    })
                end)
                task.wait(1.0)
                local PlayerModule = __require("src.modules.player")
                PlayerModule.ServerHop()
                task.wait(6.0)
                BoothModule.IsServerHopping = false
            end
            task.wait(2.0)
            return
        end

        -- 2. PLAZA FULL GUARD: If player has no booth and ALL server booths are claimed, hop immediately!
        local myBooth = BoothModule.GetMyBooth()
        if not myBooth then
            local stats = BoothModule.GetServerBoothStats()
            if stats.totalBooths > 0 and stats.freeBooths == 0 then
                if not BoothModule.IsServerHopping then
                    BoothModule.IsServerHopping = true
                    pcall(function()
                        Services.StarterGui:SetCore("SendNotification", {
                            Title = "Krexel Hub - Plaza Full",
                            Text = "All plaza booths are occupied (Plaza Full)! Auto-hopping to find a server with free booths...",
                            Duration = 4
                        })
                    end)
                    task.wait(1.0)
                    local PlayerModule = __require("src.modules.player")
                    PlayerModule.ServerHop()
                    task.wait(6.0)
                    BoothModule.IsServerHopping = false
                end
                task.wait(2.0)
                return
            end
        end

        -- 3. TIMED STAY DURATION
        local isActive, hasBooth, remaining, elapsed, totalSec, statusText = BoothModule.GetStayStatus()

        if BoothModule.OnStayTimerUpdate then
            pcall(function()
                BoothModule.OnStayTimerUpdate(statusText, remaining, totalSec)
            end)
        end

        if isActive and hasBooth and remaining <= 0 and not BoothModule.IsServerHopping then
            BoothModule.IsServerHopping = true
            pcall(function()
                Services.StarterGui:SetCore("SendNotification", {
                    Title = "Krexel Hub - Stay Completed",
                    Text = "Booth stay duration completed! Teleporting to an active Trade World server...",
                    Duration = 5
                })
            end)
            task.wait(1.0)
            local PlayerModule = __require("src.modules.player")
            PlayerModule.ServerHop()
            task.wait(6.0)
            BoothModule.IsServerHopping = false
        end

        task.wait(1.0)
    end)
end

function BoothModule.StopTimedHopLoop()
    Utils.StopThread("GAG_TW_TimedBoothServerHop")
    BoothModule.StayTimerStart = nil
    BoothModule.IsServerHopping = false
end

function BoothModule.SetAutoServerHop(val)
    Config.AutoServerHop = (val == true)
    Config.Save()
    BoothModule.StayTimerStart = nil
    BoothModule.IsServerHopping = false
    if Config.AutoServerHop then
        BoothModule.StartTimedHopLoop()
    else
        BoothModule.StopTimedHopLoop()
    end
end

function BoothModule.CleanUp()
    BoothModule.StopAutoClaimLoop()
    BoothModule.StopAutoTeleportLoop()
    BoothModule.StopTimedHopLoop()
    BoothModule.ClaimedBoothUUID = nil
    BoothModule.StayTimerStart = nil
    BoothModule.IsServerHopping = false
end

return BoothModule

end

-- MODULE: src.modules.listing
__modules["src.modules.listing"] = function()
--[[
    Grow A Garden: Trade World - Module: Pet Listing & Rule Automation
    Direct Server Remote Architecture (100% Zero GUI Dependency)
    
    Verified Game Mechanisms:
    - Create Listing: ReplicatedStorage.GameEvents.TradeEvents.Booths.CreateListing:InvokeServer(itemType, itemId, listingPrice)
    - Remove Listing: ReplicatedStorage.GameEvents.TradeEvents.Booths.RemoveListing:InvokeServer(listingUUID)
    - Active Listings: TradeBoothController:GetPlayerBoothData(LocalPlayer).Listings
    - Inventory Pets: TradeBoothInventoryController:GetItemsByCategory("Pets")
--]]

local Services = __require("src.core.services")
local Utils = __require("src.core.utils")
local Config = __require("src.config")
local BoothModule = __require("src.modules.booth")
local Webhook = __require("src.core.webhook")

local ListingModule = {}
ListingModule.IsProcessing = false
ListingModule.LastListingTime = 0
ListingModule.OnRulesUpdated = nil
ListingModule.OnListingsUpdated = nil

--------------------------------------------------------------------------------
-- GAME SERVICE & REMOTE RESOLVERS
--------------------------------------------------------------------------------

local function getCreateListingRemote()
    local rep = Services.ReplicatedStorage
    if not rep then return nil end

    local ok, rem = pcall(function()
        return rep.GameEvents.TradeEvents.Booths.CreateListing
    end)
    if ok and rem and rem:IsA("RemoteFunction") then
        return rem
    end

    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        local found = ge:FindFirstChild("CreateListing", true)
        if found and found:IsA("RemoteFunction") then
            return found
        end
    end

    return rep:FindFirstChild("CreateListing", true)
end

local function getRemoveListingRemote()
    local rep = Services.ReplicatedStorage
    if not rep then return nil end

    local ok, rem = pcall(function()
        return rep.GameEvents.TradeEvents.Booths.RemoveListing
    end)
    if ok and rem and rem:IsA("RemoteFunction") then
        return rem
    end

    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        local found = ge:FindFirstChild("RemoveListing", true)
        if found and found:IsA("RemoteFunction") then
            return found
        end
    end

    return rep:FindFirstChild("RemoveListing", true)
end

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local function getTradeBoothController()
    local ok, ctrl = pcall(function()
        return require(Services.ReplicatedStorage.Modules.TradeBoothControllers.TradeBoothController)
    end)
    elevateThread()
    return ok and ctrl or nil
end

local function getTradeBoothInventoryController()
    local ok, ctrl = pcall(function()
        return require(Services.ReplicatedStorage.Modules.TradeBoothControllers.TradeBoothInventoryController)
    end)
    elevateThread()
    return ok and ctrl or nil
end

local function getDataService()
    local ok, ds = pcall(function()
        return require(Services.ReplicatedStorage.Modules.DataService)
    end)
    elevateThread()
    return ok and ds or nil
end

--------------------------------------------------------------------------------
-- PET WEIGHT CALCULATOR (AUTHORITATIVE FORMULA FROM GROW A GARDEN)
--------------------------------------------------------------------------------
-- Game Formula: Weight = BaseWeight * (1 + 0.1 * Level)
-- Level 1 (newborn): BaseWeight * 1.1
-- Level 100: BaseWeight * 11.0
-- Rounded to 2 decimal places with math.round
local function calculateGamePetWeight(baseWeight, level)
    local base = tonumber(baseWeight) or 1.0
    local lv = tonumber(level) or 1
    local roundFn = math.round or function(x) return math.floor(x + 0.5) end
    return roundFn((base * (1 + 0.1 * lv)) * 100) / 100
end

ListingModule.CalculateGamePetWeight = calculateGamePetWeight

--------------------------------------------------------------------------------
-- PET FAVORITE RESOLVER (ZERO-RISK FAVORITE SHIELD)
--------------------------------------------------------------------------------
-- Strictly verifies whether a pet is favorited from multiple authoritative sources:
-- 1. PetData.IsFavorite / PetData.Favorite
-- 2. Item.data.IsFavorite
-- 3. Live Tool Attribute 'd' (Native game favorite attribute) / 'Favorite' / 'IsFavorite'
-- 4. DataService PetsData.Favorites / TradeData.TradeLocks
local function isPetFavorited(item, petData, id)
    local cleanUUID = id and tostring(id):gsub("[{}]", ""):lower()

    -- 1. Live Tool Attribute 'd' / 'Favorite' / 'IsFavorite' (Immediate client state)
    local lp = Services.LocalPlayer
    if cleanUUID and cleanUUID ~= "" and lp then
        local bp = lp:FindFirstChild("Backpack")
        local ch = lp.Character

        local checkTool = function(tool)
            if not (tool and tool:IsA("Tool")) then return nil end
            local tUUID = tool:GetAttribute("PET_UUID")
                or tool:GetAttribute("UUID")
                or tool:GetAttribute("c")
            local tClean = tUUID and tostring(tUUID):gsub("[{}]", ""):lower()
            if tClean == cleanUUID then
                local dAttr = tool:GetAttribute("d")
                local favAttr = tool:GetAttribute("Favorite")
                local isFavAttr = tool:GetAttribute("IsFavorite")
                if dAttr ~= nil or favAttr ~= nil or isFavAttr ~= nil then
                    return (dAttr == true or favAttr == true or isFavAttr == true)
                end
            end
            return nil
        end

        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                local res = checkTool(t)
                if res ~= nil then return res end
            end
        end
        if ch then
            for _, t in ipairs(ch:GetChildren()) do
                local res = checkTool(t)
                if res ~= nil then return res end
            end
        end
    end

    -- 2. Live DataService PetInventory.Data (Authoritative server-synced state, avoids stale TradeBoothInventoryController cache)
    local ds = getDataService()
    if ds and typeof(ds.GetData) == "function" and cleanUUID and cleanUUID ~= "" then
        local liveFav = nil
        pcall(function()
            local d = ds:GetData()
            local invData = d and d.PetsData and d.PetsData.PetInventory and d.PetsData.PetInventory.Data
            if type(invData) == "table" then
                for k, entry in pairs(invData) do
                    local kClean = tostring(k):gsub("[{}]", ""):lower()
                    if kClean == cleanUUID and type(entry) == "table" and type(entry.PetData) == "table" then
                        if entry.PetData.IsFavorite ~= nil or entry.PetData.Favorite ~= nil then
                            liveFav = (entry.PetData.IsFavorite == true or entry.PetData.Favorite == true)
                        end
                        break
                    end
                end
            end
            if liveFav == nil and d and d.PetsData and type(d.PetsData.Favorites) == "table" then
                for _, fUUID in pairs(d.PetsData.Favorites) do
                    if tostring(fUUID):gsub("[{}]", ""):lower() == cleanUUID then
                        liveFav = true
                        break
                    end
                end
            end
        end)
        if liveFav ~= nil then
            return liveFav
        end
    end

    -- 3. Fallback to TradeBoothInventoryController cached PetData
    if petData and (petData.IsFavorite == true or petData.Favorite == true) then
        return true
    end
    if item and item.data and (item.data.IsFavorite == true or item.data.Favorite == true) then
        return true
    end

    return false
end

ListingModule.IsPetFavorited = isPetFavorited

--------------------------------------------------------------------------------
-- PET EQUIPPED RESOLVER (EQUIPPED SAFETY SHIELD)
--------------------------------------------------------------------------------
-- Strictly verifies whether a pet is currently equipped on the player:
-- 1. PetData.Equipped == true / item.data.Equipped == true
-- 2. DataService PetsData.EquippedPets list
-- 3. Live Tool active in player's Character model
local function isPetEquipped(item, petData, id)
    if petData and (petData.Equipped == true or petData.IsEquipped == true) then
        return true
    end
    if item and item.data and (item.data.Equipped == true or item.data.IsEquipped == true) then
        return true
    end

    local cleanUUID = id and tostring(id):gsub("[{}]", ""):lower()
    if not cleanUUID or cleanUUID == "" then return false end

    -- 1. Check DataService EquippedPets
    local ds = getDataService()
    if ds and typeof(ds.GetData) == "function" then
        local foundEquipped = false
        pcall(function()
            local d = ds:GetData()
            local eqPets = d and d.PetsData and d.PetsData.EquippedPets
            if type(eqPets) == "table" then
                for k, eqVal in pairs(eqPets) do
                    local eqCleanKey = tostring(k):gsub("[{}]", ""):lower()
                    local eqCleanVal = tostring(eqVal):gsub("[{}]", ""):lower()
                    if eqCleanKey == cleanUUID or eqCleanVal == cleanUUID then
                        foundEquipped = true
                        break
                    end
                end
            end
        end)
        if foundEquipped then
            return true
        end
    end

    -- 2. Check LocalPlayer.Character for active equipped pet tool
    local lp = Services.LocalPlayer
    if lp and lp.Character then
        for _, child in ipairs(lp.Character:GetChildren()) do
            if child:IsA("Tool") then
                local tUUID = child:GetAttribute("PET_UUID") 
                    or child:GetAttribute("UUID") 
                    or child:GetAttribute("c")
                local tClean = tUUID and tostring(tUUID):gsub("[{}]", ""):lower()
                if tClean == cleanUUID then
                    return true
                end
            end
        end
    end

    return false
end

ListingModule.IsPetEquipped = isPetEquipped

--------------------------------------------------------------------------------
-- PET & LISTINGS RESOLVERS (100% LIVE DATA)
--------------------------------------------------------------------------------

-- Returns all active listings on player's booth
function ListingModule.GetActiveListings()
    local lp = Services.LocalPlayer
    if not lp then return {} end

    local listingsMap = {}
    local boothItems = {}

    -- 1. Try native TradeBoothController:GetPlayerBoothData
    local ctrl = getTradeBoothController()
    if ctrl and typeof(ctrl.GetPlayerBoothData) == "function" then
        local ok, bData = pcall(function()
            return ctrl:GetPlayerBoothData(lp)
        end)
        if ok and bData then
            if type(bData.Listings) == "table" then
                listingsMap = bData.Listings
            end
            if type(bData.Items) == "table" then
                boothItems = bData.Items
            end
        end
    end

    -- 2. Fallback check from DataService:GetData().TradeData.Listings
    if next(listingsMap) == nil then
        local ds = getDataService()
        if ds and typeof(ds.GetData) == "function" then
            pcall(function()
                local d = ds:GetData()
                if d and d.TradeData and type(d.TradeData.Listings) == "table" then
                    listingsMap = d.TradeData.Listings
                end
            end)
        end
    end

    local result = {}
    for uuid, entry in pairs(listingsMap) do
        local itemId = entry.ItemId or uuid
        local itemType = entry.ItemType or "Pet"
        local price = tonumber(entry.Price) or 0
        local timeStamp = entry.Time or 0

        -- Resolve item metadata if present in boothItems
        local meta = boothItems[itemId] or {}
        local petData = meta.PetData or {}
        local name = petData.Name or meta.PetType or "Unknown Pet"
        local petType = meta.PetType or "Pet"
        local mutation = Utils.ResolveMutationName(petData.MutationType or meta.MutationType)
        local level = tonumber(petData.Level or petData.Age or meta.Level or meta.Age) or 1
        local rawBase = tonumber(petData.BaseWeight or meta.BaseWeight)
        local rawTotal = tonumber(petData.Weight or meta.Weight or meta.TotalWeight)
        local baseWeight, weight, lv1Weight = Utils.ResolvePetWeights(rawBase, rawTotal, level)

        table.insert(result, {
            listingUUID = tostring(uuid),
            itemId = tostring(itemId),
            itemType = tostring(itemType),
            price = price,
            time = timeStamp,
            name = name,
            petType = petType,
            mutation = mutation,
            level = level,
            baseWeight = baseWeight,
            weight = weight,
            lv1Weight = lv1Weight
        })
    end

    -- Sort by price descending
    table.sort(result, function(a, b)
        return a.price > b.price
    end)

    elevateThread()
    return result
end

-- Returns set of item IDs currently listed
function ListingModule.GetListedItemIdsSet()
    local active = ListingModule.GetActiveListings()
    local set = {}
    for _, l in ipairs(active) do
        set[l.itemId] = true
    end
    return set
end

-- Returns player's pets live from TradeBoothInventoryController
function ListingModule.GetTradeablePets()
    local invCtrl = getTradeBoothInventoryController()
    local rawPets = {}

    if invCtrl and typeof(invCtrl.GetItemsByCategory) == "function" then
        local ok, items = pcall(function()
            return invCtrl:GetItemsByCategory("Pets")
        end)
        if ok and type(items) == "table" then
            rawPets = items
        end
    end

    -- Fallback from DataService if needed
    if #rawPets == 0 then
        local ds = getDataService()
        if ds and typeof(ds.GetData) == "function" then
            pcall(function()
                local d = ds:GetData()
                local pInv = d and d.PetsData and d.PetsData.PetInventory and (d.PetsData.PetInventory.Data or d.PetsData.PetInventory)
                if type(pInv) == "table" then
                    for id, pInfo in pairs(pInv) do
                        table.insert(rawPets, {
                            id = id,
                            type = "Pet",
                            data = pInfo
                        })
                    end
                end
            end)
        end
    end

    -- Resolve trade locks
    local tradeLocks = {}
    local ds = getDataService()
    if ds and typeof(ds.GetData) == "function" then
        pcall(function()
            local d = ds:GetData()
            if d and d.TradeData and d.TradeData.TradeLocks and d.TradeData.TradeLocks.Pet then
                for _, lockedId in ipairs(d.TradeData.TradeLocks.Pet) do
                    tradeLocks[tostring(lockedId)] = true
                end
            end
        end)
    end

    local listedSet = ListingModule.GetListedItemIdsSet()
    local result = {}

    for _, item in ipairs(rawPets) do
        local id = tostring(item.id or (item.data and item.data.UUID) or "")
        local data = item.data or {}
        local petData = data.PetData or {}

        local petType = tostring(data.PetType or "Unknown")
        local customName = tostring(petData.Name or petType)
        local mutation = Utils.ResolveMutationName(petData.MutationType or data.MutationType)
        local level = tonumber(petData.Level or petData.Age or data.Level or data.Age) or 1
        local rawBase = tonumber(petData.BaseWeight or data.BaseWeight)
        local rawTotal = tonumber(petData.Weight or data.Weight or data.TotalWeight)
        local baseWeight, weight, lv1Weight = Utils.ResolvePetWeights(rawBase, rawTotal, level)

        local isFavorite = isPetFavorited(item, petData, id)
        local isEquipped = isPetEquipped(item, petData, id)
        local isLocked = (tradeLocks[id] == true)
        local isListed = (listedSet[id] == true)
        
        -- STRICT SAFETY SHIELD: Neither Favorited nor Equipped pets may ever be marked as canList
        local canList = (not isFavorite) and (not isEquipped) and (not isLocked) and (not isListed)

        table.insert(result, {
            id = id,
            type = "Pet",
            name = customName,
            petType = petType,
            mutation = mutation,
            level = level,
            baseWeight = baseWeight,
            weight = weight,
            lv1Weight = lv1Weight,
            isFavorite = isFavorite,
            isEquipped = isEquipped,
            isLocked = isLocked,
            isListed = isListed,
            canList = canList
        })
    end

    -- Sort: Available first, then by species and weight descending
    table.sort(result, function(a, b)
        if a.canList ~= b.canList then
            return a.canList == true
        end
        if a.petType ~= b.petType then
            return a.petType < b.petType
        end
        return a.weight > b.weight
    end)

    elevateThread()
    return result
end

-- Returns all pet species registered in the game from live PetRegistry (512 pets)
ListingModule._cachedGamePets = nil

function ListingModule.GetAllGamePets()
    if ListingModule._cachedGamePets and #ListingModule._cachedGamePets > 0 then
        return ListingModule._cachedGamePets
    end

    local list = {}
    local set = {}

    -- 1. Query live Data.PetRegistry.PetList (Authoritative game registry containing all 512 pets)
    pcall(function()
        local rep = Services.ReplicatedStorage
        if rep and rep:FindFirstChild("Data") and rep.Data:FindFirstChild("PetRegistry") then
            local petListMod = rep.Data.PetRegistry:FindFirstChild("PetList")
            if petListMod and petListMod:IsA("ModuleScript") then
                local data = require(petListMod)
                if type(data) == "table" then
                    for name in pairs(data) do
                        local sName = tostring(name)
                        if sName ~= "" and sName ~= "All" and not set[sName] then
                            set[sName] = true
                            table.insert(list, sName)
                        end
                    end
                end
            end
        end
    end)

    -- 2. Fallback standard list if game registry was not reachable
    if #list == 0 then
        local standardSpecies = {"Bat", "Bone Dog", "Elephant", "Ostrich", "Seal", "Spider", "Dragon", "Cat", "Dog"}
        for _, s in ipairs(standardSpecies) do
            if not set[s] then
                set[s] = true
                table.insert(list, s)
            end
        end
    end

    table.sort(list)
    ListingModule._cachedGamePets = list
    return list
end

-- Alias for backwards compatibility
function ListingModule.GetPetTypes()
    return ListingModule.GetAllGamePets()
end

--------------------------------------------------------------------------------
-- DIRECT SERVER REMOTE ACTIONS (100% PURE REMOTE - ZERO GUI)
--------------------------------------------------------------------------------

-- List a pet to the player's booth
function ListingModule.CreatePetListing(petUUID, priceInTokens)
    if not petUUID or petUUID == "" then
        return false, "Pet UUID is required!"
    end

    local price = tonumber(priceInTokens)
    if not price or price <= 0 then
        return false, "Invalid price! Price must be at least 1 Token."
    end
    price = math.floor(price)

    -- STRICT BOOTH OWNERSHIP GUARD
    local myBooth = BoothModule.GetMyBooth()
    if not myBooth then
        return false, "You must claim a booth first before listing items!"
    end

    -- Ensure player is at their claimed booth so server accepts CreateListing
    if myBooth.position then
        local hrp = Services.GetHumanoidRootPart()
        if hrp then
            local dist = (hrp.Position - myBooth.position).Magnitude
            if dist > 18 then
                BoothModule.TeleportToMyBooth()
                task.wait(0.35)
            end
        end
    end

    -- STRICT FAVORITE & EQUIPPED SHIELD: Refuse to list if pet is favorited or equipped
    local cleanTargetUUID = tostring(petUUID):gsub("[{}]", ""):lower()
    local pets = ListingModule.GetTradeablePets()
    local targetPet = nil
    for _, p in ipairs(pets) do
        local pClean = tostring(p.id):gsub("[{}]", ""):lower()
        if pClean == cleanTargetUUID then
            targetPet = p
            if p.isFavorite then
                return false, "Listing blocked: Pet '" .. tostring(p.name) .. "' is Favorited! (Safety Shield)"
            end
            if p.isEquipped then
                return false, "Listing blocked: Pet '" .. tostring(p.name) .. "' is Equipped! Please unequip first."
            end
            if p.isLocked then
                return false, "Listing blocked: Pet '" .. tostring(p.name) .. "' is trade-locked!"
            end
            if p.isListed then
                return false, "Listing blocked: Pet '" .. tostring(p.name) .. "' is already listed in booth!"
            end
            break
        end
    end

    local remote = getCreateListingRemote()
    if not remote then
        return false, "CreateListing remote function not found!"
    end

    -- SERVER COOLDOWN ENFORCEMENT (Configurable 3.0s to 10.0s throttle between listings)
    local minDelay = math.clamp(tonumber(Config.ListingDelay) or 5.5, 3.0, 10.0)
    local now = os.clock()
    local elapsed = now - (ListingModule.LastListingTime or 0)
    if elapsed < minDelay then
        task.wait(minDelay - elapsed)
    end

    local ok, res = pcall(function()
        return remote:InvokeServer("Pet", petUUID, price)
    end)

    ListingModule.LastListingTime = os.clock()

    if ok and res == true then
        if typeof(ListingModule.OnListingsUpdated) == "function" then
            pcall(ListingModule.OnListingsUpdated)
        end
        pcall(function()
            Webhook.SendListingNotification(
                targetPet and targetPet.name or "Pet",
                targetPet and targetPet.petType or "Pet",
                targetPet and targetPet.weight or 0,
                price,
                targetPet and targetPet.baseWeight or nil,
                targetPet and targetPet.level or 1,
                targetPet and targetPet.mutation or "Normal"
            )
        end)
        return true, "Successfully listed pet for " .. tostring(price) .. " Tokens!"
    else
        return false, "Server rejected listing. Server requires cooldown between listings or pet is unavailable."
    end
end

-- Cancel / Remove an active listing from the booth
function ListingModule.RemoveListing(listingUUID)
    if not listingUUID or listingUUID == "" then
        return false, "Listing UUID is required!"
    end

    local remote = getRemoveListingRemote()
    if not remote then
        return false, "RemoveListing remote function not found!"
    end

    local ok, res = pcall(function()
        return remote:InvokeServer(listingUUID)
    end)

    if ok and res == true then
        if typeof(ListingModule.OnListingsUpdated) == "function" then
            pcall(ListingModule.OnListingsUpdated)
        end
        return true, "Successfully removed listing."
    else
        return false, "Server failed to remove listing."
    end
end

-- Cancel all active listings on player's booth
function ListingModule.RemoveAllListings()
    local active = ListingModule.GetActiveListings()
    if #active == 0 then
        return true, "No active listings to remove."
    end

    local remote = getRemoveListingRemote()
    if not remote then
        return false, "RemoveListing remote function not found!"
    end

    local count = 0
    for _, l in ipairs(active) do
        pcall(function()
            remote:InvokeServer(l.listingUUID)
        end)
        count = count + 1
        task.wait(0.35)
    end

    if typeof(ListingModule.OnListingsUpdated) == "function" then
        pcall(ListingModule.OnListingsUpdated)
    end

    return true, "Removed " .. count .. " listings from your booth."
end

ListingModule.CancelAllListings = ListingModule.RemoveAllListings

--------------------------------------------------------------------------------
-- MULTI-CRITERIA RULE MANAGEMENT
--------------------------------------------------------------------------------

function ListingModule.GetRules()
    if type(Config.ListingRules) ~= "table" then
        Config.ListingRules = {}
    end
    return Config.ListingRules
end

function ListingModule.AddRule(petTypesInput, mutationsInput, minWeight, maxWeight, minLevel, maxLevel, price)
    local rules = ListingModule.GetRules()

    local targetSpecies = Utils.NormalizeMultiSelection(petTypesInput)
    local targetMutations = Utils.NormalizeMultiSelection(mutationsInput)

    local round2 = function(x) return math.floor((tonumber(x) or 0) * 100 + 0.5) / 100 end
    local minW = math.max(0, round2(minWeight))
    local maxW = tonumber(maxWeight) or 0
    if maxW <= 0 then
        maxW = 0 -- 0 means No Max
    else
        maxW = round2(maxW)
        if minW > maxW then
            minW, maxW = maxW, minW
        end
    end

    local minLv = math.max(0, math.floor(tonumber(minLevel) or 0))
    local maxLv = math.max(0, math.floor(tonumber(maxLevel) or 0))
    if maxLv > 0 and minLv > maxLv then
        minLv, maxLv = maxLv, minLv
    end

    local pPrice = math.max(1, math.floor(tonumber(price) or 100))

    local ruleId = "rule_" .. tostring(os.clock()):gsub("%.", "") .. "_" .. tostring(#rules + 1)
    local newRule = {
        id = ruleId,
        petTypes = targetSpecies,
        mutations = targetMutations,
        minWeight = minW,
        maxWeight = maxW,
        minLevel = minLv,
        maxLevel = maxLv,
        price = pPrice,
        createdAt = os.time()
    }

    table.insert(rules, newRule)
    Config.Save()

    if typeof(ListingModule.OnRulesUpdated) == "function" then
        pcall(ListingModule.OnRulesUpdated)
    end

    return true, newRule
end

function ListingModule.RemoveRule(target)
    local rules = ListingModule.GetRules()
    local idx = tonumber(target)

    if not idx and type(target) == "string" then
        idx = tonumber(target:match("^%[(%d+)%]"))
    end

    if idx and rules[idx] then
        local removed = rules[idx]
        table.remove(rules, idx)
        Config.Save()
        if typeof(ListingModule.OnRulesUpdated) == "function" then
            pcall(ListingModule.OnRulesUpdated)
        end
        local spStr = type(removed.petTypes) == "table" and (#removed.petTypes > 0 and table.concat(removed.petTypes, ", ") or "Any") or tostring(removed.petType or "Any")
        return true, string.format("Rule [%d] (%s) removed.", idx, spStr)
    end

    for i, r in ipairs(rules) do
        if r.id == target or tostring(r.id):lower() == tostring(target):lower() then
            table.remove(rules, i)
            Config.Save()
            if typeof(ListingModule.OnRulesUpdated) == "function" then
                pcall(ListingModule.OnRulesUpdated)
            end
            return true, string.format("Rule [%d] removed.", i)
        end
    end

    return false, "Rule not found."
end

function ListingModule.ClearRules()
    Config.ListingRules = {}
    Config.Save()
    if typeof(ListingModule.OnRulesUpdated) == "function" then
        pcall(ListingModule.OnRulesUpdated)
    end
    return true, "All rules cleared."
end

--------------------------------------------------------------------------------
-- AUTO-LISTING CRITERIA MATCHING ENGINE & LOOP
--------------------------------------------------------------------------------

-- Checks if pet matches species, mutation, weight & level criteria
local function doesPetMatchCriteria(pet, rule)
    return Utils.MatchesPetCriteria(pet, rule)
end

ListingModule.DoesPetMatchCriteria = doesPetMatchCriteria

-- Checks if a pet matches a specific rule (including Safety Shield)
local function doesPetMatchRule(pet, rule)
    -- STRICT SAFETY SHIELD: Favorited or Equipped pets are 100% immune
    if not pet or not pet.canList or pet.isFavorite == true or pet.isEquipped == true or pet.isLocked == true then
        return false
    end
    return doesPetMatchCriteria(pet, rule)
end

-- Processes one batch of auto-listing against active rules
function ListingModule.ProcessAutoListing()
    if ListingModule.IsProcessing then return end

    local rules = ListingModule.GetRules()
    if #rules == 0 then return end

    -- Verify booth ownership first
    local myBooth = BoothModule.GetMyBooth()
    if not myBooth then
        -- Booth is not claimed, skip listing attempt safely
        return
    end

    -- Ensure player is at their claimed booth so server accepts CreateListing
    if myBooth.position then
        local hrp = Services.GetHumanoidRootPart()
        if hrp then
            local dist = (hrp.Position - myBooth.position).Magnitude
            if dist > 18 then
                BoothModule.TeleportToMyBooth()
                task.wait(0.35)
            end
        end
    end

    ListingModule.IsProcessing = true

    local pets = ListingModule.GetTradeablePets()
    local listedSet = ListingModule.GetListedItemIdsSet()

    for _, pet in ipairs(pets) do
        -- Silently ignore favorited, equipped, locked, or already listed pets (No scans, no notifications)
        if not pet.canList or pet.isFavorite or pet.isEquipped or pet.isLocked or listedSet[pet.id] then
            continue
        end

        -- Re-verify booth ownership mid-batch
        if not BoothModule.GetMyBooth() then
            break
        end

        for _, rule in ipairs(rules) do
            if doesPetMatchRule(pet, rule) then
                local success, msg = ListingModule.CreatePetListing(pet.id, rule.price)
                local currentDelay = math.clamp(tonumber(Config.ListingDelay) or 5.5, 3.0, 10.0)

                if success then
                    listedSet[pet.id] = true
                    pcall(function()
                        Services.StarterGui:SetCore("SendNotification", {
                            Title = "Krexel Hub - Auto Listed",
                            Text = string.format("Listed %s (%.2f kg) for %d Tokens! (Throttle: %.1fs)", pet.name, pet.weight, rule.price, currentDelay),
                            Duration = 4
                        })
                    end)
                    task.wait(currentDelay) -- Respect safe cooldown before evaluating next pet
                else
                    task.wait(2.5) -- Avoid fast retries on server rejection
                end
                break -- Move to next pet once matched
            end
        end
    end

    ListingModule.IsProcessing = false
end

function ListingModule.StartAutoListingLoop()
    ListingModule.IsProcessing = false
    Utils.SafeThread("GAG_TW_AutoListPets", function()
        if not Config.AutoListPets then
            Utils.StopThread("GAG_TW_AutoListPets")
            return
        end

        local lp = Services.LocalPlayer
        local pgui = lp and lp:FindFirstChild("PlayerGui")
        local loadingGui = pgui and pgui:FindFirstChild("LoadingGui")
        if loadingGui and loadingGui.Enabled then
            task.wait(0.5)
            return
        end

        local ok, err = pcall(function()
            ListingModule.ProcessAutoListing()
        end)
        ListingModule.IsProcessing = false
        if not ok then
            warn("[ListingModule] ProcessAutoListing error:", err)
        end

        task.wait(4.0)
    end)
end

function ListingModule.StopAutoListingLoop()
    Utils.StopThread("GAG_TW_AutoListPets")
    ListingModule.IsProcessing = false
end

function ListingModule.SetAutoListing(enabled)
    Config.AutoListPets = (enabled == true)
    Config.Save()

    if Config.AutoListPets then
        ListingModule.StartAutoListingLoop()
    else
        ListingModule.StopAutoListingLoop()
    end
end

function ListingModule.CleanUp()
    ListingModule.StopAutoListingLoop()
end

return ListingModule

end

-- MODULE: src.modules.snipe
__modules["src.modules.snipe"] = function()
--[[
    Grow A Garden: Trade World - Module: Pet Snipe & Auto-Buy Automation
    Direct Server Remote Architecture (100% Pure Remote - Zero GUI Dependency)

    Verified Game Mechanisms:
    - Remote: ReplicatedStorage.GameEvents.TradeEvents.Booths.BuyListing:InvokeServer(listingOwner, listingUUID)
    - Booth Listings: TradeBoothController:GetPlayerBoothData(player)
    - Tokens Balance: DataService:GetData().TradeData.Tokens
--]]

local Services = __require("src.core.services")
local Utils = __require("src.core.utils")
local Config = __require("src.config")
local ListingModule = __require("src.modules.listing")
local Webhook = __require("src.core.webhook")

local SnipeModule = {}
SnipeModule.IsProcessing = false
SnipeModule.LastScanTime = 0
SnipeModule.LastBoughtListingUUID = nil
SnipeModule.LastScanResults = {}
SnipeModule.LastTotalListings = 0
SnipeModule.MatchingCount = 0
SnipeModule.History = {}
SnipeModule.TotalSniped = 0
SnipeModule.TotalTokensSpent = 0
SnipeModule.EmptySweepsCount = 0
SnipeModule.OnRulesUpdated = nil
SnipeModule.OnScanUpdated = nil
SnipeModule.OnHistoryUpdated = nil

--------------------------------------------------------------------------------
-- THREAD PRIVILEGE & ELEVATION GUARD
--------------------------------------------------------------------------------

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

--------------------------------------------------------------------------------
-- GAME SERVICE & REMOTE RESOLVERS
--------------------------------------------------------------------------------

local function getBuyListingRemote()
    local rep = Services.ReplicatedStorage
    if not rep then return nil end

    local ok, rem = pcall(function()
        return rep.GameEvents.TradeEvents.Booths.BuyListing
    end)
    if ok and rem and rem:IsA("RemoteFunction") then
        return rem
    end

    local ge = rep:FindFirstChild("GameEvents")
    if ge then
        local found = ge:FindFirstChild("BuyListing", true)
        if found and found:IsA("RemoteFunction") then
            return found
        end
    end

    return rep:FindFirstChild("BuyListing", true)
end

local function getTradeBoothController()
    local ok, ctrl = pcall(function()
        return require(Services.ReplicatedStorage.Modules.TradeBoothControllers.TradeBoothController)
    end)
    elevateThread()
    return ok and ctrl or nil
end

local function getDataService()
    local ok, ds = pcall(function()
        return require(Services.ReplicatedStorage.Modules.DataService)
    end)
    elevateThread()
    return ok and ds or nil
end

--------------------------------------------------------------------------------
-- PLAYER TOKENS RESOLVER
--------------------------------------------------------------------------------

function SnipeModule.GetPlayerTokens()
    local ds = getDataService()
    if ds and typeof(ds.GetData) == "function" then
        local ok, data = pcall(function()
            return ds:GetData()
        end)
        if ok and data and data.TradeData and data.TradeData.Tokens ~= nil then
            return tonumber(data.TradeData.Tokens) or 0
        end
    end

    local lp = Services.LocalPlayer
    if lp then
        local pgui = lp:FindFirstChild("PlayerGui")
        local cur = pgui and pgui:FindFirstChild("CurrencyUI")
        local tokLabel = cur and cur:FindFirstChild("CurrencyHolder")
            and cur.CurrencyHolder:FindFirstChild("TradeTokens")
            and cur.CurrencyHolder.TradeTokens:FindFirstChild("TextLabel1")
        if tokLabel and tokLabel.Text ~= "" then
            local clean = tokLabel.Text:gsub("%D", "")
            local num = tonumber(clean)
            if num then return num end
        end
    end

    return 0
end

--------------------------------------------------------------------------------
-- STATS & METRICS RESOLVER
--------------------------------------------------------------------------------

function SnipeModule.GetStats()
    local sniped = tonumber(Config.TotalSniped) or SnipeModule.TotalSniped or 0
    local spent = tonumber(Config.TotalSnipeTokensSpent) or SnipeModule.TotalTokensSpent or 0
    if sniped == 0 and #SnipeModule.History > 0 then
        for _, h in ipairs(SnipeModule.History) do
            if h.success then
                sniped = sniped + 1
                spent = spent + (tonumber(h.price) or 0)
            end
        end
    end
    return sniped, spent
end

--------------------------------------------------------------------------------
-- PET WEIGHT CALCULATOR (AUTHORITATIVE GROW A GARDEN FORMULA)
--------------------------------------------------------------------------------

local function calculateGamePetWeight(baseWeight, level)
    local base = tonumber(baseWeight) or 1.0
    local lv = tonumber(level) or 1
    local roundFn = math.round or function(x) return math.floor(x + 0.5) end
    return roundFn((base * (1 + 0.1 * lv)) * 100) / 100
end

SnipeModule.CalculateGamePetWeight = calculateGamePetWeight

--------------------------------------------------------------------------------
-- TOTAL AVAILABLE LISTINGS RESOLVER
--------------------------------------------------------------------------------

function SnipeModule.GetTotalAvailableListings()
    elevateThread()
    local ctrl = getTradeBoothController()
    if not ctrl or typeof(ctrl.GetPlayerBoothData) ~= "function" then
        return SnipeModule.LastTotalListings or 0
    end

    local players = Services.Players:GetPlayers()
    local localPlayer = Services.LocalPlayer
    local totalCount = 0

    for _, plr in ipairs(players) do
        if plr ~= localPlayer then
            local ok, bData = pcall(function()
                return ctrl:GetPlayerBoothData(plr)
            end)
            if ok and bData and type(bData.Listings) == "table" then
                for _, entry in pairs(bData.Listings) do
                    local itemType = tostring(entry.ItemType or "Pet")
                    if itemType:lower() == "pet" then
                        totalCount = totalCount + 1
                    end
                end
            end
        end
    end

    SnipeModule.LastTotalListings = totalCount
    elevateThread()
    return totalCount
end

--------------------------------------------------------------------------------
-- SERVER-WIDE BOOTH SCANNER (100% LIVE DATA)
--------------------------------------------------------------------------------

function SnipeModule.GetAllServerPetListings()
    elevateThread()
    local ctrl = getTradeBoothController()
    if not ctrl or typeof(ctrl.GetPlayerBoothData) ~= "function" then
        return {}
    end

    local players = Services.Players:GetPlayers()
    local localPlayer = Services.LocalPlayer
    local petListings = {}

    for _, plr in ipairs(players) do
        if plr ~= localPlayer then
            local ok, bData = pcall(function()
                return ctrl:GetPlayerBoothData(plr)
            end)

            if ok and bData and type(bData.Listings) == "table" then
                local boothItems = (type(bData.Items) == "table") and bData.Items or {}
                for uuid, entry in pairs(bData.Listings) do
                    local itemType = tostring(entry.ItemType or "Pet")
                    if itemType:lower() == "pet" then
                        local itemId = entry.ItemId or uuid
                        local price = tonumber(entry.Price) or 0
                        local timeStamp = entry.Time or 0

                        local meta = boothItems[itemId] or {}
                        local petData = meta.PetData or {}
                        local petType = tostring(meta.PetType or petData.PetType or "Unknown")
                        local name = tostring(petData.Name or petType)
                        local mutation = Utils.ResolveMutationName(petData.MutationType or meta.MutationType)
                        local level = tonumber(petData.Level or petData.Age) or 1
                        local rawBase = tonumber(petData.BaseWeight or meta.BaseWeight)
                        local rawTotal = tonumber(petData.Weight or meta.Weight or meta.TotalWeight)
                        local baseWeight, weight, lv1Weight = Utils.ResolvePetWeights(rawBase, rawTotal, level)

                        table.insert(petListings, {
                            listingUUID = tostring(uuid),
                            itemId = tostring(itemId),
                            seller = plr,
                            sellerName = plr.Name,
                            sellerDisplayName = plr.DisplayName or plr.Name,
                            sellerUserId = plr.UserId,
                            price = price,
                            time = timeStamp,
                            petType = petType,
                            name = name,
                            mutation = mutation,
                            level = level,
                            baseWeight = baseWeight,
                            weight = weight,
                            lv1Weight = lv1Weight,
                            boothUUID = bData.BoothUUID
                        })
                    end
                end
            end
        end
    end

    SnipeModule.LastTotalListings = #petListings

    table.sort(petListings, function(a, b)
        if a.price ~= b.price then
            return a.price < b.price
        end
        return a.weight > b.weight
    end)

    return petListings
end

--------------------------------------------------------------------------------
-- MULTI-CRITERIA RULE MANAGEMENT
--------------------------------------------------------------------------------

function SnipeModule.GetRules()
    if type(Config.SnipeRules) ~= "table" then
        Config.SnipeRules = {}
    end
    return Config.SnipeRules
end

function SnipeModule.AddRule(petTypesInput, mutationsInput, minWeight, maxWeight, minLevel, maxLevel, maxPrice)
    local rules = SnipeModule.GetRules()

    local targetSpecies = Utils.NormalizeMultiSelection(petTypesInput)
    local targetMutations = Utils.NormalizeMultiSelection(mutationsInput)

    local round2 = function(x) return math.floor((tonumber(x) or 0) * 100 + 0.5) / 100 end
    local minW = math.max(0, round2(minWeight))
    local maxW = tonumber(maxWeight) or 0
    if maxW <= 0 then
        maxW = 0 -- 0 means No Max
    else
        maxW = round2(maxW)
        if minW > maxW then
            minW, maxW = maxW, minW
        end
    end

    local minLv = math.max(0, math.floor(tonumber(minLevel) or 0))
    local maxLv = math.max(0, math.floor(tonumber(maxLevel) or 0))
    if maxLv > 0 and minLv > maxLv then
        minLv, maxLv = maxLv, minLv
    end

    local maxP = math.max(1, math.floor(tonumber(maxPrice) or 2500))

    local ruleId = "snipe_rule_" .. tostring(os.clock()):gsub("%.", "") .. "_" .. tostring(#rules + 1)
    local newRule = {
        id = ruleId,
        petTypes = targetSpecies,
        mutations = targetMutations,
        minWeight = minW,
        maxWeight = maxW,
        minLevel = minLv,
        maxLevel = maxLv,
        maxPrice = maxP,
        createdAt = os.time()
    }

    table.insert(rules, newRule)
    Config.Save()

    if typeof(SnipeModule.OnRulesUpdated) == "function" then
        pcall(SnipeModule.OnRulesUpdated)
    end

    return true, newRule
end

function SnipeModule.RemoveRule(target)
    local rules = SnipeModule.GetRules()
    local idx = tonumber(target)

    if not idx and type(target) == "string" then
        idx = tonumber(target:match("^%[(%d+)%]"))
    end

    if idx and rules[idx] then
        local removed = rules[idx]
        table.remove(rules, idx)
        Config.Save()
        if typeof(SnipeModule.OnRulesUpdated) == "function" then
            pcall(SnipeModule.OnRulesUpdated)
        end
        local spStr = type(removed.petTypes) == "table" and table.concat(removed.petTypes, ", ") or tostring(removed.petType or "Rule")
        return true, string.format("Snipe Rule [%d] (%s) removed.", idx, spStr)
    end

    for i, r in ipairs(rules) do
        if r.id == target or tostring(r.id):lower() == tostring(target):lower() then
            table.remove(rules, i)
            Config.Save()
            if typeof(SnipeModule.OnRulesUpdated) == "function" then
                pcall(SnipeModule.OnRulesUpdated)
            end
            return true, string.format("Snipe Rule [%d] removed.", i)
        end
    end

    return false, "Snipe Rule not found."
end

function SnipeModule.ClearRules()
    Config.SnipeRules = {}
    Config.Save()
    if typeof(SnipeModule.OnRulesUpdated) == "function" then
        pcall(SnipeModule.OnRulesUpdated)
    end
    return true, "All snipe rules cleared."
end

--------------------------------------------------------------------------------
-- CRITERIA MATCHING ENGINE
--------------------------------------------------------------------------------

function SnipeModule.DoesListingMatchRule(listing, rule)
    local matched, checkWeight = Utils.MatchesPetCriteria(listing, rule)
    if not matched then
        return false
    end

    -- Price check (listing.price <= rule.maxPrice)
    local maxP = tonumber(rule.maxPrice) or 999999999
    if (listing.price or 0) > maxP then
        return false
    end

    return true, checkWeight
end

function SnipeModule.FindMatchingListings()
    local rules = SnipeModule.GetRules()
    if #rules == 0 then
        return {}
    end

    local allListings = SnipeModule.GetAllServerPetListings()
    local matched = {}

    for _, listing in ipairs(allListings) do
        for _, rule in ipairs(rules) do
            if SnipeModule.DoesListingMatchRule(listing, rule) then
                table.insert(matched, {
                    listing = listing,
                    rule = rule
                })
                break
            end
        end
    end

    return matched
end

--------------------------------------------------------------------------------
-- DIRECT SERVER REMOTE BUYING (100% PURE REMOTE)
--------------------------------------------------------------------------------

function SnipeModule.BuyListing(listing, bypassSafety)
    elevateThread()
    if not listing then
        return false, "Listing data is required!"
    end

    local remote = getBuyListingRemote()
    if not remote then
        return false, "BuyListing remote function not found!"
    end

    local seller = listing.seller
    if not seller or not seller.Parent then
        return false, "Seller player is no longer in this server!"
    end

    local price = tonumber(listing.price) or 0
    local currentTokens = SnipeModule.GetPlayerTokens()

    if currentTokens < price then
        return false, string.format("Insufficient tokens! Have: %d, Required: %d", currentTokens, price)
    end

    -- STRICT SAFETY TOKEN RESERVE GUARD (Prevents spending below user safety reserve)
    if not bypassSafety then
        local safetyLimit = tonumber(Config.SnipeSafetyLimit) or 0
        local balanceAfter = currentTokens - price
        if balanceAfter < safetyLimit then
            return false, string.format("Safety Token Limit reached! Buying %d Tokens pet would leave %d Tokens (below safety reserve of %d Tokens).", price, balanceAfter, safetyLimit)
        end
    end

    local ok, res = pcall(function()
        return remote:InvokeServer(seller, listing.listingUUID)
    end)

    if ok and res ~= false then
        SnipeModule.LastBoughtListingUUID = listing.listingUUID
        SnipeModule.TotalSniped = (SnipeModule.TotalSniped or 0) + 1
        SnipeModule.TotalTokensSpent = (SnipeModule.TotalTokensSpent or 0) + price
        Config.TotalSniped = (Config.TotalSniped or 0) + 1
        Config.TotalSnipeTokensSpent = (Config.TotalSnipeTokensSpent or 0) + price
        Config.Save()

        local historyEntry = {
            name = listing.name,
            petType = listing.petType,
            weight = listing.weight,
            price = price,
            sellerName = listing.sellerName,
            boothUUID = listing.boothUUID,
            time = os.time(),
            success = true
        }
        table.insert(SnipeModule.History, 1, historyEntry)
        if #SnipeModule.History > 30 then
            table.remove(SnipeModule.History)
        end

        if typeof(SnipeModule.OnHistoryUpdated) == "function" then
            pcall(SnipeModule.OnHistoryUpdated)
        end

        pcall(function()
            local sellerLabel = tostring(listing.sellerName or "Player")
            if listing.sellerDisplayName and listing.sellerDisplayName ~= "" and listing.sellerDisplayName ~= sellerLabel then
                sellerLabel = string.format("%s (@%s)", tostring(listing.sellerDisplayName), sellerLabel)
            else
                sellerLabel = "@" .. sellerLabel
            end
            Webhook.SendSnipeNotification(
                sellerLabel,
                listing.sellerUserId,
                listing.name,
                listing.petType,
                listing.weight,
                price,
                listing.baseWeight or nil,
                listing.level or 1,
                listing.mutation or "Normal",
                currentTokens
            )
        end)

        return true, string.format("Successfully purchased %s (%.2f kg • Base Lv 1: %.2f kg) from @%s for %d Tokens!", listing.name, listing.weight, listing.baseWeight or listing.weight, listing.sellerName, price)
    else
        local errMsg = tostring(res or "Server rejected purchase (listing may already be sold or booth closed)")
        return false, errMsg
    end
end

--------------------------------------------------------------------------------
-- AUTO-SNIPE ENGINE LOOP
--------------------------------------------------------------------------------

function SnipeModule.ProcessAutoSnipe()
    if SnipeModule.IsProcessing then return end

    local rules = SnipeModule.GetRules()
    if #rules == 0 then return end

    SnipeModule.IsProcessing = true

    local matches = SnipeModule.FindMatchingListings()
    SnipeModule.LastScanResults = matches
    SnipeModule.MatchingCount = #matches
    SnipeModule.LastScanTime = os.time()

    if typeof(SnipeModule.OnScanUpdated) == "function" then
        pcall(SnipeModule.OnScanUpdated, matches)
    end

    -- Auto Server Hop on No Targets (hops if plaza has no matching items after 3 sweeps)
    if Config.AutoHopNoSnipe then
        if #matches == 0 then
            SnipeModule.EmptySweepsCount = (SnipeModule.EmptySweepsCount or 0) + 1
            if SnipeModule.EmptySweepsCount >= 3 then
                SnipeModule.EmptySweepsCount = 0
                pcall(function()
                    Services.StarterGui:SetCore("SendNotification", {
                        Title = "Krexel Hub - Pet Sniping",
                        Text = "No target pets found after 3 plaza sweeps. Auto-hopping to new server...",
                        Duration = 4
                    })
                end)
                task.spawn(function()
                    task.wait(1)
                    local okPlayer, playerMod = pcall(function()
                        return __require("src.modules.player")
                    end)
                    if okPlayer and playerMod and typeof(playerMod.ServerHop) == "function" then
                        playerMod.ServerHop()
                    end
                end)
            end
        else
            SnipeModule.EmptySweepsCount = 0
        end
    else
        SnipeModule.EmptySweepsCount = 0
    end

    -- If AutoSnipePets is strictly enabled by the user, execute purchases
    if Config.AutoSnipePets and #matches > 0 then
        local safetyLimit = tonumber(Config.SnipeSafetyLimit) or 0

        for _, m in ipairs(matches) do
            if not Config.AutoSnipePets then break end

            local listing = m.listing
            local currentTokens = SnipeModule.GetPlayerTokens()
            local balanceAfter = currentTokens - listing.price

            -- Safety Token Reserve Check: never buy if balance falls below safety reserve
            if currentTokens >= listing.price and balanceAfter >= safetyLimit then
                local success, msg = SnipeModule.BuyListing(listing, false)
                if success then
                    pcall(function()
                        Services.StarterGui:SetCore("SendNotification", {
                            Title = "Krexel Hub - Pet Sniped!",
                            Text = string.format("Sniped %s (%.2f kg • Base: %.2f kg) from @%s for %d Tokens!", listing.name, listing.weight, listing.baseWeight or listing.weight, listing.sellerName, listing.price),
                            Duration = 5
                        })
                    end)
                    task.wait(1.2)
                else
                    task.wait(0.4)
                end
            end
        end
    end

    SnipeModule.IsProcessing = false
end

function SnipeModule.StartAutoSnipeLoop()
    SnipeModule.IsProcessing = false
    Utils.SafeThread("GAG_TW_AutoSnipePets", function()
        if not Config.AutoSnipePets then
            Utils.StopThread("GAG_TW_AutoSnipePets")
            return
        end

        local lp = Services.LocalPlayer
        local pgui = lp and lp:FindFirstChild("PlayerGui")
        local loadingGui = pgui and pgui:FindFirstChild("LoadingGui")
        if loadingGui and loadingGui.Enabled then
            task.wait(0.5)
            return
        end

        local ok, err = pcall(function()
            SnipeModule.ProcessAutoSnipe()
        end)
        SnipeModule.IsProcessing = false
        if not ok then
            warn("[SnipeModule] ProcessAutoSnipe error:", err)
        end

        local rawDelay = tonumber(Config.SnipeScanDelay) or 1.5
        local delaySec = math.clamp(rawDelay, 0.25, 10.0)
        task.wait(delaySec)
    end)
end

function SnipeModule.StopAutoSnipeLoop()
    Utils.StopThread("GAG_TW_AutoSnipePets")
    SnipeModule.IsProcessing = false
    SnipeModule.EmptySweepsCount = 0
end

function SnipeModule.SetAutoSnipe(enabled)
    Config.AutoSnipePets = (enabled == true)
    Config.Save()

    if Config.AutoSnipePets then
        SnipeModule.StartAutoSnipeLoop()
    else
        SnipeModule.StopAutoSnipeLoop()
    end
end

function SnipeModule.ClearHistory()
    SnipeModule.History = {}
    SnipeModule.TotalSniped = 0
    SnipeModule.TotalTokensSpent = 0
    Config.TotalSniped = 0
    Config.TotalSnipeTokensSpent = 0
    Config.Save()
    if typeof(SnipeModule.OnHistoryUpdated) == "function" then
        pcall(SnipeModule.OnHistoryUpdated)
    end
    return true
end

function SnipeModule.CleanUp()
    SnipeModule.StopAutoSnipeLoop()
end

return SnipeModule

end

-- MODULE: src.core.webhook
__modules["src.core.webhook"] = function()
--[[
    Krexel Hub - Grow A Garden: Trade World
    Discord Webhook Notifications Engine (Clean Edition)
    Styled 100% after Krexel Hub - Tap Simulator Reborn:
    - Ultra clean Discord embed layout (no bloated telemetry dumps or ascii trees)
    - Emerald Green test embed with Player, Alert Filter, Plaza fields
    - Crisp 3-column inline fields for desktop & mobile
    - Robust executor compatibility with rate-limit queueing & zero-error payload sanitization
--]]

local Services = __require("src.core.services")
local Utils = __require("src.core.utils")
local Config = __require("src.config")
local LiveData = __require("src.core.live_data")

local Webhook = {
    _isInitialized = false,
    _salesConnection = nil,
    _isProcessingQueue = false,
    _queue = {},
    _lastSendTime = 0,
    _scriptStartTime = os.time(),
    _totalSalesSent = 0,
    _totalSnipesSent = 0,
    _totalListingsSent = 0,
    _totalClaimsSent = 0,
}

local KREXEL_ICON_URL = "https://krexel-hub-api.xkrexel.workers.dev/icon.png"

--------------------------------------------------------------------------------
-- 1. HTTP REQUEST WRAPPER & RESOLVERS (100% EXECUTOR COMPATIBLE)
--------------------------------------------------------------------------------

local function getHttpRequestFunction()
    local env = (typeof(getgenv) == "function" and getgenv()) or getfenv()
    local fn = rawget(env, "request")
        or rawget(env, "http_request")
        or (syn and syn.request)
        or (http and http.request)
        or (env.syn and env.syn.request)
        or (env.http and env.http.request)
    if typeof(fn) == "function" then
        return fn
    end
    pcall(function()
        if typeof(request) == "function" then fn = request end
        if not fn and typeof(http_request) == "function" then fn = http_request end
    end)
    return fn
end

local function cleanUrl(url)
    if not url or type(url) ~= "string" then return "" end
    return url:gsub("^%s+", ""):gsub("%s+$", "")
end

local function getWebhookURL()
    local url = Config.WebhookURL
    if not url or url == "" then
        url = Config.WebhookUrl or Config.DiscordWebhookUrl or ""
    end
    return cleanUrl(url)
end

local function isValidWebhookUrl(url)
    url = cleanUrl(url)
    if url == "" then return false end
    return (string.find(url, "discord%.com/api/webhooks") ~= nil)
        or (string.find(url, "discordapp%.com/api/webhooks") ~= nil)
end

local function formatMention(mentionStr)
    if not mentionStr or mentionStr == "" then return nil end
    local s = tostring(mentionStr):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" then return nil end
    if s == "@everyone" or s == "@here" then
        return s
    end
    if string.sub(s, 1, 2) == "<@" and string.sub(s, -1) == ">" then
        return s
    end
    if string.match(s, "^%d+$") then
        return "<@" .. s .. ">"
    end
    return s
end

local function getMentionID()
    local id = Config.WebhookMentionID or Config.WebhookPingUserId or ""
    return formatMention(id)
end

local function getTimestamp()
    if DateTime and typeof(DateTime.now) == "function" then
        local ok, iso = pcall(function() return DateTime.now():ToIsoDate() end)
        if ok and iso then return iso end
    end
    return os.date("!%Y-%m-%dT%H:%M:%SZ")
end

local function formatComma(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local k
    while true do
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

--------------------------------------------------------------------------------
-- 2. PAYLOAD SANITIZER & HTTP POST ENGINE
--------------------------------------------------------------------------------

local function sanitizeEmbed(embed)
    if type(embed) ~= "table" then return {} end
    if type(embed.fields) == "table" then
        for _, f in ipairs(embed.fields) do
            local n = tostring(f.name or "Info"):gsub("^%s+", ""):gsub("%s+$", "")
            if n == "" then n = "Info" end
            if #n > 250 then n = n:sub(1, 247) .. "..." end
            f.name = n

            local v = tostring(f.value or "-"):gsub("^%s+", ""):gsub("%s+$", "")
            if v == "" then v = "-" end
            if #v > 1000 then v = v:sub(1, 997) .. "..." end
            f.value = v

            f.inline = (f.inline == true)
        end
    end
    if embed.title and #embed.title > 250 then
        embed.title = embed.title:sub(1, 247) .. "..."
    end
    if embed.description and #embed.description > 4000 then
        embed.description = embed.description:sub(1, 3997) .. "..."
    end
    return embed
end

function Webhook.PostPayload(url, payloadTable)
    url = cleanUrl(url or getWebhookURL())
    if not isValidWebhookUrl(url) then
        return false, "Invalid or empty Discord Webhook URL"
    end

    local reqFn = getHttpRequestFunction()
    if not reqFn then
        return false, "Executor does not support HTTP requests (request / http_request not found)"
    end

    -- Sanitize all embeds to strictly comply with Discord Embed specifications
    if type(payloadTable) == "table" and type(payloadTable.embeds) == "table" then
        for _, emb in ipairs(payloadTable.embeds) do
            sanitizeEmbed(emb)
        end
    end

    local httpService = Services.HttpService or game:GetService("HttpService")
    local okJson, jsonBody = pcall(function()
        return httpService:JSONEncode(payloadTable)
    end)
    if not okJson or not jsonBody then
        return false, "Failed to JSON encode webhook payload: " .. tostring(jsonBody)
    end

    local okReq, response = pcall(reqFn, {
        Url = url,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json"
        },
        Body = jsonBody
    })

    if not okReq then
        return false, "HTTP request failed: " .. tostring(response)
    end

    local statusCode = response and (response.StatusCode or response.status_code or response.Status)
    local numStatus = tonumber(statusCode) or 0
    if numStatus >= 200 and numStatus < 300 then
        return true, "Success"
    else
        local respBody = tostring(response and (response.Body or response.body) or "")
        return false, string.format("HTTP %s: %s", tostring(numStatus), respBody ~= "" and respBody or "No response details")
    end
end

Webhook.SendRawWebhook = Webhook.PostPayload

--------------------------------------------------------------------------------
-- 3. RATE-LIMITED ASYNC DISPATCH QUEUE
--------------------------------------------------------------------------------

function Webhook.Enqueue(url, payloadTable)
    url = cleanUrl(url or getWebhookURL())
    if not isValidWebhookUrl(url) then return end

    table.insert(Webhook._queue, { url = url, payload = payloadTable })

    if not Webhook._isProcessingQueue then
        Webhook._isProcessingQueue = true
        task.spawn(function()
            while #Webhook._queue > 0 do
                local item = table.remove(Webhook._queue, 1)
                if item and item.url and item.payload then
                    local now = os.clock()
                    local elapsed = now - (Webhook._lastSendTime or 0)
                    if elapsed < 1.15 then
                        task.wait(1.15 - elapsed)
                    end
                    local ok, err = Webhook.PostPayload(item.url, item.payload)
                    Webhook._lastSendTime = os.clock()
                    if not ok then
                        warn("[Trade World Webhook Queue]:", err)
                    end
                end
            end
            Webhook._isProcessingQueue = false
        end)
    end
end

--------------------------------------------------------------------------------
-- 4. TELEMETRY GETTERS & NOTIFICATION HELPERS
--------------------------------------------------------------------------------

local function getPlayerTokens()
    pcall(function()
        if LiveData and typeof(LiveData.Refresh) == "function" then
            LiveData.Refresh()
        end
    end)
    if LiveData and LiveData.State and LiveData.State.RawTokens and LiveData.State.RawTokens > 0 then
        return LiveData.State.RawTokens
    end

    local rep = Services.ReplicatedStorage
    if rep then
        local ok, ds = pcall(function()
            local mod = rep:FindFirstChild("Modules") and rep.Modules:FindFirstChild("DataService")
            return mod and require(mod)
        end)
        if ok and ds and typeof(ds.GetData) == "function" then
            local okData, data = pcall(function() return ds:GetData() end)
            if okData and data and data.TradeData and data.TradeData.Tokens ~= nil then
                return tonumber(data.TradeData.Tokens) or 0
            end
        end
    end

    local lp = Services.LocalPlayer
    if lp then
        local pgui = lp:FindFirstChild("PlayerGui")
        if pgui then
            local okVal, val = pcall(function()
                return pgui:FindFirstChild("CurrencyUI")
                    and pgui.CurrencyUI:FindFirstChild("CurrencyHolder")
                    and pgui.CurrencyUI.CurrencyHolder:FindFirstChild("TradeTokens")
                    and pgui.CurrencyUI.CurrencyHolder.TradeTokens:FindFirstChild("TextLabel1")
                    and pgui.CurrencyUI.CurrencyHolder.TradeTokens.TextLabel1:FindFirstChild("val")
            end)
            if okVal and val and tonumber(val.Value) then
                return tonumber(val.Value)
            end
        end
    end

    return 0
end

function Webhook.IsNotificationEnabled(notificationType)
    if not Config.WebhookEnabled then
        return false
    end
    local selected = Config.WebhookSelectedNotifications
    if selected == nil then
        local t = tostring(notificationType):lower()
        if t:find("sale") or t:find("sold") then return Config.WebhookNotifySale ~= false and Config.WebhookOnSale ~= false end
        if t:find("list") then return Config.WebhookNotifyListing ~= false and Config.WebhookOnList ~= false end
        if t:find("snipe") then return Config.WebhookNotifySnipe ~= false and Config.WebhookOnSnipe ~= false end
        if t:find("claim") or t:find("booth") then return Config.WebhookNotifyClaim ~= false end
        return true
    end

    local targetLower = tostring(notificationType):lower()
    if type(selected) == "table" then
        for _, v in ipairs(selected) do
            local s = tostring(v):lower()
            if s == targetLower or string.find(targetLower, s) or string.find(s, targetLower) then
                return true
            end
        end
        for k, v in pairs(selected) do
            if v == true then
                local s = tostring(k):lower()
                if s == targetLower or string.find(targetLower, s) or string.find(s, targetLower) then
                    return true
                end
            end
        end
    end
    return false
end

local function getActiveFilterSummary()
    local alerts = {}
    if Webhook.IsNotificationEnabled("Pet Sold") then
        table.insert(alerts, "Sale")
    end
    if Webhook.IsNotificationEnabled("Pet Listed") then
        table.insert(alerts, "Listing")
    end
    if Webhook.IsNotificationEnabled("Pet Sniped") then
        table.insert(alerts, "Snipe")
    end
    if Webhook.IsNotificationEnabled("Booth Claimed") then
        table.insert(alerts, "Booth")
    end

    if #alerts == 0 then
        return "None selected"
    elseif #alerts == 4 then
        return "4 events selected (All)"
    else
        return table.concat(alerts, ", ")
    end
end

local function formatWeightDisplay(curW, lv, baseW)
    local cur = tonumber(curW) or 0
    local level = math.max(1, tonumber(lv) or 1)
    local base = tonumber(baseW)

    if (not base or base <= 0 or (level > 1 and math.abs(base - cur) < 0.01)) and cur > 0 and Utils and Utils.CalculateLevel1Weight then
        base = Utils.CalculateLevel1Weight(cur, level)
    end

    if cur <= 0 then
        return "N/A"
    end

    if level == 1 or not base or base <= 0 then
        return string.format("%.2f kg", cur)
    else
        return string.format("%.2f kg (Base: %.2f kg)", cur, base)
    end
end

--------------------------------------------------------------------------------
-- 5. CLEAN EMBED BUILDERS (100% TAP SIMULATOR REBORN STANDARD)
--------------------------------------------------------------------------------

-- Test Webhook Embed (Exact replica of TSR connected card)
function Webhook.BuildTestEmbed()
    local lp = Services.LocalPlayer
    local dispName = lp and lp.DisplayName or "Player"
    local uName = lp and lp.Name or "Player"
    local mention = getMentionID()

    local payload = {
        username = "Krexel Hub - Grow A Garden: Trade World",
        avatar_url = KREXEL_ICON_URL,
        content = mention and (mention .. " [Test Ping]") or nil,
        embeds = {
            {
                title = "Discord Webhook Connected!",
                description = "Your Krexel Hub webhook is connected and ready to notify you on Trade World events.",
                color = 0x22C55E, -- Emerald Green
                fields = {
                    {
                        name = "Player",
                        value = string.format("%s (@%s)", dispName, uName),
                        inline = true
                    },
                    {
                        name = "Alert Filter",
                        value = getActiveFilterSummary(),
                        inline = true
                    },
                    {
                        name = "Plaza",
                        value = "Trade World Plaza",
                        inline = true
                    }
                },
                footer = {
                    text = "Krexel Hub - Grow A Garden: Trade World",
                    icon_url = KREXEL_ICON_URL
                },
                timestamp = getTimestamp()
            }
        }
    }

    return payload
end

local function getLocalAccountLabel()
    local lp = Services.LocalPlayer
    if not lp then return "Player" end
    local disp = tostring(lp.DisplayName or lp.Name or "Player")
    local uname = tostring(lp.Name or "Player")
    if disp ~= "" and disp ~= uname then
        return string.format("%s (@%s)", disp, uname)
    end
    return "@" .. uname
end

-- Pet Listed in Booth Embed (Clean 2-row 3-column format)
function Webhook.BuildListingEmbed(petName, petSpecies, weight, price, currentTokens, baseWeight, level, mutation)
    local accLabel = getLocalAccountLabel()
    local pName = tostring(petName or petSpecies or "Pet")
    local pSpecies = tostring(petSpecies or "Pet")
    local pMut = Utils.ResolveMutationName(mutation)
    local mutPrefix = (pMut ~= "Normal") and string.format("[%s] ", pMut) or ""
    local pPrice = tonumber(price) or 0
    local pLevel = tonumber(level) or 1
    local tokens = currentTokens or getPlayerTokens()
    local weightStr = formatWeightDisplay(weight, pLevel, baseWeight)
    local mention = getMentionID()

    local payload = {
        username = "Krexel Hub - Trade World",
        avatar_url = KREXEL_ICON_URL,
        content = mention and (mention .. " [Pet Listed]") or nil,
        embeds = {
            {
                title = "Pet Listed for Sale!",
                description = string.format("**%s** listed **%s%s** (%s) for sale in Trade World booth.", accLabel, mutPrefix, pSpecies, pName),
                color = 0x6366F1, -- Indigo Accent
                fields = {
                    {
                        name = "Pet",
                        value = string.format("%s (Lv. %d)", pSpecies, pLevel),
                        inline = true
                    },
                    {
                        name = "Mutation",
                        value = pMut,
                        inline = true
                    },
                    {
                        name = "Weight",
                        value = weightStr,
                        inline = true
                    },
                    {
                        name = "Price",
                        value = string.format("%s Tokens", formatComma(pPrice)),
                        inline = true
                    },
                    {
                        name = "Pet Name",
                        value = pName,
                        inline = true
                    },
                    {
                        name = "Tokens Balance",
                        value = string.format("%s Tokens", formatComma(tokens)),
                        inline = true
                    }
                },
                footer = {
                    text = "Krexel Hub - Grow A Garden: Trade World",
                    icon_url = KREXEL_ICON_URL
                },
                timestamp = getTimestamp()
            }
        }
    }

    return payload
end

-- Pet Sold from Booth Embed (Clean 2-row 3-column format)
function Webhook.BuildSaleEmbed(buyerName, buyerUserId, petName, petSpecies, weight, grossPrice, netTokens, currentTokens, baseWeight, level, mutation)
    local accLabel = getLocalAccountLabel()
    local pName = tostring(petName or petSpecies or "Pet")
    local pSpecies = tostring(petSpecies or "Pet")
    local pMut = Utils.ResolveMutationName(mutation)
    local mutPrefix = (pMut ~= "Normal") and string.format("[%s] ", pMut) or ""
    local gross = tonumber(grossPrice) or 0
    local net = tonumber(netTokens) or math.floor(gross * 0.99)
    local pLevel = tonumber(level) or 1
    local weightStr = formatWeightDisplay(weight, pLevel, baseWeight)
    local bName = tostring(buyerName or "Anonymous Player")
    local tokens = currentTokens or getPlayerTokens()
    local mention = getMentionID()

    local payload = {
        username = "Krexel Hub - Trade World",
        avatar_url = KREXEL_ICON_URL,
        content = mention and (mention .. " [Pet Sold]") or nil,
        embeds = {
            {
                title = "Pet Sold from Booth!",
                description = string.format("**%s** purchased **%s%s** (%s) from **%s**'s booth for **%s Tokens**!", bName, mutPrefix, pSpecies, pName, accLabel, formatComma(gross)),
                color = 0xF59E0B, -- Amber Gold
                fields = {
                    {
                        name = "Pet",
                        value = string.format("%s (Lv. %d)", pSpecies, pLevel),
                        inline = true
                    },
                    {
                        name = "Mutation",
                        value = pMut,
                        inline = true
                    },
                    {
                        name = "Weight",
                        value = weightStr,
                        inline = true
                    },
                    {
                        name = "Seller (You)",
                        value = accLabel,
                        inline = true
                    },
                    {
                        name = "Buyer",
                        value = bName,
                        inline = true
                    },
                    {
                        name = "Net Profit",
                        value = string.format("+%s Tokens\nTokens Now: %s", formatComma(net), formatComma(tokens)),
                        inline = true
                    }
                },
                footer = {
                    text = "Krexel Hub - Grow A Garden: Trade World",
                    icon_url = KREXEL_ICON_URL
                },
                timestamp = getTimestamp()
            }
        }
    }

    return payload
end

-- Pet Sniped from Plaza Embed (Clean 2-row 3-column format)
function Webhook.BuildSnipeEmbed(sellerName, sellerUserId, petName, petSpecies, weight, pricePaid, currentTokens, baseWeight, level, mutation)
    local accLabel = getLocalAccountLabel()
    local pName = tostring(petName or petSpecies or "Pet")
    local pSpecies = tostring(petSpecies or "Pet")
    local pMut = Utils.ResolveMutationName(mutation)
    local mutPrefix = (pMut ~= "Normal") and string.format("[%s] ", pMut) or ""
    local price = tonumber(pricePaid) or 0
    local pLevel = tonumber(level) or 1
    local weightStr = formatWeightDisplay(weight, pLevel, baseWeight)
    local sName = tostring(sellerName or "Player")
    local tokens = currentTokens or getPlayerTokens()
    local mention = getMentionID()

    local payload = {
        username = "Krexel Hub - Trade World",
        avatar_url = KREXEL_ICON_URL,
        content = mention and (mention .. " [Pet Sniped]") or nil,
        embeds = {
            {
                title = "Pet Sniped from Plaza!",
                description = string.format("**%s** sniped **%s%s** (%s) from **%s** for **%s Tokens**!", accLabel, mutPrefix, pSpecies, pName, sName, formatComma(price)),
                color = 0xEC4899, -- Pink / Magenta
                fields = {
                    {
                        name = "Pet",
                        value = string.format("%s (Lv. %d)", pSpecies, pLevel),
                        inline = true
                    },
                    {
                        name = "Mutation",
                        value = pMut,
                        inline = true
                    },
                    {
                        name = "Weight",
                        value = weightStr,
                        inline = true
                    },
                    {
                        name = "Buyer (You)",
                        value = accLabel,
                        inline = true
                    },
                    {
                        name = "Seller",
                        value = sName,
                        inline = true
                    },
                    {
                        name = "Price Paid",
                        value = string.format("%s Tokens\nTokens Now: %s", formatComma(price), formatComma(tokens)),
                        inline = true
                    }
                },
                footer = {
                    text = "Krexel Hub - Grow A Garden: Trade World",
                    icon_url = KREXEL_ICON_URL
                },
                timestamp = getTimestamp()
            }
        }
    }

    return payload
end

-- Plaza Booth Claimed Embed
function Webhook.BuildBoothClaimEmbed(boothUUID, boothPosition, skinName)
    local lp = Services.LocalPlayer
    local dispName = lp and lp.DisplayName or "Player"
    local uName = lp and lp.Name or "Player"
    local bUUID = tostring(boothUUID or "Unknown")
    local shortUUID = #bUUID > 8 and bUUID:sub(1, 8) or bUUID
    local skin = tostring(skinName or Config.SelectedBoothSkin or "Default")
    local tokens = getPlayerTokens()
    local mention = getMentionID()

    local dist = 0
    pcall(function()
        if boothPosition and typeof(boothPosition) == "Vector3" then
            local tw = Services.Workspace and Services.Workspace:FindFirstChild("TradeWorld")
            local ring = tw and (tw:FindFirstChild("Ring") or tw:FindFirstChild("PortalPetePlatform"))
            local center = ring and ring:GetPivot().Position or Vector3.new(-9115, 1, -23)
            dist = math.floor((Vector3.new(boothPosition.X, 0, boothPosition.Z) - Vector3.new(center.X, 0, center.Z)).Magnitude)
        end
    end)

    local zone = (dist < 65 and "Center Plaza") or (dist <= 110 and "Inner Plaza") or (dist <= 155 and "Mid Plaza") or "Outer Ring"

    local payload = {
        username = "Krexel Hub - Trade World",
        avatar_url = KREXEL_ICON_URL,
        content = mention and (mention .. " [Booth Claimed]") or nil,
        embeds = {
            {
                title = "Plaza Booth Claimed!",
                description = string.format("Trading booth claimed successfully for **%s** and is now open for business.", dispName),
                color = 0x22C55E, -- Emerald Green
                fields = {
                    {
                        name = "Player",
                        value = string.format("%s (@%s)", dispName, uName),
                        inline = true
                    },
                    {
                        name = "Booth ID",
                        value = shortUUID,
                        inline = true
                    },
                    {
                        name = "Skin",
                        value = skin,
                        inline = true
                    },
                    {
                        name = "Plaza Zone",
                        value = zone,
                        inline = true
                    },
                    {
                        name = "Distance",
                        value = string.format("%d studs", dist),
                        inline = true
                    },
                    {
                        name = "Tokens Balance",
                        value = string.format("%s Tokens", formatComma(tokens)),
                        inline = true
                    }
                },
                footer = {
                    text = "Krexel Hub - Grow A Garden: Trade World",
                    icon_url = KREXEL_ICON_URL
                },
                timestamp = getTimestamp()
            }
        }
    }

    return payload
end

--------------------------------------------------------------------------------
-- 6. PUBLIC DISPATCH METHODS
--------------------------------------------------------------------------------

function Webhook.SendTest(url)
    local targetUrl = cleanUrl(url or getWebhookURL())
    if not isValidWebhookUrl(targetUrl) then
        return false, "Please enter a valid Discord Webhook URL first."
    end

    local payload = Webhook.BuildTestEmbed()
    return Webhook.PostPayload(targetUrl, payload)
end

Webhook.TestWebhook = Webhook.SendTest

function Webhook.SendTestMessage(Window)
    local targetUrl = getWebhookURL()
    if not isValidWebhookUrl(targetUrl) then
        if Window and typeof(Window.Notify) == "function" then
            Window:Notify({
                Title = "Webhook URL Missing",
                Content = "Please enter a valid Discord Webhook URL first.",
                Duration = 3,
                Type = "Warning"
            })
        end
        return false, "Webhook URL is missing or invalid"
    end

    if Window and typeof(Window.Notify) == "function" then
        Window:Notify({
            Title = "Sending Webhook",
            Content = "Sending clean test embed to Discord...",
            Duration = 2.0,
            Type = "Info"
        })
    end

    local ok, err = Webhook.SendTest(targetUrl)
    if ok then
        if Window and typeof(Window.Notify) == "function" then
            Window:Notify({
                Title = "Webhook Connected",
                Content = "Clean test webhook delivered successfully!",
                Duration = 3.5,
                Type = "Success"
            })
        end
    else
        if Window and typeof(Window.Notify) == "function" then
            Window:Notify({
                Title = "Webhook Test Failed",
                Content = tostring(err or "Failed to deliver webhook."),
                Duration = 4,
                Type = "Error"
            })
        end
    end
    return ok, err
end

function Webhook.SendBoothClaimNotification(boothUUID, boothPosition, skinName)
    if not Webhook.IsNotificationEnabled("Booth Claimed") then return false end
    local url = getWebhookURL()
    if not isValidWebhookUrl(url) then return false end

    local payload = Webhook.BuildBoothClaimEmbed(boothUUID, boothPosition, skinName)
    Webhook._totalClaimsSent = (Webhook._totalClaimsSent or 0) + 1
    Webhook.Enqueue(url, payload)
    return true
end

function Webhook.SendListingNotification(petName, petSpecies, weight, price, baseWeight, level, mutation)
    if not Webhook.IsNotificationEnabled("Pet Listed") then return false end
    local url = getWebhookURL()
    if not isValidWebhookUrl(url) then return false end

    task.spawn(function()
        local tokens = getPlayerTokens()
        local payload = Webhook.BuildListingEmbed(petName, petSpecies, weight, price, tokens, baseWeight, level, mutation)
        Webhook._totalListingsSent = (Webhook._totalListingsSent or 0) + 1
        Webhook.Enqueue(url, payload)
    end)
    return true
end

function Webhook.SendSaleNotification(buyerName, buyerUserId, petName, petSpecies, weight, grossPrice, netTokens, baseWeight, level, mutation)
    if not Webhook.IsNotificationEnabled("Pet Sold") then return false end
    local url = getWebhookURL()
    if not isValidWebhookUrl(url) then return false end

    local gross = tonumber(grossPrice) or 0
    local net = tonumber(netTokens) or math.floor(gross * 0.99)

    task.spawn(function()
        local startTokens = getPlayerTokens()
        local currentTokens = startTokens
        local startWait = os.clock()

        -- Poll briefly for server balance replication
        while os.clock() - startWait < 0.8 do
            task.wait(0.2)
            local fresh = getPlayerTokens()
            if fresh > 0 and startTokens > 0 and fresh > startTokens then
                currentTokens = fresh
                break
            end
        end

        if currentTokens == 0 then
            currentTokens = getPlayerTokens()
        end
        if currentTokens > 0 and startTokens > 0 and currentTokens == startTokens then
            currentTokens = startTokens + net
        end

        local payload = Webhook.BuildSaleEmbed(
            buyerName,
            buyerUserId,
            petName,
            petSpecies,
            weight,
            gross,
            net,
            currentTokens,
            baseWeight,
            level,
            mutation
        )

        Webhook._totalSalesSent = (Webhook._totalSalesSent or 0) + 1
        Webhook.Enqueue(url, payload)
    end)

    return true
end

function Webhook.SendSnipeNotification(sellerName, sellerUserId, petName, petSpecies, weight, pricePaid, baseWeight, level, mutation, tokensBefore)
    if not Webhook.IsNotificationEnabled("Pet Sniped") then return false end
    local url = getWebhookURL()
    if not isValidWebhookUrl(url) then return false end

    local price = tonumber(pricePaid) or 0
    local preBuy = tonumber(tokensBefore)

    task.spawn(function()
        local refTokens = preBuy or getPlayerTokens()
        local currentTokens = getPlayerTokens()

        if currentTokens >= refTokens and refTokens > 0 then
            local startWait = os.clock()
            while os.clock() - startWait < 0.8 do
                task.wait(0.2)
                local fresh = getPlayerTokens()
                if fresh < refTokens then
                    currentTokens = fresh
                    break
                end
            end
        end

        if currentTokens == 0 and refTokens == 0 then
            currentTokens = getPlayerTokens()
        elseif currentTokens >= refTokens and refTokens > 0 then
            currentTokens = math.max(0, refTokens - price)
        end

        local payload = Webhook.BuildSnipeEmbed(
            sellerName,
            sellerUserId,
            petName,
            petSpecies,
            weight,
            price,
            currentTokens,
            baseWeight,
            level,
            mutation
        )

        Webhook._totalSnipesSent = (Webhook._totalSnipesSent or 0) + 1
        Webhook.Enqueue(url, payload)
    end)

    return true
end

--------------------------------------------------------------------------------
-- 7. LIVE GAME SALES LISTENER (AddToHistory RemoteEvent Interceptor)
--------------------------------------------------------------------------------

function Webhook._attachSalesListener(remote)
    if Webhook._salesConnection then return end

    local lp = Services.LocalPlayer
    local myUserId = lp and lp.UserId or 0

    Webhook._salesConnection = Utils.TrackConnection(remote.OnClientEvent:Connect(function(entry)
        if type(entry) ~= "table" then return end

        local seller = entry.seller
        local sellerId = seller and (seller.userId or seller.UserId)
        if not sellerId or tonumber(sellerId) ~= myUserId then
            return
        end

        local statusResult = ""
        if type(entry.status) == "table" then
            statusResult = tostring(entry.status.result or entry.status.status or "")
        elseif type(entry.status) == "string" then
            statusResult = entry.status
        elseif entry.result then
            statusResult = tostring(entry.result)
        end

        local lowerResult = statusResult:lower()
        if lowerResult == "failed" or lowerResult == "fail" or lowerResult == "cancelled" or lowerResult == "error" then
            return
        end
        if lowerResult ~= "completed" and lowerResult ~= "success" and lowerResult ~= "sold" then
            return
        end

        local buyer = entry.buyer or {}
        local buyerUserId = tonumber(buyer.userId or buyer.UserId or entry.buyerUserId) or 0
        local rawBuyerName = buyer.username or buyer.Username or buyer.name or buyer.Name or buyer.displayName or buyer.DisplayName
        local buyerDisplay = buyer.displayName or buyer.DisplayName
        if (not rawBuyerName or rawBuyerName == "") and buyerUserId > 0 then
            local p = Services.Players and Services.Players:GetPlayerByUserId(buyerUserId)
            if p then
                rawBuyerName = p.Name
                buyerDisplay = p.DisplayName
            else
                pcall(function()
                    rawBuyerName = Services.Players:GetNameFromUserIdAsync(buyerUserId)
                end)
            end
        end
        local buyerName = tostring(rawBuyerName or (buyerUserId > 0 and ("User #" .. tostring(buyerUserId)) or "Buyer"))
        if buyerDisplay and buyerDisplay ~= "" and buyerDisplay ~= buyerName and not tostring(buyerName):find("@") then
            buyerName = string.format("%s (@%s)", tostring(buyerDisplay), tostring(buyerName))
        elseif rawBuyerName and rawBuyerName ~= "" and not tostring(buyerName):find("@") then
            buyerName = "@" .. buyerName
        end
        local grossPrice = tonumber(entry.price or (entry.Price and entry.Price.Amount) or entry.Amount) or 0

        local netTokens = math.floor(grossPrice * 0.99)
        pcall(function()
            local rep = Services.ReplicatedStorage
            local tbdMod = rep and rep:FindFirstChild("Data") and rep.Data:FindFirstChild("TradeBoothsData")
            if tbdMod then
                local tbd = require(tbdMod)
                if tbd and typeof(tbd.applyFee) == "function" then
                    netTokens = math.floor(tbd.applyFee(grossPrice))
                end
            end
        end)

        local item = entry.item or {}
        local data = item.data or {}
        local itemData = data.ItemData or {}
        local petData = data.PetData or {}

        local petSpecies = tostring(data.PetType or petData.PetType or itemData.ItemName or "Pet")
        local petCustomName = tostring(petData.Name or petSpecies)
        local mutation = Utils.ResolveMutationName(petData.MutationType or data.MutationType)
        local rawBaseWeight = tonumber(petData.BaseWeight or petData.Weight or data.Weight) or 1.0
        local level = tonumber(petData.Level or petData.Age) or 1
        local baseW, totalW = Utils.ResolvePetWeights(rawBaseWeight, nil, level)

        Webhook.SendSaleNotification(
            buyerName,
            buyerUserId,
            petCustomName,
            petSpecies,
            totalW,
            grossPrice,
            netTokens,
            baseW,
            level,
            mutation
        )
    end))
end

function Webhook.InitSalesListener()
    if Webhook._salesConnection then return end

    local rep = Services.ReplicatedStorage
    if not rep then return end

    local function findAddToHistory()
        local ge = rep:FindFirstChild("GameEvents")
        local te = ge and ge:FindFirstChild("TradeEvents")
        local booths = te and te:FindFirstChild("Booths")
        return booths and booths:FindFirstChild("AddToHistory")
    end

    local addToHistory = findAddToHistory()
    if not addToHistory then
        task.spawn(function()
            local attempts = 0
            while not Webhook._salesConnection and attempts < 15 do
                task.wait(1.0)
                attempts = attempts + 1
                local remote = findAddToHistory()
                if remote and remote:IsA("RemoteEvent") and not Webhook._salesConnection then
                    Webhook._attachSalesListener(remote)
                    break
                end
            end
        end)
        return
    end

    if addToHistory:IsA("RemoteEvent") then
        Webhook._attachSalesListener(addToHistory)
    end
end

--------------------------------------------------------------------------------
-- 8. LIFECYCLE MANAGEMENT
--------------------------------------------------------------------------------

function Webhook.Init()
    if Webhook._isInitialized then return end
    Webhook._isInitialized = true
    Webhook.InitSalesListener()
end

function Webhook.CleanUp()
    if Webhook._salesConnection then
        pcall(function()
            Webhook._salesConnection:Disconnect()
        end)
        Webhook._salesConnection = nil
    end
    table.clear(Webhook._queue)
    Webhook._isProcessingQueue = false
    Webhook._isInitialized = false
end

return Webhook

end

-- MODULE: src.tabs.dashboard_tab
__modules["src.tabs.dashboard_tab"] = function()
--[[
    Krexel Hub - Grow A Garden: Trade World
    Tab: Dashboard (Hero Bento Metrics & World Navigation)
    100% User-Friendly Native English Interface (Fluid Obsidian v4.5)
--]]

local Services = __require("src.core.services")
local PlayerModule = __require("src.modules.player")
local BoothModule = __require("src.modules.booth")
local Utils = __require("src.core.utils")
local LiveData = __require("src.core.live_data")
local genv = (typeof(getgenv) == "function" and getgenv()) or _G

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local DashboardTabBuilder = {}

function DashboardTabBuilder.Build(Window, UILibrary)
    elevateThread()

    local DashboardTab = Window:CreateTab({
        Title = "Dashboard",
        Icon = "dashboard"
    })

    -- ========================================================================
    -- 1. HERO OVERVIEW SECTION (Account & Live Bento Metrics)
    -- ========================================================================
    local heroSection = DashboardTab:CreateSection({
        Title = "Dashboard & Experience",
        Subtitle = "Live Stream",
        Opened = true,
        Columns = 2
    })

    heroSection:AddAccountGamePanel()

    -- Strict high-contrast palette: Lavender, Bright White, Slate Grey, Blue
    local colLavender = Color3.fromRGB(216, 180, 254)
    local colWhite    = Color3.fromRGB(248, 250, 252)
    local colSlate    = Color3.fromRGB(148, 163, 184)
    local colBlue     = Color3.fromRGB(56, 189, 248)

    local state = LiveData.Get()
    local initialTokens = (state and state.Tokens and state.Tokens ~= "0" and state.Tokens ~= "")
        and state.Tokens
        or Utils.FormatWithCommas(state and state.RawTokens or 0)
    local initialBalance = tostring(state and state.Balance or "0"):gsub("🌸", " Blossom · ")

    local initialBoothVal = "No Active Booth"
    local initialBoothSub = "Scanning Plaza..."
    pcall(function()
        local myBooth = BoothModule.GetMyBooth()
        if myBooth and myBooth.uuid then
            local bId = tostring(myBooth.uuid)
            if #bId > 14 then
                bId = bId:sub(1, 14) .. "..."
            end
            initialBoothVal = "Claimed"
            initialBoothSub = "Booth: " .. bId
        elseif BoothModule.ClaimedBoothUUID then
            local bId = tostring(BoothModule.ClaimedBoothUUID)
            if #bId > 14 then
                bId = bId:sub(1, 14) .. "..."
            end
            initialBoothVal = "Claimed"
            initialBoothSub = "Booth: " .. bId
        end
    end)

    local pCount = (state and tonumber(state.PlayerCount)) or #Services.Players:GetPlayers()
    local maxP = (state and tonumber(state.MaxPlayers)) or 12
    local ping = (state and tonumber(state.Ping)) or 0
    local initialServerVal = string.format("%d / %d Players", pCount, maxP)
    local initialServerSub = string.format("%d ms Latency", ping)

    local statGrid = heroSection:AddStatGrid({
        { Title = "Trade Tokens", Value = initialTokens, Subtext = "Trade Currency", Color = colLavender },
        { Title = "Sheckles Balance", Value = initialBalance, Subtext = "Wallet Balance", Color = colWhite },
        { Title = "Booth Status", Value = initialBoothVal, Subtext = initialBoothSub, Color = colSlate },
        { Title = "Server Status", Value = initialServerVal, Subtext = initialServerSub, Color = colBlue }
    })

    local _lastOverviewUpdate = 0
    local function updateOverviewUI(stats)
        elevateThread()
        if not stats then return end
        local now = os.clock()
        if (now - _lastOverviewUpdate) < 0.4 then
            return
        end
        _lastOverviewUpdate = now

        if statGrid and Window and not Window.Unloaded then
            pcall(function()
                elevateThread()

                -- 1. Trade Tokens (live formatted count with comma separation)
                local rawTok = stats.RawTokens or 0
                local tokStr = (stats.Tokens and stats.Tokens ~= "0" and stats.Tokens ~= "")
                    and stats.Tokens
                    or Utils.FormatWithCommas(rawTok)
                statGrid:UpdateCard(1, tokStr, "Trade Currency", colLavender)

                -- 2. Sheckles Balance (live currency string)
                local bal = tostring(stats.Balance or "0"):gsub("🌸", " Blossom · ")
                statGrid:UpdateCard(2, bal, "Wallet Balance", colWhite)

                -- 3. Booth Status (Claimed with UUID / Scanning / No Active Booth)
                local myBooth = nil
                pcall(function()
                    myBooth = BoothModule.GetMyBooth()
                end)
                if myBooth and myBooth.uuid then
                    local bId = tostring(myBooth.uuid)
                    if #bId > 14 then
                        bId = bId:sub(1, 14) .. "..."
                    end
                    statGrid:UpdateCard(3, "Claimed", "Booth: " .. bId, colLavender)
                elseif BoothModule.ClaimedBoothUUID then
                    local bId = tostring(BoothModule.ClaimedBoothUUID)
                    if #bId > 14 then
                        bId = bId:sub(1, 14) .. "..."
                    end
                    statGrid:UpdateCard(3, "Claimed", "Booth: " .. bId, colLavender)
                else
                    statGrid:UpdateCard(3, "No Active Booth", "Scanning Plaza...", colSlate)
                end

                -- 4. Server Status (Player count / Max players, Ping ms)
                local pCountVal = tonumber(stats.PlayerCount) or #Services.Players:GetPlayers()
                local maxPVal = tonumber(stats.MaxPlayers) or 12
                local pingVal = tonumber(stats.Ping) or 0
                statGrid:UpdateCard(4, string.format("%d / %d Players", pCountVal, maxPVal), string.format("%d ms Latency", pingVal), colBlue)
            end)
        end
    end

    LiveData.OnUpdate(function(stats)
        elevateThread()
        pcall(updateOverviewUI, stats)
    end)

    Utils.SafeThread("DashboardTabOverviewTicker", function()
        task.wait(3.0)
        if Utils.ShouldRefreshTab(Window, DashboardTab) then
            elevateThread()
            pcall(updateOverviewUI, LiveData.Get())
        end
    end)

    task.spawn(function()
        task.wait(0.1)
        elevateThread()
        if LiveData.State then
            pcall(updateOverviewUI, LiveData.State)
        end
    end)

    -- ========================================================================
    -- 2. SECTION: WORLD NAVIGATION & FAST TRAVEL
    -- ========================================================================
    local navSection = DashboardTab:CreateSection({
        Title = "World Navigation & Fast Travel",
        Subtitle = "Plaza, Booths & Worlds",
        Opened = false
    })

    local function teleportToBooth(boothModel, boothPos)
        elevateThread()
        local hrp = Services.GetHumanoidRootPart()
        if not hrp then
            return false, "Character HumanoidRootPart not found!"
        end

        local pos = boothPos
        if not pos and boothModel then
            for _, d in ipairs(boothModel:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.Parent then
                    if d.Parent:IsA("Attachment") then
                        pos = d.Parent.WorldPosition
                        break
                    elseif d.Parent:IsA("BasePart") then
                        pos = d.Parent.Position
                        break
                    end
                end
            end
            if not pos then
                local ok, p = pcall(function() return boothModel:GetPivot().Position end)
                if ok and p then
                    pos = p
                end
            end
        end

        if not pos then
            return false, "Could not determine booth position!"
        end

        local standPos = Vector3.new(pos.X, 3.8, pos.Z)
        local lookCFrame = CFrame.new(standPos)
        if boothModel then
            local ok, p = pcall(function() return boothModel:GetPivot().Position end)
            if ok and p then
                lookCFrame = CFrame.lookAt(standPos, Vector3.new(p.X, standPos.Y, p.Z))
            end
        end

        hrp.CFrame = lookCFrame
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)

        return true
    end

    -- DualButton 1: Plaza Center & My Claimed Booth
    navSection:AddDualButton({
        LeftTitle = "Plaza Center",
        LeftCallback = function()
            elevateThread()
            local ok, msg = BoothModule.TeleportToPlazaCenter()
            UILibrary:Notify({
                Title = "Teleport",
                Content = ok and (msg or "Teleported to Plaza Center!") or tostring(msg or "Failed to teleport to Plaza Center"),
                Duration = 2.5
            })
        end,
        RightTitle = "My Claimed Booth",
        RightCallback = function()
            elevateThread()
            local ok, msg = BoothModule.TeleportToMyBooth()
            UILibrary:Notify({
                Title = "Teleport",
                Content = ok and (msg or "Teleported to your claimed booth!") or tostring(msg or "Failed to teleport to your booth"),
                Duration = 2.5
            })
        end
    })

    -- DualButton 2: Nearest Free Booth & Random Plaza Booth
    navSection:AddDualButton({
        LeftTitle = "Nearest Free Booth",
        LeftCallback = function()
            elevateThread()
            local nearest = BoothModule.GetNearestUnclaimedBooth()
            if nearest then
                local ok, err = teleportToBooth(nearest.model, nearest.position)
                UILibrary:Notify({
                    Title = "Teleport",
                    Content = ok and string.format("Teleported to Nearest Free Booth (%s, %dm away)!", nearest.zoneShort or "Free", math.floor(nearest.distance or 0)) or tostring(err or "Failed to teleport"),
                    Duration = 2.5
                })
            else
                UILibrary:Notify({
                    Title = "Teleport",
                    Content = "No unclaimed booths found in this server!",
                    Duration = 2.5
                })
            end
        end,
        RightTitle = "Random Plaza Booth",
        RightCallback = function()
            elevateThread()
            local allBooths = BoothModule.GetAllBooths()
            if allBooths and #allBooths > 0 then
                local chosen = allBooths[math.random(1, #allBooths)]
                local ok, err = teleportToBooth(chosen)
                UILibrary:Notify({
                    Title = "Teleport",
                    Content = ok and string.format("Teleported to Random Plaza Booth (%s)!", chosen.Name:sub(1, 10)) or tostring(err or "Failed to teleport"),
                    Duration = 2.5
                })
            else
                UILibrary:Notify({
                    Title = "Teleport",
                    Content = "No plaza booths found in this server!",
                    Duration = 2.5
                })
            end
        end
    })

    -- Trade World to Main Garden Countdown Teleport (Matching Grow A Garden)
    local mainGardenThread = nil
    local mainGardenKV = navSection:AddKeyValue({
        Title = "Main Garden Teleport",
        Value = "Idle (Ready)",
        ValueColor = Color3.fromRGB(248, 250, 252)
    })

    navSection:AddDualButton({
        LeftTitle = "Teleport to Main Garden (30s)",
        LeftCallback = function()
            elevateThread()
            if mainGardenThread then
                pcall(task.cancel, mainGardenThread)
                mainGardenThread = nil
            end

            UILibrary:Notify({
                Title = "Main Garden",
                Content = "Teleport countdown initiated (30 seconds)!",
                Duration = 3
            })

            mainGardenThread = task.spawn(function()
                for remaining = 30, 1, -1 do
                    if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                        pcall(function()
                            mainGardenKV:SetValue(string.format("Teleporting in %ds...", remaining), Color3.fromRGB(216, 180, 254))
                        end)
                    end
                    task.wait(1)
                end

                if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                    pcall(function()
                        mainGardenKV:SetValue("Teleporting now...", Color3.fromRGB(216, 180, 254))
                    end)
                end

                UILibrary:Notify({
                    Title = "Main Garden",
                    Content = "Connecting to Main Garden server...",
                    Duration = 4
                })

                task.wait(0.5)
                elevateThread()
                local ok, err = PlayerModule.TeleportToMainServer()
                if not ok then
                    if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                        pcall(function()
                            mainGardenKV:SetValue("Error (" .. tostring(err) .. ")", Color3.fromRGB(239, 68, 68))
                        end)
                    end
                end
                mainGardenThread = nil
            end)
        end,
        RightTitle = "Cancel Teleport",
        RightCallback = function()
            elevateThread()
            if mainGardenThread then
                pcall(task.cancel, mainGardenThread)
                mainGardenThread = nil
            end
            if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                pcall(function()
                    mainGardenKV:SetValue("Idle (Cancelled)", Color3.fromRGB(148, 163, 184))
                end)
            end
            UILibrary:Notify({
                Title = "Main Garden",
                Content = "Countdown cancelled.",
                Duration = 2.5
            })
        end
    })

    navSection:AddButton({
        Title = "Instant Return to Main Garden",
        Description = "Instantly teleports back to Grow A Garden Main Server (PlaceId: 16732694052 / 126884695634066)",
        Callback = function()
            elevateThread()
            if mainGardenThread then
                pcall(task.cancel, mainGardenThread)
                mainGardenThread = nil
            end
            if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                pcall(function()
                    mainGardenKV:SetValue("Teleporting...", Color3.fromRGB(216, 180, 254))
                end)
            end
            UILibrary:Notify({
                Title = "Main Garden",
                Content = "Teleporting to Main Garden...",
                Duration = 3
            })
            task.wait(0.3)
            elevateThread()
            local ok, err = PlayerModule.TeleportToMainServer()
            if not ok then
                if mainGardenKV and typeof(mainGardenKV.SetValue) == "function" then
                    pcall(function()
                        mainGardenKV:SetValue("Error (" .. tostring(err) .. ")", Color3.fromRGB(239, 68, 68))
                    end)
                end
            end
        end
    })

    return DashboardTab
end

return DashboardTabBuilder

end
__modules["src.tabs.main_tab"] = __modules["src.tabs.dashboard_tab"]

-- MODULE: src.tabs.booth_tab
__modules["src.tabs.booth_tab"] = function()
--[[
    Grow A Garden: Trade World - Tab: Booth Management
    Direct Server Remote Architecture - Plaza Telemetry & Aesthetic Customization
--]]

local Config = __require("src.config")
local BoothModule = __require("src.modules.booth")
local PlayerModule = __require("src.modules.player")
local Services = __require("src.core.services")
local Utils = __require("src.core.utils")

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

-- Backward compatibility binding
if not BoothModule.ApplySkin and BoothModule.EquipSkin then
    BoothModule.ApplySkin = BoothModule.EquipSkin
end

local BoothTabBuilder = {}

function BoothTabBuilder.Build(Window, UILibrary)
    elevateThread()

    local BoothTab = Window:CreateTab({
        Title = "Booth Management",
        Icon = "store"
    })

    ----------------------------------------------------------------------------
    -- 1. SECTION: BOOTH & PLAZA TELEMETRY
    ----------------------------------------------------------------------------
    local telemetrySection = BoothTab:CreateSection({
        Title = "Booth & Plaza Telemetry",
        Subtitle = "Plaza Metrics & Live Status",
        Opened = true
    })

    -- 4 Bento Metric Cards
    local statGrid = telemetrySection:AddStatGrid({
        {
            Title = "Your Booth",
            Value = "Scanning...",
            Subtext = "Connecting...",
            Color = Color3.fromRGB(168, 85, 247)
        },
        {
            Title = "Plaza Zone",
            Value = "0 studs",
            Subtext = "Center",
            Color = Color3.fromRGB(52, 211, 153)
        },
        {
            Title = "Server Booths",
            Value = "0 Free",
            Subtext = "0/0 Occupied",
            Color = Color3.fromRGB(96, 165, 250)
        },
        {
            Title = "Auto Server Hop",
            Value = "Disabled",
            Subtext = "Standby",
            Color = Color3.fromRGB(140, 128, 172)
        }
    })

    -- KeyValue Details Rows
    local kvBoothClaim = telemetrySection:AddKeyValue({
        Title = "Booth Claim Status",
        Value = "Scanning...",
        ValueColor = Color3.fromRGB(244, 63, 94)
    })

    local kvActiveSkin = telemetrySection:AddKeyValue({
        Title = "Active Booth Skin",
        Value = "Default",
        ValueColor = Color3.fromRGB(168, 85, 247)
    })

    ----------------------------------------------------------------------------
    -- 2. SECTION: BOOTH CLAIM AUTOMATION
    ----------------------------------------------------------------------------
    local claimSection = BoothTab:CreateSection({
        Title = "Booth Claim Automation",
        Subtitle = "Auto Claim Free Booths",
        Opened = false
    })

    claimSection:AddToggle("AutoClaimBoothToggle", {
        Title = "Auto Claim Booth",
        Description = "Teleports to the closest available booth and secures it via direct server remote",
        Default = Config.AutoClaimBooth == true,
        Callback = function(val)
            elevateThread()
            Config.AutoClaimBooth = (val == true)
            Config.Save()
            if Config.AutoClaimBooth then
                BoothModule.StartAutoClaimLoop()
            else
                BoothModule.StopAutoClaimLoop()
            end
            UILibrary:Notify({
                Title = "Auto Claim Booth",
                Content = val and "Auto Claim active! Securing closest free booth." or "Auto Claim disabled.",
                Duration = 3
            })
        end
    })

    claimSection:AddButton({
        Title = "Instant Claim Nearest Free Booth",
        Description = "One-click teleport directly to the nearest unclaimed booth and fires claim remote",
        Callback = function()
            elevateThread()
            UILibrary:Notify({
                Title = "Claiming Booth",
                Content = "Locating nearest free booth and securing ownership...",
                Duration = 2.5
            })

            local skin = Config.SelectedBoothSkin or "Default"
            local success, res = BoothModule.ClaimNearestBooth(skin)

            if success then
                UILibrary:Notify({
                    Title = "Booth Claimed",
                    Content = "Successfully claimed booth: " .. tostring(res):sub(1, 8) .. "!",
                    Duration = 4
                })
            else
                UILibrary:Notify({
                    Title = "Claim Failed",
                    Content = tostring(res),
                    Duration = 3.5
                })
            end
        end
    })

    ----------------------------------------------------------------------------
    -- 3. SECTION: BOOTH CUSTOMIZATION & SKINS
    ----------------------------------------------------------------------------
    local skinSection = BoothTab:CreateSection({
        Title = "Booth Customization & Skins",
        Subtitle = "Plaza Aesthetics & Styling",
        Opened = false
    })

    local function getFormattedSkinOptions()
        elevateThread()
        local available = BoothModule.GetAvailableSkins()
        local owned = BoothModule.GetOwnedSkins()
        local options = {}

        for _, skin in ipairs(available) do
            local isOwned = table.find(owned, skin) ~= nil
            local label = isOwned and (skin .. " [Owned]") or (skin .. " [Locked]")
            table.insert(options, label)
        end

        if #options == 0 then
            table.insert(options, "Default [Owned]")
        end

        return options
    end

    local function parseSkinFromLabel(label)
        if not label then return "Default" end
        local raw = label:match("^(.-)%s*%[")
        if raw and raw ~= "" then
            return raw:match("^%s*(.-)%s*$")
        end
        return label
    end

    local function getFormattedCurrentSkin()
        elevateThread()
        local current = Config.SelectedBoothSkin or "Default"
        local owned = BoothModule.GetOwnedSkins()
        local isOwned = table.find(owned, current) ~= nil
        return isOwned and (current .. " [Owned]") or (current .. " [Locked]")
    end

    local function applySkinDirect(skinName)
        elevateThread()
        skinName = skinName or Config.SelectedBoothSkin or "Default"
        local applyFn = BoothModule.ApplySkin or BoothModule.EquipSkin
        if typeof(applyFn) == "function" then
            return applyFn(skinName)
        end
        return false, "ApplySkin remote function unavailable."
    end

    skinSection:AddToggle("AutoApplyBoothSkinToggle", {
        Title = "Auto Apply Selected Skin",
        Description = "Automatically applies your chosen skin whenever you claim a booth or join a server",
        Default = Config.AutoApplyBoothSkin == true,
        Callback = function(val)
            elevateThread()
            Config.AutoApplyBoothSkin = (val == true)
            Config.Save()
            if Config.AutoApplyBoothSkin then
                local myBooth = BoothModule.GetMyBooth()
                if myBooth then
                    applySkinDirect(Config.SelectedBoothSkin)
                end
            end
            UILibrary:Notify({
                Title = "Auto Apply Skin",
                Content = val and "Auto Apply active! Selected booth skin will be maintained." or "Auto Apply Skin disabled.",
                Duration = 3
            })
        end
    })

    local skinDropdown = nil
    skinDropdown = skinSection:AddDropdown("SelectBoothSkinDropdown", {
        Title = "Select Booth Skin",
        Description = "Browse all skins from game registry with live [Owned] and [Locked] indicators",
        Values = getFormattedSkinOptions(),
        Default = getFormattedCurrentSkin(),
        Multi = false,
        Callback = function(val)
            elevateThread()
            local rawSkin = parseSkinFromLabel(val)
            Config.SelectedBoothSkin = rawSkin
            Config.Save()
            if Config.AutoApplyBoothSkin then
                applySkinDirect(rawSkin)
            end
        end
    })

    skinSection:AddButton({
        Title = "Apply Skin to My Booth Now",
        Description = "Transmits direct skin application remotes to update your 3D booth model",
        Callback = function()
            elevateThread()
            local skin = Config.SelectedBoothSkin or "Default"
            local success, msg = applySkinDirect(skin)
            UILibrary:Notify({
                Title = "Booth Skin",
                Content = tostring(msg or "Skin applied!"),
                Duration = 3.5
            })
        end
    })

    skinSection:AddButton({
        Title = "Teleport to My Booth",
        Description = "Teleports character directly in front of your claimed booth",
        Callback = function()
            elevateThread()
            local success, msg = BoothModule.TeleportToMyBooth()
            UILibrary:Notify({
                Title = "Booth Teleport",
                Content = tostring(msg),
                Duration = 3.5
            })
        end
    })

    ----------------------------------------------------------------------------
    -- 4. SECTION: SERVER HOPPING & ROTATION
    ----------------------------------------------------------------------------
    local hopSection = BoothTab:CreateSection({
        Title = "Server Hopping & Rotation",
        Subtitle = "Auto Hop on Low Population or Stay Duration",
        Opened = false
    })

    hopSection:AddToggle("EnableTimedServerHopToggle", {
        Title = "Enable Auto Server Hop",
        Description = "Automatically rotates to a populated server when player count drops below minimum or stay duration is reached",
        Default = Config.AutoServerHop == true,
        Flag = "AutoServerHop",
        Callback = function(val)
            elevateThread()
            BoothModule.SetAutoServerHop(val)
            UILibrary:Notify({
                Title = "Auto Server Hop",
                Content = val and string.format("Auto Server Hop enabled! Min players: %d • Stay: %d Mins.", tonumber(Config.MinHopPlayers) or 10, tonumber(Config.BoothStayDuration) or 30) or "Auto Server Hop disabled.",
                Duration = 3
            })
        end
    })

    hopSection:AddSlider("MinPlayersHopSlider", {
        Title = "Min Players in Server",
        Description = "If server has fewer players than this (upon joining or while AFK), auto-hop immediately to a busier server",
        Min = 1,
        Max = 25,
        Step = 1,
        Suffix = " Players",
        Default = math.clamp(tonumber(Config.MinHopPlayers) or 10, 1, 25),
        Flag = "MinHopPlayers",
        Callback = function(val)
            local num = tonumber(val)
            if num and num >= 1 then
                Config.MinHopPlayers = math.floor(num)
                Config.Save()
            end
        end
    })

    hopSection:AddSlider("StayDurationSlider", {
        Title = "Max Stay Duration",
        Description = "Maximum minutes to stay in current server before automatic server hop",
        Min = 5,
        Max = 120,
        Step = 5,
        Suffix = " Mins",
        Default = math.clamp(tonumber(Config.BoothStayDuration) or 30, 5, 120),
        Flag = "BoothStayDuration",
        Callback = function(val)
            local num = tonumber(val)
            if num and num >= 5 then
                Config.BoothStayDuration = num
                Config.Save()
            end
        end
    })

    local kvStayCountdown = hopSection:AddKeyValue({
        Title = "Server Hop Status",
        Value = "Disabled",
        ValueColor = Color3.fromRGB(140, 128, 172)
    })

    hopSection:AddDualButton({
        LeftTitle = "Hop Server Now",
        LeftCallback = function()
            elevateThread()
            if PlayerModule.IsHopping then return end
            UILibrary:Notify({
                Title = "Server Hop",
                Content = "Searching for an active Trade World server...",
                Duration = 3
            })
            PlayerModule.ServerHop()
        end,
        RightTitle = "Reset Stay Timer",
        RightCallback = function()
            elevateThread()
            if typeof(BoothModule.ResetStayTimer) == "function" then
                BoothModule.ResetStayTimer()
            else
                BoothModule.StayTimerStart = tick()
            end
            UILibrary:Notify({
                Title = "Stay Timer Reset",
                Content = string.format("Stay duration timer reset (%d Mins).", tonumber(Config.BoothStayDuration) or 30),
                Duration = 3
            })
        end
    })

    ----------------------------------------------------------------------------
    -- 5. REACTIVE LIVE TELEMETRY UPDATER
    ----------------------------------------------------------------------------
    local lastOwnedSkinCount = 0

    local function updateTelemetry()
        elevateThread()
        if not (Window and Window.Gui and Window.Gui.Parent) then return end

        local stats = BoothModule.GetServerBoothStats()
        local myBooth = stats.myBooth
        local currentPlayers = #Services.Players:GetPlayers()
        local minPlayers = tonumber(Config.MinHopPlayers) or 10

        -- 1. Card 1: Your Booth Status
        local boothVal, boothSub, boothCol
        if myBooth then
            local activeSkin = myBooth.activeSkin or "Default"
            local info = BoothModule.GetSkinInfo(activeSkin)
            local dName = (info and info.DisplayName) or activeSkin
            boothVal = "Claimed (" .. tostring(myBooth.uuid):sub(1, 8) .. ")"
            boothSub = "Skin: " .. dName
            boothCol = Color3.fromRGB(52, 211, 153)

            kvBoothClaim:SetValue("Claimed (" .. tostring(myBooth.uuid) .. ")", Color3.fromRGB(52, 211, 153))
            kvActiveSkin:SetValue(dName, Color3.fromRGB(168, 85, 247))

            -- Auto apply skin maintenance check
            if Config.AutoApplyBoothSkin and Config.SelectedBoothSkin and activeSkin ~= Config.SelectedBoothSkin then
                applySkinDirect(Config.SelectedBoothSkin)
            end
        else
            boothVal = "Scanning..."
            boothSub = "No booth claimed"
            boothCol = Color3.fromRGB(244, 63, 94)

            kvBoothClaim:SetValue("No booth claimed in server", Color3.fromRGB(244, 63, 94))
            kvActiveSkin:SetValue(Config.SelectedBoothSkin or "Default", Color3.fromRGB(140, 128, 172))
        end
        statGrid:UpdateCard(1, boothVal, boothSub, boothCol)

        -- 2. Card 2: Plaza Zone Distance
        local dist = stats.plazaDistance or 0
        local zoneCol = stats.plazaZoneColor or Color3.fromRGB(52, 211, 153)
        local zoneShort = stats.plazaZoneShort or "Center"
        statGrid:UpdateCard(2, string.format("%d studs", dist), zoneShort, zoneCol)

        -- 3. Card 3: Server Booths (Free / Total / Occupied)
        local boothCountCol = stats.freeBooths > 0 and Color3.fromRGB(96, 165, 250) or Color3.fromRGB(244, 63, 94)
        statGrid:UpdateCard(
            3,
            string.format("%d Free", stats.freeBooths),
            string.format("%d/%d Occupied", stats.claimedBooths, stats.totalBooths),
            boothCountCol
        )

        -- 4. Card 4 & Stay Timer KeyValue: Auto Server Hop
        local hopActive, hasBooth, remaining, _, _, _, hopShort = BoothModule.GetStayStatus()
        local hopVal, hopSub, hopCol
        local kvStayVal, kvStayCol

        if not Config.AutoServerHop then
            hopVal = "Disabled"
            hopSub = "Standby"
            hopCol = Color3.fromRGB(140, 128, 172)
            kvStayVal = "Disabled"
            kvStayCol = Color3.fromRGB(140, 128, 172)
        elseif minPlayers > 0 and currentPlayers < minPlayers then
            hopVal = "Active"
            hopSub = string.format("Low Pop (%d/%d)", currentPlayers, minPlayers)
            hopCol = Color3.fromRGB(244, 63, 94)
            kvStayVal = string.format("Low Pop (%d/%d Players) - Hopping...", currentPlayers, minPlayers)
            kvStayCol = Color3.fromRGB(244, 63, 94)
        elseif not hasBooth and stats.totalBooths > 0 and stats.freeBooths == 0 then
            hopVal = "Active"
            hopSub = "Plaza Full (0 Free)"
            hopCol = Color3.fromRGB(244, 63, 94)
            kvStayVal = "Plaza Full (0 Free Booths) - Hopping..."
            kvStayCol = Color3.fromRGB(244, 63, 94)
        elseif not hasBooth then
            hopVal = "Active"
            hopSub = "Waiting for Booth"
            hopCol = Color3.fromRGB(251, 191, 36)
            kvStayVal = "Waiting for Claimed Booth..."
            kvStayCol = Color3.fromRGB(251, 191, 36)
        else
            local mins = math.floor(remaining / 60)
            local secs = math.floor(remaining % 60)
            local timeFormatted = string.format("%02d:%02d", mins, secs)
            hopVal = "Active"
            hopSub = string.format("Remaining: %s", timeFormatted)
            hopCol = Color3.fromRGB(52, 211, 153)
            kvStayVal = string.format("%s Remaining (Duration: %d Mins)", timeFormatted, tonumber(Config.BoothStayDuration) or 30)
            kvStayCol = Color3.fromRGB(52, 211, 153)
        end

        statGrid:UpdateCard(4, hopVal, hopSub, hopCol)
        kvStayCountdown:SetValue(kvStayVal, kvStayCol)

        -- Live sync skin catalog if player unlocked/acquired new skins
        local owned = BoothModule.GetOwnedSkins()
        if #owned ~= lastOwnedSkinCount then
            lastOwnedSkinCount = #owned
            if skinDropdown then
                skinDropdown:Refresh(getFormattedSkinOptions(), getFormattedCurrentSkin())
            end
        end
    end

    -- Hook stay timer reactive event
    BoothModule.OnStayTimerUpdate = function()
        updateTelemetry()
    end

    -- Ensure AutoClaim and AutoServerHop loops are synced with saved config on tab build
    local genv = (typeof(getgenv) == "function" and getgenv()) or _G
    if Config.AutoClaimBooth then
        if not (genv._GAG_TW_ActiveThreads and genv._GAG_TW_ActiveThreads["GAG_TW_AutoClaimBooth"]) then
            BoothModule.StartAutoClaimLoop()
        end
    end
    if Config.AutoServerHop then
        if not (genv._GAG_TW_ActiveThreads and genv._GAG_TW_ActiveThreads["GAG_TW_TimedBoothServerHop"]) then
            BoothModule.StartTimedHopLoop()
        end
    end

    -- Initial update & background monitor thread
    task.spawn(function()
        task.wait(0.3)
        updateTelemetry()
    end)

    Utils.SafeThread("GAG_TW_BoothStatusMonitor", function()
        if Utils.ShouldRefreshTab(Window, BoothTab) then
            updateTelemetry()
        end
        task.wait(1.5)
    end)

    if Services.Players then
        Utils.TrackConnection(Services.Players.PlayerAdded:Connect(function()
            task.wait(1.0)
            updateTelemetry()
        end))
        Utils.TrackConnection(Services.Players.PlayerRemoving:Connect(function()
            task.wait(0.5)
            updateTelemetry()
        end))
    end

    return BoothTab
end

return BoothTabBuilder

end

-- MODULE: src.tabs.listing_tab
__modules["src.tabs.listing_tab"] = function()
--[[
    Grow A Garden: Trade World - Tab: Pet Listing & Sales
    Direct Server Remote Architecture (100% Zero GUI Dependency)
    Crafted for Krexel Hub - Professional Fluid Obsidian Interface
--]]

local Config = __require("src.config")
local ListingModule = __require("src.modules.listing")
local BoothModule = __require("src.modules.booth")
local Utils = __require("src.core.utils")

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local ListingTabBuilder = {}

function ListingTabBuilder.Build(Window, UILibrary)
    elevateThread()

    local function notify(title, content, nType, duration)
        local opts = {
            Title = title,
            Content = content,
            Type = nType or "Info",
            Duration = duration or 3
        }
        if UILibrary and typeof(UILibrary.Notify) == "function" then
            UILibrary:Notify(opts)
        elseif Window and typeof(Window.Notify) == "function" then
            Window:Notify(opts)
        end
    end

    ----------------------------------------------------------------------------
    -- ROOT TAB CREATION
    ----------------------------------------------------------------------------
    local ListingTab = Window:CreateTab({
        Title = "Pet Listing & Sales",
        Icon = "sell"
    })

    ----------------------------------------------------------------------------
    -- 1. SECTION: LISTING TELEMETRY & INVENTORY
    ----------------------------------------------------------------------------
    local telemetrySection = ListingTab:CreateSection({
        Title = "Listing Telemetry & Inventory",
        Subtitle = "Plaza Listings & Safety Shield",
        Opened = true
    })

    -- 4 Bento Metric Cards
    local statGrid = telemetrySection:AddStatGrid({
        {
            Title = "Active Listings",
            Value = "0 Items",
            Subtext = "Items currently in booth",
            Color = Color3.fromRGB(251, 191, 36) -- Amber Gold
        },
        {
            Title = "Tradeable Pets",
            Value = "0 Pets",
            Subtext = "Ready in inventory",
            Color = Color3.fromRGB(52, 211, 153) -- Mint Emerald
        },
        {
            Title = "Protected Shield",
            Value = "0 Pets",
            Subtext = "100% immune Favorite/Equipped",
            Color = Color3.fromRGB(244, 63, 94) -- Rose Red Safety
        },
        {
            Title = "Configured Rules",
            Value = "0 Rules",
            Subtext = "Active filter criteria",
            Color = Color3.fromRGB(168, 85, 247) -- Krexel Violet
        }
    })

    local boothKV = telemetrySection:AddKeyValue({
        Title = "Booth Claim Status",
        Value = "Checking server booth...",
        ValueColor = Color3.fromRGB(180, 180, 192)
    })

    local engineKV = telemetrySection:AddKeyValue({
        Title = "Auto-Listing Engine",
        Value = Config.AutoListPets and "Active (Scanning)" or "Standby",
        ValueColor = Config.AutoListPets and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(140, 128, 172)
    })

    local function updateTelemetry()
        elevateThread()
        if not (Window and Window.Gui and Window.Gui.Parent)
            and not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then
            return
        end

        local rules = ListingModule.GetRules()
        local activeListings = ListingModule.GetActiveListings()
        local myBooth = BoothModule.GetMyBooth()
        local pets = ListingModule.GetTradeablePets()

        local readyCount = 0
        local protectedCount = 0
        local favCount = 0
        local eqCount = 0

        for _, p in ipairs(pets) do
            if p.isFavorite or p.isEquipped then
                protectedCount = protectedCount + 1
                if p.isFavorite then favCount = favCount + 1 end
                if p.isEquipped then eqCount = eqCount + 1 end
            elseif p.canList then
                readyCount = readyCount + 1
            end
        end

        -- Update 4 Bento Metric Cards
        local activeColor = #activeListings > 0 and Color3.fromRGB(251, 191, 36) or Color3.fromRGB(180, 180, 192)
        statGrid:UpdateCard(1, tostring(#activeListings) .. " Items", "Items currently in booth", activeColor)

        local readyColor = readyCount > 0 and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(180, 180, 192)
        statGrid:UpdateCard(2, tostring(readyCount) .. " Pets", "Ready in inventory", readyColor)

        local shieldSub = (protectedCount > 0)
            and string.format("%d Fav • %d Equipped (Immune)", favCount, eqCount)
            or "100% immune Favorite/Equipped"
        statGrid:UpdateCard(3, tostring(protectedCount) .. " Pets", shieldSub, Color3.fromRGB(244, 63, 94))

        local rulesColor = #rules > 0 and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(180, 180, 192)
        statGrid:UpdateCard(4, tostring(#rules) .. " Rules", "Active filter criteria", rulesColor)

        -- Update KeyValues
        if myBooth then
            boothKV:SetValue(
                string.format("Claimed (%s)", tostring(myBooth.uuid):sub(1, 8)),
                Color3.fromRGB(52, 211, 153)
            )
        else
            boothKV:SetValue(
                "Not Claimed",
                Color3.fromRGB(244, 63, 94)
            )
        end

        local isEngineActive = (Config.AutoListPets == true)
        engineKV:SetValue(
            isEngineActive and "Active (Scanning)" or "Standby",
            isEngineActive and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(140, 128, 172)
        )
    end

    ----------------------------------------------------------------------------
    -- 2. SECTION: AUTO LISTING AUTOMATION
    ----------------------------------------------------------------------------
    local autoSection = ListingTab:CreateSection({
        Title = "Auto Listing Automation",
        Subtitle = "Engine Controls & Safe Throttling",
        Opened = false
    })

    autoSection:AddToggle({
        Title = "Master Auto List Pets",
        Description = "Master switch for continuous inventory scanning and automatic booth listing. Favorited & Equipped pets are 100% immune and will NEVER be listed.",
        Default = Config.AutoListPets,
        Flag = "AutoListPets",
        Callback = function(val)
            elevateThread()
            ListingModule.SetAutoListing(val)
            updateTelemetry()
            notify(
                "Auto List Pets",
                val and "Auto Listing Engine started! Scanning inventory against rules..." or "Auto Listing Engine paused.",
                val and "Success" or "Info",
                2.5
            )
        end
    })

    autoSection:AddSlider({
        Title = "Listing Delay / Throttle",
        Description = "Safe throttle between listing remote calls to prevent Roblox server rate-limiting (3.0s - 10.0s)",
        Min = 3.0,
        Max = 10.0,
        Default = math.clamp(tonumber(Config.ListingDelay) or 5.5, 3.0, 10.0),
        Step = 0.5,
        Suffix = "s",
        Flag = "ListingDelay",
        Callback = function(val)
            Config.ListingDelay = tonumber(val) or 5.5
            Config.Save()
        end
    })

    autoSection:AddToggle({
        Title = "Auto-Relist Sold Pets",
        Description = "Automatically scans and relists matching pets to keep your booth slots filled as items are sold",
        Default = if Config.AutoRelistSold ~= nil then Config.AutoRelistSold else true,
        Flag = "AutoRelistSold",
        Callback = function(val)
            Config.AutoRelistSold = (val == true)
            Config.Save()
        end
    })

    autoSection:AddToggle({
        Title = "Ignore Non-Matching Pets",
        Description = "Strictly leave all pets untouched in inventory if they do not match configured criteria rules",
        Default = if Config.IgnoreNonMatching ~= nil then Config.IgnoreNonMatching else true,
        Flag = "IgnoreNonMatching",
        Callback = function(val)
            Config.IgnoreNonMatching = (val == true)
            Config.Save()
        end
    })

    ----------------------------------------------------------------------------
    -- 3. SECTION: PET LISTING RULE BUILDER
    ----------------------------------------------------------------------------
    local criteriaSection = ListingTab:CreateSection({
        Title = "Pet Listing Rule Builder",
        Subtitle = "Multi-Criteria Criteria & Pricing",
        Opened = false
    })

    -- Game Species Population
    local allGamePets = ListingModule.GetAllGamePets()
    local speciesOptions = {}
    for _, s in ipairs(allGamePets) do
        if s ~= "All" and s ~= "All Pets" then
            table.insert(speciesOptions, s)
        end
    end

    local defaultSpeciesSelection = Utils.NormalizeMultiSelection(Config.DraftRulePetTypes)

    criteriaSection:AddDropdown({
        Title = "Target Pet Species",
        Description = string.format("Select species to target (%d game species registered). Leave empty = Any Pet.", #speciesOptions),
        Options = speciesOptions,
        Default = defaultSpeciesSelection,
        Multi = true,
        Searchable = true,
        Flag = "DraftRulePetTypes",
        Callback = function(val)
            Config.DraftRulePetTypes = Utils.NormalizeMultiSelection(val)
            Config.Save()
        end
    })

    local allGameMutations = Utils.GetAllGameMutations()
    local mutationOptions = {}
    for _, m in ipairs(allGameMutations) do
        if m ~= "All" and m ~= "All Mutations" then
            table.insert(mutationOptions, m)
        end
    end

    local defaultMutationSelection = Utils.NormalizeMultiSelection(Config.DraftRuleMutations)

    criteriaSection:AddDropdown({
        Title = "Target Mutation",
        Description = string.format("Select pet mutation(s) to target (%d mutations registered). Leave empty = Any Mutation.", #mutationOptions),
        Options = mutationOptions,
        Default = defaultMutationSelection,
        Multi = true,
        Searchable = true,
        Flag = "DraftRuleMutations",
        Callback = function(val)
            Config.DraftRuleMutations = Utils.NormalizeMultiSelection(val)
            Config.Save()
        end
    })

    local function formatWeightStr(w)
        local n = tonumber(w) or 0
        if n % 1 == 0 then
            return string.format("%d", n)
        elseif (n * 10) % 1 == 0 then
            return string.format("%.1f", n)
        else
            return string.format("%.2f", n)
        end
    end

    local defMinW = tonumber(Config.DraftRuleMinWeight) or 0
    local defMaxW = tonumber(Config.DraftRuleMaxWeight) or 0
    if defMaxW >= 999999 then defMaxW = 0 end
    local defMinLv = math.floor(tonumber(Config.DraftRuleMinLevel) or 0)
    local defMaxLv = math.floor(tonumber(Config.DraftRuleMaxLevel) or 0)
    if defMaxLv >= 999999 then defMaxLv = 0 end

    criteriaSection:AddInput({
        Title = "Min Weight (KG)",
        Description = "Minimum pet weight in KG (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defMinW),
        Numeric = true,
        Flag = "DraftRuleMinWeight",
        Callback = function(val)
            Config.DraftRuleMinWeight = math.max(0, tonumber(val) or 0)
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Max Weight (KG)",
        Description = "Maximum pet weight in KG (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defMaxW),
        Numeric = true,
        Flag = "DraftRuleMaxWeight",
        Callback = function(val)
            Config.DraftRuleMaxWeight = math.max(0, tonumber(val) or 0)
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Min Level",
        Description = "Minimum pet level (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defMinLv),
        Numeric = true,
        Flag = "DraftRuleMinLevel",
        Callback = function(val)
            Config.DraftRuleMinLevel = math.max(0, math.floor(tonumber(val) or 0))
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Max Level",
        Description = "Maximum pet level (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defMaxLv),
        Numeric = true,
        Flag = "DraftRuleMaxLevel",
        Callback = function(val)
            Config.DraftRuleMaxLevel = math.max(0, math.floor(tonumber(val) or 0))
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Target Price (Tokens)",
        Description = "Exact sale price in Tokens when listing matching pets in your booth",
        Placeholder = "1000",
        Default = tostring(Config.DraftRulePrice or 1000),
        Numeric = true,
        Flag = "DraftRulePrice",
        Callback = function(val)
            local n = tonumber(val)
            if n and n > 0 then
                Config.DraftRulePrice = math.floor(n)
                Config.Save()
            end
        end
    })

    -- Forward declarations for dynamic rules updating
    local updateRulesUI = nil
    local removeRuleDropdown = nil
    local selectedRuleToRemove = nil

    local function formatRuleSummary(r)
        local speciesStr = "Any Pet"
        if type(r.petTypes) == "table" and #r.petTypes > 0 then
            speciesStr = table.concat(r.petTypes, ", ")
        elseif r.petType and r.petType ~= "" and r.petType ~= "All" and r.petType ~= "All Pets" then
            speciesStr = r.petType
        end
        local mutStr = (type(r.mutations) == "table" and #r.mutations > 0) and table.concat(r.mutations, ", ") or "Any Mutation"
        local minW = tonumber(r.minWeight) or 0
        local maxW = tonumber(r.maxWeight) or 0
        local minWStr = (minW <= 0) and "0" or (formatWeightStr(minW) .. " kg")
        local maxWStr = (maxW <= 0 or maxW >= 999999) and "No Limit" or (formatWeightStr(maxW) .. " kg")
        local minLv = tonumber(r.minLevel) or 0
        local maxLv = tonumber(r.maxLevel) or 0
        local minLvStr = (minLv <= 0) and "0" or tostring(minLv)
        local maxLvStr = (maxLv <= 0 or maxLv >= 999999) and "No Limit" or tostring(maxLv)
        return speciesStr, mutStr, minWStr, maxWStr, minLvStr, maxLvStr
    end

    local function getRuleOptionsList()
        local rules = ListingModule.GetRules()
        if #rules == 0 then
            return { "(No Rules Configured)" }
        end
        local options = {}
        for i, r in ipairs(rules) do
            local sp, mut, minW, maxW, minLv, maxLv = formatRuleSummary(r)
            table.insert(options, string.format("[%d] %s | %s | %s-%s | Lv %s-%s | %s T", i, sp, mut, minW, maxW, minLv, maxLv, Utils.FormatWithCommas(r.price or 1000)))
        end
        return options
    end

    -- AddDualButton: Add Listing Rule / Clear All Rules
    criteriaSection:AddDualButton({
        LeftTitle = "Add Listing Rule",
        LeftCallback = function()
            elevateThread()
            local speciesNames = Utils.NormalizeMultiSelection(Config.DraftRulePetTypes)
            local mutationNames = Utils.NormalizeMultiSelection(Config.DraftRuleMutations)
            local minW = tonumber(Config.DraftRuleMinWeight) or 0
            local maxW = tonumber(Config.DraftRuleMaxWeight) or 0
            if maxW >= 999999 then maxW = 0 end
            local minLv = math.floor(tonumber(Config.DraftRuleMinLevel) or 0)
            local maxLv = math.floor(tonumber(Config.DraftRuleMaxLevel) or 0)
            if maxLv >= 999999 then maxLv = 0 end
            local price = math.max(1, math.floor(tonumber(Config.DraftRulePrice) or 1000))

            local ok, newRule = ListingModule.AddRule(speciesNames, mutationNames, minW, maxW, minLv, maxLv, price)
            if updateRulesUI then updateRulesUI() end
            updateTelemetry()

            if ok then
                local displaySp = (#speciesNames == 0) and "Any Pet" or ((#speciesNames > 2) and string.format("%d Species", #speciesNames) or table.concat(speciesNames, ", "))
                local displayMut = (#mutationNames == 0) and "Any Mutation" or ((#mutationNames > 2) and string.format("%d Mutations", #mutationNames) or table.concat(mutationNames, ", "))
                local maxWDisplay = (maxW <= 0) and "No Limit" or (formatWeightStr(maxW) .. " kg")
                local maxLvDisplay = (maxLv <= 0) and "No Limit" or tostring(maxLv)
                notify(
                    "Listing Rule Created",
                    string.format("Added: %s (%s) | %s kg - %s | Lv %d - %s @ %s Tokens.", displaySp, displayMut, formatWeightStr(minW), maxWDisplay, minLv, maxLvDisplay, Utils.FormatWithCommas(price)),
                    "Success",
                    4
                )
            else
                notify("Error", "Failed to add listing rule.", "Error", 2.5)
            end
        end,
        RightTitle = "Clear All Rules",
        RightCallback = function()
            elevateThread()
            ListingModule.ClearRules()
            if updateRulesUI then updateRulesUI() end
            updateTelemetry()
            notify(
                "Rules Cleared",
                "All auto-listing criteria rules have been removed.",
                "Info",
                2.5
            )
        end
    })

    -- Dynamic Display of Active Rules
    local rulesDisplayParagraph = criteriaSection:AddParagraph({
        Title = "Configured Listing Rules",
        Content = "<font color='#94A3B8'>Loading rules...</font>"
    })

    removeRuleDropdown = criteriaSection:AddDropdown({
        Title = "Select Rule to Delete",
        Description = "Choose an active rule from the queue to remove",
        Options = getRuleOptionsList(),
        Default = getRuleOptionsList()[1],
        Multi = false,
        Flag = "SelectedRuleToRemove",
        Callback = function(val)
            selectedRuleToRemove = val
        end
    })

    criteriaSection:AddButton({
        Title = "Remove Selected Rule",
        Description = "Deletes the chosen rule from your active auto-listing criteria queue",
        Callback = function()
            elevateThread()
            local target = selectedRuleToRemove or (removeRuleDropdown and removeRuleDropdown:GetValue())
            if not target or target == "(No Rules Configured)" or target == "" then
                notify(
                    "No Rule Selected",
                    "Please configure a rule first or select a valid rule from the list.",
                    "Warning",
                    2.5
                )
                return
            end

            local success, msg = ListingModule.RemoveRule(target)
            if updateRulesUI then updateRulesUI() end
            updateTelemetry()

            notify(
                success and "Rule Removed" or "Error",
                tostring(msg),
                success and "Success" or "Error",
                2.5
            )
        end
    })

    updateRulesUI = function()
        elevateThread()
        if not (Window and Window.Gui and Window.Gui.Parent)
            and not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then
            return
        end

        local rules = ListingModule.GetRules()

        if #rules == 0 then
            pcall(function()
                rulesDisplayParagraph:SetContent("No active listing rules. Build criteria above (Target Pet Species, Weight Range, Target Price) and click 'Add Listing Rule'.\n\n🛡 Strict Safety Shield: Favorited and Equipped pets are ALWAYS immune and will NEVER be listed.")
            end)
        else
            local lines = {}
            table.insert(lines, string.format("<b>Active Criteria Rules (%d Active):</b>", #rules))

            for i, r in ipairs(rules) do
                local sp, mut, minW, maxW, minLv, maxLv = formatRuleSummary(r)
                table.insert(lines, string.format(
                    "<b>[%d] %s</b> | Mut: <b>%s</b> | KG: <b>%s - %s</b> | Lv: <b>%s - %s</b> | Price: <b>%s Tokens</b>",
                    i, sp, mut, minW, maxW, minLv, maxLv, Utils.FormatWithCommas(r.price or 1000)
                ))
            end

            table.insert(lines, "\n🛡 <b>Strict Safety Shield:</b> Favorited & Equipped pets are 100% immune from listing.")
            if not Config.AutoListPets then
                table.insert(lines, "<font color='#FBBF24'><b>⚠️ Auto-Listing Engine is STANDBY!</b></font> Turn ON <b>'Master Auto List Pets'</b> above to start auto-listing.")
            else
                table.insert(lines, "<font color='#34D399'><b>● Auto-Listing Engine is RUNNING!</b></font> Scanning inventory for matching pets...")
            end

            pcall(function()
                rulesDisplayParagraph:SetContent(table.concat(lines, "\n"))
            end)
        end

        if removeRuleDropdown and typeof(removeRuleDropdown.SetValues) == "function" then
            local opts = getRuleOptionsList()
            removeRuleDropdown:SetValues(opts, opts[1])
            selectedRuleToRemove = opts[1]
        end
    end

    ----------------------------------------------------------------------------
    -- 4. SECTION: BOOTH MERCHANDISE MANAGER
    ----------------------------------------------------------------------------
    local merchandiseSection = ListingTab:CreateSection({
        Title = "Booth Merchandise Manager",
        Subtitle = "Live Booth Inventory & Cancel",
        Opened = false
    })

    local merchandiseParagraph = merchandiseSection:AddParagraph({
        Title = "Live Booth Merchandise",
        Content = "<font color='#94A3B8'>Fetching booth items from server...</font>"
    })

    local function updateMerchandiseUI()
        elevateThread()
        if not (Window and Window.Gui and Window.Gui.Parent)
            and not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then
            return
        end

        local active = ListingModule.GetActiveListings()

        if #active == 0 then
            pcall(function()
                merchandiseParagraph:SetContent("<font color='#94A3B8'>Your booth has no active listings currently.</font>")
            end)
        else
            local lines = {}
            table.insert(lines, string.format("<font color='#34D399'><b>Live Booth Merchandise (%d Items Listed):</b></font>", #active))

            for i = 1, math.min(15, #active) do
                local l = active[i]
                local shortUUID = tostring(l.listingUUID or l.itemId or "-"):sub(1, 8)
                local lv = math.max(1, tonumber(l.level) or 1)
                local curW = tonumber(l.weight) or 0
                local baseLv1 = tonumber(l.baseWeight)
                if (not baseLv1 or (lv > 1 and baseLv1 == curW)) and curW > 0 and Utils and Utils.CalculateLevel1Weight then
                    baseLv1 = Utils.CalculateLevel1Weight(curW, lv)
                end
                baseLv1 = baseLv1 or curW
                table.insert(lines, string.format(
                    "<b>• [%s] %s</b> (Lv %d • <font color='#60A5FA'><b>%.2f kg</b></font> <font color='#94A3B8'>[Base Lv 1: %.2f kg]</font>) — <font color='#FBBF24'><b>%s Tokens</b></font> <font color='#64748B' size='11'>[ID: %s]</font>",
                    tostring(l.petType or "Pet"),
                    tostring(l.name or "Pet"),
                    lv,
                    curW,
                    baseLv1,
                    Utils.FormatWithCommas(tonumber(l.price) or 0),
                    shortUUID
                ))
            end

            if #active > 15 then
                table.insert(lines, string.format("<font color='#94A3B8'>...and %d more items listed in booth</font>", #active - 15))
            end

            pcall(function()
                merchandiseParagraph:SetContent(table.concat(lines, "\n"))
            end)
        end
    end

    merchandiseSection:AddDualButton({
        LeftTitle = "Cancel All Active Listings",
        LeftCallback = function()
            elevateThread()
            notify(
                "Cancelling Listings",
                "Removing all active items from your booth...",
                "Warning",
                2
            )
            local cancelFn = ListingModule.CancelAllListings or ListingModule.RemoveAllListings
            local success, msg = cancelFn()
            updateMerchandiseUI()
            updateTelemetry()
            notify(
                success and "Listings Cancelled" or "Error",
                tostring(msg),
                success and "Success" or "Error",
                3
            )
        end,
        RightTitle = "Refresh Merchandise",
        RightCallback = function()
            elevateThread()
            updateMerchandiseUI()
            if updateRulesUI then updateRulesUI() end
            updateTelemetry()
            notify(
                "Refreshed",
                "Booth merchandise and listing telemetry refreshed.",
                "Info",
                2
            )
        end
    })

    ----------------------------------------------------------------------------
    -- 5. REACTIVE HOOKS & BACKGROUND THREADS
    ----------------------------------------------------------------------------
    ListingModule.OnRulesUpdated = function()
        elevateThread()
        if updateRulesUI then updateRulesUI() end
        updateTelemetry()
    end

    ListingModule.OnListingsUpdated = function()
        elevateThread()
        updateMerchandiseUI()
        updateTelemetry()
    end

    task.spawn(function()
        task.wait(0.5)
        if updateRulesUI then updateRulesUI() end
        updateMerchandiseUI()
        updateTelemetry()
    end)

    Utils.SafeThread("GAG_TW_ListingTabTelemetryMonitor", function()
        if Utils.ShouldRefreshTab(Window, ListingTab) then
            updateTelemetry()
        end
        task.wait(3.0)
    end)

    Utils.SafeThread("GAG_TW_ListingTabMerchandiseMonitor", function()
        if Utils.ShouldRefreshTab(Window, ListingTab) then
            updateMerchandiseUI()
        end
        task.wait(5.0)
    end)

    if Config.AutoListPets then
        local genv = (typeof(getgenv) == "function" and getgenv()) or _G
        if not (genv._GAG_TW_ActiveThreads and genv._GAG_TW_ActiveThreads["GAG_TW_AutoListPets"]) then
            ListingModule.StartAutoListingLoop()
        end
    end

    return ListingTab
end

return ListingTabBuilder

end

-- MODULE: src.tabs.snipe_tab
__modules["src.tabs.snipe_tab"] = function()
--[[
    Grow A Garden: Trade World - Tab: Pet Sniping & Market
    100% Native English Interface - Fluid Obsidian Architecture
    Direct Server Remote Sniping & Real-Time Marketplace Analytics
--]]

local Config = __require("src.config")
local SnipeModule = __require("src.modules.snipe")
local ListingModule = __require("src.modules.listing")
local Services = __require("src.core.services")
local Utils = __require("src.core.utils")

--------------------------------------------------------------------------------
-- STRICT THREAD ELEVATION GUARD
--------------------------------------------------------------------------------

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local SnipeTabBuilder = {}

function SnipeTabBuilder.Build(Window, UILibrary)
    elevateThread()

    local SnipeTab = Window:CreateTab({
        Title = "Pet Sniping & Market",
        Icon = "buy"
    })

    ----------------------------------------------------------------------------
    -- 1. SECTION: MARKETPLACE TELEMETRY (PLAZA SCANS & SNIPING STATS)
    ----------------------------------------------------------------------------
    local telemetrySection = SnipeTab:CreateSection({
        Title = "Marketplace Telemetry",
        Subtitle = "Plaza Scans & Sniping Stats",
        Opened = true
    })

    -- 4 Bento Metric Cards
    local statGrid = telemetrySection:AddStatGrid({
        {
            Title = "Available Listings",
            Value = "0 Listings",
            Subtext = "All plaza booths",
            Color = Color3.fromRGB(56, 189, 248) -- Sky Blue
        },
        {
            Title = "Sniped Pets",
            Value = "0 Pets",
            Subtext = "Successful purchases",
            Color = Color3.fromRGB(52, 211, 153) -- Emerald Mint
        },
        {
            Title = "Tokens Spent",
            Value = "0 Tokens",
            Subtext = "Total invested",
            Color = Color3.fromRGB(251, 191, 36) -- Amber Gold
        },
        {
            Title = "Active Filters",
            Value = "0 Filters",
            Subtext = "Configured criteria",
            Color = Color3.fromRGB(168, 85, 247) -- Krexel Violet
        }
    })

    -- KeyValue: Sniping Engine Status
    local engineKV = telemetrySection:AddKeyValue({
        Title = "Sniping Engine",
        Value = Config.AutoSnipePets and "Active (Scanning)" or "Standby (Idle)",
        ValueColor = Config.AutoSnipePets and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(148, 163, 184)
    })

    ----------------------------------------------------------------------------
    -- 2. SECTION: AUTO SNIPING ENGINE (TARGET EXECUTION & PURCHASE CONTROLS)
    ----------------------------------------------------------------------------
    local engineSection = SnipeTab:CreateSection({
        Title = "Auto Sniping Engine",
        Subtitle = "Target Execution & Purchase Controls",
        Opened = false
    })

    -- Toggle: Master Auto Snipe
    engineSection:AddToggle({
        Title = "Master Auto Snipe",
        Description = "Continuously scan plaza booths and automatically purchase matching pets via pure remote execution",
        Default = Config.AutoSnipePets,
        Callback = function(val)
            SnipeModule.SetAutoSnipe(val)
            pcall(function()
                engineKV:SetValue(
                    val and "Active (Scanning)" or "Standby (Idle)",
                    val and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(148, 163, 184)
                )
            end)
            UILibrary:Notify({
                Title = "Auto Sniping Engine",
                Content = val and "Master Auto Snipe active! Scanning plaza booths..." or "Master Auto Snipe paused (Standby).",
                Duration = 3
            })
        end
    })

    -- Slider: Plaza Scan Delay (Min: 0.5, Max: 5.0, Step: 0.25, Suffix: "s", Default: 1.5)
    engineSection:AddSlider({
        Title = "Plaza Scan Delay",
        Description = "Safe interval between plaza booth scans across all server players",
        Min = 0.5,
        Max = 5.0,
        Step = 0.25,
        Suffix = "s",
        Default = math.clamp(tonumber(Config.SnipeScanDelay) or 1.5, 0.5, 5.0),
        Callback = function(val)
            Config.SnipeScanDelay = tonumber(val) or 1.5
            Config.Save()
        end
    })

    -- Toggle: Auto Server Hop on No Targets
    engineSection:AddToggle({
        Title = "Auto Server Hop on No Targets",
        Description = "Automatically hops to another Trade World server if no matching targets are found after 3 sweeps",
        Default = Config.AutoHopNoSnipe,
        Callback = function(val)
            Config.AutoHopNoSnipe = (val == true)
            Config.Save()
            UILibrary:Notify({
                Title = "Plaza Server Hop",
                Content = val and "Auto Server Hop on No Targets enabled (hops after 3 sweeps)." or "Auto Server Hop on No Targets disabled.",
                Duration = 3
            })
        end
    })

    engineSection:AddInput({
        Title = "Minimum Tokens to Keep",
        Description = "Safety token reserve: stops sniping if purchase would drop balance below this (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(math.max(0, math.floor(tonumber(Config.SnipeSafetyLimit) or 0))),
        Numeric = true,
        Flag = "SnipeSafetyLimit",
        Callback = function(val)
            Config.SnipeSafetyLimit = math.max(0, math.floor(tonumber(val) or 0))
            Config.Save()
        end
    })

    ----------------------------------------------------------------------------
    -- 3. SECTION: SNIPE CRITERIA BUILDER (SPECIES, WEIGHT & PRICE TARGET)
    ----------------------------------------------------------------------------
    local criteriaSection = SnipeTab:CreateSection({
        Title = "Snipe Criteria Builder",
        Subtitle = "Species, Weight & Price Target",
        Opened = false
    })

    -- Build pet species list
    local rawGamePets = ListingModule.GetAllGamePets()
    local petSpeciesOptions = {}
    for _, sp in ipairs(rawGamePets) do
        if sp ~= "All" and sp ~= "All Pets" then
            table.insert(petSpeciesOptions, sp)
        end
    end

    local defaultSpeciesSelection = Utils.NormalizeMultiSelection(Config.DraftSnipePetTypes)

    -- Multi-Select Dropdown: Target Pet Species
    local speciesDropdown = criteriaSection:AddDropdown({
        Title = "Target Pet Species",
        Description = string.format("Select pet species to snipe (%d total game species). Leave empty = Any Pet.", #petSpeciesOptions),
        Options = petSpeciesOptions,
        Default = defaultSpeciesSelection,
        Multi = true,
        Searchable = true,
        Callback = function(val)
            Config.DraftSnipePetTypes = Utils.NormalizeMultiSelection(val)
            Config.Save()
        end
    })

    -- Multi-Select Dropdown: Target Mutation
    local allGameMutations = Utils.GetAllGameMutations()
    local mutationOptions = {}
    for _, m in ipairs(allGameMutations) do
        if m ~= "All" and m ~= "All Mutations" then
            table.insert(mutationOptions, m)
        end
    end

    local defaultMutationSelection = Utils.NormalizeMultiSelection(Config.DraftSnipeMutations)

    criteriaSection:AddDropdown({
        Title = "Target Mutation",
        Description = string.format("Select pet mutation(s) to snipe (%d mutations registered). Leave empty = Any Mutation.", #mutationOptions),
        Options = mutationOptions,
        Default = defaultMutationSelection,
        Multi = true,
        Searchable = true,
        Flag = "DraftSnipeMutations",
        Callback = function(val)
            Config.DraftSnipeMutations = Utils.NormalizeMultiSelection(val)
            Config.Save()
        end
    })

    -- Inputs: Min KG, Max KG, Min Level, Max Level (All default 0 = No Limit)
    local defSnipeMinW = tonumber(Config.DraftSnipeMinWeight) or 0
    local defSnipeMaxW = tonumber(Config.DraftSnipeMaxWeight) or 0
    if defSnipeMaxW >= 999999 then defSnipeMaxW = 0 end
    local defSnipeMinLv = math.floor(tonumber(Config.DraftSnipeMinLevel) or 0)
    local defSnipeMaxLv = math.floor(tonumber(Config.DraftSnipeMaxLevel) or 0)
    if defSnipeMaxLv >= 999999 then defSnipeMaxLv = 0 end

    criteriaSection:AddInput({
        Title = "Min Weight (KG)",
        Description = "Minimum pet weight in KG (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defSnipeMinW),
        Numeric = true,
        Flag = "DraftSnipeMinWeight",
        Callback = function(val)
            Config.DraftSnipeMinWeight = math.max(0, tonumber(val) or 0)
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Max Weight (KG)",
        Description = "Maximum pet weight in KG (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defSnipeMaxW),
        Numeric = true,
        Flag = "DraftSnipeMaxWeight",
        Callback = function(val)
            Config.DraftSnipeMaxWeight = math.max(0, tonumber(val) or 0)
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Min Level",
        Description = "Minimum pet level (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defSnipeMinLv),
        Numeric = true,
        Flag = "DraftSnipeMinLevel",
        Callback = function(val)
            Config.DraftSnipeMinLevel = math.max(0, math.floor(tonumber(val) or 0))
            Config.Save()
        end
    })

    criteriaSection:AddInput({
        Title = "Max Level",
        Description = "Maximum pet level (0 = No Limit)",
        Placeholder = "0",
        Default = tostring(defSnipeMaxLv),
        Numeric = true,
        Flag = "DraftSnipeMaxLevel",
        Callback = function(val)
            Config.DraftSnipeMaxLevel = math.max(0, math.floor(tonumber(val) or 0))
            Config.Save()
        end
    })

    -- Input: Maximum Purchase Price (Tokens) - No slider
    local dPrice = math.max(1, math.floor(tonumber(Config.DraftSnipeMaxPrice) or 2500))
    criteriaSection:AddInput({
        Title = "Maximum Purchase Price (Tokens)",
        Description = "Highest price in Tokens willing to spend (custom uncapped)",
        Placeholder = "2500",
        Default = tostring(dPrice),
        Numeric = true,
        Flag = "DraftSnipeMaxPrice",
        Callback = function(val)
            local n = tonumber(val)
            if n and n > 0 then
                Config.DraftSnipeMaxPrice = math.floor(n)
                Config.Save()
            end
        end
    })

    -- Rule cards display and removal dropdown forward declarations
    local rulesCard = nil
    local removeRuleDropdown = nil

    local function formatWeightStr(w)
        local n = tonumber(w) or 0
        if n % 1 == 0 then
            return string.format("%d", n)
        elseif (n * 10) % 1 == 0 then
            return string.format("%.1f", n)
        else
            return string.format("%.2f", n)
        end
    end

    local function formatSnipeRuleSummary(r)
        local spStr = "Any Pet"
        if type(r.petTypes) == "table" and #r.petTypes > 0 then
            spStr = table.concat(r.petTypes, ", ")
        elseif r.petType and r.petType ~= "" and r.petType ~= "All" and r.petType ~= "All Pets" then
            spStr = r.petType
        end
        local mutStr = (type(r.mutations) == "table" and #r.mutations > 0) and table.concat(r.mutations, ", ") or "Any Mutation"
        local minW = tonumber(r.minWeight) or 0
        local maxW = tonumber(r.maxWeight) or 0
        local minWStr = (minW <= 0) and "0" or (formatWeightStr(minW) .. " kg")
        local maxWStr = (maxW <= 0 or maxW >= 999999) and "No Limit" or (formatWeightStr(maxW) .. " kg")
        local minLv = tonumber(r.minLevel) or 0
        local maxLv = tonumber(r.maxLevel) or 0
        local minLvStr = (minLv <= 0) and "0" or tostring(minLv)
        local maxLvStr = (maxLv <= 0 or maxLv >= 999999) and "No Limit" or tostring(maxLv)
        local maxP = tonumber(r.maxPrice) or 2500
        return spStr, mutStr, minWStr, maxWStr, minLvStr, maxLvStr, maxP
    end

    local function getRuleOptionsList()
        local rules = SnipeModule.GetRules()
        if #rules == 0 then
            return { "(No Active Rules Configured)" }
        end
        local list = {}
        for i, r in ipairs(rules) do
            local sp, mut, minW, maxW, minLv, maxLv, maxP = formatSnipeRuleSummary(r)
            table.insert(list, string.format("[%d] %s | %s | %s-%s | Lv %s-%s | <= %s T", i, sp, mut, minW, maxW, minLv, maxLv, Utils.FormatWithCommas(maxP)))
        end
        return list
    end

    local function updateRulesDisplay()
        elevateThread()
        if not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then return end
        local rules = SnipeModule.GetRules()

        if rulesCard then
            if #rules == 0 then
                pcall(function()
                    rulesCard:SetContent("No active snipe rules configured. Set species, mutation, weight, level, and price above and click 'Add Snipe Rule'.")
                end)
            else
                local lines = {}
                for i, r in ipairs(rules) do
                    local sp, mut, minW, maxW, minLv, maxLv, maxP = formatSnipeRuleSummary(r)
                    table.insert(lines, string.format(
                        "<b>[%d] %s</b> | Mut: <b>%s</b> | KG: <b>%s - %s</b> | Lv: <b>%s - %s</b> | Max: <b>%s Tokens</b>",
                        i, sp, mut, minW, maxW, minLv, maxLv, Utils.FormatWithCommas(maxP)
                    ))
                end
                pcall(function()
                    rulesCard:SetContent(table.concat(lines, "\n"))
                end)
            end
        end

        if removeRuleDropdown and typeof(removeRuleDropdown.SetValues) == "function" then
            local opts = getRuleOptionsList()
            removeRuleDropdown:SetValues(opts)
            if opts[1] then
                removeRuleDropdown:SetValue(opts[1], false)
            end
        end
    end

    -- AddDualButton: Left: "Add Snipe Rule", Right: "Clear All Snipe Rules"
    criteriaSection:AddDualButton({
        LeftTitle = "Add Snipe Rule",
        LeftCallback = function()
            local speciesNames = Utils.NormalizeMultiSelection(Config.DraftSnipePetTypes)
            local mutationNames = Utils.NormalizeMultiSelection(Config.DraftSnipeMutations)
            local minW = tonumber(Config.DraftSnipeMinWeight) or 0.0
            local maxW = tonumber(Config.DraftSnipeMaxWeight) or 0.0
            if maxW >= 999999 then maxW = 0 end
            local minLv = math.floor(tonumber(Config.DraftSnipeMinLevel) or 0)
            local maxLv = math.floor(tonumber(Config.DraftSnipeMaxLevel) or 0)
            if maxLv >= 999999 then maxLv = 0 end
            local maxP = math.max(1, math.floor(tonumber(Config.DraftSnipeMaxPrice) or 2500))

            local ok, newRule = SnipeModule.AddRule(speciesNames, mutationNames, minW, maxW, minLv, maxLv, maxP)
            updateRulesDisplay()
            if SnipeModule.OnScanUpdated then pcall(SnipeModule.OnScanUpdated) end

            if ok then
                local spLabel = (#speciesNames == 0) and "Any Pet" or ((#speciesNames > 2) and string.format("%d Species", #speciesNames) or table.concat(speciesNames, ", "))
                local mutLabel = (#mutationNames == 0) and "Any Mutation" or ((#mutationNames > 2) and string.format("%d Mutations", #mutationNames) or table.concat(mutationNames, ", "))
                local maxWDisplay = (maxW <= 0) and "No Limit" or (formatWeightStr(maxW) .. " kg")
                local maxLvDisplay = (maxLv <= 0) and "No Limit" or tostring(maxLv)
                UILibrary:Notify({
                    Title = "Snipe Rule Added",
                    Content = string.format("Added: %s (%s) | %s kg - %s | Lv %d - %s | <= %s Tokens", spLabel, mutLabel, formatWeightStr(minW), maxWDisplay, minLv, maxLvDisplay, Utils.FormatWithCommas(maxP)),
                    Duration = 3.5
                })
            end
        end,
        RightTitle = "Clear All Snipe Rules",
        RightCallback = function()
            local ok, msg = SnipeModule.ClearRules()
            updateRulesDisplay()
            UILibrary:Notify({
                Title = "Snipe Rules Cleared",
                Content = tostring(msg or "All snipe rules have been cleared."),
                Duration = 3
            })
        end
    })

    -- Dynamic Display of Active Snipe Rules
    rulesCard = criteriaSection:AddParagraph({
        Title = "Active Snipe Criteria Rules",
        Content = "Loading active criteria..."
    })

    -- Delete individual rule controls
    local selectedRuleToDelete = nil
    removeRuleDropdown = criteriaSection:AddDropdown({
        Title = "Select Rule to Delete",
        Description = "Choose any active rule from the list above to delete",
        Options = getRuleOptionsList(),
        Default = getRuleOptionsList()[1],
        Multi = false,
        Searchable = true,
        Callback = function(val)
            selectedRuleToDelete = val
        end
    })

    criteriaSection:AddButton({
        Title = "Delete Selected Rule",
        Description = "Removes the selected rule from your active auto-snipe queue",
        Callback = function()
            local target = selectedRuleToDelete or (removeRuleDropdown and removeRuleDropdown:GetValue())
            if not target or target == "(No Active Rules Configured)" or target == "" then
                UILibrary:Notify({
                    Title = "No Rule Selected",
                    Content = "Please select an active rule from the dropdown first!",
                    Duration = 2.5
                })
                return
            end

            local ok, msg = SnipeModule.RemoveRule(target)
            updateRulesDisplay()
            UILibrary:Notify({
                Title = ok and "Rule Removed" or "Error",
                Content = tostring(msg),
                Duration = 3
            })
        end
    })

    ----------------------------------------------------------------------------
    -- 4. SECTION: RECENT SNIPE LOG (PURCHASE HISTORY & RECEIPTS)
    ----------------------------------------------------------------------------
    local logSection = SnipeTab:CreateSection({
        Title = "Recent Snipe Log",
        Subtitle = "Purchase History & Receipts",
        Opened = false
    })

    local snipeLogParagraph = logSection:AddParagraph({
        Title = "Purchase Receipts & Transaction Records",
        Content = "<font color='#94A3B8'>No snipe purchases recorded yet in this session.</font>"
    })

    local function updateRecentSnipeLog()
        elevateThread()
        if not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then return end
        local hist = SnipeModule.History or {}
        if #hist == 0 then
            pcall(function()
                snipeLogParagraph:SetContent("<font color='#94A3B8'>No snipe purchases recorded yet in this session.</font>")
            end)
            return
        end

        local lines = {}
        for i, h in ipairs(hist) do
            if i > 20 then break end
            local boothText = h.boothUUID and ("Booth #" .. tostring(h.boothUUID):sub(1, 8)) or ("Seller @" .. tostring(h.sellerName or "Unknown"))
            local timeStr = os.date("%X", h.time or os.time())
            table.insert(lines, string.format(
                "<font color='#34D399'>✔</font> <b>%s</b> (<font color='#60A5FA'>%.2f KG</font>) | <font color='#FBBF24'><b>%s Tokens</b></font> | %s | %s",
                tostring(h.name or h.petType or "Pet"),
                tonumber(h.weight) or 0.0,
                Utils.FormatWithCommas(h.price or 0),
                boothText,
                timeStr
            ))
        end
        pcall(function()
            snipeLogParagraph:SetContent(table.concat(lines, "\n"))
        end)
    end

    -- AddButton: Clear Snipe History
    logSection:AddButton({
        Title = "Clear Snipe History",
        Description = "Wipes recent purchase receipts and clears snipe telemetry counters",
        Callback = function()
            SnipeModule.ClearHistory()
            updateRecentSnipeLog()
            UILibrary:Notify({
                Title = "Snipe History Cleared",
                Content = "Recent purchase records and counters have been reset.",
                Duration = 2.5
            })
        end
    })

    ----------------------------------------------------------------------------
    -- 5. LIVE TELEMETRY UPDATE ENGINE
    ----------------------------------------------------------------------------
    local function updateTelemetry()
        elevateThread()
        if not (Window and Window.Gui and Window.Gui.Parent)
            and not (Window and Window.ScreenGui and Window.ScreenGui.Parent) then
            return
        end

        local totalListings = 0
        local okList, count = pcall(function()
            return SnipeModule.GetTotalAvailableListings()
        end)
        if okList and tonumber(count) then
            totalListings = count
        end

        local snipedCount, tokensSpent = SnipeModule.GetStats()
        local rules = SnipeModule.GetRules()

        elevateThread()

        local okCard, errCard = pcall(function()
            statGrid:UpdateCard(1, string.format("%d Listings", totalListings), "All plaza booths", Color3.fromRGB(56, 189, 248))
            statGrid:UpdateCard(2, string.format("%d Pets", snipedCount), "Successful purchases", Color3.fromRGB(52, 211, 153))
            statGrid:UpdateCard(3, string.format("%s Tokens", Utils.FormatWithCommas(tokensSpent)), "Total invested", Color3.fromRGB(251, 191, 36))
            statGrid:UpdateCard(4, string.format("%d Filters", #rules), "Configured criteria", Color3.fromRGB(168, 85, 247))
        end)
        if not okCard then
            warn("[SnipeTab UpdateCard Error]:", errCard)
        end

        pcall(function()
            engineKV:SetValue(
                Config.AutoSnipePets and "Active (Scanning)" or "Standby (Idle)",
                Config.AutoSnipePets and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(148, 163, 184)
            )
        end)
    end

    -- Background Telemetry Loop (Utils.SafeThread already loops)
    Utils.SafeThread("GAG_TW_SnipeTelemetryMonitor", function()
        if Utils.ShouldRefreshTab(Window, SnipeTab) then
            updateTelemetry()
        end
        task.wait(2.5)
    end)

    if Services.Players then
        Utils.TrackConnection(Services.Players.PlayerAdded:Connect(function()
            task.wait(1.5)
            updateTelemetry()
        end))
        Utils.TrackConnection(Services.Players.PlayerRemoving:Connect(function()
            task.wait(0.5)
            updateTelemetry()
        end))
    end

    SnipeModule.OnRulesUpdated = function()
        updateRulesDisplay()
        updateTelemetry()
    end

    SnipeModule.OnHistoryUpdated = function()
        updateRecentSnipeLog()
        updateTelemetry()
    end

    SnipeModule.OnScanUpdated = function()
        updateTelemetry()
    end

    -- Initial synchronization
    task.spawn(function()
        task.wait(0.5)
        updateRulesDisplay()
        updateRecentSnipeLog()
        updateTelemetry()
    end)

    if Config.AutoSnipePets then
        local genv = (typeof(getgenv) == "function" and getgenv()) or _G
        if not (genv._GAG_TW_ActiveThreads and genv._GAG_TW_ActiveThreads["GAG_TW_AutoSnipePets"]) then
            SnipeModule.StartAutoSnipeLoop()
        end
    end

    return SnipeTab
end

return SnipeTabBuilder

end

-- MODULE: src.tabs.system_tab
__modules["src.tabs.system_tab"] = function()
--[[
    Grow A Garden: Trade World - Tab: System & Utility
    100% User-Friendly Native English Interface (Fluid Obsidian Architecture)
    Movement, Physics, Optimization, Server Management, ESP Overlays, Webhook & Hub Configuration
--]]

local Config = __require("src.config")
local Services = __require("src.core.services")
local Utils = __require("src.core.utils")
local PlayerModule = __require("src.modules.player")
local Webhook = __require("src.core.webhook")

local function elevateThread()
    local setid = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(getgenv) == "function" and (getgenv().setthreadidentity or getgenv().set_thread_identity))
    if setid then pcall(setid, 8) end
end

local SystemTabBuilder = {}

function SystemTabBuilder.Build(Window, UILibrary)
    elevateThread()

    local SystemTab = Window:CreateTab({
        Title = "System & Utility",
        Icon = "settings"
    })

    ----------------------------------------------------------------------------
    -- 1. SECTION: MOVEMENT & SPEED
    ----------------------------------------------------------------------------
    local moveSection = SystemTab:CreateSection({
        Title = "Movement & Speed",
        Subtitle = "WalkSpeed, Jump & Fly",
        Opened = false
    })

    moveSection:AddToggle({
        Title = "Enable WalkSpeed",
        Description = "Toggle adjustable movement speed for your character",
        Default = Config.EnableWalkSpeed,
        Flag = "EnableWalkSpeed",
        Callback = function(val)
            Config.EnableWalkSpeed = val
            PlayerModule.SetWalkSpeed(Config.WalkSpeed, val)
            Config.Save()
        end
    })

    moveSection:AddSlider({
        Title = "WalkSpeed Value",
        Description = "Set character movement speed (Default: 16, Fast: 32 - 150)",
        Min = 16,
        Max = 150,
        Step = 1,
        Default = Config.WalkSpeed or 32,
        Suffix = " studs/s",
        Callback = function(val)
            local num = tonumber(val)
            if num and num > 0 then
                Config.WalkSpeed = num
                PlayerModule.SetWalkSpeed(num, Config.EnableWalkSpeed)
                Config.Save()
            end
        end
    })

    moveSection:AddToggle({
        Title = "Enable JumpPower",
        Description = "Toggle high jump velocity for your character",
        Default = Config.EnableJumpPower,
        Flag = "EnableJumpPower",
        Callback = function(val)
            Config.EnableJumpPower = val
            PlayerModule.SetJumpPower(Config.JumpPower, val)
            Config.Save()
        end
    })

    moveSection:AddSlider({
        Title = "JumpPower Value",
        Description = "Set character jump strength (Default: 50, High: 100 - 250)",
        Min = 50,
        Max = 250,
        Step = 5,
        Default = Config.JumpPower or 100,
        Suffix = " power",
        Callback = function(val)
            local num = tonumber(val)
            if num and num > 0 then
                Config.JumpPower = num
                PlayerModule.SetJumpPower(num, Config.EnableJumpPower)
                Config.Save()
            end
        end
    })

    moveSection:AddToggle({
        Title = "Infinite Jump",
        Description = "Jump continuously in mid-air without ground contact",
        Default = Config.InfiniteJump,
        Keybind = Enum.KeyCode.RightAlt,
        Flag = "InfiniteJump",
        Callback = function(val)
            Config.InfiniteJump = val
            PlayerModule.SetInfiniteJump(val)
            Config.Save()
        end
    })

    moveSection:AddToggle({
        Title = "Auto Jump",
        Description = "Periodically jump with natural timing variation to keep character active",
        Default = Config.AutoJump,
        Flag = "AutoJump",
        Callback = function(val)
            Config.AutoJump = val
            PlayerModule.SetAutoJump(val, Config.AutoJumpInterval)
            Config.Save()
        end
    })

    moveSection:AddSlider({
        Title = "Auto Jump Interval",
        Description = "Delay between jumps in seconds (Default: 300s = 5 Mins)",
        Min = 10,
        Max = 600,
        Step = 10,
        Default = Config.AutoJumpInterval or 300,
        Suffix = "s",
        Callback = function(val)
            local num = tonumber(val)
            if num and num > 0 then
                Config.AutoJumpInterval = num
                if Config.AutoJump then
                    PlayerModule.SetAutoJump(true, num)
                end
                Config.Save()
            end
        end
    })

    moveSection:AddToggle({
        Title = "Fly Mode",
        Description = "Freely fly across the map in any direction (WASD + Space/Shift)",
        Default = Config.Fly,
        Flag = "Fly",
        Callback = function(val)
            Config.Fly = val
            PlayerModule.SetFly(val, Config.FlySpeed)
            Config.Save()
        end
    })

    moveSection:AddSlider({
        Title = "Fly Speed",
        Description = "Flight movement velocity (Default: 50, Fast: 80 - 150)",
        Min = 10,
        Max = 200,
        Step = 5,
        Default = Config.FlySpeed or 50,
        Suffix = " studs/s",
        Callback = function(val)
            local num = tonumber(val)
            if num and num > 0 then
                Config.FlySpeed = num
                if Config.Fly then
                    PlayerModule.SetFly(true, num)
                end
                Config.Save()
            end
        end
    })

    ----------------------------------------------------------------------------
    -- 2. SECTION: PHYSICS & COLLISION
    ----------------------------------------------------------------------------
    local physicsSection = SystemTab:CreateSection({
        Title = "Physics & Collision",
        Subtitle = "Noclip, Gravity & Anti-Sit",
        Opened = false
    })

    physicsSection:AddToggle({
        Title = "Noclip",
        Description = "Allows character to pass through walls, booths, and barriers",
        Default = Config.Noclip,
        Keybind = Enum.KeyCode.V,
        Flag = "Noclip",
        Callback = function(val)
            Config.Noclip = val
            PlayerModule.SetNoclip(val)
            Config.Save()
        end
    })

    physicsSection:AddToggle({
        Title = "Low Gravity",
        Description = "Reduces gravity for lighter, floaty jumps across the plaza",
        Default = Config.LowGravity,
        Flag = "LowGravity",
        Callback = function(val)
            Config.LowGravity = val
            PlayerModule.SetLowGravity(val)
            Config.Save()
        end
    })

    physicsSection:AddToggle({
        Title = "Anti-Sit",
        Description = "Prevents your character from automatically sitting down on chairs or benches",
        Default = Config.AntiSit,
        Flag = "AntiSit",
        Callback = function(val)
            Config.AntiSit = val
            PlayerModule.SetAntiSit(val)
            Config.Save()
        end
    })

    ----------------------------------------------------------------------------
    -- 3. SECTION: PERFORMANCE & OPTIMIZATION
    ----------------------------------------------------------------------------
    local perfSection = SystemTab:CreateSection({
        Title = "Performance & Optimization",
        Subtitle = "FPS Booster, Graphics & Memory",
        Opened = false
    })

    perfSection:AddToggle({
        Title = "FPS Booster (Low Graphics)",
        Description = "Lowers graphics quality and optimizes lighting to maximize framerate and smoothness",
        Default = Config.FPSBooster,
        Flag = "FPSBooster",
        Callback = function(val)
            Config.FPSBooster = val
            PlayerModule.SetFPSBooster(val)
            Config.Save()
            Window:Notify({
                Title = "FPS Booster",
                Content = val and "Performance graphics enabled." or "Default graphics restored.",
                Duration = 2.5,
                Type = "Info"
            })
        end
    })

    perfSection:AddToggle({
        Title = "Super Potato Mode",
        Description = "Strips all textures, particles, decals, and post-effects for ultra-low spec devices",
        Default = Config.SuperPotatoMode,
        Flag = "SuperPotatoMode",
        Callback = function(val)
            Config.SuperPotatoMode = val
            PlayerModule.SetSuperPotatoMode(val)
            Config.Save()
            Window:Notify({
                Title = "Super Potato Mode",
                Content = val and "Super potato mode enabled." or "Default graphics restored.",
                Duration = 2.5,
                Type = "Info"
            })
        end
    })

    perfSection:AddToggle({
        Title = "Full Bright",
        Description = "Illuminates all dark areas of the trade plaza with ambient day lighting",
        Default = Config.FullBright,
        Flag = "FullBright",
        Callback = function(val)
            Config.FullBright = val
            PlayerModule.SetFullBright(val)
            Config.Save()
            Window:Notify({
                Title = "Full Bright",
                Content = val and "Full bright illumination enabled." or "Default lighting restored.",
                Duration = 2.5,
                Type = "Info"
            })
        end
    })

    perfSection:AddToggle({
        Title = "Disable 3D Rendering",
        Description = "Stops 3D viewport rendering to drastically save battery and GPU power",
        Default = Config.Disable3DRendering,
        Flag = "Disable3DRendering",
        Callback = function(val)
            Config.Disable3DRendering = val
            PlayerModule.Set3DRendering(val)
            Config.Save()
            Window:Notify({
                Title = "3D Rendering Saver",
                Content = val and "3D Rendering paused to conserve battery/GPU." or "3D Rendering restored.",
                Duration = 3,
                Type = "Info"
            })
        end
    })

    perfSection:AddSlider({
        Title = "FPS Cap Limiter",
        Description = "Set maximum client framerate cap (30 - 360 FPS)",
        Min = 30,
        Max = 360,
        Step = 15,
        Default = Config.TargetFPSCap or 165,
        Suffix = " FPS",
        Callback = function(val)
            local num = tonumber(val)
            if num and num > 0 then
                Config.TargetFPSCap = num
                PlayerModule.SetFPSCap(num)
                Config.Save()
            end
        end
    })

    ----------------------------------------------------------------------------
    -- 4. SECTION: SERVER MANAGEMENT
    ----------------------------------------------------------------------------
    local serverSection = SystemTab:CreateSection({
        Title = "Server Management",
        Subtitle = "Hop, Rejoin & JobId",
        Opened = false
    })

    serverSection:AddCopyBox({
        Title = "Server Job ID",
        Value = tostring(game.JobId ~= "" and game.JobId or "Local/Studio")
    })

    serverSection:AddDualButton({
        LeftTitle = "Rejoin Server",
        LeftCallback = function()
            Window:Notify({
                Title = "Rejoining",
                Content = "Reconnecting to current server instance...",
                Duration = 3,
                Type = "Info"
            })
            task.wait(0.6)
            PlayerModule.RejoinServer()
        end,
        RightTitle = "Server Hop (Trade World)",
        RightCallback = function()
            if PlayerModule.IsHopping then return end
            Window:Notify({
                Title = "Server Hop",
                Content = "Finding optimal Trade World server with open player slots...",
                Duration = 3,
                Type = "Info"
            })
            PlayerModule.ServerHop()
        end
    })

    local inputTargetJobId = ""

    serverSection:AddInput({
        Title = "Target Job ID",
        Description = "Type or paste target server Job ID string",
        Placeholder = "Example: ae66d6d1-81ff-41c6-b2ae-0ac94080de76",
        Finished = false,
        Callback = function(val)
            inputTargetJobId = tostring(val or ""):gsub("%s+", "")
        end
    })

    serverSection:AddButton({
        Title = "Join Target Job ID",
        Description = "Connect directly to the specified server Job ID",
        Callback = function()
            if inputTargetJobId == "" then
                Window:Notify({
                    Title = "Join Failed",
                    Content = "Please enter a valid Target Job ID in the input field first!",
                    Duration = 3.5,
                    Type = "Warning"
                })
                return
            end

            Window:Notify({
                Title = "Teleporting",
                Content = "Connecting to server: " .. inputTargetJobId:sub(1, 14) .. "...",
                Duration = 4,
                Type = "Info"
            })
            task.wait(0.5)
            PlayerModule.JoinJobId(inputTargetJobId)
        end
    })

    serverSection:AddButton({
        Title = "Hop to Least Populated Server",
        Description = "Finds and joins the public server with the lowest player count",
        Callback = function()
            Window:Notify({
                Title = "Server Hop",
                Content = "Scanning Roblox servers for lowest player count...",
                Duration = 3,
                Type = "Info"
            })
            PlayerModule.ServerHopLowestPlayers(function(chosen)
                Window:Notify({
                    Title = "Server Found",
                    Content = string.format("Joining server with %d/%d players...", chosen.playing or 0, chosen.maxPlayers or 0),
                    Duration = 4,
                    Type = "Success"
                })
            end)
        end
    })

    ----------------------------------------------------------------------------
    -- 5. SECTION: DISCORD WEBHOOK (100% TAP SIMULATOR REBORN UI/UX)
    ----------------------------------------------------------------------------
    local webhookSection = SystemTab:CreateSection({
        Title = "Discord Webhook",
        Subtitle = "Get Discord alerts on sales, listings & snipes",
        Opened = false
    })

    webhookSection:AddParagraph({
        Title = "How it works",
        Content = "Paste your Discord Webhook URL below and select which trade events you want to get notified about. Whenever an event matches your selection, a clean embed is sent straight to Discord!"
    })

    webhookSection:AddToggle({
        Title = "Enable Discord Webhook",
        Description = "Turns Discord webhook notifications on or off",
        Default = Config.WebhookEnabled,
        Flag = "WebhookEnabled",
        Callback = function(val)
            Config.WebhookEnabled = val
            Config.Save()
            Window:Notify({
                Title = "Discord Webhook",
                Content = val and "Webhook notifications enabled!" or "Webhook notifications disabled.",
                Duration = 2.0,
                Type = val and "Success" or "Info"
            })
        end
    })

    webhookSection:AddInput({
        Title = "Webhook URL",
        Description = "Paste your Discord channel Webhook URL",
        Placeholder = "https://discord.com/api/webhooks/...",
        Default = Config.WebhookURL or Config.WebhookUrl or "",
        Finished = true,
        Callback = function(val)
            local clean = tostring(val or ""):gsub("^%s+", ""):gsub("%s+$", "")
            Config.WebhookURL = clean
            Config.WebhookUrl = clean
            if clean ~= "" then
                Config.WebhookEnabled = true
            end
            Config.Save()
            Window:Notify({
                Title = "Webhook URL Saved",
                Content = (clean ~= "" and "Webhook URL saved successfully." or "Webhook URL cleared."),
                Duration = 2.5,
                Type = "Info"
            })
        end
    })

    webhookSection:AddInput({
        Title = "Mention User / Role ID (Optional)",
        Description = "Enter your Discord User ID to get pinged on events (or @everyone)",
        Placeholder = "Enter User ID or @everyone...",
        Default = Config.WebhookMentionID or Config.WebhookPingUserId or "",
        Finished = true,
        Callback = function(val)
            local clean = tostring(val or ""):gsub("^%s+", ""):gsub("%s+$", "")
            Config.WebhookMentionID = clean
            Config.WebhookPingUserId = clean
            Config.Save()
        end
    })

    local notifOptions = { "Pet Sold", "Pet Listed", "Pet Sniped", "Booth Claimed" }
    local defaultNotifs = Config.WebhookSelectedNotifications
    if type(defaultNotifs) ~= "table" or next(defaultNotifs) == nil then
        defaultNotifs = { "Pet Sold", "Pet Listed", "Pet Sniped", "Booth Claimed" }
    end

    webhookSection:AddDropdown({
        Title = "Select Events to Notify",
        Description = "Pick which trade events send Discord alerts (supports Select All / Clear All)",
        Options = notifOptions,
        Default = defaultNotifs,
        Multi = true,
        MultiSelect = true,
        Searchable = false,
        Flag = "WebhookSelectedNotifications",
        Callback = function(val)
            Config.WebhookSelectedNotifications = Utils.NormalizeMultiSelection(val)
            local set = {}
            if type(val) == "table" then
                for k, v in pairs(val) do
                    if type(k) == "string" and v == true then set[k:lower()] = true end
                    if type(v) == "string" then set[v:lower()] = true end
                end
            end
            Config.WebhookNotifySale = (set["pet sold"] == true)
            Config.WebhookOnSale = Config.WebhookNotifySale
            Config.WebhookNotifyListing = (set["pet listed"] == true)
            Config.WebhookOnList = Config.WebhookNotifyListing
            Config.WebhookNotifySnipe = (set["pet sniped"] == true)
            Config.WebhookOnSnipe = Config.WebhookNotifySnipe
            Config.WebhookNotifyClaim = (set["booth claimed"] == true)

            Config.Save()
            local count = 0
            for _ in pairs(set) do count = count + 1 end
            Window:Notify({
                Title = "Webhook Filter Updated",
                Content = string.format("%d trade event(s) selected for Discord alerts.", count),
                Duration = 2.0,
                Type = "Info"
            })
        end
    })

    webhookSection:AddButton({
        Title = "Test Webhook",
        Description = "Sends a test embed message to verify your Discord Webhook connection",
        Callback = function()
            Webhook.SendTestMessage(Window)
        end
    })

    ----------------------------------------------------------------------------
    -- 6. SECTION: THEME & VISUAL CUSTOMIZATION
    ----------------------------------------------------------------------------
    local themeSection = SystemTab:CreateSection({
        Title = "Theme & Visual Customization",
        Subtitle = "Live Accent",
        Columns = 2,
        Opened = false
    })

    local themePresets = {
        "Indigo (Default)",
        "Emerald Cyber",
        "Crimson Rose",
        "Amber Gold",
        "Sky Cyan",
        "Violet Pulse"
    }
    if Window and typeof(Window.GetThemePresets) == "function" then
        pcall(function()
            local p = Window:GetThemePresets()
            if p and #p > 0 then themePresets = p end
        end)
    end

    themeSection:AddDropdown({
        Title = "Live Theme Preset",
        Description = "Updates the accent color across all active components in real time",
        Options = themePresets,
        Default = Config.ThemePreset or "Indigo (Default)",
        Flag = "ActiveThemePreset",
        Callback = function(presetName)
            Config.ThemePreset = presetName
            Config.CustomAccentRGB = false
            if Window and typeof(Window.SetThemePreset) == "function" then
                Window:SetThemePreset(presetName)
            end
            Config.Save()
            Window:Notify({
                Title = "Theme Updated",
                Content = "Active preset: " .. tostring(presetName),
                Type = "Info",
                Duration = 2
            })
        end
    })

    local defaultAccentCol = Color3.fromRGB(94, 106, 210)
    if type(Config.CustomAccentRGB) == "table" and #Config.CustomAccentRGB == 3 then
        defaultAccentCol = Color3.fromRGB(Config.CustomAccentRGB[1], Config.CustomAccentRGB[2], Config.CustomAccentRGB[3])
    end

    themeSection:AddColorPicker({
        Title = "Custom UI Accent Color",
        Description = "Pick a custom accent color or enable Chroma rainbow mode for the UI",
        Default = defaultAccentCol,
        AllowRainbow = true,
        Callback = function(customAccent)
            if typeof(customAccent) == "Color3" then
                Config.CustomAccentRGB = {
                    math.floor(customAccent.R * 255 + 0.5),
                    math.floor(customAccent.G * 255 + 0.5),
                    math.floor(customAccent.B * 255 + 0.5)
                }
                Config.Save()
            end
            if Window and typeof(Window.SetAccent) == "function" then
                Window:SetAccent(customAccent)
            end
        end
    })

    themeSection:AddSlider({
        Title = "UI & Font Scale",
        Description = "Scale the entire interface and font sizing (80% to 130%)",
        Min = 80,
        Max = 130,
        Default = math.clamp(tonumber(Config.UIScalePercent) or 100, 80, 130),
        Step = 5,
        Suffix = "%",
        Flag = "UIScalePercent",
        Callback = function(pct)
            Config.UIScalePercent = tonumber(pct) or 100
            if Window and typeof(Window.SetScale) == "function" then
                Window:SetScale(Config.UIScalePercent / 100)
            end
            Config.Save()
        end
    })

    ----------------------------------------------------------------------------
    -- 7. SECTION: CONFIGURATION & STORAGE
    ----------------------------------------------------------------------------
    local configSection = SystemTab:CreateSection({
        Title = "Configuration & Storage",
        Subtitle = "Settings Storage & Hotkeys",
        Opened = false
    })

    configSection:AddKeybind({
        Title = "Menu Toggle Key",
        Description = "Keyboard key to show or hide the main interface",
        Default = Config.MinimizeKey or Enum.KeyCode.RightControl,
        Mode = "Toggle",
        Callback = function(key)
            if key then
                Config.MinimizeKey = key
                if Window and typeof(Window.SetToggleKey) == "function" then
                    Window:SetToggleKey(key)
                end
                Config.Save()
            end
        end
    })

    configSection:AddDualButton({
        LeftTitle = "Save Current Config",
        LeftCallback = function()
            Config.Save()
            Window:Notify({
                Title = "Config Saved",
                Content = "Current settings successfully saved to disk.",
                Duration = 3,
                Type = "Success"
            })
        end,
        RightTitle = "Reset to Default Config",
        RightCallback = function()
            Config.Reset()

            -- Reset in-engine states
            pcall(function()
                PlayerModule.SetWalkSpeed(16, false)
                PlayerModule.SetJumpPower(50, false)
                PlayerModule.SetInfiniteJump(false)
                PlayerModule.SetAutoJump(false)
                PlayerModule.SetFly(false)
                PlayerModule.SetNoclip(false)
                PlayerModule.SetLowGravity(false)
                PlayerModule.SetAntiSit(false)
                PlayerModule.SetFPSBooster(false)
                PlayerModule.SetSuperPotatoMode(false)
                PlayerModule.SetFullBright(false)
                PlayerModule.Set3DRendering(false)
                PlayerModule.SetFPSCap(165)
            end)

            if webhookUrlInput and typeof(webhookUrlInput.SetValue) == "function" then
                webhookUrlInput:SetValue("", false)
            end

            Window:Notify({
                Title = "Config Reset",
                Content = "All settings have been restored to default values.",
                Duration = 3,
                Type = "Info"
            })
        end
    })

    local pastedImportCode = ""

    configSection:AddInput({
        Title = "Import Configuration Code",
        Description = "Paste a shared configuration JSON string here (Press Enter to set)",
        Placeholder = "Paste JSON code...",
        Finished = true,
        Callback = function(val)
            pastedImportCode = tostring(val or "")
        end
    })

    configSection:AddDualButton({
        LeftTitle = "Export Config JSON",
        LeftCallback = function()
            local jsonStr, err = Config.ExportJSON()
            if not jsonStr then
                Window:Notify({
                    Title = "Export Failed",
                    Content = tostring(err or "Failed to encode configuration."),
                    Duration = 3,
                    Type = "Error"
                })
                return
            end

            local copied = false
            pcall(function()
                if typeof(setclipboard) == "function" then
                    setclipboard(jsonStr)
                    copied = true
                elseif typeof(toclipboard) == "function" then
                    toclipboard(jsonStr)
                    copied = true
                end
            end)

            if copied then
                Window:Notify({
                    Title = "Config Copied",
                    Content = "Configuration JSON copied to clipboard!",
                    Duration = 3.5,
                    Type = "Success"
                })
            else
                Window:Notify({
                    Title = "Clipboard Unavailable",
                    Content = "Could not access clipboard on this executor.",
                    Duration = 3,
                    Type = "Warning"
                })
            end
        end,
        RightTitle = "Import Config JSON",
        RightCallback = function()
            local codeToImport = pastedImportCode:match("^%s*(.-)%s*$")
            if not codeToImport or codeToImport == "" then
                pcall(function()
                    if typeof(getclipboard) == "function" then
                        codeToImport = getclipboard()
                    elseif typeof(get_clipboard) == "function" then
                        codeToImport = get_clipboard()
                    end
                end)
            end

            if not codeToImport or codeToImport == "" then
                Window:Notify({
                    Title = "Import Empty",
                    Content = "Please paste the configuration JSON into the box above or copy it first.",
                    Duration = 3.5,
                    Type = "Warning"
                })
                return
            end

            local ok, msg = Config.ImportJSON(codeToImport)
            if ok then
                pcall(function()
                    PlayerModule.SetWalkSpeed(Config.WalkSpeed, Config.EnableWalkSpeed)
                    PlayerModule.SetJumpPower(Config.JumpPower, Config.EnableJumpPower)
                    PlayerModule.SetInfiniteJump(Config.InfiniteJump)
                    PlayerModule.SetAutoJump(Config.AutoJump, Config.AutoJumpInterval)
                    PlayerModule.SetFly(Config.Fly, Config.FlySpeed)
                    PlayerModule.SetNoclip(Config.Noclip)
                    PlayerModule.SetLowGravity(Config.LowGravity)
                    PlayerModule.SetAntiSit(Config.AntiSit)
                    PlayerModule.SetFPSBooster(Config.FPSBooster)
                    PlayerModule.SetSuperPotatoMode(Config.SuperPotatoMode)
                    PlayerModule.SetFullBright(Config.FullBright)
                    PlayerModule.Set3DRendering(Config.Disable3DRendering)
                    PlayerModule.SetFPSCap(Config.TargetFPSCap)
                end)
                Window:Notify({
                    Title = "Config Imported",
                    Content = "Configuration imported and applied successfully!",
                    Duration = 3.5,
                    Type = "Success"
                })
            else
                Window:Notify({
                    Title = "Import Failed",
                    Content = tostring(msg or "Invalid JSON string format."),
                    Duration = 3.5,
                    Type = "Error"
                })
            end
        end
    })

    return SystemTab
end

return SystemTabBuilder

end
__modules["src.tabs.settings_tab"] = __modules["src.tabs.system_tab"]
__modules["src.tabs.misc_tab"] = __modules["src.tabs.system_tab"]

-- MAIN BOOTSTRAPPER
do
    local genv = (typeof(getgenv) == "function" and getgenv()) or _G
    if genv._Krexel_GAG_TradeWorld_Unload and typeof(genv._Krexel_GAG_TradeWorld_Unload) == "function" then
        pcall(genv._Krexel_GAG_TradeWorld_Unload)
        genv._Krexel_GAG_TradeWorld_Unload = nil
    end

    local UILibrary = __require("src.core.ui_library")
    local Config = __require("src.config")
    local Services = __require("src.core.services")
    local Utils = __require("src.core.utils")
    local LiveData = __require("src.core.live_data")
    local PlayerModule = __require("src.modules.player")
    local BoothModule = __require("src.modules.booth")
    local ListingModule = __require("src.modules.listing")
    local SnipeModule = __require("src.modules.snipe")
    local Webhook = __require("src.core.webhook")

    -- 5 Enterprise Professional Tabs
    local DashboardTab = __require("src.tabs.dashboard_tab")
    local BoothTab = __require("src.tabs.booth_tab")
    local ListingTab = __require("src.tabs.listing_tab")
    local SnipeTab = __require("src.tabs.snipe_tab")
    local SystemTab = __require("src.tabs.system_tab")

    -- 1. Load saved config if exists
    Config.Load()

    -- 2. Initialize Player Safety, Performance, Booth & Live Data Stream
    PlayerModule.AutoSkipLoadingScreen()
    PlayerModule.InitPerformance()
    PlayerModule.InitAntiAFK()
    PlayerModule.InitTeleportFailureHandler()
    PlayerModule.StartMovementLoop()
    if Config.AutoClaimBooth then
        BoothModule.StartAutoClaimLoop()
    end
    if Config.AutoServerHop then
        BoothModule.StartTimedHopLoop()
    end
    if Config.AutoListPets then
        ListingModule.StartAutoListingLoop()
    end
    if Config.AutoSnipePets then
        SnipeModule.StartAutoSnipeLoop()
    end
    LiveData.Init()
    Webhook.Init()

    -- 3. Create Krexel UI Window
    local function cleanupTradeWorldHub()
        pcall(function() LiveData.Destroy() end)
        pcall(function() PlayerModule.CleanUp() end)
        pcall(function() BoothModule.CleanUp() end)
        pcall(function() ListingModule.CleanUp() end)
        pcall(function() SnipeModule.CleanUp() end)
        pcall(function() Webhook.CleanUp() end)
        pcall(function() Utils.StopAllThreads() end)

        if genv._Krexel_GAG_TradeWorld_Unload then
            genv._Krexel_GAG_TradeWorld_Unload = nil
        end
    end

    local Window = UILibrary:CreateWindow({
        Title = "Krexel Hub",
        Subtitle = "Grow A Garden: Trade World",
        Size = UDim2.fromOffset(820, 540),
        ToggleKey = Config.MinimizeKey or Enum.KeyCode.RightControl,
        ConfigFolder = "KrexelHubConfigs",
        OnClose = cleanupTradeWorldHub,
        OnUnload = cleanupTradeWorldHub,
        SaveConfig = function()
            Config.Save()
        end
    })

    if not Window then
        warn("[Trade World] Failed to initialize Window.")
        return
    end

    genv._Krexel_GAG_TradeWorld_Unload = function()
        if Window and typeof(Window.Destroy) == "function" then
            Window:Destroy()
        end
    end

    -- 4. Build Tabs in Exact Enterprise Order
    DashboardTab.Build(Window, UILibrary)
    BoothTab.Build(Window, UILibrary)
    ListingTab.Build(Window, UILibrary)
    SnipeTab.Build(Window, UILibrary)
    SystemTab.Build(Window, UILibrary)

    -- 5. Send Initial Welcome Notification
    UILibrary:Notify({
        Title = "Krexel Hub Loaded",
        Content = "Welcome to Grow A Garden: Trade World Hub!",
        Duration = 4.5
    })

    print("[Krexel Hub] Grow A Garden: Trade World Standalone initialized successfully!")
end

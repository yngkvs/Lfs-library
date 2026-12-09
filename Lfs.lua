--[[
	Lfs UI Library  v2.0.0
	Dark, modern Roblox UI library.

	Windows ......... resizable, draggable, animated open / close, gradient border
	Navigation ...... logo, categories, tabs, subtabs, search
	Sections ........ two columns, collapsible
	Elements ........ toggle (+ keybind, colour, nested settings), slider, dropdown (single / multi / search),
	                  keybind, textbox, colour picker, button, label, paragraph, divider
	Extras .......... notifications, keybind list, stats windows, configs, accent colour, UI scale

	Load it with:
		local Lfs = loadstring(game:HttpGet("https://raw.githubusercontent.com/yngkvs/Lfs-library/refs/heads/main/Lfs.lua"))()
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Remove any previous instance (safe to re-execute)
local env = (getgenv and getgenv()) or _G
if env.__LfsLib and env.__LfsLib.Unload then
	pcall(function() env.__LfsLib:Unload() end)
end

local Lfs
Lfs = {
	Version = "2.0.0",
	Flags = {},          -- every element created with a Flag lives here
	Keybinds = {},
	Windows = {},
	Panels = {},
	Icons = {  -- Lucide icons (asset ids). Use the lucide name or an alias like combat / visuals / misc
		["swords"] = "rbxassetid://81872698913435",
		["sword"] = "rbxassetid://124448418211665",
		["eye"] = "rbxassetid://100033680381365",
		["settings"] = "rbxassetid://80758916183665",
		["crosshair"] = "rbxassetid://134242818164054",
		["user"] = "rbxassetid://81589895647169",
		["users"] = "rbxassetid://115398113982385",
		["zap"] = "rbxassetid://130551565616516",
		["globe"] = "rbxassetid://114238209622913",
		["folder"] = "rbxassetid://80846616596607",
		["sliders-horizontal"] = "rbxassetid://85538382643347",
		["shield"] = "rbxassetid://110987169760162",
		["wrench"] = "rbxassetid://112148279212860",
		["info"] = "rbxassetid://124560466474914",
		["circle-check"] = "rbxassetid://85262178816537",
		["triangle-alert"] = "rbxassetid://125920361880643",
		["circle-x"] = "rbxassetid://76821953846248",
		["circle-alert"] = "rbxassetid://83898160590116",
		["keyboard"] = "rbxassetid://121474456068237",
		["chart-bar"] = "rbxassetid://105389816384108",
		["activity"] = "rbxassetid://94212016861936",
		["search"] = "rbxassetid://121018724060431",
		["x"] = "rbxassetid://110786993356448",
		["chevron-down"] = "rbxassetid://134243273101015",
		["list"] = "rbxassetid://113179976918783",
		["list-checks"] = "rbxassetid://99809353635593",
		["palette"] = "rbxassetid://86350350950064",
		["bell"] = "rbxassetid://97392696311902",
		["target"] = "rbxassetid://87563802520297",
		["mouse-pointer-2"] = "rbxassetid://117093892862228",
		["boxes"] = "rbxassetid://136372617578355",
		["shapes"] = "rbxassetid://129989433311409",
		["layers"] = "rbxassetid://81973586053257",
		["rocket"] = "rbxassetid://87412317685854",
		["sparkles"] = "rbxassetid://138635884129147",
		["flame"] = "rbxassetid://98218034436456",
		["heart"] = "rbxassetid://116559368303288",
		["star"] = "rbxassetid://136141469398409",
		["map-pin"] = "rbxassetid://84279202219901",
		["package"] = "rbxassetid://97261141732706",
		["gamepad-2"] = "rbxassetid://92483947987410",
		["cpu"] = "rbxassetid://77549309870247",
		["monitor"] = "rbxassetid://72664649203050",
		["terminal"] = "rbxassetid://106783148545356",
		["puzzle"] = "rbxassetid://136837798892463",
		["ellipsis"] = "rbxassetid://140019550645825",
		["menu"] = "rbxassetid://77021539815611",
		["lock"] = "rbxassetid://134724289526879",
		["move"] = "rbxassetid://116138709011735",
		["text-cursor-input"] = "rbxassetid://107551944047171",
		["component"] = "rbxassetid://110027788875080",
		combat = "swords",
		visuals = "eye",
		misc = "shapes",
		movement = "zap",
		player = "user",
		world = "globe",
		config = "folder",
		aim = "crosshair",
		main = "sliders-horizontal",
		stats = "chart-bar",
		keybinds = "keyboard",
		success = "circle-check",
		warning = "triangle-alert",
		error = "circle-x",
	},
	MenuOpen = true,
	Unloaded = false,
	ConfigFolder = "Lfs",
	Theme = {
		Accent = Color3.fromRGB(66, 153, 255),
		Background = Color3.fromRGB(9, 9, 12),
		Sidebar = Color3.fromRGB(12, 12, 16),
		Section = Color3.fromRGB(15, 15, 20),
		Inset = Color3.fromRGB(10, 10, 14),
		Element = Color3.fromRGB(22, 22, 29),
		Hover = Color3.fromRGB(31, 31, 40),
		Stroke = Color3.fromRGB(28, 28, 37),
		Off = Color3.fromRGB(38, 38, 49),
		Text = Color3.fromRGB(236, 236, 244),
		SubText = Color3.fromRGB(122, 122, 138),
		DimText = Color3.fromRGB(78, 78, 92),
		Success = Color3.fromRGB(80, 200, 120),
		Warning = Color3.fromRGB(255, 184, 77),
		Error = Color3.fromRGB(255, 90, 90),
	},
	_Connections = {},
	_AccentFns = {},
	_UnloadFns = {},
	_Listening = false,
}
env.__LfsLib = Lfs

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local Enum_ = Enum
local LEFT, RIGHT = Enum_.TextXAlignment.Left, Enum_.TextXAlignment.Right
local WHITE = Color3.new(1, 1, 1)

local function Create(class, props, children)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
	if inst:IsA("TextButton") then inst.AutoButtonColor = false; inst.Text = "" end
	if inst:IsA("ImageButton") then inst.AutoButtonColor = false end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		inst.BackgroundTransparency = 1
		inst.Font = Enum_.Font.GothamMedium
		inst.TextSize = 13
		inst.TextColor3 = Lfs.Theme.Text
	end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then inst.BackgroundTransparency = 1 end
	local parent = props.Parent
	for k, v in pairs(props) do
		if k ~= "Parent" then inst[k] = v end
	end
	if children then for _, c in ipairs(children) do c.Parent = inst end end
	inst.Parent = parent
	return inst
end

local function Corner(inst, r) return Create("UICorner", {Parent = inst, CornerRadius = UDim.new(0, r)}) end
local function Stroke(inst, color, thickness)
	return Create("UIStroke", {Parent = inst, Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum_.ApplyStrokeMode.Border})
end
local function Pad(inst, l, t, r, b)
	return Create("UIPadding", {Parent = inst, PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b)})
end
local function List(parent, padding, fill)
	return Create("UIListLayout", {Parent = parent, Padding = UDim.new(0, padding or 0), FillDirection = fill or Enum_.FillDirection.Vertical, SortOrder = Enum_.SortOrder.LayoutOrder})
end

local function Tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum_.EasingStyle.Quint, dir or Enum_.EasingDirection.Out), props)
	t:Play()
	return t
end

local function Connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Lfs._Connections, c)
	return c
end

local function Fire(cb, ...)
	if type(cb) == "function" then
		local ok, err = pcall(cb, ...)
		if not ok then warn("[Lfs] callback error: " .. tostring(err)) end
	end
end

local function OnAccent(fn)
	fn(Lfs.Theme.Accent)
	table.insert(Lfs._AccentFns, fn)
end

local function Register(flag, obj)
	if flag then
		obj.Flag = flag
		Lfs.Flags[flag] = obj
	end
end

local function AccentSeq(c)
	return ColorSequence.new(c:Lerp(WHITE, 0.28), c)
end

local function InputName(input)
	if input.UserInputType == Enum_.UserInputType.Keyboard then return input.KeyCode.Name end
	local n = input.UserInputType.Name
	if n == "MouseButton1" or n == "MouseButton2" or n == "MouseButton3" then return n end
	return nil
end

local ShortKeys = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", MouseButton1 = "MB1", MouseButton2 = "MB2",
	MouseButton3 = "MB3", Return = "Enter", Backspace = "Bksp", Escape = "Esc",
}
local function KeyText(k) return ShortKeys[k] or k end

local function IsPress(input)
	return input.UserInputType == Enum_.UserInputType.MouseButton1 or input.UserInputType == Enum_.UserInputType.Touch
end
local function IsMove(input)
	return input.UserInputType == Enum_.UserInputType.MouseMovement or input.UserInputType == Enum_.UserInputType.Touch
end

local function MakeDraggable(handle, target)
	local dragging, startMouse, startPos = false, nil, nil
	Connect(handle.InputBegan, function(input)
		if IsPress(input) then
			dragging = true
			startMouse = input.Position
			startPos = target.Position
		end
	end)
	Connect(UserInputService.InputChanged, function(input)
		if dragging and IsMove(input) then
			local d = input.Position - startMouse
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	Connect(UserInputService.InputEnded, function(input)
		if IsPress(input) then dragging = false end
	end)
end

-- Calls onUpdate(x, y) with 0..1 values while the user drags inside a frame
local function DragArea(frame, onUpdate, onBegin, onEnd)
	local dragging = false
	local function update(pos)
		local ap, as = frame.AbsolutePosition, frame.AbsoluteSize
		onUpdate(math.clamp((pos.X - ap.X) / math.max(as.X, 1), 0, 1), math.clamp((pos.Y - ap.Y) / math.max(as.Y, 1), 0, 1))
	end
	Connect(frame.InputBegan, function(input)
		if IsPress(input) then
			dragging = true
			if onBegin then onBegin() end
			update(input.Position)
		end
	end)
	Connect(UserInputService.InputChanged, function(input)
		if dragging and IsMove(input) then update(input.Position) end
	end)
	Connect(UserInputService.InputEnded, function(input)
		if IsPress(input) and dragging then
			dragging = false
			if onEnd then onEnd() end
		end
	end)
end

----------------------------------------------------------------------
-- File helpers
----------------------------------------------------------------------
local function HasFS()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" and type(listfiles) == "function"
end

local function EnsureFolders(path)
	local built = ""
	for part in string.gmatch(path, "[^/\\]+") do
		built = built == "" and part or (built .. "/" .. part)
		if not isfolder(built) then makefolder(built) end
	end
end

local function Clean(name)
	name = tostring(name or ""):gsub("[^%w _%-]", "")
	return (name:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Downloads a PNG and turns it into a usable asset (needs getcustomasset). Returns nil on failure.
local function LoadRemoteImage(url, name)
	if not (writefile and getcustomasset and isfile and makefolder and isfolder) then return nil end
	local folder = Lfs.ConfigFolder .. "/assets"
	local path = folder .. "/" .. name
	pcall(EnsureFolders, folder)
	local ok, data = pcall(function() return game:HttpGet(url) end)
	if ok and type(data) == "string" and #data > 8 and data:sub(2, 4) == "PNG" then
		pcall(writefile, path, data)
	end
	local has = false
	pcall(function() has = isfile(path) end)
	if not has then return nil end
	local ok2, asset = pcall(getcustomasset, path)
	if ok2 then return asset end
	return nil
end

----------------------------------------------------------------------
-- Icons
----------------------------------------------------------------------
function Lfs:RegisterIcon(name, id) self.Icons[name] = id end
function Lfs:RegisterIcons(map) for k, v in pairs(map) do self.Icons[k] = v end end

local function ResolveIcon(icon)
	if type(icon) == "number" then return "rbxassetid://" .. icon end
	if type(icon) ~= "string" or icon == "" then return nil end
	for _ = 1, 3 do
		local m = Lfs.Icons[icon]
		if m == nil then break end
		if type(m) == "number" then return "rbxassetid://" .. m end
		icon = m
	end
	if icon:match("^rbxasset") then return icon end
	if icon:match("^%d+$") then return "rbxassetid://" .. icon end
	return nil
end

-- Returns {Instance = holder, Empty = bool, SetColor = fn}. Empty when the icon couldn't be resolved.
local function MakeIcon(parent, icon, size, color)
	local holder = Create("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size)})
	local obj = {Instance = holder, Empty = true, SetColor = function() end}
	local image = ResolveIcon(icon)
	if image then
		obj.Empty = false
		local img = Create("ImageLabel", {Parent = holder, Size = UDim2.fromScale(1, 1), Image = image, ImageColor3 = color})
		function obj.SetColor(c) Tween(img, 0.2, {ImageColor3 = c}) end
	end
	return obj
end

----------------------------------------------------------------------
-- Root GUI
----------------------------------------------------------------------
local function GetGuiParent()
	if gethui then
		local ok, ui = pcall(gethui)
		if ok and ui then return ui end
	end
	local ok = pcall(function() local t = Instance.new("Folder"); t.Parent = CoreGui; t:Destroy() end)
	if ok then return CoreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

function Lfs:_EnsureGui()
	if self.Gui then return self.Gui end
	local gui = Create("ScreenGui", {Name = "Lfs_" .. HttpService:GenerateGUID(false):sub(1, 8), ResetOnSpawn = false, ZIndexBehavior = Enum_.ZIndexBehavior.Sibling, DisplayOrder = 999})
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	gui.Parent = GetGuiParent()
	self.Gui = gui
	self._NotifHolder = Create("Frame", {Parent = gui, Name = "Notifications", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 300, 1, -32)})
	local l = List(self._NotifHolder, 8)
	l.VerticalAlignment = Enum_.VerticalAlignment.Bottom
	return gui
end

function Lfs:SetAccent(color)
	self.Theme.Accent = color
	for _, fn in ipairs(self._AccentFns) do pcall(fn, color) end
end

function Lfs:OnUnload(fn) table.insert(self._UnloadFns, fn) end

function Lfs:Unload()
	if self.Unloaded then return end
	self.Unloaded = true
	for _, fn in ipairs(self._UnloadFns) do pcall(fn) end
	for _, c in ipairs(self._Connections) do pcall(function() c:Disconnect() end) end
	if self.Gui then self.Gui:Destroy() end
	table.clear(self.Flags)
	table.clear(self.Keybinds)
	env.__LfsLib = nil
end

----------------------------------------------------------------------
-- Notifications
----------------------------------------------------------------------
function Lfs:Notify(opts)
	if self.Unloaded then return end
	if type(opts) == "string" then opts = {Content = opts} end
	opts = opts or {}
	self:_EnsureGui()
	local T = self.Theme
	local title = opts.Title or "Lfs"
	local content = opts.Content or ""
	local duration = opts.Duration or 4
	local kind = opts.Type or "Info"
	local color = ({Info = T.Accent, Success = T.Success, Warning = T.Warning, Error = T.Error})[kind] or T.Accent
	local width = 300
	local textH = 14
	pcall(function() textH = TextService:GetTextSize(content, 12, Enum_.Font.Gotham, Vector2.new(width - 62, 1000)).Y end)
	local height = math.max(14 + 16 + 3 + textH + 16, 56)

	self._notifN = (self._notifN or 0) + 1
	local wrapper = Create("Frame", {Parent = self._NotifHolder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = self._notifN})
	local card = Create("CanvasGroup", {Parent = wrapper, BackgroundColor3 = T.Section, Size = UDim2.new(1, 0, 0, height), Position = UDim2.new(0, 60, 0, 0), GroupTransparency = 1})
	Corner(card, 10)
	local cstroke = Stroke(card, T.Stroke, 1)
	cstroke.Transparency = 1
	-- soft tinted glow behind the icon
	local glow = Create("Frame", {Parent = card, Size = UDim2.new(0, 90, 1, 0), BackgroundColor3 = color, BackgroundTransparency = 0.9})
	Create("UIGradient", {Parent = glow, Transparency = NumberSequence.new(0, 1)})
	local badge = Create("Frame", {Parent = card, Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = color, BackgroundTransparency = 0.82})
	Corner(badge, 8)
	local ic = MakeIcon(badge, kind:lower(), 16, color)
	ic.Instance.Position = UDim2.fromOffset(6, 6)
	Create("TextLabel", {Parent = card, Position = UDim2.fromOffset(50, 11), Size = UDim2.new(1, -62, 0, 16), Text = title, Font = Enum_.Font.GothamBold, TextSize = 13, TextXAlignment = LEFT})
	Create("TextLabel", {Parent = card, Position = UDim2.fromOffset(50, 29), Size = UDim2.new(1, -62, 0, textH), Text = content, Font = Enum_.Font.Gotham, TextSize = 12, TextColor3 = T.SubText, TextXAlignment = LEFT, TextYAlignment = Enum_.TextYAlignment.Top, TextWrapped = true})
	local bar = Create("Frame", {Parent = card, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = color})

	local dismissed = false
	local function dismiss()
		if dismissed then return end
		dismissed = true
		Tween(card, 0.25, {GroupTransparency = 1, Position = UDim2.new(0, 60, 0, 0)})
		Tween(cstroke, 0.2, {Transparency = 1})
		task.delay(0.15, function() Tween(wrapper, 0.25, {Size = UDim2.new(1, 0, 0, 0)}) end)
		task.delay(0.45, function() wrapper:Destroy() end)
	end
	local click = Create("TextButton", {Parent = card, Size = UDim2.fromScale(1, 1), ZIndex = 5})
	click.MouseButton1Click:Connect(dismiss)

	Tween(wrapper, 0.3, {Size = UDim2.new(1, 0, 0, height)})
	Tween(card, 0.4, {GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0)})
	Tween(cstroke, 0.4, {Transparency = 0})
	if duration > 0 then
		Tween(bar, duration, {Size = UDim2.new(0, 0, 0, 2)}, Enum_.EasingStyle.Linear)
		task.delay(duration, dismiss)
	else
		bar.Visible = false
	end
	return {Dismiss = dismiss}
end

----------------------------------------------------------------------
-- Keybind objects
----------------------------------------------------------------------
local function NewKeybind(opts, ownerToggle)
	local kb = {
		Type = "Keybind",
		Key = opts.Default or "None",
		Mode = opts.Mode or (ownerToggle and "Toggle" or "Press"),
		State = false,
		Name = opts.Name or "Keybind",
		ShowInList = opts.ShowInList ~= false,
		Toggle = ownerToggle,
		Callback = opts.Callback,
		Changed = opts.ChangedCallback,
	}
	function kb:IsActive()
		if self.Toggle then return self.Toggle.Value end
		return self.State
	end
	function kb:_Press()
		if self.Toggle then
			if self.Mode == "Hold" then self.Toggle:Set(true) else self.Toggle:Set(not self.Toggle.Value) end
		elseif self.Mode == "Hold" then
			self.State = true; Fire(self.Callback, true)
		elseif self.Mode == "Toggle" then
			self.State = not self.State; Fire(self.Callback, self.State)
		else
			Fire(self.Callback)
		end
		Lfs:_RefreshKeybindList()
	end
	function kb:_Release()
		if self.Mode ~= "Hold" then return end
		if self.Toggle then self.Toggle:Set(false) else self.State = false; Fire(self.Callback, false) end
		Lfs:_RefreshKeybindList()
	end
	function kb:SetKey(key, silent)
		self.Key = key or "None"
		if self.Chip then self.Chip.Text = KeyText(self.Key) end
		Lfs:_RefreshKeybindList()
		if not silent then Fire(self.Changed, self.Key) end
	end
	function kb:Serialize() return {Key = self.Key, Mode = self.Mode} end
	function kb:Deserialize(d)
		if type(d) == "table" then
			self.Mode = d.Mode or self.Mode
			self:SetKey(d.Key or "None")
		end
	end
	table.insert(Lfs.Keybinds, kb)
	return kb
end

local function BuildKeybindChip(container, kb, order)
	local T = Lfs.Theme
	local chip = Create("TextButton", {Parent = container, Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum_.AutomaticSize.X, BackgroundTransparency = 0, BackgroundColor3 = T.Inset, Text = KeyText(kb.Key), TextColor3 = T.SubText, TextSize = 11, LayoutOrder = order or 1})
	Corner(chip, 6)
	local st = Stroke(chip, T.Stroke, 1)
	Pad(chip, 8, 0, 8, 0)
	Create("UISizeConstraint", {Parent = chip, MinSize = Vector2.new(32, 22)})
	kb.Chip = chip

	chip.MouseEnter:Connect(function() if not Lfs._Listening then Tween(st, 0.15, {Color = Lfs.Theme.DimText}) end end)
	chip.MouseLeave:Connect(function() if not Lfs._Listening then Tween(st, 0.15, {Color = Lfs.Theme.Stroke}) end end)
	chip.MouseButton1Click:Connect(function()
		if Lfs._Listening then return end
		Lfs._Listening = true
		chip.Text = "..."
		chip.TextColor3 = Lfs.Theme.Accent
		st.Color = Lfs.Theme.Accent
		local conn
		conn = UserInputService.InputBegan:Connect(function(input)
			local name = InputName(input)
			if not name or name == "MouseButton1" then return end
			if name == "Escape" then name = "None" end
			conn:Disconnect()
			chip.TextColor3 = Lfs.Theme.SubText
			st.Color = Lfs.Theme.Stroke
			kb:SetKey(name)
			task.delay(0.1, function() Lfs._Listening = false end)
		end)
	end)
	chip.MouseButton2Click:Connect(function()
		local modes = kb.Toggle and {"Toggle", "Hold"} or {"Press", "Toggle", "Hold"}
		local idx = table.find(modes, kb.Mode) or 0
		kb.Mode = modes[idx % #modes + 1]
		kb.State = false
		Lfs:Notify({Title = "Keybind", Content = kb.Name .. " mode: " .. kb.Mode, Duration = 2})
		Lfs:_RefreshKeybindList()
	end)
	return chip
end

Connect(UserInputService.InputBegan, function(input, processed)
	if Lfs._Listening or Lfs.Unloaded then return end
	if UserInputService:GetFocusedTextBox() then return end
	local name = InputName(input)
	if not name then return end
	if processed and name:find("Mouse") then return end
	for _, w in ipairs(Lfs.Windows) do
		if w.MenuKey == name then w:Toggle() end
	end
	for _, kb in ipairs(Lfs.Keybinds) do
		if kb.Key == name then kb:_Press() end
	end
end)
Connect(UserInputService.InputEnded, function(input)
	if Lfs._Listening or Lfs.Unloaded then return end
	local name = InputName(input)
	if not name then return end
	for _, kb in ipairs(Lfs.Keybinds) do
		if kb.Key == name then kb:_Release() end
	end
end)

----------------------------------------------------------------------
-- Expander: an animated, clipped panel that opens underneath a row
----------------------------------------------------------------------
local function Expander(holder, order)
	local clip = Create("Frame", {Parent = holder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true, LayoutOrder = order})
	local ex = {Clip = clip, Open = false, Height = 0}
	function ex:SetHeight(h)
		self.Height = h
		if self.Open then Tween(clip, 0.2, {Size = UDim2.new(1, 0, 0, h)}) end
	end
	function ex:SetOpen(o)
		self.Open = o
		Tween(clip, 0.28, {Size = UDim2.new(1, 0, 0, o and self.Height or 0)})
	end
	return ex
end

----------------------------------------------------------------------
-- Colour picker
----------------------------------------------------------------------
local function BuildColorPicker(holder, container, opts, order)
	local T = Lfs.Theme
	local cp = {Type = "ColorPicker", Value = opts.Default or Color3.fromRGB(66, 153, 255), Callback = opts.Callback}
	local h, s, v = cp.Value:ToHSV()

	local chip = Create("TextButton", {Parent = container, Size = UDim2.fromOffset(30, 18), BackgroundTransparency = 0, BackgroundColor3 = cp.Value, LayoutOrder = order or 1})
	Corner(chip, 6)
	Stroke(chip, T.Stroke, 1)

	local ex = Expander(holder, 20)
	ex:SetHeight(124)
	local box = Create("Frame", {Parent = ex.Clip, Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 116), BackgroundColor3 = T.Inset})
	Corner(box, 8)
	Stroke(box, T.Stroke, 1)

	local sv = Create("Frame", {Parent = box, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -40, 1, -16), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Active = true})
	Corner(sv, 6)
	local white = Create("Frame", {Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE})
	Corner(white, 6)
	Create("UIGradient", {Parent = white, Transparency = NumberSequence.new(0, 1)})
	local black = Create("Frame", {Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0)})
	Corner(black, 6)
	Create("UIGradient", {Parent = black, Rotation = 90, Transparency = NumberSequence.new(1, 0)})
	local svCursor = Create("Frame", {Parent = sv, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1})
	Corner(svCursor, 6)
	Stroke(svCursor, WHITE, 2)

	local hue = Create("Frame", {Parent = box, Position = UDim2.new(1, -24, 0, 8), Size = UDim2.new(0, 16, 1, -16), BackgroundColor3 = WHITE, Active = true})
	Corner(hue, 6)
	local pts = {}
	for i = 0, 6 do table.insert(pts, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
	Create("UIGradient", {Parent = hue, Rotation = 90, Color = ColorSequence.new(pts)})
	local hueCursor = Create("Frame", {Parent = hue, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 5), BackgroundColor3 = WHITE})
	Corner(hueCursor, 3)
	Stroke(hueCursor, Color3.fromRGB(10, 10, 12), 1)

	local function apply(silent)
		cp.Value = Color3.fromHSV(h, s, v)
		chip.BackgroundColor3 = cp.Value
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(0.5, h)
		if not silent then Fire(cp.Callback, cp.Value) end
	end
	apply(true)
	DragArea(sv, function(x, y) s = x; v = 1 - y; apply() end)
	DragArea(hue, function(_, y) h = math.min(y, 0.999); apply() end)

	function cp:Set(color, silent)
		h, s, v = color:ToHSV()
		apply(silent)
	end
	cp.Ex = ex
	function cp:SetOpen(o) ex:SetOpen(o) end
	function cp:Serialize() return self.Value:ToHex() end
	function cp:Deserialize(hex) local ok, c = pcall(Color3.fromHex, hex); if ok then self:Set(c) end end
	chip.MouseButton1Click:Connect(function() ex:SetOpen(not ex.Open) end)
	return cp
end

----------------------------------------------------------------------
-- Section (holds elements)
----------------------------------------------------------------------
local Section = {}
Section.__index = Section

-- every element lives in a "holder": [ header row ][ optional expanding panels ]
function Section:_Row(name)
	local holder = Create("Frame", {Parent = self.Items, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, LayoutOrder = #self.Elements + 1})
	List(holder, 0)
	table.insert(self.Elements, {Frame = holder, Name = string.lower(name or "")})
	return holder
end

local function Header(holder, height, noHit)
	local T = Lfs.Theme
	local header = Create("Frame", {Parent = holder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height), LayoutOrder = 0})
	local bg = Create("Frame", {Parent = header, Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -2), BackgroundColor3 = T.Element, BackgroundTransparency = 1})
	Corner(bg, 8)
	local hit
	if not noHit then hit = Create("TextButton", {Parent = header, Size = UDim2.fromScale(1, 1)}) end
	header.MouseEnter:Connect(function() Tween(bg, 0.15, {BackgroundTransparency = 0.5}) end)
	header.MouseLeave:Connect(function() Tween(bg, 0.15, {BackgroundTransparency = 1}) end)
	return header, hit
end

local function NameLabel(header, height, opts, reserve)
	local T = Lfs.Theme
	local label, desc
	if opts.Description then
		label = Create("TextLabel", {Parent = header, Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -reserve, 0, 16), Text = opts.Name or "", TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
		desc = Create("TextLabel", {Parent = header, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -reserve, 0, 14), Text = opts.Description, Font = Enum_.Font.Gotham, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
	else
		label = Create("TextLabel", {Parent = header, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -reserve, 0, height), Text = opts.Name or "", TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
	end
	return label, desc
end

local function Accessories(header, rightOffset)
	local acc = Create("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -rightOffset, 0.5, 0), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum_.AutomaticSize.X})
	local l = List(acc, 6, Enum_.FillDirection.Horizontal)
	l.VerticalAlignment = Enum_.VerticalAlignment.Center
	return acc
end

-- TOGGLE ------------------------------------------------------------
function Section:AddToggle(opts)
	opts = type(opts) == "string" and {Name = opts} or (opts or {})
	local T = Lfs.Theme
	local sec = self
	local holder = self:_Row(opts.Name)
	local H = opts.Description and 44 or 34
	local header, hit = Header(holder, H)
	local toggle = {Type = "Toggle", Value = false, Callback = opts.Callback, Holder = holder}
	NameLabel(header, H, opts, 140)

	local OFFKNOB = Color3.fromRGB(140, 140, 156)
	local switch = Create("Frame", {Parent = header, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(36, 20), BackgroundColor3 = T.Off})
	Corner(switch, 10)
	local sStroke = Stroke(switch, T.Accent, 1)
	sStroke.Transparency = 1
	local knob = Create("Frame", {Parent = switch, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = OFFKNOB})
	Corner(knob, 7)
	local acc = Accessories(header, 60)

	function toggle:Set(v, silent, instant)
		v = v and true or false
		local changed = v ~= self.Value
		self.Value = v
		local d = instant and 0 or 0.22
		Tween(knob, d, {Position = v and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = v and WHITE or OFFKNOB})
		Tween(switch, d, {BackgroundColor3 = v and Lfs.Theme.Accent or Lfs.Theme.Off})
		Tween(sStroke, d, {Transparency = v and 0.65 or 1})
		if changed and not silent then Fire(self.Callback, v) end
		if changed then Lfs:_RefreshKeybindList() end
	end
	function toggle:AddKeybind(kopts)
		kopts = kopts or {}
		kopts.Name = kopts.Name or opts.Name
		local kb = NewKeybind(kopts, self)
		BuildKeybindChip(acc, kb, 3)
		Register(kopts.Flag, kb)
		return kb
	end
	function toggle:AddColorPicker(copts)
		copts = copts or {}
		local cp = BuildColorPicker(holder, acc, copts, 2)
		Register(copts.Flag, cp)
		return cp
	end
	-- nested options that open underneath the toggle. Returns a section-like object.
	function toggle:AddSettings()
		local ex = Expander(holder, 10)
		local inner = Create("Frame", {Parent = ex.Clip, Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, BackgroundColor3 = Lfs.Theme.Inset})
		Corner(inner, 8)
		Stroke(inner, Lfs.Theme.Stroke, 1)
		List(inner, 0)
		Pad(inner, 4, 4, 4, 4)
		Connect(inner:GetPropertyChangedSignal("AbsoluteSize"), function() ex:SetHeight(inner.AbsoluteSize.Y + 6) end)

		local gear = Create("TextButton", {Parent = acc, Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 0, BackgroundColor3 = Lfs.Theme.Inset, LayoutOrder = 1})
		Corner(gear, 6)
		local gst = Stroke(gear, Lfs.Theme.Stroke, 1)
		local gi = MakeIcon(gear, "settings", 13, Lfs.Theme.SubText)
		gi.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		gi.Instance.Position = UDim2.fromScale(0.5, 0.5)
		gear.MouseButton1Click:Connect(function()
			ex:SetOpen(not ex.Open)
			gi.SetColor(ex.Open and Lfs.Theme.Accent or Lfs.Theme.SubText)
			Tween(gst, 0.2, {Color = ex.Open and Lfs.Theme.Accent or Lfs.Theme.Stroke})
			Tween(gi.Instance, 0.3, {Rotation = ex.Open and 90 or 0})
		end)
		return setmetatable({Page = sec.Page, Items = inner, Elements = {}, Name = opts.Name}, Section)
	end
	function toggle:Serialize() return self.Value end
	function toggle:Deserialize(v) self:Set(v == true) end

	hit.MouseButton1Click:Connect(function() toggle:Set(not toggle.Value) end)
	if opts.Default then toggle:Set(true, true, true) end
	Register(opts.Flag, toggle)
	return toggle
end

-- SLIDER ------------------------------------------------------------
function Section:AddSlider(opts)
	opts = opts or {}
	local T = Lfs.Theme
	local min, max = opts.Min or 0, opts.Max or 100
	local inc = opts.Increment or 1
	local dec = #((tostring(inc):match("%.(%d+)")) or "")
	local suffix = opts.Suffix or ""
	local holder = self:_Row(opts.Name)
	local header = Header(holder, 50, true)
	local slider = {Type = "Slider", Value = min, Min = min, Max = max, Callback = opts.Callback, Holder = holder}
	Create("TextLabel", {Parent = header, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -110, 0, 18), Text = opts.Name or "", TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
	local pill = Create("Frame", {Parent = header, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(70, 20), BackgroundColor3 = T.Inset})
	Corner(pill, 6)
	local pStroke = Stroke(pill, T.Stroke, 1)
	local box = Create("TextBox", {Parent = pill, Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = T.Text, TextSize = 12, ClearTextOnFocus = false})
	local hit = Create("Frame", {Parent = header, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 16)})
	local track = Create("Frame", {Parent = hit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = T.Off})
	Corner(track, 2)
	local fill = Create("Frame", {Parent = track, Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE})
	Corner(fill, 2)
	local grad = Create("UIGradient", {Parent = fill, Color = AccentSeq(T.Accent)})
	local knob = Create("Frame", {Parent = fill, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = WHITE})
	Corner(knob, 6)
	local kStroke = Stroke(knob, T.Accent, 2)

	local function fmt(v) return string.format("%." .. dec .. "f", v) .. suffix end
	function slider:Set(v, silent, instant)
		v = tonumber(v)
		if not v then return end
		v = math.clamp(v, min, max)
		v = math.floor((v - min) / inc + 0.5) * inc + min
		v = math.clamp(tonumber(string.format("%." .. dec .. "f", v)), min, max)
		local changed = v ~= self.Value
		self.Value = v
		box.Text = fmt(v)
		Tween(fill, instant and 0 or 0.08, {Size = UDim2.fromScale((v - min) / math.max(max - min, 1e-9), 1)}, Enum_.EasingStyle.Linear)
		if changed and not silent then Fire(self.Callback, v) end
	end
	function slider:Serialize() return self.Value end
	function slider:Deserialize(v) self:Set(v) end

	OnAccent(function(c) grad.Color = AccentSeq(c); kStroke.Color = c end)
	DragArea(hit, function(x) slider:Set(min + (max - min) * x) end,
		function() Tween(knob, 0.15, {Size = UDim2.fromOffset(15, 15)}); Tween(pStroke, 0.15, {Color = Lfs.Theme.Accent}) end,
		function() Tween(knob, 0.15, {Size = UDim2.fromOffset(12, 12)}); Tween(pStroke, 0.2, {Color = Lfs.Theme.Stroke}) end)
	box.Focused:Connect(function() box.Text = tostring(slider.Value); Tween(pStroke, 0.15, {Color = Lfs.Theme.Accent}) end)
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text:match("-?%d+%.?%d*"))
		if n then slider:Set(n) end
		box.Text = fmt(slider.Value)
		Tween(pStroke, 0.2, {Color = Lfs.Theme.Stroke})
	end)
	slider:Set(opts.Default or min, true, true)
	Register(opts.Flag, slider)
	return slider
end

-- DROPDOWN ----------------------------------------------------------
function Section:AddDropdown(opts)
	opts = opts or {}
	local T = Lfs.Theme
	local holder = self:_Row(opts.Name)
	local H = opts.Description and 46 or 38
	local header, hit = Header(holder, H)
	local dd = {Type = "Dropdown", Multi = opts.Multi == true, Values = opts.Values or {}, Callback = opts.Callback, Holder = holder, _Items = {}}
	dd.Value = dd.Multi and {} or nil
	local label, desc = NameLabel(header, H, opts, 0)
	label.Size = UDim2.new(0.38, 0, 0, label.Size.Y.Offset)
	if desc then desc.Size = UDim2.new(0.38, 0, 0, 14) end

	local chip = Create("Frame", {Parent = header, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0.62, -18, 0, 26), BackgroundColor3 = T.Inset})
	Corner(chip, 7)
	local chipStroke = Stroke(chip, T.Stroke, 1)
	local valueLabel = Create("TextLabel", {Parent = chip, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), Text = "None", TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd, TextColor3 = T.SubText})
	local chev = MakeIcon(chip, "chevron-down", 14, T.SubText)
	chev.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	chev.Instance.Position = UDim2.new(1, -14, 0.5, 0)

	local searchable = opts.Search == true or #dd.Values > 9
	local searchH = searchable and 34 or 0
	local ex = Expander(holder, 10)
	local box = Create("Frame", {Parent = ex.Clip, Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 0), BackgroundColor3 = T.Inset})
	Corner(box, 8)
	Stroke(box, T.Stroke, 1)
	local searchBox
	if searchable then
		searchBox = Create("TextBox", {Parent = box, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 34), Text = "", PlaceholderText = "Search...", PlaceholderColor3 = T.DimText, TextSize = 12, Font = Enum_.Font.Gotham, TextXAlignment = LEFT, ClearTextOnFocus = false})
		Pad(searchBox, 12, 0, 12, 0)
		Create("Frame", {Parent = box, Position = UDim2.fromOffset(0, 33), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Stroke})
	end
	local scroll = Create("ScrollingFrame", {Parent = box, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, searchH), Size = UDim2.new(1, 0, 0, 0), ScrollBarThickness = 2, ScrollBarImageColor3 = T.Hover, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum_.AutomaticSize.Y, BorderSizePixel = 0})
	Create("UIPadding", {Parent = scroll, PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3)})
	local lay = List(scroll, 2)
	lay.HorizontalAlignment = Enum_.HorizontalAlignment.Center

	local function relayout()
		local count = 0
		for _, it in ipairs(dd._Items) do if it.Button.Visible then count += 1 end end
		local lh = math.min(count, 6) * 28 + 6
		scroll.Size = UDim2.new(1, 0, 0, lh)
		box.Size = UDim2.new(1, -12, 0, searchH + lh)
		ex:SetHeight(searchH + lh + 9)
	end

	function dd:_UpdateText()
		local txt, has = "None", false
		if self.Multi then
			local t = {}
			for _, val in ipairs(self.Values) do if self.Value[val] then table.insert(t, tostring(val)) end end
			if #t > 0 then txt = table.concat(t, ", "); has = true end
		elseif self.Value ~= nil then
			txt = tostring(self.Value); has = true
		end
		valueLabel.Text = txt
		valueLabel.TextColor3 = has and Lfs.Theme.Text or Lfs.Theme.SubText
	end
	function dd:_Refresh()
		local A = Lfs.Theme
		for _, it in ipairs(self._Items) do
			local sel
			if self.Multi then sel = self.Value[it.Value] == true else sel = (self.Value == it.Value) end
			it.Selected = sel
			Tween(it.Button, 0.15, {BackgroundColor3 = sel and A.Accent or A.Hover, BackgroundTransparency = sel and 0.86 or 1})
			Tween(it.Label, 0.15, {TextColor3 = sel and A.Accent or A.SubText})
			Tween(it.Bar, 0.15, {BackgroundTransparency = sel and 0 or 1, BackgroundColor3 = A.Accent})
		end
		self:_UpdateText()
	end
	function dd:Set(v, silent)
		if self.Multi then
			local new = {}
			if type(v) == "table" then
				for k, val in pairs(v) do
					if type(k) == "number" then new[val] = true elseif val then new[k] = true end
				end
			end
			self.Value = new
		else
			self.Value = v
		end
		self:_Refresh()
		if not silent then Fire(self.Callback, self.Value) end
	end
	function dd:GetList()
		if not self.Multi then return self.Value and {self.Value} or {} end
		local t = {}
		for _, val in ipairs(self.Values) do if self.Value[val] then table.insert(t, val) end end
		return t
	end
	function dd:SetOpen(o)
		self.Open = o
		ex:SetOpen(o)
		Tween(chev.Instance, 0.25, {Rotation = o and 180 or 0})
		Tween(chipStroke, 0.2, {Color = o and Lfs.Theme.Accent or Lfs.Theme.Stroke})
	end
	function dd:_Build()
		for _, c in ipairs(scroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		self._Items = {}
		for i, val in ipairs(self.Values) do
			local b = Create("TextButton", {Parent = scroll, Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, BackgroundColor3 = Lfs.Theme.Hover, LayoutOrder = i})
			Corner(b, 6)
			local bar = Create("Frame", {Parent = b, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 12), BackgroundColor3 = Lfs.Theme.Accent, BackgroundTransparency = 1})
			Corner(bar, 2)
			local l = Create("TextLabel", {Parent = b, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -18, 1, 0), Text = tostring(val), TextXAlignment = LEFT, TextSize = 12, TextColor3 = Lfs.Theme.SubText, TextTruncate = Enum_.TextTruncate.AtEnd})
			local it = {Button = b, Label = l, Bar = bar, Value = val, Selected = false}
			table.insert(self._Items, it)
			b.MouseEnter:Connect(function() if not it.Selected then Tween(b, 0.12, {BackgroundTransparency = 0.5}) end end)
			b.MouseLeave:Connect(function() if not it.Selected then Tween(b, 0.12, {BackgroundTransparency = 1}) end end)
			b.MouseButton1Click:Connect(function()
				if self.Multi then
					local new = {}
					for k in pairs(self.Value) do new[k] = true end
					new[val] = (not new[val]) or nil
					self:Set(new)
				else
					if opts.AllowNone and self.Value == val then self:Set(nil) else self:Set(val) end
					self:SetOpen(false)
				end
			end)
		end
		relayout()
		self:_Refresh()
	end
	function dd:SetValues(values)
		self.Values = values or {}
		if self.Multi then
			for k in pairs(self.Value) do if not table.find(self.Values, k) then self.Value[k] = nil end end
		elseif self.Value ~= nil and not table.find(self.Values, self.Value) then
			self.Value = nil
		end
		self:_Build()
	end
	function dd:Serialize()
		if self.Multi then return self:GetList() end
		return self.Value
	end
	function dd:Deserialize(v) self:Set(v) end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchBox.Text:lower()
			for _, it in ipairs(dd._Items) do
				it.Button.Visible = q == "" or tostring(it.Value):lower():find(q, 1, true) ~= nil
			end
			relayout()
		end)
	end
	OnAccent(function() if dd.Open then chipStroke.Color = Lfs.Theme.Accent end; dd:_Refresh() end)
	hit.MouseButton1Click:Connect(function() dd:SetOpen(not dd.Open) end)
	dd:_Build()
	if opts.Default ~= nil then dd:Set(opts.Default, true) end
	Register(opts.Flag, dd)
	return dd
end

-- KEYBIND -----------------------------------------------------------
function Section:AddKeybind(opts)
	opts = opts or {}
	local holder = self:_Row(opts.Name)
	local header = Header(holder, 34, true)
	NameLabel(header, 34, opts, 100)
	local acc = Accessories(header, 12)
	local kb = NewKeybind(opts, nil)
	BuildKeybindChip(acc, kb, 1)
	Register(opts.Flag, kb)
	kb.Holder = holder
	return kb
end

-- COLOUR PICKER -----------------------------------------------------
function Section:AddColorPicker(opts)
	opts = opts or {}
	local holder = self:_Row(opts.Name)
	local header, hit = Header(holder, 34)
	NameLabel(header, 34, opts, 100)
	local acc = Accessories(header, 12)
	local cp = BuildColorPicker(holder, acc, opts, 1)
	hit.MouseButton1Click:Connect(function() cp:SetOpen(not cp.Ex.Open) end)
	cp.Holder = holder
	Register(opts.Flag, cp)
	return cp
end

-- TEXTBOX -----------------------------------------------------------
function Section:AddTextbox(opts)
	opts = opts or {}
	local T = Lfs.Theme
	local holder = self:_Row(opts.Name)
	local H = opts.Description and 46 or 38
	local header = Header(holder, H, true)
	local tb = {Type = "Textbox", Value = opts.Default or "", Callback = opts.Callback, Holder = holder}
	local label, desc = NameLabel(header, H, opts, 0)
	label.Size = UDim2.new(0.38, 0, 0, label.Size.Y.Offset)
	if desc then desc.Size = UDim2.new(0.38, 0, 0, 14) end
	local box = Create("Frame", {Parent = header, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0.62, -18, 0, 26), BackgroundColor3 = T.Inset})
	Corner(box, 7)
	local stroke = Stroke(box, T.Stroke, 1)
	local input = Create("TextBox", {Parent = box, Size = UDim2.fromScale(1, 1), Text = tb.Value, PlaceholderText = opts.Placeholder or "", PlaceholderColor3 = T.DimText, TextColor3 = T.Text, TextSize = 12, Font = Enum_.Font.Gotham, TextXAlignment = LEFT, ClearTextOnFocus = false, TextTruncate = Enum_.TextTruncate.AtEnd})
	Pad(input, 10, 0, 10, 0)

	function tb:Set(text, silent)
		text = tostring(text or "")
		self.Value = text
		input.Text = text
		if not silent then Fire(self.Callback, text) end
	end
	function tb:Serialize() return self.Value end
	function tb:Deserialize(v) self:Set(v) end

	input.Focused:Connect(function() Tween(stroke, 0.15, {Color = Lfs.Theme.Accent}) end)
	input.FocusLost:Connect(function()
		Tween(stroke, 0.15, {Color = Lfs.Theme.Stroke})
		local text = input.Text
		if opts.Numeric then
			text = text:gsub("[^%d%.%-]", "")
			input.Text = text
		end
		tb.Value = text
		Fire(tb.Callback, text)
	end)
	if opts.Live then
		input:GetPropertyChangedSignal("Text"):Connect(function()
			tb.Value = input.Text
			Fire(tb.Callback, input.Text)
		end)
	end
	Register(opts.Flag, tb)
	return tb
end

-- BUTTON ------------------------------------------------------------
function Section:AddButton(opts)
	opts = type(opts) == "string" and {Name = opts} or (opts or {})
	local T = Lfs.Theme
	local holder = self:_Row(opts.Name)
	local header = Create("Frame", {Parent = holder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 0})
	local accent = opts.Style == "Accent"
	local btn = Create("TextButton", {Parent = header, Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 0, BackgroundColor3 = accent and WHITE or T.Element, Text = opts.Name or "Button", TextSize = 12.5, TextColor3 = accent and WHITE or T.Text})
	Corner(btn, 8)
	local st = (not accent) and Stroke(btn, T.Stroke, 1) or nil
	local grad
	if accent then
		grad = Create("UIGradient", {Parent = btn, Rotation = 90, Color = AccentSeq(T.Accent)})
		OnAccent(function(c) grad.Color = AccentSeq(c) end)
	end
	if opts.Icon then
		local ic = MakeIcon(btn, opts.Icon, 14, accent and WHITE or T.SubText)
		if not ic.Empty then ic.Instance.Position = UDim2.new(0, 12, 0.5, -7) end
	end
	local obj = {Type = "Button", Holder = holder}
	btn.MouseEnter:Connect(function()
		if accent then Tween(btn, 0.15, {BackgroundTransparency = 0.12}) else Tween(btn, 0.15, {BackgroundColor3 = Lfs.Theme.Hover}); Tween(st, 0.15, {Color = Lfs.Theme.DimText}) end
	end)
	btn.MouseLeave:Connect(function()
		if accent then Tween(btn, 0.15, {BackgroundTransparency = 0}) else Tween(btn, 0.15, {BackgroundColor3 = Lfs.Theme.Element}); Tween(st, 0.15, {Color = Lfs.Theme.Stroke}) end
		Tween(btn, 0.1, {Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 5)})
	end)
	btn.MouseButton1Down:Connect(function() Tween(btn, 0.08, {Size = UDim2.new(1, -6, 0, 28), Position = UDim2.fromOffset(3, 6)}) end)
	btn.MouseButton1Up:Connect(function() Tween(btn, 0.14, {Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 5)}) end)
	btn.MouseButton1Click:Connect(function() Fire(opts.Callback) end)
	function obj:SetText(t) btn.Text = t end
	return obj
end

-- LABEL / PARAGRAPH / DIVIDER --------------------------------------
function Section:AddLabel(text)
	local T = Lfs.Theme
	local holder = self:_Row(text)
	local l = Create("TextLabel", {Parent = holder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, Text = text or "", TextColor3 = T.SubText, TextSize = 12, Font = Enum_.Font.Gotham, TextXAlignment = LEFT, TextWrapped = true})
	Pad(l, 12, 6, 12, 6)
	local obj = {Type = "Label", Holder = holder}
	function obj:Set(t) l.Text = t end
	return obj
end

function Section:AddParagraph(opts)
	opts = opts or {}
	local T = Lfs.Theme
	local holder = self:_Row((opts.Title or "") .. " " .. (opts.Content or ""))
	local card = Create("Frame", {Parent = holder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, BackgroundColor3 = T.Inset})
	Corner(card, 8)
	Stroke(card, T.Stroke, 1)
	List(card, 3)
	Pad(card, 12, 10, 12, 10)
	local title = Create("TextLabel", {Parent = card, Size = UDim2.new(1, 0, 0, 16), Text = opts.Title or "", Font = Enum_.Font.GothamBold, TextSize = 12.5, TextXAlignment = LEFT, LayoutOrder = 1})
	local body = Create("TextLabel", {Parent = card, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, Text = opts.Content or "", Font = Enum_.Font.Gotham, TextSize = 12, TextColor3 = T.SubText, TextXAlignment = LEFT, TextWrapped = true, LayoutOrder = 2})
	local obj = {Type = "Paragraph", Holder = holder}
	function obj:Set(t, c) title.Text = t or title.Text; body.Text = c or body.Text end
	return obj
end

function Section:AddDivider()
	local holder = self:_Row("")
	local f = Create("Frame", {Parent = holder, Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1})
	Create("Frame", {Parent = f, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = Lfs.Theme.Stroke})
end

----------------------------------------------------------------------
-- Page (a tab or subtab)
----------------------------------------------------------------------
local Page = {}
Page.__index = Page

local function NewPage(window, name)
	local T = Lfs.Theme
	local page = setmetatable({Window = window, Name = name, Sections = {}, _count = {Left = 0, Right = 0}}, Page)
	page.Holder = Create("CanvasGroup", {Parent = window._Content, Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false})
	local scroll = Create("ScrollingFrame", {Parent = page.Holder, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum_.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = T.Hover, ScrollingDirection = Enum_.ScrollingDirection.Y, BorderSizePixel = 0})
	local wrap = Create("Frame", {Parent = scroll, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y})
	Pad(wrap, 14, 4, 14, 14)
	local cols = Create("Frame", {Parent = wrap, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y})
	List(cols, 12, Enum_.FillDirection.Horizontal)
	for _, side in ipairs({"Left", "Right"}) do
		local col = Create("Frame", {Parent = cols, BackgroundTransparency = 1, Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, LayoutOrder = side == "Left" and 1 or 2})
		List(col, 12)
		page[side] = col
	end
	return page
end

function Page:AddSection(opts)
	opts = type(opts) == "string" and {Name = opts} or (opts or {})
	local T = Lfs.Theme
	local side = opts.Side
	if side ~= "Left" and side ~= "Right" then side = (self._count.Left <= self._count.Right) and "Left" or "Right" end
	self._count[side] += 1
	local sec = setmetatable({Page = self, Name = opts.Name or "Section", Elements = {}, Collapsed = false}, Section)
	sec.Frame = Create("Frame", {Parent = self[side], BackgroundColor3 = T.Section, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, LayoutOrder = self._count[side]})
	Corner(sec.Frame, 10)
	Stroke(sec.Frame, T.Stroke, 1)
	List(sec.Frame, 0)

	local header = Create("Frame", {Parent = sec.Frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 0})
	local pill = Create("Frame", {Parent = header, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(3, 13), BackgroundColor3 = T.Accent})
	Corner(pill, 2)
	OnAccent(function(c) pill.BackgroundColor3 = c end)
	local x = 24
	if opts.Icon then
		local ic = MakeIcon(header, opts.Icon, 14, T.SubText)
		if not ic.Empty then ic.Instance.Position = UDim2.new(0, 24, 0.5, -7); x = 44 end
	end
	Create("TextLabel", {Parent = header, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 36, 1, 0), Text = sec.Name, Font = Enum_.Font.GothamBold, TextSize = 12.5, TextXAlignment = LEFT})
	local chev = MakeIcon(header, "chevron-down", 14, T.DimText)
	chev.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	chev.Instance.Position = UDim2.new(1, -20, 0.5, 0)
	local hbtn = Create("TextButton", {Parent = header, Size = UDim2.fromScale(1, 1)})
	local line = Create("Frame", {Parent = sec.Frame, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Stroke, LayoutOrder = 1})

	local body = Create("Frame", {Parent = sec.Frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, ClipsDescendants = true, LayoutOrder = 2})
	sec.Items = Create("Frame", {Parent = body, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y})
	List(sec.Items, 1)
	Pad(sec.Items, 6, 6, 6, 8)

	function sec:SetCollapsed(c)
		if c == self.Collapsed then return end
		self.Collapsed = c
		Tween(chev.Instance, 0.25, {Rotation = c and -90 or 0})
		if c then
			body.AutomaticSize = Enum_.AutomaticSize.None
			body.Size = UDim2.new(1, 0, 0, self.Items.AbsoluteSize.Y)
			Tween(body, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
		else
			Tween(body, 0.25, {Size = UDim2.new(1, 0, 0, self.Items.AbsoluteSize.Y)})
			task.delay(0.27, function() if not self.Collapsed then body.AutomaticSize = Enum_.AutomaticSize.Y end end)
		end
	end
	if opts.Collapsible == false then
		chev.Instance.Visible = false
		hbtn.Visible = false
	else
		hbtn.MouseButton1Click:Connect(function() sec:SetCollapsed(not sec.Collapsed) end)
	end
	if opts.Collapsed then sec:SetCollapsed(true) end
	table.insert(self.Sections, sec)
	return sec
end

function Page:_Search(q)
	q = string.lower(q or "")
	for _, sec in ipairs(self.Sections) do
		local any = false
		local secMatch = q == "" or sec.Name:lower():find(q, 1, true) ~= nil
		for _, el in ipairs(sec.Elements) do
			local show = secMatch or el.Name:find(q, 1, true) ~= nil
			el.Frame.Visible = show
			any = any or show
		end
		sec.Frame.Visible = secMatch or any
	end
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local Window = {}
Window.__index = Window

function Window:_Select(page)
	if self.Current == page then return end
	local prev = self.Current
	self.Current = page
	if prev then
		prev:_SetActive(false)
		prev.Holder.Visible = false
		prev:_Search("")
	end
	page:_SetActive(true)
	page.Holder.GroupTransparency = 1
	page.Holder.Position = UDim2.fromOffset(0, 12)
	page.Holder.Visible = true
	Tween(page.Holder, 0.3, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
	self._Title.Text = page.Parent and page.Parent.Name or page.Name
	self._Sub.Text = page.Parent and page.Name or (self.SubTitle or "")
	if self._Search.Text ~= "" then self._Search.Text = "" end
end

function Window:Select(page) self:_Select(page) end

function Window:SetVisible(v)
	if v == self.Visible then return end
	self.Visible = v
	Lfs.MenuOpen = v
	local main = self.Main
	if v then
		main.Visible = true
		self._Scale.Scale = self.BaseScale * 0.93
		Tween(self._Scale, 0.3, {Scale = self.BaseScale})
		Tween(main, 0.22, {GroupTransparency = 0}, Enum_.EasingStyle.Quad)
		Tween(self._Stroke, 0.22, {Transparency = 0}, Enum_.EasingStyle.Quad)
	else
		Tween(self._Scale, 0.2, {Scale = self.BaseScale * 0.95}, Enum_.EasingStyle.Quad)
		Tween(main, 0.18, {GroupTransparency = 1}, Enum_.EasingStyle.Quad)
		Tween(self._Stroke, 0.15, {Transparency = 1}, Enum_.EasingStyle.Quad)
		task.delay(0.2, function() if not self.Visible then main.Visible = false end end)
	end
	for _, p in ipairs(Lfs.Panels) do p:_Update() end
end
function Window:Toggle() self:SetVisible(not self.Visible) end
function Window:SetScale(s)
	self.BaseScale = s
	if self.Visible then Tween(self._Scale, 0.2, {Scale = s}) end
end
function Window:Notify(opts) return Lfs:Notify(opts) end
function Window:Destroy() Lfs:Unload() end

function Window:AddCategory(name)
	self._order += 1
	local l = Create("TextLabel", {Parent = self._TabList, Size = UDim2.new(1, 0, 0, 24), Text = string.upper(name), Font = Enum_.Font.GothamBold, TextSize = 10, TextColor3 = Lfs.Theme.DimText, TextXAlignment = LEFT, LayoutOrder = self._order})
	Pad(l, 10, 8, 0, 0)
end

function Window:AddTab(opts)
	opts = type(opts) == "string" and {Name = opts} or (opts or {})
	local T = Lfs.Theme
	local window = self
	local page = NewPage(self, opts.Name or "Tab")
	page.SubTabs = {}
	page.Expanded = false
	self._order += 1
	table.insert(self.Tabs, page)

	local group = Create("Frame", {Parent = self._TabList, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, LayoutOrder = self._order})
	List(group, 2)
	local btn = Create("TextButton", {Parent = group, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.Accent, BackgroundTransparency = 1, LayoutOrder = 0})
	Corner(btn, 8)
	Create("UIGradient", {Parent = btn, Transparency = NumberSequence.new(0, 1)})
	local bar = Create("Frame", {Parent = btn, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(3, 0), BackgroundColor3 = T.Accent})
	Corner(bar, 2)
	local icon = MakeIcon(btn, opts.Icon, 16, T.SubText)
	if icon.Empty then icon.Instance:Destroy() else icon.Instance.Position = UDim2.new(0, 13, 0.5, -8) end
	local lx = icon.Empty and 14 or 38
	local label = Create("TextLabel", {Parent = btn, Position = UDim2.fromOffset(lx, 0), Size = UDim2.new(1, -(lx + 26), 1, 0), Text = page.Name, TextColor3 = T.SubText, TextXAlignment = LEFT})
	local chev = MakeIcon(btn, "chevron-down", 14, T.SubText)
	chev.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	chev.Instance.Position = UDim2.new(1, -16, 0.5, 0)
	chev.Instance.Rotation = -90
	chev.Instance.Visible = false
	local subHolder = Create("Frame", {Parent = group, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true, LayoutOrder = 1})
	List(subHolder, 2)

	function page:_SetActive(a)
		self.Active = a
		Tween(btn, 0.25, {BackgroundTransparency = a and 0.8 or 1})
		Tween(bar, 0.25, {Size = UDim2.fromOffset(3, a and 16 or 0)})
		Tween(label, 0.2, {TextColor3 = a and Lfs.Theme.Text or Lfs.Theme.SubText})
		icon.SetColor(a and Lfs.Theme.Accent or Lfs.Theme.SubText)
	end
	function page:_SetExpanded(b)
		self.Expanded = b
		Tween(subHolder, 0.25, {Size = UDim2.new(1, 0, 0, b and (#self.SubTabs * 28 + 2) or 0)})
		Tween(chev.Instance, 0.25, {Rotation = b and 0 or -90})
	end
	OnAccent(function(c)
		bar.BackgroundColor3 = c
		btn.BackgroundColor3 = c
		if page.Active then icon.SetColor(c) end
	end)

	btn.MouseEnter:Connect(function() if not page.Active then Tween(label, 0.15, {TextColor3 = Color3.fromRGB(190, 190, 204)}) end end)
	btn.MouseLeave:Connect(function() if not page.Active then Tween(label, 0.15, {TextColor3 = Lfs.Theme.SubText}) end end)
	btn.MouseButton1Click:Connect(function()
		if #page.SubTabs > 0 then
			local inside = window.Current and window.Current.Parent == page
			if inside then
				page:_SetExpanded(not page.Expanded)
			else
				page:_SetExpanded(true)
				window:_Select(page.SubTabs[1])
			end
		else
			window:_Select(page)
		end
	end)

	function page:AddSubTab(sopts)
		sopts = type(sopts) == "string" and {Name = sopts} or (sopts or {})
		local sub = NewPage(window, sopts.Name or "SubTab")
		sub.Parent = page
		table.insert(page.SubTabs, sub)
		chev.Instance.Visible = true

		local sbtn = Create("TextButton", {Parent = subHolder, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Lfs.Theme.Hover, BackgroundTransparency = 1, LayoutOrder = #page.SubTabs})
		Corner(sbtn, 7)
		local dot = Create("Frame", {Parent = sbtn, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 20, 0.5, 0), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = Lfs.Theme.DimText})
		Corner(dot, 2)
		local slabel = Create("TextLabel", {Parent = sbtn, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -40, 1, 0), Text = sub.Name, TextSize = 12.5, TextColor3 = Lfs.Theme.SubText, TextXAlignment = LEFT})

		function sub:_SetActive(a)
			self.Active = a
			Tween(slabel, 0.2, {TextColor3 = a and Lfs.Theme.Text or Lfs.Theme.SubText})
			Tween(dot, 0.2, {BackgroundColor3 = a and Lfs.Theme.Accent or Lfs.Theme.DimText, Size = a and UDim2.fromOffset(6, 6) or UDim2.fromOffset(4, 4)})
			page:_SetActive(a)
		end
		OnAccent(function(c) if sub.Active then dot.BackgroundColor3 = c end end)
		sbtn.MouseEnter:Connect(function() Tween(sbtn, 0.12, {BackgroundTransparency = 0.6}) end)
		sbtn.MouseLeave:Connect(function() Tween(sbtn, 0.12, {BackgroundTransparency = 1}) end)
		sbtn.MouseButton1Click:Connect(function() window:_Select(sub) end)

		if page.Expanded then page:_SetExpanded(true) end
		if window.Current == page then
			page:_SetExpanded(true)
			window:_Select(sub)
		end
		return sub
	end

	if not self.Current then self:_Select(page) end
	return page
end

function Window:BuildConfigSection(page, side)
	local sec = page:AddSection({Name = "Configuration", Side = side or "Left"})
	local nameBox = sec:AddTextbox({Name = "Config Name", Placeholder = "Enter a name..."})
	local list = sec:AddDropdown({Name = "Saved Configs", Values = Lfs:ListConfigs()})
	local auto = sec:AddLabel("Autoload: " .. (Lfs:GetAutoload() or "none"))
	local function refresh() list:SetValues(Lfs:ListConfigs()) end

	sec:AddButton({Name = "Create Config", Style = "Accent", Icon = "folder", Callback = function()
		local ok, res = Lfs:SaveConfig(nameBox.Value)
		if ok then
			refresh(); list:Set(res, true)
			Lfs:Notify({Title = "Config", Content = "Created '" .. res .. "'", Type = "Success"})
		else
			Lfs:Notify({Title = "Config", Content = tostring(res), Type = "Error"})
		end
	end})
	sec:AddButton({Name = "Load Selected", Callback = function()
		if not list.Value then return Lfs:Notify({Title = "Config", Content = "Select a config first", Type = "Warning"}) end
		local ok, err = Lfs:LoadConfig(list.Value)
		Lfs:Notify({Title = "Config", Content = ok and ("Loaded '" .. list.Value .. "'") or tostring(err), Type = ok and "Success" or "Error"})
	end})
	sec:AddButton({Name = "Overwrite Selected", Callback = function()
		if not list.Value then return Lfs:Notify({Title = "Config", Content = "Select a config first", Type = "Warning"}) end
		local ok, err = Lfs:SaveConfig(list.Value)
		Lfs:Notify({Title = "Config", Content = ok and ("Saved '" .. list.Value .. "'") or tostring(err), Type = ok and "Success" or "Error"})
	end})
	sec:AddButton({Name = "Delete Selected", Callback = function()
		if not list.Value then return end
		local n = list.Value
		Lfs:DeleteConfig(n)
		refresh(); list:Set(nil, true)
		Lfs:Notify({Title = "Config", Content = "Deleted '" .. n .. "'", Type = "Warning"})
	end})
	sec:AddButton({Name = "Set As Autoload", Callback = function()
		if not list.Value then return Lfs:Notify({Title = "Config", Content = "Select a config first", Type = "Warning"}) end
		Lfs:SetAutoload(list.Value)
		auto:Set("Autoload: " .. list.Value)
		Lfs:Notify({Title = "Config", Content = "'" .. list.Value .. "' will load on start", Type = "Info"})
	end})
	sec:AddButton({Name = "Refresh List", Callback = refresh})
	return sec
end

function Window:BuildUISettings(page, side)
	local window = self
	local sec = page:AddSection({Name = "Interface", Side = side or "Right"})
	sec:AddKeybind({Name = "Menu Key", Flag = "Lfs_MenuKey", Default = self.MenuKey, Mode = "Press", ShowInList = false, ChangedCallback = function(k)
		window.MenuKey = (k == "None") and "RightShift" or k
	end})
	sec:AddColorPicker({Name = "Accent Colour", Flag = "Lfs_Accent", Default = Lfs.Theme.Accent, Callback = function(c) Lfs:SetAccent(c) end})
	sec:AddSlider({Name = "UI Scale", Flag = "Lfs_Scale", Min = 0.6, Max = 1.4, Default = self.BaseScale, Increment = 0.05, Callback = function(v) window:SetScale(v) end})
	sec:AddToggle({Name = "Keybind List", Description = "Show active keybinds on screen", Flag = "Lfs_KeybindList", Callback = function(v) Lfs:CreateKeybindList():SetVisible(v) end})
	sec:AddButton({Name = "Unload UI", Icon = "x", Callback = function() Lfs:Unload() end})
	return sec
end

function Lfs:CreateWindow(opts)
	opts = opts or {}
	local T = self.Theme
	local gui = self:_EnsureGui()
	local window = setmetatable({Tabs = {}, MenuKey = opts.MenuKey or "RightShift", BaseScale = opts.Scale or 1, Visible = false, SubTitle = opts.SubTitle or "", _order = 0}, Window)
	if opts.ConfigFolder then self:SetFolder(opts.ConfigFolder) end
	if opts.Accent then self.Theme.Accent = opts.Accent end

	local size = opts.Size or UDim2.fromOffset(740, 490)
	window.W, window.H = size.X.Offset, size.Y.Offset
	local main = Create("CanvasGroup", {Name = "Main", Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(window.W, window.H), BackgroundColor3 = T.Background, GroupTransparency = 1, Visible = false})
	Corner(main, 12)
	-- gradient border: faint accent at the top fading into the base stroke colour
	window._Stroke = Stroke(main, WHITE, 1)
	window._Stroke.Transparency = 1   -- the stroke sits outside the CanvasGroup, so it is faded manually
	local sg = Create("UIGradient", {Parent = window._Stroke, Rotation = 90})
	OnAccent(function(c)
		sg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c:Lerp(Lfs.Theme.Stroke, 0.35)),
			ColorSequenceKeypoint.new(0.4, Lfs.Theme.Stroke),
			ColorSequenceKeypoint.new(1, Lfs.Theme.Stroke),
		})
	end)
	window.Main = main
	window._Scale = Create("UIScale", {Parent = main, Scale = window.BaseScale})

	-- ambient accent glow in the top of the content area
	local glow = Create("Frame", {Parent = main, Position = UDim2.fromOffset(176, 0), Size = UDim2.new(1, -176, 0, 190), BackgroundColor3 = T.Accent})
	Create("UIGradient", {Parent = glow, Rotation = 90, Transparency = NumberSequence.new(0.93, 1)})
	OnAccent(function(c) glow.BackgroundColor3 = c end)

	-- Sidebar
	local sidebar = Create("Frame", {Parent = main, Size = UDim2.new(0, 176, 1, 0), BackgroundColor3 = T.Sidebar})
	Create("Frame", {Parent = sidebar, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = T.Stroke})
	local logo = Create("Frame", {Parent = sidebar, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 66)})
	local titleText = Create("TextLabel", {Parent = logo, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -26, 1, 0), Text = opts.Title or "Lfs", Font = Enum_.Font.GothamBlack, TextSize = 22, TextXAlignment = LEFT})
	if opts.Logo then
		local lsize = opts.LogoSize or UDim2.fromOffset(108, 36)
		local img = Create("ImageLabel", {Parent = logo, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = lsize, ScaleType = Enum_.ScaleType.Fit, ImageTransparency = 1})
		local src = opts.Logo
		if type(src) == "string" and src:match("^https?://") then
			task.spawn(function()
				local asset = LoadRemoteImage(src, "logo.png")
				if asset and img.Parent then
					img.Image = asset
					titleText.Visible = false
					Tween(img, 0.4, {ImageTransparency = 0})
				end
			end)
		else
			local resolved = ResolveIcon(src)
			if resolved then
				img.Image = resolved
				img.ImageTransparency = 0
				titleText.Visible = false
			end
		end
	end
	Create("Frame", {Parent = sidebar, Position = UDim2.fromOffset(14, 65), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = T.Stroke})

	local tabScroll = Create("ScrollingFrame", {Parent = sidebar, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 1, -124), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum_.AutomaticSize.Y, ScrollBarThickness = 0, BorderSizePixel = 0})
	window._TabList = Create("Frame", {Parent = tabScroll, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y})
	Pad(window._TabList, 10, 2, 10, 2)
	List(window._TabList, 2)

	local footer = Create("Frame", {Parent = sidebar, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1})
	Create("Frame", {Parent = footer, Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0), BackgroundColor3 = T.Stroke})
	local avatar = Create("ImageLabel", {Parent = footer, Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 0, BackgroundColor3 = T.Element})
	Corner(avatar, 17)
	local aStroke = Stroke(avatar, T.Accent, 1.5)
	aStroke.Transparency = 0.4
	OnAccent(function(c) aStroke.Color = c end)
	task.spawn(function()
		local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum_.ThumbnailType.HeadShot, Enum_.ThumbnailSize.Size48x48) end)
		if ok and avatar.Parent then avatar.Image = img end
	end)
	Create("TextLabel", {Parent = footer, Position = UDim2.fromOffset(56, 12), Size = UDim2.new(1, -62, 0, 17), Text = LocalPlayer.DisplayName, Font = Enum_.Font.GothamBold, TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
	Create("TextLabel", {Parent = footer, Position = UDim2.fromOffset(56, 29), Size = UDim2.new(1, -62, 0, 14), Text = "@" .. LocalPlayer.Name, Font = Enum_.Font.Gotham, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})

	-- Top bar
	local top = Create("Frame", {Parent = main, Position = UDim2.fromOffset(176, 0), Size = UDim2.new(1, -176, 0, 58), BackgroundTransparency = 1})
	window._Title = Create("TextLabel", {Parent = top, Position = UDim2.fromOffset(18, 10), Size = UDim2.new(1, -270, 0, 20), Text = "", Font = Enum_.Font.GothamBold, TextSize = 16, TextXAlignment = LEFT})
	window._Sub = Create("TextLabel", {Parent = top, Position = UDim2.fromOffset(18, 31), Size = UDim2.new(1, -270, 0, 16), Text = "", Font = Enum_.Font.Gotham, TextSize = 11.5, TextColor3 = T.SubText, TextXAlignment = LEFT})
	local searchHolder = Create("Frame", {Parent = top, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(180, 30), BackgroundColor3 = T.Section})
	Corner(searchHolder, 8)
	local sStroke = Stroke(searchHolder, T.Stroke, 1)
	window._Search = Create("TextBox", {Parent = searchHolder, Size = UDim2.fromScale(1, 1), Text = "", PlaceholderText = "Search elements", PlaceholderColor3 = T.DimText, TextSize = 12, Font = Enum_.Font.Gotham, TextXAlignment = LEFT, ClearTextOnFocus = false})
	Pad(window._Search, 32, 0, 10, 0)
	local sIcon = MakeIcon(searchHolder, "search", 14, T.DimText)
	sIcon.Instance.Position = UDim2.new(0, 10, 0.5, -7)
	window._Search.Focused:Connect(function() Tween(sStroke, 0.15, {Color = Lfs.Theme.Accent}); sIcon.SetColor(Lfs.Theme.Accent) end)
	window._Search.FocusLost:Connect(function() Tween(sStroke, 0.15, {Color = Lfs.Theme.Stroke}); sIcon.SetColor(Lfs.Theme.DimText) end)
	window._Search:GetPropertyChangedSignal("Text"):Connect(function()
		if window.Current then window.Current:_Search(window._Search.Text) end
	end)
	local close = Create("TextButton", {Parent = top, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, BackgroundColor3 = T.Section})
	Corner(close, 8)
	local cIcon = MakeIcon(close, "x", 14, T.SubText)
	cIcon.Instance.Position = UDim2.new(0.5, -7, 0.5, -7)
	close.MouseEnter:Connect(function() Tween(close, 0.15, {BackgroundTransparency = 0}); cIcon.SetColor(Lfs.Theme.Text) end)
	close.MouseLeave:Connect(function() Tween(close, 0.15, {BackgroundTransparency = 1}); cIcon.SetColor(Lfs.Theme.SubText) end)
	close.MouseButton1Click:Connect(function() window:SetVisible(false) end)

	window._Content = Create("Frame", {Parent = main, BackgroundTransparency = 1, Position = UDim2.fromOffset(176, 58), Size = UDim2.new(1, -176, 1, -58), ClipsDescendants = true})

	MakeDraggable(top, main)
	MakeDraggable(logo, main)

	-- Resize grip (bottom-right)
	if opts.Resizable ~= false then
		local grip = Create("TextButton", {Parent = main, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(20, 20), ZIndex = 20})
		Create("Frame", {Parent = grip, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(12, 1), Rotation = -45, BackgroundColor3 = T.DimText})
		Create("Frame", {Parent = grip, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(6, 1), Rotation = -45, BackgroundColor3 = T.DimText})
		local resizing, startMouse, startW, startH, startPos = false, nil, 0, 0, nil
		local minW, minH = opts.MinWidth or 600, opts.MinHeight or 380
		Connect(grip.InputBegan, function(input)
			if IsPress(input) then
				resizing = true
				startMouse = input.Position
				startW, startH, startPos = window.W, window.H, main.Position
			end
		end)
		Connect(UserInputService.InputChanged, function(input)
			if resizing and IsMove(input) then
				local sc = window._Scale.Scale
				local d = input.Position - startMouse
				local w = math.clamp(startW + d.X / sc, minW, 1400)
				local h = math.clamp(startH + d.Y / sc, minH, 900)
				window.W, window.H = w, h
				main.Size = UDim2.fromOffset(w, h)
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (w - startW) * sc / 2, startPos.Y.Scale, startPos.Y.Offset + (h - startH) * sc / 2)
			end
		end)
		Connect(UserInputService.InputEnded, function(input)
			if IsPress(input) then resizing = false end
		end)
	end

	-- Mobile open button
	local wantMobile = opts.MobileButton
	if wantMobile == nil then wantMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled end
	if wantMobile then
		local mb = Create("TextButton", {Parent = gui, Position = UDim2.new(0, 14, 0, 14), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 0, BackgroundColor3 = T.Background, Text = string.sub(opts.Title or "L", 1, 1), Font = Enum_.Font.GothamBlack, TextSize = 18})
		Corner(mb, 21)
		local st = Stroke(mb, T.Accent, 1.5)
		OnAccent(function(c) st.Color = c end)
		mb.MouseButton1Click:Connect(function() window:Toggle() end)
	end

	table.insert(self.Windows, window)
	if not opts.StartHidden then window:SetVisible(true) else self.MenuOpen = false end
	return window
end

----------------------------------------------------------------------
-- Floating panels (keybind list / stats windows)
----------------------------------------------------------------------
local function NewPanel(title, position, width, iconName)
	local T = Lfs.Theme
	local gui = Lfs:_EnsureGui()
	local panel = {UserVisible = true, Mode = "Always", _shown = false, Alive = true}
	local frame = Create("CanvasGroup", {Parent = gui, Name = title, Position = position, Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum_.AutomaticSize.Y, BackgroundColor3 = T.Background, GroupTransparency = 1, Visible = false})
	Corner(frame, 10)
	local pstroke = Stroke(frame, T.Stroke, 1)
	pstroke.Transparency = 1
	List(frame, 0)
	local bar = Create("Frame", {Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 0})
	local ic = MakeIcon(bar, iconName, 14, T.Accent)
	local tx = 12
	if ic.Empty then ic.Instance:Destroy() else
		ic.Instance.Position = UDim2.fromOffset(12, 9)
		OnAccent(function(c) ic.SetColor(c) end)
		tx = 32
	end
	Create("TextLabel", {Parent = bar, Position = UDim2.fromOffset(tx, 0), Size = UDim2.new(1, -(tx + 8), 1, 0), Text = title, Font = Enum_.Font.GothamBold, TextSize = 12, TextXAlignment = LEFT})
	local accentLine = Create("Frame", {Parent = frame, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Accent, LayoutOrder = 1})
	Create("UIGradient", {Parent = accentLine, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})})
	OnAccent(function(c) accentLine.BackgroundColor3 = c end)
	panel.Body = Create("Frame", {Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum_.AutomaticSize.Y, LayoutOrder = 2})
	List(panel.Body, 4)
	Pad(panel.Body, 12, 8, 12, 10)
	panel.Frame = frame
	MakeDraggable(bar, frame)

	function panel:_Update()
		local show = self.UserVisible and (self.Mode == "Always" or (self.Mode == "Closed" and not Lfs.MenuOpen) or (self.Mode == "Open" and Lfs.MenuOpen))
		show = show and true or false
		if show == self._shown then return end
		self._shown = show
		if show then
			frame.Visible = true
			Tween(frame, 0.25, {GroupTransparency = 0})
			Tween(pstroke, 0.25, {Transparency = 0})
		else
			Tween(frame, 0.2, {GroupTransparency = 1})
			Tween(pstroke, 0.15, {Transparency = 1})
			task.delay(0.22, function() if not self._shown then frame.Visible = false end end)
		end
	end
	function panel:SetVisible(v) self.UserVisible = v; self:_Update() end
	function panel:SetMode(m) self.Mode = m; self:_Update() end
	table.insert(Lfs.Panels, panel)
	return panel
end

function Lfs:CreateKeybindList(opts)
	if self._KeybindList then return self._KeybindList end
	opts = opts or {}
	local p = NewPanel("Keybinds", opts.Position or UDim2.new(0, 16, 0.4, 0), opts.Width or 200, "keyboard")
	p.UserVisible = opts.Visible == true
	p.Mode = opts.Mode or "Always"
	self._KeybindList = p
	function p:Refresh()
		for _, c in ipairs(self.Body:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local n = 0
		for _, kb in ipairs(Lfs.Keybinds) do
			if kb.Key ~= "None" and kb.ShowInList then
				n += 1
				local active = kb:IsActive()
				local r = Create("Frame", {Parent = self.Body, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = n})
				Create("TextLabel", {Parent = r, Size = UDim2.new(0.6, 0, 1, 0), Text = kb.Name, TextSize = 12, TextColor3 = active and Lfs.Theme.Accent or Lfs.Theme.SubText, TextXAlignment = LEFT, TextTruncate = Enum_.TextTruncate.AtEnd})
				Create("TextLabel", {Parent = r, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.4, 0, 1, 0), Text = "[" .. KeyText(kb.Key) .. "] " .. kb.Mode, TextSize = 11, Font = Enum_.Font.Gotham, TextColor3 = active and Lfs.Theme.Accent or Lfs.Theme.DimText, TextXAlignment = RIGHT})
			end
		end
		if n == 0 then
			local r = Create("Frame", {Parent = self.Body, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18)})
			Create("TextLabel", {Parent = r, Size = UDim2.fromScale(1, 1), Text = "No keybinds set", TextSize = 12, TextColor3 = Lfs.Theme.DimText, TextXAlignment = LEFT})
		end
	end
	p:Refresh()
	p:_Update()
	return p
end

function Lfs:_RefreshKeybindList()
	if self._KeybindList then self._KeybindList:Refresh() end
end

-- A small stats window. Mode: "Always" | "Closed" (only when the menu is closed) | "Open"
function Lfs:CreateInfoWindow(opts)
	opts = opts or {}
	local p = NewPanel(opts.Title or "Info", opts.Position or UDim2.new(1, -216, 0.4, 0), opts.Width or 200, opts.Icon or "chart-bar")
	p.Mode = opts.Mode or "Always"
	p.UserVisible = opts.Visible ~= false
	p.Rows = {}
	local order = 0
	function p:AddRow(name, value)
		order += 1
		local r = Create("Frame", {Parent = self.Body, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = order})
		Create("TextLabel", {Parent = r, Size = UDim2.new(0.5, 0, 1, 0), Text = name, TextSize = 12, TextColor3 = Lfs.Theme.SubText, TextXAlignment = LEFT})
		local val = Create("TextLabel", {Parent = r, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, 0, 1, 0), Text = "-", TextSize = 12, TextXAlignment = RIGHT, TextTruncate = Enum_.TextTruncate.AtEnd})
		local row = {Name = name}
		function row:Set(v) val.Text = tostring(v) end
		if type(value) == "function" then row.Getter = value else row:Set(value == nil and "-" or value) end
		self.Rows[name] = row
		return row
	end
	function p:SetRow(name, v) local r = self.Rows[name]; if r then r:Set(v) end end
	p:_Update()
	task.spawn(function()
		while not Lfs.Unloaded and p.Alive do
			if p._shown then
				for _, r in pairs(p.Rows) do
					if r.Getter then
						local ok, v = pcall(r.Getter)
						r:Set(ok and v or "?")
					end
				end
			end
			task.wait(opts.Interval or 0.5)
		end
	end)
	return p
end

----------------------------------------------------------------------
-- Configs
----------------------------------------------------------------------
function Lfs:SetFolder(path)
	self.ConfigFolder = path
	if HasFS() then pcall(EnsureFolders, path .. "/configs") end
end

function Lfs:_ConfigPath(name) return self.ConfigFolder .. "/configs/" .. name .. ".json" end

function Lfs:ListConfigs()
	local out = {}
	if not HasFS() then return out end
	pcall(function()
		EnsureFolders(self.ConfigFolder .. "/configs")
		for _, f in ipairs(listfiles(self.ConfigFolder .. "/configs")) do
			local n = f:match("([^/\\]+)%.json$")
			if n then table.insert(out, n) end
		end
	end)
	table.sort(out)
	return out
end

function Lfs:SaveConfig(name)
	name = Clean(name)
	if name == "" then return false, "Enter a config name" end
	if not HasFS() then return false, "Your executor has no file support" end
	local data = {}
	for flag, obj in pairs(self.Flags) do
		if obj.Serialize and not obj.IgnoreConfig then data[flag] = obj:Serialize() end
	end
	local ok, err = pcall(function()
		EnsureFolders(self.ConfigFolder .. "/configs")
		writefile(self:_ConfigPath(name), HttpService:JSONEncode(data))
	end)
	if not ok then return false, err end
	return true, name
end

function Lfs:LoadConfig(name)
	name = Clean(name)
	if not HasFS() then return false, "Your executor has no file support" end
	local path = self:_ConfigPath(name)
	if not isfile or not isfile(path) then return false, "Config not found" end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok or type(data) ~= "table" then return false, "Config file is corrupted" end
	for flag, val in pairs(data) do
		local obj = self.Flags[flag]
		if obj and obj.Deserialize then
			local s, e = pcall(obj.Deserialize, obj, val)
			if not s then warn("[Lfs] could not load '" .. flag .. "': " .. tostring(e)) end
		end
	end
	return true
end

function Lfs:DeleteConfig(name)
	name = Clean(name)
	if HasFS() and delfile then pcall(delfile, self:_ConfigPath(name)) end
	if self:GetAutoload() == name then self:SetAutoload(nil) end
end

function Lfs:SetAutoload(name)
	if not HasFS() then return end
	pcall(function()
		EnsureFolders(self.ConfigFolder)
		if name then writefile(self.ConfigFolder .. "/autoload.txt", Clean(name))
		elseif delfile and isfile(self.ConfigFolder .. "/autoload.txt") then delfile(self.ConfigFolder .. "/autoload.txt") end
	end)
end

function Lfs:GetAutoload()
	if not HasFS() or not isfile then return nil end
	local path = self.ConfigFolder .. "/autoload.txt"
	local ok, res = pcall(function() if isfile(path) then return readfile(path) end end)
	if ok and res and res ~= "" then return res end
	return nil
end

-- Call after your whole UI is built
function Lfs:LoadAutoload()
	local name = self:GetAutoload()
	if name then
		local ok, err = self:LoadConfig(name)
		self:Notify({Title = "Config", Content = ok and ("Autoloaded '" .. name .. "'") or tostring(err), Type = ok and "Success" or "Error"})
	end
end

return Lfs

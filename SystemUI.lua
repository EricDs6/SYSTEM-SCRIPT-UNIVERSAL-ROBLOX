--!nonstrict
local __SUI_MODULES = {}
__SUI_MODULES["theme"] = function()
local Theme = {}
Theme.Presets = {
Blue = {
Accent = Color3.fromRGB(0, 162, 255),
AccentDark = Color3.fromRGB(0, 128, 204),
},
Purple = {
Accent = Color3.fromRGB(139, 92, 246),
AccentDark = Color3.fromRGB(109, 62, 214),
},
Crimson = {
Accent = Color3.fromRGB(239, 68, 68),
AccentDark = Color3.fromRGB(190, 48, 48),
},
Emerald = {
Accent = Color3.fromRGB(16, 185, 129),
AccentDark = Color3.fromRGB(12, 145, 100),
},
Amber = {
Accent = Color3.fromRGB(245, 158, 11),
AccentDark = Color3.fromRGB(200, 122, 8),
},
}
Theme.Fonts = {
Regular = Enum.Font.Gotham,
Medium = Enum.Font.GothamMedium,
Bold = Enum.Font.GothamBold,
Mono = Enum.Font.RobotoMono,
}
Theme.TweenFast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Theme.TweenSlow = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
function Theme.ToHex(c)
if typeof(c) ~= "Color3" then return "#00A2FF" end
return string.format(
"#%02X%02X%02X",
math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
)
end
function Theme.FromHex(str)
if type(str) ~= "string" then return nil end
local clean = str:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^#", "")
if #clean ~= 6 or not clean:match("^[0-9a-fA-F]+$") then return nil end
local r = tonumber(clean:sub(1, 2), 16)
local g = tonumber(clean:sub(3, 4), 16)
local b = tonumber(clean:sub(5, 6), 16)
if not (r and g and b) then return nil end
return Color3.fromRGB(r, g, b)
end
function Theme.New(presetName, transparency)
local preset = Theme.Presets[presetName or "Blue"] or Theme.Presets.Blue
local panelTrans = math.clamp(tonumber(transparency) or 4, 0, 35)
local palette = {
BG = Color3.fromRGB(25, 27, 29),
BGAlt = Color3.fromRGB(20, 22, 24),
Topbar = Color3.fromRGB(17, 18, 20),
Surface = Color3.fromRGB(45, 48, 51),
SurfaceHover = Color3.fromRGB(54, 57, 61),
SurfaceActive = Color3.fromRGB(62, 66, 70),
Accent = preset.Accent,
AccentDark = preset.AccentDark,
AccentDim = preset.AccentDark,
AccentGlow = Color3.fromRGB(255, 255, 255),
On = Color3.fromRGB(0, 176, 111),
OnBG = Color3.fromRGB(39, 44, 48),
Off = Color3.fromRGB(189, 190, 190),
OffBG = Color3.fromRGB(35, 37, 39),
Text = Color3.fromRGB(255, 255, 255),
TextSecondary = Color3.fromRGB(189, 190, 190),
TextMuted = Color3.fromRGB(130, 132, 136),
Border = Color3.fromRGB(57, 59, 61),
BorderSubtle = Color3.fromRGB(50, 52, 55),
Red = Color3.fromRGB(247, 75, 82),
RedHover = Color3.fromRGB(255, 95, 102),
Gold = Color3.fromRGB(250, 204, 21),
GoldBG = Color3.fromRGB(58, 49, 24),
}
local self = {
Palette = palette,
PresetName = presetName or "Blue",
Transparency = panelTrans,
_targets = {},
_listeners = {},
}
function self:RegisterPreset(name, accent, accentDark)
Theme.Presets[name] = { Accent = accent, AccentDark = accentDark or accent }
end
function self:Bind(inst, prop, kind)
if not inst then return inst end
if #self._targets > 160 then
local i = 1
while i <= #self._targets do
local t = self._targets[i].inst
if not t or not t.Parent then
table.remove(self._targets, i)
else
i += 1
end
end
end
table.insert(self._targets, { inst = inst, prop = prop, kind = kind or "Accent" })
return inst
end
function self:OnChange(cb)
if type(cb) == "function" then
table.insert(self._listeners, cb)
end
end
function self:GetPanelTransparency()
return math.clamp((self.Transparency or 4) / 100, 0, 0.35)
end
local function refreshTargetsAndNotify()
local bgTrans = self:GetPanelTransparency()
local i = 1
while i <= #self._targets do
local entry = self._targets[i]
local inst = entry.inst
if not inst or not inst.Parent then
table.remove(self._targets, i)
else
if entry.kind == "PanelTrans" then
pcall(function() inst[entry.prop] = bgTrans end)
elseif palette[entry.kind] ~= nil then
pcall(function() inst[entry.prop] = palette[entry.kind] end)
end
i += 1
end
end
for _, cb in ipairs(self._listeners) do
pcall(cb, self.PresetName, self.Transparency, palette)
end
end
function self:Apply(newPresetName, newTransparency)
if newPresetName and Theme.Presets[newPresetName] then
self.PresetName = newPresetName
local p = Theme.Presets[newPresetName]
palette.Accent = p.Accent
palette.AccentDark = p.AccentDark
palette.AccentDim = p.AccentDark
end
if newTransparency ~= nil then
self.Transparency = math.clamp(math.floor(tonumber(newTransparency) or 4), 0, 35)
end
refreshTargetsAndNotify()
end
function self:ApplyCustomColor(color3)
if typeof(color3) ~= "Color3" then return end
self.PresetName = "Custom"
local h, s, v = color3:ToHSV()
local dark = Color3.fromHSV(h, s, math.clamp(v * 0.78, 0, 1))
palette.Accent = color3
palette.AccentDark = dark
palette.AccentDim = dark
refreshTargetsAndNotify()
end
function self:Clear()
table.clear(self._targets)
table.clear(self._listeners)
end
return self
end
return Theme
end
__SUI_MODULES["el"] = function()
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local El = {}
local ACCENT_MAP = {
["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a",
["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["Ä"] = "a",
["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
["í"] = "i", ["ì"] = "i", ["î"] = "i", ["ï"] = "i",
["Í"] = "i", ["Ì"] = "i", ["Î"] = "i", ["Ï"] = "i",
["ó"] = "o", ["ò"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o",
["Ó"] = "o", ["Ò"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ö"] = "o",
["ú"] = "u", ["ù"] = "u", ["û"] = "u", ["ü"] = "u",
["Ú"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u",
["ç"] = "c", ["Ç"] = "c", ["ñ"] = "n", ["Ñ"] = "n",
}
function El.NormalizeText(str)
if not str or str == "" then return "" end
local out = tostring(str):gsub("[%z\1-\127\194-\244][\128-\191]*", function(ch)
return ACCENT_MAP[ch] or ch
end)
return out:lower():gsub("%s+", "")
end
function El.NewMaid()
local maid = { _tasks = {} }
function maid:Give(taskObj)
if taskObj ~= nil then
table.insert(self._tasks, taskObj)
end
return taskObj
end
function maid:Clean()
for i = #self._tasks, 1, -1 do
local t = self._tasks[i]
self._tasks[i] = nil
local tt = typeof(t)
if tt == "RBXScriptConnection" then
pcall(function() t:Disconnect() end)
elseif tt == "Instance" then
pcall(function() t:Destroy() end)
elseif type(t) == "function" then
pcall(t)
elseif type(t) == "table" and type(t.Destroy) == "function" then
pcall(function() t:Destroy() end)
end
end
end
return maid
end
function El.Tween(inst, props, tweenInfo)
if not inst or not inst.Parent then return nil end
local ti = tweenInfo or TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tw = TweenService:Create(inst, ti, props)
tw:Play()
return tw
end
function El.New(className, props, children)
local inst = Instance.new(className)
local parent = nil
local corner = nil
local stroke = nil
local padding = nil
local themeBind = nil
if props then
for k, v in pairs(props) do
if k == "Parent" then
parent = v
elseif k == "Corner" then
corner = v
elseif k == "Stroke" then
stroke = v
elseif k == "Padding" then
padding = v
elseif k == "ThemeBind" then
themeBind = v
else
inst[k] = v
end
end
end
if corner ~= nil then
local c = Instance.new("UICorner")
c.CornerRadius = (typeof(corner) == "UDim") and corner or UDim.new(0, corner)
c.Parent = inst
end
if stroke ~= nil then
local s = Instance.new("UIStroke")
if typeof(stroke) == "Color3" then
s.Color = stroke
s.Thickness = 1
elseif type(stroke) == "table" then
s.Color = stroke.Color or Color3.fromRGB(57, 59, 61)
s.Thickness = stroke.Thickness or 1
if stroke.Transparency ~= nil then s.Transparency = stroke.Transparency end
end
s.Parent = inst
end
if padding ~= nil then
local p = Instance.new("UIPadding")
if type(padding) == "number" then
local u = UDim.new(0, padding)
p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = u, u, u, u
elseif type(padding) == "table" then
if padding.L then p.PaddingLeft = UDim.new(0, padding.L) end
if padding.R then p.PaddingRight = UDim.new(0, padding.R) end
if padding.T then p.PaddingTop = UDim.new(0, padding.T) end
if padding.B then p.PaddingBottom = UDim.new(0, padding.B) end
end
p.Parent = inst
end
if themeBind and type(themeBind) == "table" and themeBind[1] then
local themeObj = themeBind[1]
for prop, kind in pairs(themeBind) do
if prop ~= 1 then
themeObj:Bind(inst, prop, kind)
end
end
end
if children then
for _, child in ipairs(children) do
if typeof(child) == "Instance" then
child.Parent = inst
end
end
end
if parent then
inst.Parent = parent
end
return inst
end
function El.List(parent, opts)
opts = opts or {}
local ll = Instance.new("UIListLayout")
ll.Padding = UDim.new(0, opts.Padding or 5)
ll.FillDirection = opts.Direction or Enum.FillDirection.Vertical
ll.SortOrder = opts.SortOrder or Enum.SortOrder.LayoutOrder
if opts.HAlign then ll.HorizontalAlignment = opts.HAlign end
if opts.VAlign then ll.VerticalAlignment = opts.VAlign end
ll.Parent = parent
return ll
end
function El.Hover(btn, normalProps, hoverProps, getNormalProps)
btn.MouseEnter:Connect(function()
El.Tween(btn, type(hoverProps) == "function" and hoverProps() or hoverProps)
end)
btn.MouseLeave:Connect(function()
local np = getNormalProps and getNormalProps() or normalProps
El.Tween(btn, np)
end)
end
function El.MakeDraggable(handle, target, opts)
opts = opts or {}
local dragging = false
local dragStart, startPos = nil, nil
local moveConn, endConn = nil, nil
local function stop()
dragging = false
if moveConn then pcall(function() moveConn:Disconnect() end); moveConn = nil end
if endConn then pcall(function() endConn:Disconnect() end); endConn = nil end
end
local beginConn = handle.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragStart = opts.UseMouseLocation and UserInputService:GetMouseLocation() or input.Position
startPos = target.Position
if not moveConn then
moveConn = UserInputService.InputChanged:Connect(function(inp)
if not dragging or not target.Parent then return end
if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
local cur = opts.UseMouseLocation and UserInputService:GetMouseLocation() or inp.Position
local d = cur - dragStart
if opts.Clamp then
local cam = workspace.CurrentCamera
local vw = cam and cam.ViewportSize.X or 1280
local vh = cam and cam.ViewportSize.Y or 720
local w = target.AbsoluteSize.X
local h = target.AbsoluteSize.Y
local baseX = startPos.X.Scale * vw + startPos.X.Offset
local baseY = startPos.Y.Scale * vh + startPos.Y.Offset
local nx = math.clamp(baseX + d.X, 4, math.max(4, vw - w - 4))
local ny = math.clamp(baseY + d.Y, 4, math.max(4, vh - h - 4))
target.Position = UDim2.new(0, nx, 0, ny)
else
target.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + d.X,
startPos.Y.Scale, startPos.Y.Offset + d.Y
)
end
end
end)
end
if not endConn then
endConn = UserInputService.InputEnded:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
stop()
if opts.OnDrop then
pcall(opts.OnDrop, target.AbsolutePosition)
end
end
end)
end
end
end)
return function()
stop()
if beginConn then pcall(function() beginConn:Disconnect() end) end
end
end
function El.AttachTooltip(screenGui, theme, targetBtn, getTextFn)
if not screenGui or not targetBtn or type(getTextFn) ~= "function" then return end
local P = theme and theme.Palette or {
Border = Color3.fromRGB(57, 59, 61),
Text = Color3.fromRGB(255, 255, 255),
}
local tooltip = screenGui:FindFirstChild("SystemUI_Tooltip")
local ttLabel = tooltip and tooltip:FindFirstChild("Label")
if not tooltip then
tooltip = El.New("Frame", {
Name = "SystemUI_Tooltip",
Size = UDim2.new(0, 0, 0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = Color3.fromRGB(17, 18, 20),
BackgroundTransparency = 0.05,
BorderSizePixel = 0,
Visible = false,
ZIndex = 220,
Corner = 5,
Stroke = { Color = P.Border, Thickness = 1 },
Parent = screenGui,
})
ttLabel = El.New("TextLabel", {
Name = "Label",
Size = UDim2.new(0, 0, 1, 0),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
Text = "",
TextColor3 = P.Text,
Font = Enum.Font.GothamMedium,
TextSize = 10,
ZIndex = 221,
Padding = { L = 8, R = 8 },
Parent = tooltip,
})
end
targetBtn.MouseEnter:Connect(function()
if not tooltip or not tooltip.Parent or not ttLabel then return end
ttLabel.Text = tostring(getTextFn() or "")
tooltip.Visible = true
task.defer(function()
if not tooltip or not tooltip.Parent or not tooltip.Visible then return end
local ap = targetBtn.AbsolutePosition
local as = targetBtn.AbsoluteSize
local cam = workspace.CurrentCamera
local vpW = cam and cam.ViewportSize.X or 1280
local vpH = cam and cam.ViewportSize.Y or 720
local tw = math.max(40, tooltip.AbsoluteSize.X)
local tx = math.clamp(ap.X + as.X * 0.5 - tw * 0.5, 8, math.max(8, vpW - tw - 8))
local ty = ap.Y + as.Y + 6
if ty + 24 > vpH then
ty = math.max(6, ap.Y - 26)
end
tooltip.Position = UDim2.new(0, tx, 0, ty)
end)
end)
targetBtn.MouseLeave:Connect(function()
if tooltip and tooltip.Parent then
tooltip.Visible = false
end
end)
end
function El.ConfirmModal(parentFrame, theme, opts)
opts = opts or {}
local modalName = opts.Name or "SystemUI_ConfirmOverlay"
if not parentFrame then return nil end
local existing = parentFrame:FindFirstChild(modalName)
if existing then return existing end
local P = theme and theme.Palette or {
BG = Color3.fromRGB(25, 27, 29),
Surface = Color3.fromRGB(45, 48, 51),
Accent = Color3.fromRGB(0, 162, 255),
Border = Color3.fromRGB(57, 59, 61),
Text = Color3.fromRGB(255, 255, 255),
TextSecondary = Color3.fromRGB(189, 190, 190),
}
local overlay = El.New("TextButton", {
Name = modalName,
Size = UDim2.new(1, 0, 1, 0),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.45,
Text = "",
AutoButtonColor = false,
ZIndex = 200,
Parent = parentFrame,
})
local box = El.New("Frame", {
Size = UDim2.new(0, 290, 0, 138),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 0),
BackgroundColor3 = P.BG,
BorderSizePixel = 0,
ZIndex = 201,
Corner = 8,
Stroke = { Color = P.Border, Thickness = 1 },
Parent = overlay,
}, {
El.New("TextLabel", {
Size = UDim2.new(1, -24, 0, 22),
Position = UDim2.new(0, 12, 0, 12),
BackgroundTransparency = 1,
Text = tostring(opts.Title or "Confirm"),
TextColor3 = P.Text,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 202,
}),
El.New("TextLabel", {
Size = UDim2.new(1, -24, 0, 36),
Position = UDim2.new(0, 12, 0, 38),
BackgroundTransparency = 1,
Text = tostring(opts.Description or ""),
TextColor3 = P.TextSecondary,
Font = Enum.Font.GothamMedium,
TextSize = 10,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 202,
}),
})
local cancelBtn = El.New("TextButton", {
Size = UDim2.new(0.5, -16, 0, 30),
Position = UDim2.new(0, 12, 1, -42),
BackgroundColor3 = P.Surface,
Text = tostring(opts.CancelText or "Cancel"),
TextColor3 = P.Text,
Font = Enum.Font.GothamBold,
TextSize = 11,
AutoButtonColor = false,
ZIndex = 202,
Corner = 6,
Parent = box,
})
local confirmBtn = El.New("TextButton", {
Size = UDim2.new(0.5, -16, 0, 30),
Position = UDim2.new(0.5, 4, 1, -42),
BackgroundColor3 = opts.ConfirmColor or P.Accent,
Text = tostring(opts.ConfirmText or "Confirm"),
TextColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamBold,
TextSize = 11,
AutoButtonColor = false,
ZIndex = 202,
Corner = 6,
Parent = box,
})
local function close(fireCancel)
if overlay and overlay.Parent then
overlay:Destroy()
end
if fireCancel and opts.OnCancel then
pcall(opts.OnCancel)
end
end
overlay.MouseButton1Click:Connect(function() close(true) end)
cancelBtn.MouseButton1Click:Connect(function() close(true) end)
confirmBtn.MouseButton1Click:Connect(function()
close(false)
if opts.OnConfirm then pcall(opts.OnConfirm) end
end)
return overlay
end
return El
end
__SUI_MODULES["toast"] = function()
local TweenService = game:GetService("TweenService")
return function(El, ThemeMod)
local Toast = {}
function Toast.New(screenGui, theme)
local self = {
_gui = screenGui,
_theme = theme,
_container = nil,
_index = 0,
_active = {},
Silent = false,
}
local function ensureContainer()
if self._container and self._container.Parent then
return self._container
end
if not self._gui or not self._gui.Parent then return nil end
local container = El.New("Frame", {
Name = "SystemUI_ToastContainer",
Size = UDim2.new(0, 320, 1, -50),
Position = UDim2.new(1, -330, 0, 40),
BackgroundTransparency = 1,
ZIndex = 9999,
Parent = self._gui,
})
El.List(container, { Padding = 6, VAlign = Enum.VerticalAlignment.Top })
self._container = container
return container
end
function self:GetIndex()
return self._index
end
function self:Notify(opts, color, duration, persistent)
if self.Silent then return end
local container = ensureContainer()
if not container then return end
local message, toastColor, dur, isPersistent
if type(opts) == "table" then
message = tostring(opts.Text or opts.Message or "")
toastColor = opts.Color
dur = opts.Duration
isPersistent = opts.Persistent == true
else
message = tostring(opts or "")
toastColor = color
dur = duration
isPersistent = persistent == true
end
local P = self._theme.Palette
toastColor = toastColor or P.Accent
dur = dur or 3
self._index += 1
local toast = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(22, 24, 27),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Text = "",
AutoButtonColor = false,
LayoutOrder = self._index,
ZIndex = 10000,
ClipsDescendants = true,
Corner = 8,
Parent = container,
})
local stroke = El.New("UIStroke", {
Color = toastColor,
Thickness = 1,
Transparency = 1,
Parent = toast,
})
El.New("Frame", {
Size = UDim2.new(0, 3, 1, 0),
BackgroundColor3 = toastColor,
BorderSizePixel = 0,
ZIndex = 10002,
Parent = toast,
})
local textPad = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ZIndex = 10001,
Padding = { L = 12, R = isPersistent and 36 or 12, T = 8, B = isPersistent and 8 or 10 },
Parent = toast,
})
local label = El.New("TextLabel", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Text = message,
TextColor3 = P.Text,
TextTransparency = 1,
Font = ThemeMod.Fonts.Medium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextWrapped = true,
ZIndex = 10001,
Parent = textPad,
})
local closeBtn = nil
if isPersistent then
closeBtn = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -28, 0.5, -11),
BackgroundColor3 = Color3.fromRGB(45, 48, 54),
Text = "×",
TextColor3 = Color3.fromRGB(200, 202, 208),
Font = ThemeMod.Fonts.Bold,
TextSize = 14,
AutoButtonColor = false,
ZIndex = 10003,
Corner = 4,
Parent = toast,
})
El.Hover(
closeBtn,
{ BackgroundColor3 = Color3.fromRGB(45, 48, 54), TextColor3 = Color3.fromRGB(200, 202, 208) },
{ BackgroundColor3 = P.Red, TextColor3 = Color3.new(1, 1, 1) }
)
end
local progressBar = nil
if not isPersistent then
progressBar = El.New("Frame", {
Name = "ProgressBar",
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 3, 1, 0),
Size = UDim2.new(1, -3, 0, 2),
BackgroundColor3 = toastColor,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 10002,
Parent = toast,
})
end
El.Tween(toast, { BackgroundTransparency = 0.05 }, ThemeMod.TweenFast)
El.Tween(stroke, { Transparency = 0.45 }, ThemeMod.TweenFast)
El.Tween(label, { TextTransparency = 0 }, ThemeMod.TweenFast)
local closed = false
local function closeToast()
if closed then return end
closed = true
for i = #self._active, 1, -1 do
if self._active[i] == closeToast then
table.remove(self._active, i)
break
end
end
if toast and toast.Parent then
El.Tween(toast, { BackgroundTransparency = 1 }, ThemeMod.TweenFast)
El.Tween(stroke, { Transparency = 1 }, ThemeMod.TweenFast)
El.Tween(label, { TextTransparency = 1 }, ThemeMod.TweenFast)
if progressBar then
El.Tween(progressBar, { BackgroundTransparency = 1 }, ThemeMod.TweenFast)
end
task.delay(0.18, function()
if toast and toast.Parent then toast:Destroy() end
end)
end
end
if not isPersistent then
while #self._active >= 5 do
local oldest = table.remove(self._active, 1)
if oldest then pcall(oldest) end
end
table.insert(self._active, closeToast)
toast.MouseButton1Click:Connect(closeToast)
end
if closeBtn then
closeBtn.MouseButton1Click:Connect(closeToast)
end
if not isPersistent then
if progressBar then
TweenService:Create(progressBar, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
Size = UDim2.new(0, 0, 0, 2),
}):Play()
end
task.delay(dur, closeToast)
end
return closeToast
end
return self
end
return Toast
end
end
__SUI_MODULES["popup"] = function()
local UserInputService = game:GetService("UserInputService")
return function(El, ThemeMod)
local Popup = {}
function Popup.New(screenGui, theme, anchorFrame, opts)
opts = opts or {}
local maid = El.NewMaid()
local self = {
_gui = screenGui,
_theme = theme,
_anchor = anchorFrame,
_popups = {},
_order = {},
_maid = maid,
_activeSlider = nil,
_subPanelsVisible = true,
OnAutoSave = opts.OnAutoSave,
Silent = false,
}
maid:Give(UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
if self._activeSlider then
self._activeSlider = nil
if self.OnAutoSave then pcall(self.OnAutoSave) end
end
end
end))
maid:Give(UserInputService.InputChanged:Connect(function(input)
if self._activeSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
local loc = UserInputService:GetMouseLocation()
self._activeSlider(loc.X, loc.Y)
end
end))
maid:Give(UserInputService.InputBegan:Connect(function(input, gpe)
if gpe then return end
if input.KeyCode == Enum.KeyCode.Escape then
if UserInputService:GetFocusedTextBox() then return end
local lastKey = self._order[#self._order]
if lastKey then
self:Close(lastKey)
end
end
end))
local function removeFromOrder(key)
for i = #self._order, 1, -1 do
if self._order[i] == key then
table.remove(self._order, i)
end
end
end
function self:StartSliderDrag(fn)
self._activeSlider = fn
local loc = UserInputService:GetMouseLocation()
fn(loc.X, loc.Y)
end
function self:StartDrag2D(fn)
self._activeSlider = fn
local loc = UserInputService:GetMouseLocation()
fn(loc.X, loc.Y)
end
function self:IsOpen(key)
return self._popups[key] ~= nil
end
function self:Close(key)
local rec = self._popups[key]
if rec then
if rec.stopDrag then pcall(rec.stopDrag) end
if rec.frame and rec.frame.Parent then pcall(function() rec.frame:Destroy() end) end
self._popups[key] = nil
end
removeFromOrder(key)
end
function self:CloseAll()
local keys = {}
for k in pairs(self._popups) do table.insert(keys, k) end
for _, k in ipairs(keys) do self:Close(k) end
end
function self:SetVisible(visible)
self._subPanelsVisible = visible
for _, rec in pairs(self._popups) do
if rec and rec.frame and rec.frame.Parent then
rec.frame.Visible = visible
end
end
end
function self:Show(key, title, controls)
if self.Silent then return nil end
if not self._gui or not self._gui.Parent then return nil end
self:Close(key)
if not controls or #controls == 0 then return nil end
local P = self._theme.Palette
local Font = ThemeMod.Fonts.Medium
local FontBold = ThemeMod.Fonts.Bold
local popW = 244
local openCount = #self._order
local pop = El.New("Frame", {
Name = "SystemUI_Popup_" .. tostring(key),
Size = UDim2.new(0, popW, 0, 100),
BackgroundColor3 = P.BG,
BackgroundTransparency = self._theme:GetPanelTransparency(),
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 120,
Corner = 8,
Stroke = { Color = P.Border, Thickness = 1 },
ThemeBind = { self._theme, BackgroundTransparency = "PanelTrans" },
Parent = self._gui,
})
local header = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 30),
BackgroundColor3 = P.BGAlt,
BorderSizePixel = 0,
ZIndex = 121,
Parent = pop,
}, {
El.New("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, -1),
BackgroundColor3 = P.BorderSubtle,
BorderSizePixel = 0,
ZIndex = 122,
}),
El.New("Frame", {
Size = UDim2.new(0, 3, 0, 14),
Position = UDim2.new(0, 8, 0.5, -7),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
ZIndex = 122,
Corner = UDim.new(1, 0),
ThemeBind = { self._theme, BackgroundColor3 = "Accent" },
}),
El.New("TextLabel", {
Size = UDim2.new(1, -68, 1, 0),
Position = UDim2.new(0, 16, 0, 0),
BackgroundTransparency = 1,
Text = tostring(title),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 122,
}),
})
local minPop = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -52, 0.5, -11),
BackgroundColor3 = P.Surface,
Text = "—",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 11,
AutoButtonColor = false,
ZIndex = 122,
Corner = 4,
Parent = header,
})
El.Hover(minPop, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.SurfaceHover })
local closePop = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -26, 0.5, -11),
BackgroundColor3 = P.Surface,
Text = "×",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 14,
AutoButtonColor = false,
ZIndex = 122,
Corner = 4,
Parent = header,
})
El.Hover(closePop, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.Red })
closePop.MouseButton1Click:Connect(function() self:Close(key) end)
local body = El.New("Frame", {
Size = UDim2.new(1, -16, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
Position = UDim2.new(0, 8, 0, 36),
BackgroundTransparency = 1,
ZIndex = 121,
Parent = pop,
})
local bodyLayout = El.List(body, { Padding = 5 }) or body:FindFirstChildOfClass("UIListLayout")
local totalH = 44
local popMinimized = false
local function syncPopHeight()
if not pop or not pop.Parent then return end
local contentH = bodyLayout and bodyLayout.AbsoluteContentSize.Y or (totalH - 44)
totalH = math.max(44, contentH + 44)
if not popMinimized then
pop.Size = UDim2.new(0, popW, 0, totalH)
local cam = workspace.CurrentCamera
local vpH = cam and cam.ViewportSize.Y or 720
local curY = pop.Position.Y.Offset
local maxY = math.max(10, vpH - totalH - 10)
if curY > maxY then
pop.Position = UDim2.new(pop.Position.X.Scale, pop.Position.X.Offset, 0, maxY)
end
end
end
if bodyLayout then
bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncPopHeight)
end
for idx, ctrl in ipairs(controls) do
if ctrl.type == "slider" then
local minV = ctrl.min or 0
local maxV = ctrl.max or 100
local step = (type(ctrl.step) == "number" and ctrl.step > 0) and ctrl.step or 1
local isFloat = (math.abs(step - math.floor(step + 0.5)) > 1e-9)
local decPlaces = 0
if isFloat then
local sStr = tostring(step)
local dot = sStr:find("%.")
if dot then decPlaces = #sStr - dot end
end
local function roundStep(val)
local snapped = minV + math.floor((val - minV) / step + 0.5) * step
snapped = math.clamp(snapped, minV, maxV)
if decPlaces > 0 then
local mult = 10 ^ decPlaces
snapped = math.floor(snapped * mult + 0.5) / mult
else
snapped = math.floor(snapped + 0.5)
end
return snapped
end
local function fmtVal(val)
if decPlaces > 0 then
return string.format("%." .. decPlaces .. "f", val):gsub("%.?0+$", "")
end
return tostring(val)
end
local defaultV = (ctrl.default ~= nil) and roundStep(ctrl.default) or roundStep(ctrl.value or minV)
local curV = roundStep(ctrl.value or minV)
local initRatio = (maxV > minV) and math.clamp((curV - minV) / (maxV - minV), 0, 1) or 0
local card = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 42),
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = idx,
ZIndex = 122,
Corner = 6,
Stroke = P.BorderSubtle,
Parent = body,
})
El.New("TextLabel", {
Size = UDim2.new(0.62, 0, 0, 14),
Position = UDim2.new(0, 10, 0, 5),
BackgroundTransparency = 1,
Text = tostring(ctrl.label or ""),
TextColor3 = P.Text,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 123,
Parent = card,
})
local valBox = El.New("TextBox", {
Size = UDim2.new(0.32, 0, 0, 16),
Position = UDim2.new(0.65, 0, 0, 4),
BackgroundColor3 = P.Surface,
BackgroundTransparency = 1,
Text = fmtVal(curV),
TextColor3 = P.Accent,
Font = FontBold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Right,
ClearTextOnFocus = false,
ZIndex = 124,
Corner = 4,
ThemeBind = { self._theme, TextColor3 = "Accent" },
Parent = card,
})
local bar = El.New("Frame", {
Size = UDim2.new(1, -20, 0, 5),
Position = UDim2.new(0, 10, 0, 28),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
ZIndex = 123,
Corner = UDim.new(1, 0),
Parent = card,
})
local fill = El.New("Frame", {
Size = UDim2.new(initRatio, 0, 1, 0),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
ZIndex = 124,
Corner = UDim.new(1, 0),
ThemeBind = { self._theme, BackgroundColor3 = "Accent" },
Parent = bar,
})
local knob = El.New("Frame", {
Size = UDim2.new(0, 10, 0, 10),
Position = UDim2.new(initRatio, -5, 0.5, -5),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 125,
Corner = UDim.new(1, 0),
Parent = bar,
})
local function applyVal(newVal, skipSave)
newVal = roundStep(newVal)
curV = newVal
local r = (maxV > minV) and math.clamp((newVal - minV) / (maxV - minV), 0, 1) or 0
valBox.Text = fmtVal(newVal)
fill.Size = UDim2.new(r, 0, 1, 0)
knob.Position = UDim2.new(r, -5, 0.5, -5)
if ctrl.onChange then pcall(ctrl.onChange, newVal) end
if not skipSave and self.OnAutoSave then pcall(self.OnAutoSave) end
end
valBox.Focused:Connect(function() valBox.BackgroundTransparency = 0 end)
valBox.FocusLost:Connect(function()
valBox.BackgroundTransparency = 1
local parsed = tonumber(valBox.Text)
if parsed then applyVal(parsed, false) else valBox.Text = fmtVal(curV) end
end)
local hit = El.New("TextButton", {
Size = UDim2.new(1, 10, 0, 20),
Position = UDim2.new(0, -5, 0.5, -10),
BackgroundTransparency = 1,
Text = "",
ZIndex = 126,
Parent = bar,
})
local lastClickTime = 0
local lastClickPos = Vector2.zero
hit.MouseButton1Down:Connect(function()
local now = os.clock()
local pos = UserInputService:GetMouseLocation()
if (now - lastClickTime) < 0.30 and (pos - lastClickPos).Magnitude < 6 then
lastClickTime = 0
applyVal(defaultV, false)
return
end
lastClickTime = now
lastClickPos = pos
self:StartSliderDrag(function(x)
local absSize = bar.AbsoluteSize.X
if absSize == 0 then return end
local ratio = math.clamp((x - bar.AbsolutePosition.X) / absSize, 0, 1)
applyVal(minV + (maxV - minV) * ratio, true)
end)
end)
totalH += 47
elseif ctrl.type == "toggle" then
local isOn = (ctrl.value == true)
local card = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 32),
BackgroundColor3 = P.OffBG,
Text = "",
AutoButtonColor = false,
LayoutOrder = idx,
ZIndex = 122,
Corner = 6,
Parent = body,
})
local st = El.New("UIStroke", { Color = isOn and P.On or P.BorderSubtle, Thickness = 1, Parent = card })
El.New("TextLabel", {
Size = UDim2.new(0.72, 0, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
BackgroundTransparency = 1,
Text = tostring(ctrl.label or ""),
TextColor3 = P.Text,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 123,
Parent = card,
})
local sw = El.New("Frame", {
Size = UDim2.new(0, 30, 0, 16),
Position = UDim2.new(1, -40, 0.5, -8),
BackgroundColor3 = isOn and P.On or P.Surface,
BorderSizePixel = 0,
ZIndex = 123,
Corner = UDim.new(1, 0),
Parent = card,
})
local kb = El.New("Frame", {
Size = UDim2.new(0, 12, 0, 12),
Position = UDim2.new(0, isOn and 16 or 2, 0.5, -6),
BackgroundColor3 = isOn and Color3.new(1, 1, 1) or P.TextSecondary,
BorderSizePixel = 0,
ZIndex = 124,
Corner = UDim.new(1, 0),
Parent = sw,
})
card.MouseButton1Click:Connect(function()
isOn = not isOn
El.Tween(sw, { BackgroundColor3 = isOn and P.On or P.Surface })
El.Tween(kb, { Position = UDim2.new(0, isOn and 16 or 2, 0.5, -6), BackgroundColor3 = isOn and Color3.new(1, 1, 1) or P.TextSecondary })
El.Tween(st, { Color = isOn and P.On or P.BorderSubtle })
if ctrl.onChange then pcall(ctrl.onChange, isOn) end
if self.OnAutoSave then pcall(self.OnAutoSave) end
end)
totalH += 37
elseif ctrl.type == "dropdown" then
local vals = ctrl.values or {}
local curIdx = 1
for i, v in ipairs(vals) do
if v == ctrl.value then curIdx = i break end
end
local expanded = false
local holder = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 32),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = idx,
ZIndex = 122,
Corner = 6,
Stroke = P.BorderSubtle,
Parent = body,
})
El.List(holder, { Padding = 0 })
local card = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
LayoutOrder = 1,
ZIndex = 123,
Parent = holder,
})
El.New("TextLabel", {
Size = UDim2.new(0.45, 0, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
BackgroundTransparency = 1,
Text = tostring(ctrl.label or ""),
TextColor3 = P.TextSecondary,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 124,
Parent = card,
})
local valLbl = El.New("TextLabel", {
Size = UDim2.new(0.5, -20, 1, 0),
Position = UDim2.new(0.46, 0, 0, 0),
BackgroundTransparency = 1,
Text = tostring(vals[curIdx] or ""),
TextColor3 = P.Accent,
Font = FontBold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 124,
ThemeBind = { self._theme, TextColor3 = "Accent" },
Parent = card,
})
local arrowLbl = El.New("TextLabel", {
Size = UDim2.new(0, 14, 1, 0),
Position = UDim2.new(1, -18, 0, 0),
BackgroundTransparency = 1,
Text = "▾",
TextColor3 = P.TextMuted,
Font = FontBold,
TextSize = 10,
ZIndex = 124,
Parent = card,
})
local optsBox = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = P.BGAlt,
BorderSizePixel = 0,
Visible = false,
LayoutOrder = 2,
ZIndex = 123,
Padding = { L = 4, R = 4, T = 2, B = 4 },
Parent = holder,
})
El.List(optsBox, { Padding = 2 })
local optBtns = {}
local function refreshOpts()
valLbl.Text = tostring(vals[curIdx] or "")
for i, ob in ipairs(optBtns) do
local sel = (i == curIdx)
ob.Text = (sel and "✓ " or "   ") .. tostring(vals[i])
ob.TextColor3 = sel and P.Accent or P.TextSecondary
ob.BackgroundColor3 = sel and P.Surface or P.BGAlt
end
end
local function setExpanded(state)
expanded = state
optsBox.Visible = state
arrowLbl.Text = state and "▴" or "▾"
task.defer(syncPopHeight)
end
for i, v in ipairs(vals) do
local ob = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 22),
BackgroundColor3 = (i == curIdx) and P.Surface or P.BGAlt,
Text = ((i == curIdx) and "✓ " or "   ") .. tostring(v),
TextColor3 = (i == curIdx) and P.Accent or P.TextSecondary,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
AutoButtonColor = false,
LayoutOrder = i,
ZIndex = 124,
Corner = 4,
Padding = { L = 6, R = 4 },
Parent = optsBox,
})
El.Hover(ob, nil, { BackgroundColor3 = P.SurfaceHover }, function()
return { BackgroundColor3 = (i == curIdx) and P.Surface or P.BGAlt }
end)
ob.MouseButton1Click:Connect(function()
curIdx = i
refreshOpts()
setExpanded(false)
if ctrl.onChange then pcall(ctrl.onChange, vals[i]) end
if self.OnAutoSave then pcall(self.OnAutoSave) end
end)
optBtns[i] = ob
end
card.MouseButton1Click:Connect(function()
if #vals == 0 then return end
setExpanded(not expanded)
end)
card.MouseButton2Click:Connect(function()
if #vals == 0 then return end
curIdx = (curIdx % #vals) + 1
refreshOpts()
if ctrl.onChange then pcall(ctrl.onChange, vals[curIdx]) end
if self.OnAutoSave then pcall(self.OnAutoSave) end
end)
totalH += 37
elseif ctrl.type == "button" then
local btn = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 28),
BackgroundColor3 = P.AccentDark,
Text = tostring(ctrl.label or "Action"),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 10,
AutoButtonColor = false,
LayoutOrder = idx,
ZIndex = 122,
Corner = 5,
ThemeBind = { self._theme, BackgroundColor3 = "AccentDark" },
Parent = body,
})
El.Hover(btn, { BackgroundColor3 = P.AccentDark }, { BackgroundColor3 = P.Accent }, function()
return { BackgroundColor3 = P.AccentDark }
end)
btn.MouseButton1Click:Connect(function()
if ctrl.onClick then pcall(ctrl.onClick) end
end)
totalH += 33
elseif ctrl.type == "color" then
local curColor = (typeof(ctrl.value) == "Color3") and ctrl.value or P.Accent
local card = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 32),
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = idx,
ZIndex = 122,
Corner = 6,
Stroke = P.BorderSubtle,
Parent = body,
})
El.New("TextLabel", {
Size = UDim2.new(0.5, 0, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
BackgroundTransparency = 1,
Text = tostring(ctrl.label or "Color"),
TextColor3 = P.Text,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 123,
Parent = card,
})
local swatch = El.New("Frame", {
Size = UDim2.new(0, 18, 0, 18),
Position = UDim2.new(1, -26, 0.5, -9),
BackgroundColor3 = curColor,
BorderSizePixel = 0,
ZIndex = 123,
Corner = 4,
Stroke = P.Border,
Parent = card,
})
local hexBox = El.New("TextBox", {
Size = UDim2.new(0, 62, 0, 18),
Position = UDim2.new(1, -94, 0.5, -9),
BackgroundColor3 = P.Surface,
Text = ThemeMod.ToHex(curColor),
TextColor3 = P.Text,
Font = ThemeMod.Fonts.Mono,
TextSize = 9,
ClearTextOnFocus = false,
ZIndex = 124,
Corner = 4,
Parent = card,
})
hexBox.FocusLost:Connect(function()
local parsed = ThemeMod.FromHex(hexBox.Text)
if parsed then
curColor = parsed
swatch.BackgroundColor3 = parsed
hexBox.Text = ThemeMod.ToHex(parsed)
if ctrl.onChange then pcall(ctrl.onChange, parsed) end
if self.OnAutoSave then pcall(self.OnAutoSave) end
else
hexBox.Text = ThemeMod.ToHex(curColor)
end
end)
totalH += 37
end
end
syncPopHeight()
minPop.MouseButton1Click:Connect(function()
popMinimized = not popMinimized
body.Visible = not popMinimized
El.Tween(pop, { Size = UDim2.new(0, popW, 0, popMinimized and 30 or totalH) })
end)
if self._subPanelsVisible == false then
pop.Visible = false
end
local cam = workspace.CurrentCamera
local vpW = cam and cam.ViewportSize.X or 1280
local vpH = cam and cam.ViewportSize.Y or 720
local posX, posY = 20, 60
if self._anchor and self._anchor.Parent then
local mfPos = self._anchor.AbsolutePosition
local mfSize = self._anchor.AbsoluteSize
posX = mfPos.X + mfSize.X + 10
if posX + popW > vpW - 10 then
posX = mfPos.X - popW - 10
end
posY = mfPos.Y + (openCount * 26)
end
pop.Position = UDim2.new(
0, math.clamp(posX, 10, math.max(10, vpW - popW - 10)),
0, math.clamp(posY, 10, math.max(10, vpH - totalH - 10))
)
local stopDrag = El.MakeDraggable(header, pop, { Clamp = true, UseMouseLocation = true })
self._popups[key] = { frame = pop, stopDrag = stopDrag }
table.insert(self._order, key)
return pop
end
function self:Destroy()
self:CloseAll()
maid:Clean()
end
return self
end
return Popup
end
end
__SUI_MODULES["subwindow"] = function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
return function(El, ThemeMod)
local SubWindow = {}
local function getDefaultParent()
if RunService:IsStudio() then
return Players.LocalPlayer:WaitForChild("PlayerGui")
end
if type(gethui) == "function" then
local ok, g = pcall(gethui)
if ok and g then return g end
end
return game:GetService("CoreGui")
end
function SubWindow.Create(opts)
opts = opts or {}
local maid = El.NewMaid()
local id = tostring(opts.Id or "SubWin")
local guiName = opts.GuiName or ("GH_Sub_" .. id)
local W = opts.Width or 240
local H = opts.Height or 280
local TOPBAR = opts.TopbarHeight or 32
local pad = opts.ContentPadding or 8
local zBase = opts.ZIndex or 10
local useScreenGui = (opts.UseScreenGui ~= false)
local theme = opts.Theme or ThemeMod.New("Blue", 4)
local P = theme.Palette
local Font = ThemeMod.Fonts.Medium
local FontBold = ThemeMod.Fonts.Bold
local parentGui = opts.Parent or getDefaultParent()
local gui = nil
if useScreenGui then
if parentGui:FindFirstChild(guiName) then
pcall(function() parentGui[guiName]:Destroy() end)
end
gui = El.New("ScreenGui", {
Name = guiName,
ResetOnSpawn = false,
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = opts.DisplayOrder or 100,
Parent = parentGui,
})
end
local initPos = opts.Position
if not initPos then
local cam = workspace.CurrentCamera
local vpW = cam and cam.ViewportSize.X or 1280
local vpH = cam and cam.ViewportSize.Y or 720
local px, py
if opts.AnchorFrame and opts.AnchorFrame.Parent then
local mfPos = opts.AnchorFrame.AbsolutePosition
local mfSize = opts.AnchorFrame.AbsoluteSize
px = mfPos.X + mfSize.X + 10
if px + W > vpW - 10 then
px = mfPos.X - W - 10
end
py = mfPos.Y + 40
else
local off = opts.CascadeOffset or 0
px = (vpW - W) * 0.5 + off
py = (vpH - H) * 0.5 + off
end
px = math.clamp(px, 6, math.max(6, vpW - W - 6))
py = math.clamp(py, 6, math.max(6, vpH - H - 6))
initPos = UDim2.new(0, px, 0, py)
end
local frame = El.New("Frame", {
Name = opts.FrameName or "Frame",
Size = UDim2.new(0, W, 0, H),
Position = initPos,
BackgroundColor3 = P.BG,
BackgroundTransparency = theme:GetPanelTransparency(),
BorderSizePixel = 0,
ClipsDescendants = true,
Active = true,
ZIndex = zBase,
Corner = 8,
Stroke = { Color = P.Border, Thickness = 1 },
ThemeBind = { theme, BackgroundTransparency = "PanelTrans" },
Parent = gui or opts.ContainerParent or parentGui,
})
local customAccent = (typeof(opts.AccentColor) == "Color3")
local accentBind = nil
if not customAccent then
accentBind = { theme, BackgroundColor3 = "Accent" }
end
local topbar = El.New("TextButton", {
Name = "Topbar",
Size = UDim2.new(1, 0, 0, TOPBAR),
BackgroundColor3 = P.BGAlt,
BorderSizePixel = 0,
Text = "",
AutoButtonColor = false,
ZIndex = zBase + 1,
Parent = frame,
}, {
El.New("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, -1),
BackgroundColor3 = P.BorderSubtle,
BorderSizePixel = 0,
ZIndex = zBase + 2,
}),
El.New("Frame", {
Size = UDim2.new(0, 3, 0, 14),
Position = UDim2.new(0, 8, 0.5, -7),
BackgroundColor3 = customAccent and opts.AccentColor or P.Accent,
BorderSizePixel = 0,
ZIndex = zBase + 2,
Corner = UDim.new(1, 0),
ThemeBind = accentBind,
}),
})
local showMin = (opts.ShowMinimize ~= false)
local titleLabel = El.New("TextLabel", {
Size = UDim2.new(1, showMin and -72 or -44, 1, 0),
Position = UDim2.new(0, 16, 0, 0),
BackgroundTransparency = 1,
Text = tostring(opts.Title or "Window"),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = zBase + 2,
Parent = topbar,
})
local minBtn = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -52, 0.5, -11),
BackgroundColor3 = P.Surface,
Text = "—",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 11,
AutoButtonColor = false,
Visible = showMin,
ZIndex = zBase + 2,
Corner = 4,
Parent = topbar,
})
El.Hover(minBtn, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.SurfaceHover })
local closeBtn = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -26, 0.5, -11),
BackgroundColor3 = P.Surface,
Text = "×",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 14,
AutoButtonColor = false,
ZIndex = zBase + 2,
Corner = 4,
Parent = topbar,
})
El.Hover(closeBtn, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.Red })
local fullBody = (opts.FullBody == true)
local topPad = math.floor(pad / 2)
local content = El.New("Frame", {
Name = "Content",
Size = fullBody and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -pad * 2, 1, -(TOPBAR + pad)),
Position = fullBody and UDim2.new(0, 0, 0, 0) or UDim2.new(0, pad, 0, TOPBAR + topPad),
BackgroundTransparency = 1,
ZIndex = zBase + 1,
Parent = frame,
})
local hasSearch = (type(opts.Search) == "table")
local wantScroll = (opts.Scroll == true) or (opts.Scroll == nil and hasSearch)
local searchBox = nil
local scroll = nil
if hasSearch then
searchBox = El.New("TextBox", {
Name = "Search",
Size = UDim2.new(1, 0, 0, 26),
BackgroundColor3 = P.OffBG,
PlaceholderText = tostring(opts.Search.Placeholder or "Search..."),
PlaceholderColor3 = P.TextMuted,
Text = "",
TextColor3 = P.Text,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
ZIndex = zBase + 3,
Corner = 5,
Padding = { L = 8, R = 6 },
Stroke = { Color = P.BorderSubtle, Thickness = 1 },
Parent = content,
})
if type(opts.Search.OnSearch) == "function" then
maid:Give(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
pcall(opts.Search.OnSearch, searchBox.Text, El.NormalizeText(searchBox.Text))
end))
end
end
if wantScroll then
local yOff = hasSearch and 32 or 0
scroll = El.New("ScrollingFrame", {
Name = "List",
Size = UDim2.new(1, 0, 1, -yOff),
Position = UDim2.new(0, 0, 0, yOff),
BackgroundTransparency = 1,
ScrollBarThickness = 3,
ScrollBarImageColor3 = P.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(0, 0, 0, 0),
BorderSizePixel = 0,
ZIndex = zBase + 2,
ThemeBind = { theme, ScrollBarImageColor3 = "Accent" },
Parent = content,
})
El.List(scroll, { Padding = opts.ListPadding or 4 })
end
maid:Give(El.MakeDraggable(topbar, frame, { Clamp = true }))
local minimized = false
minBtn.MouseButton1Click:Connect(function()
minimized = not minimized
if minimized then
content.Visible = false
El.Tween(frame, { Size = UDim2.new(0, W, 0, TOPBAR) }, ThemeMod.TweenFast)
else
El.Tween(frame, { Size = UDim2.new(0, W, 0, H) }, ThemeMod.TweenFast)
task.delay(0.14, function()
if not minimized and frame.Parent then
content.Visible = true
end
end)
end
end)
local closed = false
local function closeFn()
if closed then return end
closed = true
maid:Clean()
if type(opts.OnUnregister) == "function" then
pcall(opts.OnUnregister)
end
local root = gui or frame
if root and root.Parent then
pcall(function() root:Destroy() end)
end
if type(opts.OnClose) == "function" then
pcall(opts.OnClose)
end
end
closeBtn.MouseButton1Click:Connect(closeFn)
if opts.CloseOnEscape ~= false then
maid:Give(UserInputService.InputBegan:Connect(function(input, gpe)
if gpe then return end
if input.KeyCode == Enum.KeyCode.Escape and not UserInputService:GetFocusedTextBox() then
closeFn()
end
end))
end
if type(opts.OnRegister) == "function" then
pcall(opts.OnRegister, gui or frame)
end
return {
Gui = gui,
Frame = frame,
Topbar = topbar,
Content = content,
SearchBox = searchBox,
Scroll = scroll,
Maid = maid,
SetTitle = function(_, t)
if titleLabel and titleLabel.Parent then
titleLabel.Text = tostring(t)
end
end,
ClearList = function()
if not scroll then return end
for _, c in ipairs(scroll:GetChildren()) do
if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
c:Destroy()
end
end
end,
Close = closeFn,
Destroy = closeFn,
}
end
return SubWindow
end
end
__SUI_MODULES["widgets"] = function()
return function(El, ThemeMod)
local Widgets = {}
local function createSwitch(parent, theme, initialState, layoutOrder, pos, useAccentOn)
local P = theme.Palette
local function onColor()
return useAccentOn and P.Accent or P.On
end
local bg = El.New("Frame", {
Size = UDim2.new(0, 34, 0, 18),
Position = pos or UDim2.new(0, 0, 0, 0),
BackgroundColor3 = initialState and onColor() or P.Surface,
BorderSizePixel = 0,
LayoutOrder = layoutOrder or 0,
ZIndex = 5,
Corner = UDim.new(1, 0),
Parent = parent,
})
local knob = El.New("Frame", {
Size = UDim2.new(0, 12, 0, 12),
Position = initialState and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
BackgroundColor3 = initialState and Color3.new(1, 1, 1) or P.TextSecondary,
BorderSizePixel = 0,
ZIndex = 6,
Corner = UDim.new(1, 0),
Parent = bg,
})
local function setVisual(state)
El.Tween(bg, { BackgroundColor3 = state and onColor() or P.Surface })
El.Tween(knob, {
Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
BackgroundColor3 = state and Color3.new(1, 1, 1) or P.TextSecondary,
})
end
return bg, knob, setVisual
end
function Widgets.Attach(tabApi, container, winCtx)
local theme = winCtx.Theme
local P = theme.Palette
local Font = ThemeMod.Fonts.Medium
local FontBold = ThemeMod.Fonts.Bold
local orderCounter = 0
local function nextOrder(step)
orderCounter += (step or 1)
return (winCtx.OrderOffset or 0) + orderCounter * 10
end
function tabApi:AddToggle(id, config)
if type(id) == "table" then
config = id
id = config.Id or config.Name or config.Title or ("Toggle_" .. tostring(orderCounter + 1))
end
config = config or {}
local title = config.Title or tostring(id)
local desc = config.Description or config.Desc or ""
local hasDesc = (desc ~= "")
local cardH = hasDesc and 44 or 34
local isFav = (config.Favorite == true)
local state = (config.Default == true or config.Value == true)
local hasCfg = (type(config.Config) == "function" or type(config.Config) == "table")
local allowFav = (config.AllowFavorite ~= false)
local allowKeybind = (config.AllowKeybind ~= false)
local categoryName = config.Category or tabApi.Name or ""
local layoutOrd = nextOrder()
local frame = El.New("TextButton", {
Name = tostring(id),
Size = UDim2.new(1, 0, 0, cardH),
BackgroundColor3 = state and P.OnBG or P.OffBG,
Text = "",
AutoButtonColor = false,
LayoutOrder = layoutOrd,
ZIndex = 4,
Corner = 6,
Parent = container,
})
local cardStroke = El.New("UIStroke", {
Color = state and P.On or P.BorderSubtle,
Thickness = 1,
Parent = frame,
})
local accentBar = El.New("Frame", {
Name = "ActiveBar",
Size = UDim2.new(0, 3, 1, -12),
Position = UDim2.new(0, 3, 0, 6),
BackgroundColor3 = P.On,
BorderSizePixel = 0,
Visible = state,
ZIndex = 5,
Corner = UDim.new(1, 0),
Parent = frame,
})
local starBtn = nil
local leftOffset = 12
if allowFav then
leftOffset = 30
starBtn = El.New("TextButton", {
Name = "FavBtn",
Size = UDim2.new(0, 20, 0, 20),
Position = UDim2.new(0, 8, 0.5, -10),
BackgroundTransparency = 1,
Text = isFav and "★" or "☆",
TextColor3 = isFav and P.Gold or P.TextMuted,
Font = FontBold,
TextSize = 13,
AutoButtonColor = false,
ZIndex = 6,
Parent = frame,
})
end
local rightBox = El.New("Frame", {
Name = "RightControls",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.new(0, 0, 1, 0),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 5,
Parent = frame,
})
El.List(rightBox, {
Direction = Enum.FillDirection.Horizontal,
HAlign = Enum.HorizontalAlignment.Right,
VAlign = Enum.VerticalAlignment.Center,
Padding = 6,
})
local catTag = El.New("TextLabel", {
Name = "CatTag",
Size = UDim2.new(0, 52, 0, 16),
BackgroundColor3 = P.Surface,
BackgroundTransparency = 0.25,
Text = categoryName,
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 8,
Visible = false,
LayoutOrder = 1,
ZIndex = 5,
Corner = 4,
Parent = rightBox,
})
local keyBadge = El.New("TextButton", {
Name = "KeyBadge",
Size = UDim2.new(0, 38, 0, 16),
BackgroundColor3 = P.Surface,
Text = "",
TextColor3 = P.Accent,
Font = FontBold,
TextSize = 8,
AutoButtonColor = false,
Visible = false,
LayoutOrder = 2,
ZIndex = 6,
Corner = 4,
ThemeBind = { theme, TextColor3 = "Accent" },
Parent = rightBox,
})
if hasCfg then
local gearBtn = El.New("TextButton", {
Name = "ConfigBtn",
Size = UDim2.new(0, 22, 0, 22),
BackgroundColor3 = P.Surface,
Text = "",
AutoButtonColor = false,
LayoutOrder = 3,
ZIndex = 6,
Corner = 5,
Parent = rightBox,
})
for i, yOff in ipairs({ -4, 0, 4 }) do
local line = El.New("Frame", {
Size = UDim2.new(0, 12, 0, 1.5),
Position = UDim2.new(0.5, -6, 0.5, yOff),
BackgroundColor3 = P.TextSecondary,
BorderSizePixel = 0,
ZIndex = 7,
Parent = gearBtn,
})
El.New("Frame", {
Size = UDim2.new(0, 3, 0, 3),
Position = UDim2.new(0, (i == 2) and 7 or 2, 0.5, -1),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
ZIndex = 8,
Corner = UDim.new(1, 0),
ThemeBind = { theme, BackgroundColor3 = "Accent" },
Parent = line,
})
end
El.Hover(gearBtn, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.SurfaceHover })
gearBtn.MouseButton1Click:Connect(function()
if winCtx.Popup:IsOpen(id) then
winCtx.Popup:Close(id)
else
local controls = type(config.Config) == "function" and config.Config() or config.Config
winCtx.Popup:Show(id, config.ConfigTitle or title, controls)
end
end)
end
local _, _, setSwitchVisual = createSwitch(rightBox, theme, state, 4)
local initRightW = 34 + (hasCfg and 28 or 0)
local label = El.New("TextLabel", {
Name = "ToggleLabel",
Size = hasDesc and UDim2.new(1, -(leftOffset + 18 + initRightW), 0, 16) or UDim2.new(1, -(leftOffset + 18 + initRightW), 1, 0),
Position = hasDesc and UDim2.new(0, leftOffset, 0, 6) or UDim2.new(0, leftOffset, 0, 0),
BackgroundTransparency = 1,
Text = title,
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = frame,
})
local descLabel = nil
if hasDesc then
descLabel = El.New("TextLabel", {
Name = "DescLabel",
Size = UDim2.new(1, -(leftOffset + 18 + initRightW), 0, 14),
Position = UDim2.new(0, leftOffset, 0, 23),
BackgroundTransparency = 1,
Text = desc,
TextColor3 = P.TextMuted,
Font = ThemeMod.Fonts.Regular,
TextSize = 9,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = frame,
})
end
local function syncTextWidth()
local rw = 34 + (hasCfg and 28 or 0) + (keyBadge.Visible and 38 or 0) + (catTag.Visible and 58 or 0)
local margin = -(leftOffset + 18 + rw)
label.Size = hasDesc and UDim2.new(1, margin, 0, 16) or UDim2.new(1, margin, 1, 0)
if descLabel then
descLabel.Size = UDim2.new(1, margin, 0, 14)
end
end
catTag:GetPropertyChangedSignal("Visible"):Connect(syncTextWidth)
keyBadge:GetPropertyChangedSignal("Visible"):Connect(syncTextWidth)
local toggleObj = {
Id = id,
Instance = frame,
Value = state,
Favorite = isFav,
Keybind = config.Keybind,
KeybindMode = config.KeybindMode or "Toggle",
Category = categoryName,
OrigOrder = layoutOrd,
_label = label,
_descLabel = descLabel,
_catTag = catTag,
_keyBadge = keyBadge,
_origParent = container,
}
local function applyState(newState, fireCallback)
state = (newState == true)
toggleObj.Value = state
accentBar.Visible = state
setSwitchVisual(state)
El.Tween(frame, { BackgroundColor3 = state and P.OnBG or P.OffBG })
El.Tween(cardStroke, { Color = state and P.On or P.BorderSubtle })
if winCtx.OnItemStateChanged then
winCtx.OnItemStateChanged(toggleObj)
end
if fireCallback and config.Callback then
pcall(config.Callback, state, toggleObj)
end
end
function toggleObj:SetValue(v, fireCallback)
applyState(v, fireCallback == true)
end
function toggleObj:GetValue() return state end
function toggleObj:SetTitle(t)
label.Text = tostring(t)
if winCtx.RebuildSearchBlob then winCtx.RebuildSearchBlob(toggleObj) end
end
function toggleObj:SetDesc(d)
if descLabel then
descLabel.Text = tostring(d)
if winCtx.RebuildSearchBlob then winCtx.RebuildSearchBlob(toggleObj) end
end
end
function toggleObj:SetKeybindBadge(keyName, mode)
toggleObj.Keybind = keyName
if mode then toggleObj.KeybindMode = mode end
if keyName and keyName ~= "" then
local short = tostring(keyName):sub(1, 3):upper()
local suffix = (toggleObj.KeybindMode == "Hold") and "·H]" or "]"
keyBadge.Text = "[" .. short .. suffix
keyBadge.Visible = true
else
keyBadge.Visible = false
end
end
function toggleObj:SetFavorite(fav)
isFav = (fav == true)
toggleObj.Favorite = isFav
if starBtn then
starBtn.Text = isFav and "★" or "☆"
starBtn.TextColor3 = isFav and P.Gold or P.TextMuted
end
end
function toggleObj:Destroy() frame:Destroy() end
keyBadge.MouseButton1Click:Connect(function()
if not toggleObj.Keybind or toggleObj.Keybind == "" then return end
toggleObj.KeybindMode = (toggleObj.KeybindMode == "Hold") and "Toggle" or "Hold"
toggleObj:SetKeybindBadge(toggleObj.Keybind, toggleObj.KeybindMode)
if config.OnKeybindMode then
pcall(config.OnKeybindMode, toggleObj.KeybindMode, toggleObj)
end
end)
if config.Keybind and config.Keybind ~= "" then
toggleObj:SetKeybindBadge(config.Keybind, toggleObj.KeybindMode)
end
if starBtn then
starBtn.MouseButton1Click:Connect(function()
toggleObj:SetFavorite(not isFav)
if config.OnFavorite then pcall(config.OnFavorite, isFav, toggleObj) end
if winCtx.RefreshFilter then winCtx.RefreshFilter() end
end)
end
El.Hover(frame, nil, { BackgroundColor3 = P.SurfaceHover }, function()
return { BackgroundColor3 = state and P.OnBG or P.OffBG }
end)
frame.MouseButton1Click:Connect(function()
applyState(not state, true)
end)
if allowKeybind then
frame.MouseButton2Click:Connect(function()
if winCtx.ListenKeybind then
winCtx.ListenKeybind(toggleObj, config.OnKeybind)
end
end)
end
if winCtx.RegisterItem then
winCtx.RegisterItem(toggleObj)
end
return toggleObj
end
function tabApi:AddSlider(id, config)
if type(id) == "table" then config = id; id = config.Title or "Slider" end
config = config or {}
local minV = config.Min or 0
local maxV = config.Max or 100
local curV = config.Default or config.Value or minV
local suffix = config.Suffix or ""
local initRatio = (maxV > minV) and math.clamp((curV - minV) / (maxV - minV), 0, 1) or 0
local card = El.New("Frame", {
Name = tostring(id),
Size = UDim2.new(1, 0, 0, 44),
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 4,
Corner = 6,
Stroke = P.BorderSubtle,
Parent = container,
})
El.New("TextLabel", {
Size = UDim2.new(0.65, 0, 0, 16),
Position = UDim2.new(0, 10, 0, 5),
BackgroundTransparency = 1,
Text = config.Title or tostring(id),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = card,
})
local valBox = El.New("TextBox", {
Size = UDim2.new(0.3, 0, 0, 16),
Position = UDim2.new(0.68, -4, 0, 5),
BackgroundColor3 = P.Surface,
BackgroundTransparency = 1,
Text = tostring(curV) .. suffix,
TextColor3 = P.Accent,
Font = FontBold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Right,
ClearTextOnFocus = false,
ZIndex = 6,
Corner = 4,
ThemeBind = { theme, TextColor3 = "Accent" },
Parent = card,
})
local bar = El.New("Frame", {
Size = UDim2.new(1, -20, 0, 5),
Position = UDim2.new(0, 10, 0, 30),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
ZIndex = 5,
Corner = UDim.new(1, 0),
Parent = card,
})
local fill = El.New("Frame", {
Size = UDim2.new(initRatio, 0, 1, 0),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
ZIndex = 6,
Corner = UDim.new(1, 0),
ThemeBind = { theme, BackgroundColor3 = "Accent" },
Parent = bar,
})
local knob = El.New("Frame", {
Size = UDim2.new(0, 10, 0, 10),
Position = UDim2.new(initRatio, -5, 0.5, -5),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 7,
Corner = UDim.new(1, 0),
Parent = bar,
})
local sliderObj = { Value = curV, Instance = card }
local function applyVal(v, fire)
v = math.clamp(math.floor(v + 0.5), minV, maxV)
curV = v
sliderObj.Value = v
local r = (maxV > minV) and math.clamp((v - minV) / (maxV - minV), 0, 1) or 0
valBox.Text = tostring(v) .. suffix
fill.Size = UDim2.new(r, 0, 1, 0)
knob.Position = UDim2.new(r, -5, 0.5, -5)
if fire and config.Callback then pcall(config.Callback, v) end
end
valBox.Focused:Connect(function()
valBox.BackgroundTransparency = 0
valBox.Text = tostring(curV)
end)
valBox.FocusLost:Connect(function()
valBox.BackgroundTransparency = 1
local parsed = tonumber(valBox.Text)
if parsed then applyVal(parsed, true) else valBox.Text = tostring(curV) .. suffix end
end)
local hit = El.New("TextButton", {
Size = UDim2.new(1, 10, 0, 20),
Position = UDim2.new(0, -5, 0.5, -10),
BackgroundTransparency = 1,
Text = "",
ZIndex = 8,
Parent = bar,
})
hit.MouseButton1Down:Connect(function()
winCtx.Popup:StartSliderDrag(function(x)
local absSize = bar.AbsoluteSize.X
if absSize == 0 then return end
local r = math.clamp((x - bar.AbsolutePosition.X) / absSize, 0, 1)
applyVal(minV + (maxV - minV) * r, true)
end)
end)
function sliderObj:SetValue(v, fire) applyVal(v, fire == true) end
function sliderObj:GetValue() return curV end
function sliderObj:Destroy() card:Destroy() end
return sliderObj
end
function tabApi:AddDropdown(id, config)
if type(id) == "table" then config = id; id = config.Title or "Dropdown" end
config = config or {}
local title = config.Title or tostring(id)
local frame = El.New("Frame", {
Name = tostring(id),
Size = UDim2.new(1, 0, 0, 38),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 4,
Corner = 5,
Parent = container,
})
El.New("TextLabel", {
Size = UDim2.new(0.58, 0, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
BackgroundTransparency = 1,
Text = title,
TextColor3 = P.TextSecondary,
Font = Font,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = frame,
})
local dropBtn = El.New("TextButton", {
Size = UDim2.new(0.38, -6, 0, 22),
Position = UDim2.new(0.6, 4, 0, 8),
BackgroundColor3 = P.OffBG,
Text = config.Default and ("  " .. tostring(config.Default)) or "  Select...",
TextColor3 = config.Default and P.Text or P.TextMuted,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ZIndex = 5,
Corner = 4,
Parent = frame,
})
El.New("TextLabel", {
Size = UDim2.new(0, 14, 1, 0),
Position = UDim2.new(1, -16, 0, 0),
BackgroundTransparency = 1,
Text = "▼",
TextColor3 = P.TextMuted,
Font = Font,
TextSize = 8,
ZIndex = 6,
Parent = dropBtn,
})
local listFrame = El.New("Frame", {
Name = "DropdownList",
Size = UDim2.new(0, 120, 0, 0),
Position = UDim2.new(0.6, 4, 0, 32),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 20,
Visible = false,
Corner = 4,
Stroke = P.Border,
Parent = frame,
})
local listScroll = El.New("ScrollingFrame", {
Size = UDim2.new(1, -4, 1, -4),
Position = UDim2.new(0, 2, 0, 2),
BackgroundTransparency = 1,
ScrollBarThickness = 2,
ScrollBarImageColor3 = P.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(0, 0, 0, 0),
BorderSizePixel = 0,
ZIndex = 21,
ThemeBind = { theme, ScrollBarImageColor3 = "Accent" },
Parent = listFrame,
})
El.List(listScroll, { Padding = 1 })
local isMulti = (config.Multi == true)
local selected = {}
if isMulti and type(config.Default) == "table" then
for k, v in pairs(config.Default) do
if type(k) == "number" then
selected[v] = true
elseif v == true then
selected[k] = true
end
end
end
local dropdownObj = {
Value = isMulti and selected or config.Default,
Instance = frame,
_values = config.Values or {},
_callbacks = {},
_multi = isMulti,
}
if config.Callback then table.insert(dropdownObj._callbacks, config.Callback) end
local function getSelectedList()
local out = {}
for _, v in ipairs(dropdownObj._values) do
if selected[v] then table.insert(out, v) end
end
return out
end
local function updateMultiBtnText()
local list = getSelectedList()
if #list > 0 then
dropBtn.Text = "  " .. table.concat(list, ", ")
dropBtn.TextColor3 = P.Text
else
dropBtn.Text = "  Select..."
dropBtn.TextColor3 = P.TextMuted
end
end
local function closeList()
El.Tween(listFrame, { Size = UDim2.new(0, dropBtn.AbsoluteSize.X, 0, 0) })
task.delay(0.15, function() listFrame.Visible = false end)
end
local function buildList(values)
for _, child in ipairs(listScroll:GetChildren()) do
if child:IsA("TextButton") then child:Destroy() end
end
for i, val in ipairs(values) do
local isSel = isMulti and (selected[val] == true)
local opt = El.New("TextButton", {
Name = tostring(val),
Size = UDim2.new(1, 0, 0, 24),
BackgroundColor3 = P.Surface,
Text = isMulti and (isSel and ("  ✓ " .. tostring(val)) or ("    " .. tostring(val))) or ("  " .. tostring(val)),
TextColor3 = isSel and P.Accent or P.TextSecondary,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
LayoutOrder = i,
ZIndex = 22,
Corner = 3,
Parent = listScroll,
})
El.Hover(opt, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.SurfaceHover })
opt.MouseButton1Click:Connect(function()
if isMulti then
selected[val] = not selected[val]
local nowSel = (selected[val] == true)
opt.Text = nowSel and ("  ✓ " .. tostring(val)) or ("    " .. tostring(val))
opt.TextColor3 = nowSel and P.Accent or P.TextSecondary
updateMultiBtnText()
local list = getSelectedList()
for _, cb in ipairs(dropdownObj._callbacks) do pcall(cb, list, selected) end
else
dropdownObj.Value = val
dropBtn.Text = "  " .. tostring(val)
dropBtn.TextColor3 = P.Text
closeList()
for _, cb in ipairs(dropdownObj._callbacks) do pcall(cb, val) end
end
end)
end
end
function dropdownObj:SetValues(values)
self._values = values
buildList(values)
if isMulti then updateMultiBtnText() end
end
function dropdownObj:SetValue(val)
if isMulti and type(val) == "table" then
table.clear(selected)
for k, v in pairs(val) do
if type(k) == "number" then
selected[v] = true
elseif v == true then
selected[k] = true
end
end
self.Value = selected
buildList(self._values)
updateMultiBtnText()
else
self.Value = val
dropBtn.Text = "  " .. tostring(val)
dropBtn.TextColor3 = P.Text
end
end
function dropdownObj:GetSelected()
return getSelectedList()
end
function dropdownObj:OnChanged(cb) table.insert(self._callbacks, cb) end
function dropdownObj:Destroy() frame:Destroy() end
buildList(dropdownObj._values)
if isMulti then updateMultiBtnText() end
dropBtn.MouseButton1Click:Connect(function()
if listFrame.Visible then
closeList()
else
listFrame.Visible = true
local listH = math.min(#dropdownObj._values * 25 + 4, 150)
El.Tween(listFrame, { Size = UDim2.new(0, dropBtn.AbsoluteSize.X, 0, listH) })
end
end)
dropBtn:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if listFrame.Visible then
listFrame.Size = UDim2.new(0, dropBtn.AbsoluteSize.X, 0, listFrame.Size.Y.Offset)
end
end)
return dropdownObj
end
function tabApi:AddInput(id, config)
if type(id) == "table" then config = id; id = config.Title or "Input" end
config = config or {}
local frame = El.New("Frame", {
Name = tostring(id),
Size = UDim2.new(1, 0, 0, 44),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 4,
Corner = 5,
Parent = container,
})
El.New("TextLabel", {
Size = UDim2.new(1, -12, 0, 14),
Position = UDim2.new(0, 10, 0, 4),
BackgroundTransparency = 1,
Text = config.Title or tostring(id),
TextColor3 = P.TextSecondary,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = frame,
})
local inputBox = El.New("TextBox", {
Size = UDim2.new(1, -20, 0, 20),
Position = UDim2.new(0, 10, 0, 20),
BackgroundColor3 = P.OffBG,
PlaceholderText = config.Placeholder or "",
PlaceholderColor3 = P.TextMuted,
Text = config.Default or "",
TextColor3 = P.Text,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
ZIndex = 5,
Corner = 4,
Padding = { L = 6, R = 6 },
Parent = frame,
})
if config.Callback then
inputBox.FocusLost:Connect(function(enterPressed)
if enterPressed and inputBox.Text ~= "" then
pcall(config.Callback, inputBox.Text)
end
end)
end
return {
Instance = frame,
GetText = function() return inputBox.Text end,
SetText = function(_, t) inputBox.Text = tostring(t or "") end,
Destroy = function() frame:Destroy() end,
}
end
local function buildColorPicker(parent, layoutOrd, title, defaultColor, callback, inGroupCard)
local curColor = (typeof(defaultColor) == "Color3") and defaultColor or P.Accent
local h, s, v = curColor:ToHSV()
local expanded = false
local holderCorner = nil
if not inGroupCard then holderCorner = 6 end
local holder = El.New("Frame", {
Name = "ColorPicker",
Size = UDim2.new(1, 0, 0, 36),
BackgroundColor3 = inGroupCard and P.OffBG or P.OffBG,
BackgroundTransparency = inGroupCard and 1 or 0,
BorderSizePixel = 0,
ClipsDescendants = true,
LayoutOrder = layoutOrd,
ZIndex = 4,
Corner = holderCorner,
Stroke = (not inGroupCard) and P.BorderSubtle or nil,
Parent = parent,
})
local padX = inGroupCard and 0 or 10
local header = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
ZIndex = 5,
Parent = holder,
})
local tLbl = El.New("TextLabel", {
Size = UDim2.new(1, -(padX * 2 + 104), 1, 0),
Position = UDim2.new(0, padX, 0, 0),
BackgroundTransparency = 1,
Text = tostring(title or "Color"),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = header,
})
local hexBox = El.New("TextBox", {
Size = UDim2.new(0, 68, 0, 20),
Position = UDim2.new(1, -(padX + 96), 0.5, -10),
BackgroundColor3 = P.Surface,
Text = ThemeMod.ToHex(curColor),
TextColor3 = P.Text,
Font = ThemeMod.Fonts.Mono,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Center,
ClearTextOnFocus = false,
ZIndex = 6,
Corner = 4,
Stroke = P.BorderSubtle,
Parent = header,
})
local swatchBtn = El.New("TextButton", {
Size = UDim2.new(0, 22, 0, 22),
Position = UDim2.new(1, -(padX + 22), 0.5, -11),
BackgroundColor3 = curColor,
Text = "",
AutoButtonColor = false,
ZIndex = 6,
Corner = 5,
Stroke = P.Border,
Parent = header,
})
local panel = El.New("Frame", {
Size = UDim2.new(1, -(padX * 2), 0, 100),
Position = UDim2.new(0, padX, 0, 36),
BackgroundTransparency = 1,
Visible = false,
ZIndex = 5,
Parent = holder,
})
local svBox = El.New("Frame", {
Size = UDim2.new(1, -28, 0, 86),
Position = UDim2.new(0, 0, 0, 4),
BackgroundColor3 = Color3.fromHSV(h, 1, 1),
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 6,
Corner = 5,
Stroke = P.Border,
Parent = panel,
})
local satLayer = El.New("Frame", {
Size = UDim2.new(1, 0, 1, 0),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 7,
Parent = svBox,
})
El.New("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0),
NumberSequenceKeypoint.new(1, 1),
}),
Parent = satLayer,
})
local valLayer = El.New("Frame", {
Size = UDim2.new(1, 0, 1, 0),
BackgroundColor3 = Color3.new(0, 0, 0),
BorderSizePixel = 0,
ZIndex = 8,
Parent = svBox,
})
El.New("UIGradient", {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0),
}),
Parent = valLayer,
})
local svKnob = El.New("Frame", {
Size = UDim2.new(0, 10, 0, 10),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(s, 0, 1 - v, 0),
BackgroundColor3 = curColor,
BorderSizePixel = 0,
ZIndex = 9,
Corner = UDim.new(1, 0),
Stroke = { Color = Color3.new(1, 1, 1), Thickness = 1.5 },
Parent = svBox,
})
local svHit = El.New("TextButton", {
Size = UDim2.new(1, 0, 1, 0),
BackgroundTransparency = 1,
Text = "",
ZIndex = 10,
Parent = svBox,
})
local hueBar = El.New("Frame", {
Size = UDim2.new(0, 18, 0, 86),
Position = UDim2.new(1, -18, 0, 4),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 6,
Corner = 5,
Stroke = P.Border,
Parent = panel,
})
El.New("UIGradient", {
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 1, 1)),
ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 1, 1)),
}),
Parent = hueBar,
})
local hueKnob = El.New("Frame", {
Size = UDim2.new(1, 2, 0, 4),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, h, 0),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 9,
Corner = 2,
Stroke = { Color = Color3.new(0, 0, 0), Thickness = 1 },
Parent = hueBar,
})
local hueHit = El.New("TextButton", {
Size = UDim2.new(1, 0, 1, 0),
BackgroundTransparency = 1,
Text = "",
ZIndex = 10,
Parent = hueBar,
})
local pickerObj = {
Instance = holder,
Value = curColor,
}
local function syncVisuals(fire)
curColor = Color3.fromHSV(h, s, v)
pickerObj.Value = curColor
svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
svKnob.BackgroundColor3 = curColor
hueKnob.Position = UDim2.new(0.5, 0, h, 0)
swatchBtn.BackgroundColor3 = curColor
hexBox.Text = ThemeMod.ToHex(curColor)
if fire and callback then
pcall(callback, curColor)
end
end
local function toggleOpen()
expanded = not expanded
if expanded then
panel.Visible = true
El.Tween(holder, { Size = UDim2.new(1, 0, 0, 136) })
else
El.Tween(holder, { Size = UDim2.new(1, 0, 0, 36) })
task.delay(0.15, function()
if not expanded and panel.Parent then panel.Visible = false end
end)
end
end
swatchBtn.MouseButton1Click:Connect(toggleOpen)
svHit.MouseButton1Down:Connect(function()
if not winCtx.Popup or not winCtx.Popup.StartDrag2D then return end
winCtx.Popup:StartDrag2D(function(mx, my)
local aw = svBox.AbsoluteSize.X
local ah = svBox.AbsoluteSize.Y
if aw <= 0 or ah <= 0 then return end
s = math.clamp((mx - svBox.AbsolutePosition.X) / aw, 0, 1)
v = 1 - math.clamp((my - svBox.AbsolutePosition.Y) / ah, 0, 1)
syncVisuals(true)
end)
end)
hueHit.MouseButton1Down:Connect(function()
if not winCtx.Popup or not winCtx.Popup.StartDrag2D then return end
winCtx.Popup:StartDrag2D(function(_, my)
local ah = hueBar.AbsoluteSize.Y
if ah <= 0 then return end
h = math.clamp((my - hueBar.AbsolutePosition.Y) / ah, 0, 1)
syncVisuals(true)
end)
end)
hexBox.FocusLost:Connect(function()
local parsed = ThemeMod.FromHex(hexBox.Text)
if parsed then
h, s, v = parsed:ToHSV()
syncVisuals(true)
else
hexBox.Text = ThemeMod.ToHex(curColor)
end
end)
function pickerObj:SetValue(c, fire)
if typeof(c) ~= "Color3" then return end
h, s, v = c:ToHSV()
syncVisuals(fire == true)
end
function pickerObj:GetValue() return curColor end
function pickerObj:SetTitle(t) tLbl.Text = tostring(t) end
function pickerObj:Destroy() holder:Destroy() end
return pickerObj
end
function tabApi:AddColorPicker(id, config)
if type(id) == "table" then config = id; id = config.Title or "ColorPicker" end
config = config or {}
local obj = buildColorPicker(container, nextOrder(), config.Title or tostring(id), config.Default or P.Accent, config.Callback, false)
obj.Instance.Name = tostring(id)
return obj
end
function tabApi:AddButton(config)
config = config or {}
local style = config.Style or "Accent"
local baseColor = (style == "Danger" and P.Red) or (style == "Surface" and P.Surface) or P.AccentDark
local hoverColor = (style == "Danger" and P.RedHover) or (style == "Surface" and P.SurfaceHover) or P.Accent
local btn = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, 28),
BackgroundColor3 = baseColor,
Text = "",
AutoButtonColor = false,
LayoutOrder = nextOrder(),
ZIndex = 4,
Corner = 5,
ThemeBind = (style == "Accent") and { theme, BackgroundColor3 = "AccentDark" } or nil,
Parent = container,
})
local bLabel = El.New("TextLabel", {
Size = UDim2.new(1, -16, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
BackgroundTransparency = 1,
Text = config.Title or "Button",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = btn,
})
El.Hover(btn, nil, function()
return { BackgroundColor3 = (style == "Accent") and P.Accent or hoverColor }
end, function()
return { BackgroundColor3 = (style == "Accent") and P.AccentDark or baseColor }
end)
btn.MouseButton1Click:Connect(function()
if config.Callback then pcall(config.Callback) end
end)
return {
Instance = btn,
SetTitle = function(_, t) bLabel.Text = tostring(t) end,
Destroy = function() btn:Destroy() end,
}
end
function tabApi:AddParagraph(config)
config = config or {}
local pFrame = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 38),
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 4,
Corner = 5,
Parent = container,
})
local pTitle = El.New("TextLabel", {
Size = UDim2.new(1, -12, 0, 14),
Position = UDim2.new(0, 8, 0, 4),
BackgroundTransparency = 1,
Text = config.Title or "",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = pFrame,
})
local pContent = El.New("TextLabel", {
Size = UDim2.new(1, -12, 0, 14),
Position = UDim2.new(0, 8, 0, 20),
BackgroundTransparency = 1,
Text = config.Content or "",
TextColor3 = P.Accent,
Font = Font,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
ThemeBind = { theme, TextColor3 = "Accent" },
Parent = pFrame,
})
return {
Instance = pFrame,
SetTitle = function(_, t) pTitle.Text = tostring(t) end,
SetDesc = function(_, d) pContent.Text = tostring(d) end,
Destroy = function() pFrame:Destroy() end,
}
end
function tabApi:AddSection(title)
local lbl = El.New("TextLabel", {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Text = string.upper(tostring(title or "")),
TextColor3 = P.TextMuted,
Font = FontBold,
TextSize = 9,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = nextOrder(),
ZIndex = 4,
Padding = { L = 4, T = 4 },
Parent = container,
})
local sectionObj = { Instance = lbl }
function sectionObj:SetTitle(t) lbl.Text = string.upper(tostring(t or "")) end
function sectionObj:AddParagraph(cfg) return tabApi:AddParagraph(cfg) end
function sectionObj:AddButton(cfg) return tabApi:AddButton(cfg) end
function sectionObj:AddDropdown(id, cfg) return tabApi:AddDropdown(id, cfg) end
function sectionObj:AddToggle(id, cfg) return tabApi:AddToggle(id, cfg) end
function sectionObj:AddSlider(id, cfg) return tabApi:AddSlider(id, cfg) end
function sectionObj:AddInput(id, cfg) return tabApi:AddInput(id, cfg) end
function sectionObj:AddColorPicker(id, cfg) return tabApi:AddColorPicker(id, cfg) end
return sectionObj
end
function tabApi:AddGroupCard(name)
local card = El.New("Frame", {
Name = tostring(name or "GroupCard"),
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = P.OffBG,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 3,
Corner = 7,
Stroke = P.BorderSubtle,
Padding = { L = 12, R = 12, T = 4, B = 4 },
Parent = container,
})
El.List(card, { Padding = 0 })
local rowOrder = 0
local function nextRow()
rowOrder += 1
return rowOrder
end
local group = { Instance = card }
function group:NextOrder()
return nextRow()
end
function group:AddDivider()
return El.New("Frame", {
Size = UDim2.new(1, 0, 0, 1),
BackgroundColor3 = P.BorderSubtle,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
LayoutOrder = nextRow(),
ZIndex = 4,
Parent = card,
})
end
function group:AddToggleRow(cfg)
cfg = cfg or {}
if rowOrder > 0 and cfg.Divider ~= false then group:AddDivider() end
local isOn = (cfg.Default == true or cfg.Value == true)
local hasSub = (cfg.Subtitle and cfg.Subtitle ~= "")
local row = El.New("TextButton", {
Size = UDim2.new(1, 0, 0, hasSub and 44 or 34),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
LayoutOrder = nextRow(),
ZIndex = 4,
Parent = card,
})
local tLbl = El.New("TextLabel", {
Size = UDim2.new(1, -50, 0, 16),
Position = UDim2.new(0, 0, 0, hasSub and 7 or 9),
BackgroundTransparency = 1,
Text = cfg.Title or "",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = row,
})
local sLbl = nil
if hasSub then
sLbl = El.New("TextLabel", {
Size = UDim2.new(1, -50, 0, 13),
Position = UDim2.new(0, 0, 0, 24),
BackgroundTransparency = 1,
Text = cfg.Subtitle,
TextColor3 = P.TextMuted,
Font = Font,
TextSize = 9,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = row,
})
end
local useAccentOn = (cfg.AccentOn == true)
local swBg, _, setVis = createSwitch(row, theme, isOn, 0, UDim2.new(1, -34, 0.5, -9), useAccentOn)
if useAccentOn then
theme:OnChange(function()
if swBg and swBg.Parent then
swBg.BackgroundColor3 = isOn and P.Accent or P.Surface
end
end)
end
local function setVal(v, fire)
isOn = (v == true)
setVis(isOn)
if fire and cfg.Callback then pcall(cfg.Callback, isOn) end
end
row.MouseButton1Click:Connect(function() setVal(not isOn, true) end)
return {
Instance = row,
SetValue = function(_, v, fire) setVal(v, fire == true) end,
GetValue = function() return isOn end,
SetTitle = function(_, t) tLbl.Text = tostring(t) end,
SetSubtitle = function(_, s) if sLbl then sLbl.Text = tostring(s) end end,
}
end
function group:AddSliderRow(cfg)
cfg = cfg or {}
if rowOrder > 0 and cfg.Divider ~= false then group:AddDivider() end
local minV = cfg.Min or 0
local maxV = cfg.Max or 100
local step = (type(cfg.Step) == "number" and cfg.Step > 0) and cfg.Step or 1
local suffix = cfg.Suffix or ""
local isFloat = (math.abs(step - math.floor(step + 0.5)) > 1e-9)
local decPlaces = 0
if isFloat then
local sStr = tostring(step)
local dot = sStr:find("%.")
if dot then decPlaces = #sStr - dot end
end
local function roundStep(val)
local snapped = minV + math.floor((val - minV) / step + 0.5) * step
snapped = math.clamp(snapped, minV, maxV)
if decPlaces > 0 then
local mult = 10 ^ decPlaces
snapped = math.floor(snapped * mult + 0.5) / mult
else
snapped = math.floor(snapped + 0.5)
end
return snapped
end
local function fmtVal(val)
if decPlaces > 0 then
return string.format("%." .. decPlaces .. "f", val):gsub("%.?0+$", "")
end
return tostring(val)
end
local curV = roundStep(cfg.Value ~= nil and cfg.Value or (cfg.Default ~= nil and cfg.Default or minV))
local initRatio = (maxV > minV) and math.clamp((curV - minV) / (maxV - minV), 0, 1) or 0
local row = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
LayoutOrder = nextRow(),
ZIndex = 4,
Parent = card,
})
local tLbl = El.New("TextLabel", {
Size = UDim2.new(0.68, 0, 0, 16),
Position = UDim2.new(0, 0, 0, 6),
BackgroundTransparency = 1,
Text = cfg.Title or "",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
Parent = row,
})
local valBox = El.New("TextBox", {
Size = UDim2.new(0.28, 0, 0, 16),
Position = UDim2.new(0.72, 0, 0, 6),
BackgroundColor3 = P.Surface,
BackgroundTransparency = 1,
Text = fmtVal(curV) .. suffix,
TextColor3 = P.Accent,
Font = FontBold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Right,
ClearTextOnFocus = false,
ZIndex = 6,
Corner = 4,
ThemeBind = { theme, TextColor3 = "Accent" },
Parent = row,
})
local bar = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 5),
Position = UDim2.new(0, 0, 0, 30),
BackgroundColor3 = P.Surface,
BorderSizePixel = 0,
ZIndex = 5,
Corner = UDim.new(1, 0),
Parent = row,
})
local fill = El.New("Frame", {
Size = UDim2.new(initRatio, 0, 1, 0),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
ZIndex = 6,
Corner = UDim.new(1, 0),
ThemeBind = { theme, BackgroundColor3 = "Accent" },
Parent = bar,
})
local knob = El.New("Frame", {
Size = UDim2.new(0, 10, 0, 10),
Position = UDim2.new(initRatio, -5, 0.5, -5),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 7,
Corner = UDim.new(1, 0),
Parent = bar,
})
local function applyVal(v, fire)
v = roundStep(v)
curV = v
local r = (maxV > minV) and math.clamp((v - minV) / (maxV - minV), 0, 1) or 0
valBox.Text = fmtVal(v) .. suffix
fill.Size = UDim2.new(r, 0, 1, 0)
knob.Position = UDim2.new(r, -5, 0.5, -5)
if fire and cfg.Callback then pcall(cfg.Callback, v) end
end
valBox.Focused:Connect(function()
valBox.BackgroundTransparency = 0
valBox.Text = fmtVal(curV)
end)
valBox.FocusLost:Connect(function()
valBox.BackgroundTransparency = 1
local parsed = tonumber(valBox.Text)
if parsed then applyVal(parsed, true) else valBox.Text = fmtVal(curV) .. suffix end
end)
local hit = El.New("TextButton", {
Size = UDim2.new(1, 10, 0, 20),
Position = UDim2.new(0, -5, 0.5, -10),
BackgroundTransparency = 1,
Text = "",
ZIndex = 8,
Parent = bar,
})
hit.MouseButton1Down:Connect(function()
if winCtx.Popup and winCtx.Popup.StartSliderDrag then
winCtx.Popup:StartSliderDrag(function(x)
local absSize = bar.AbsoluteSize.X
if absSize == 0 then return end
local r = math.clamp((x - bar.AbsolutePosition.X) / absSize, 0, 1)
applyVal(minV + (maxV - minV) * r, true)
end)
end
end)
return {
Instance = row,
SetValue = function(_, v, fire) applyVal(v, fire == true) end,
GetValue = function() return curV end,
SetTitle = function(_, t) tLbl.Text = tostring(t) end,
}
end
function group:AddPillsRow(cfg)
cfg = cfg or {}
if rowOrder > 0 and cfg.Divider ~= false then group:AddDivider() end
local options = cfg.Options or {}
local selected = cfg.Default or (options[1] and (options[1].Id or options[1]))
local row = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
LayoutOrder = nextRow(),
ZIndex = 4,
Parent = card,
})
local tLbl = El.New("TextLabel", {
Size = UDim2.new(0.45, 0, 1, 0),
BackgroundTransparency = 1,
Text = cfg.Title or "",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = row,
})
local pillsWrap = El.New("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.new(0, 0, 0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 5,
Parent = row,
})
El.List(pillsWrap, {
Direction = Enum.FillDirection.Horizontal,
HAlign = Enum.HorizontalAlignment.Right,
VAlign = Enum.VerticalAlignment.Center,
Padding = 5,
})
local buttons = {}
local function refreshPills()
for id, btn in pairs(buttons) do
local active = (id == selected)
El.Tween(btn, {
BackgroundColor3 = active and P.Accent or P.Surface,
TextColor3 = active and Color3.new(1, 1, 1) or P.TextSecondary,
})
end
end
for i, opt in ipairs(options) do
local optId = type(opt) == "table" and opt.Id or opt
local optLbl = type(opt) == "table" and (opt.Label or opt.Id) or tostring(opt)
local active = (optId == selected)
local pill = El.New("TextButton", {
Size = UDim2.new(0, cfg.PillWidth or 46, 0, 22),
BackgroundColor3 = active and P.Accent or P.Surface,
Text = tostring(optLbl),
TextColor3 = active and Color3.new(1, 1, 1) or P.TextSecondary,
Font = FontBold,
TextSize = 10,
AutoButtonColor = false,
LayoutOrder = i,
ZIndex = 6,
Corner = 5,
Parent = pillsWrap,
})
buttons[optId] = pill
pill.MouseButton1Click:Connect(function()
selected = optId
refreshPills()
if cfg.Callback then pcall(cfg.Callback, optId) end
end)
end
theme:OnChange(function() refreshPills() end)
return {
Instance = row,
SetTitle = function(_, t) tLbl.Text = tostring(t) end,
SetValue = function(_, v) selected = v; refreshPills() end,
GetValue = function() return selected end,
}
end
function group:AddSwatchesRow(cfg)
cfg = cfg or {}
if rowOrder > 0 and cfg.Divider ~= false then group:AddDivider() end
local selected = cfg.Default or theme.PresetName
local row = El.New("Frame", {
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
LayoutOrder = nextRow(),
ZIndex = 4,
Parent = card,
})
local tLbl = El.New("TextLabel", {
Size = UDim2.new(0.45, 0, 1, 0),
BackgroundTransparency = 1,
Text = cfg.Title or "Theme",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
Parent = row,
})
local wrap = El.New("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.new(0, 0, 0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 5,
Parent = row,
})
El.List(wrap, {
Direction = Enum.FillDirection.Horizontal,
HAlign = Enum.HorizontalAlignment.Right,
VAlign = Enum.VerticalAlignment.Center,
Padding = 6,
})
local orderNames = cfg.Order or { "Blue", "Purple", "Crimson", "Emerald", "Amber" }
local strokes = {}
local function refreshSwatches()
for name, st in pairs(strokes) do
st.Thickness = (name == selected) and 2 or 1
st.Color = (name == selected) and Color3.new(1, 1, 1) or P.Border
end
end
for i, pName in ipairs(orderNames) do
local preset = ThemeMod.Presets[pName]
if preset then
local sw = El.New("TextButton", {
Size = UDim2.new(0, 20, 0, 20),
BackgroundColor3 = preset.Accent,
Text = "",
AutoButtonColor = false,
LayoutOrder = i,
ZIndex = 6,
Corner = UDim.new(1, 0),
Parent = wrap,
})
local st = El.New("UIStroke", {
Color = (pName == selected) and Color3.new(1, 1, 1) or P.Border,
Thickness = (pName == selected) and 2 or 1,
Parent = sw,
})
strokes[pName] = st
sw.MouseButton1Click:Connect(function()
selected = pName
refreshSwatches()
if cfg.Managed ~= true then
theme:Apply(pName, nil)
end
if cfg.Callback then pcall(cfg.Callback, pName) end
end)
end
end
theme:OnChange(function(presetName)
selected = presetName
refreshSwatches()
end)
return {
Instance = row,
SetTitle = function(_, t) tLbl.Text = tostring(t) end,
}
end
function group:AddColorPickerRow(cfg)
cfg = cfg or {}
if rowOrder > 0 and cfg.Divider ~= false then group:AddDivider() end
return buildColorPicker(card, nextRow(), cfg.Title or "Custom Color", cfg.Default or P.Accent, cfg.Callback, true)
end
return group
end
return tabApi
end
return Widgets
end
end
__SUI_MODULES["window"] = function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
return function(El, ThemeMod, ToastMod, PopupMod, SubWindowMod, WidgetsMod)
local WindowMod = {}
local function getDefaultParent()
if RunService:IsStudio() then
return Players.LocalPlayer:WaitForChild("PlayerGui")
end
if type(gethui) == "function" then
local ok, g = pcall(gethui)
if ok and g then return g end
end
return game:GetService("CoreGui")
end
function WindowMod.Create(opts)
opts = opts or {}
local maid = El.NewMaid()
local guiName = opts.Name or "SystemUI"
local parentGui = opts.Parent or getDefaultParent()
if parentGui:FindFirstChild(guiName) then
pcall(function() parentGui[guiName]:Destroy() end)
end
local theme = ThemeMod.New(opts.Theme or "Blue", opts.Transparency or 4)
local P = theme.Palette
local Font = ThemeMod.Fonts.Medium
local FontBold = ThemeMod.Fonts.Bold
local PanelW = opts.Width or 620
local PanelH = opts.Height or 440
local TopbarH = opts.TopbarHeight or 36
local SidebarW = opts.SidebarWidth or 144
local ScreenGui = El.New("ScreenGui", {
Name = guiName,
ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = opts.DisplayOrder or 10,
Parent = parentGui,
})
local MainFrame = El.New("Frame", {
Name = "MainFrame",
Size = UDim2.new(0, PanelW, 0, PanelH),
BackgroundColor3 = P.BG,
BackgroundTransparency = theme:GetPanelTransparency(),
BorderSizePixel = 0,
ClipsDescendants = true,
Visible = false,
Corner = 8,
Stroke = P.Border,
ThemeBind = { theme, BackgroundTransparency = "PanelTrans" },
Parent = ScreenGui,
})
local MainScale = El.New("UIScale", { Name = "ResponsiveScale", Scale = 1, Parent = MainFrame })
local function getTargetScale()
if opts.Responsive == false then return 1 end
local cam = workspace.CurrentCamera
if not cam then return 1 end
local vp = cam.ViewportSize
return math.clamp(math.min((vp.X - 24) / PanelW, (vp.Y - 24) / PanelH), 0.55, 1)
end
MainScale.Scale = getTargetScale()
do
local cam = workspace.CurrentCamera
if cam then
maid:Give(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
if MainFrame.Visible then MainScale.Scale = getTargetScale() end
end))
end
end
if type(opts.Position) == "table" and tonumber(opts.Position.x) and tonumber(opts.Position.y) then
local cam = workspace.CurrentCamera
local vpW = cam and cam.ViewportSize.X or 1280
local vpH = cam and cam.ViewportSize.Y or 720
MainFrame.Position = UDim2.new(
0, math.clamp(tonumber(opts.Position.x), 4, math.max(4, vpW - PanelW - 4)),
0, math.clamp(tonumber(opts.Position.y), 4, math.max(4, vpH - PanelH - 4))
)
else
MainFrame.Position = UDim2.new(0.5, -PanelW / 2, 0.5, -PanelH / 2)
end
local toast = ToastMod.New(ScreenGui, theme)
local popup = PopupMod.New(ScreenGui, theme, MainFrame, { OnAutoSave = opts.OnAutoSave })
local Topbar = El.New("Frame", {
Name = "Topbar",
Size = UDim2.new(1, 0, 0, TopbarH),
BackgroundColor3 = P.Topbar,
BorderSizePixel = 0,
ZIndex = 2,
Parent = MainFrame,
}, {
El.New("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, -1),
BackgroundColor3 = P.Border,
BorderSizePixel = 0,
ZIndex = 3,
}),
})
El.New("TextLabel", {
Size = UDim2.new(0, 180, 1, 0),
Position = UDim2.new(0, 14, 0, 0),
BackgroundTransparency = 1,
Text = tostring(opts.Title or "SYSTEM"),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 3,
Parent = Topbar,
})
local TopbarActions = El.New("Frame", {
Name = "TopbarActions",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -66, 0.5, 0),
Size = UDim2.new(0, 0, 0, 24),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 4,
Parent = Topbar,
})
El.List(TopbarActions, {
Direction = Enum.FillDirection.Horizontal,
HAlign = Enum.HorizontalAlignment.Right,
VAlign = Enum.VerticalAlignment.Center,
Padding = 5,
})
local MinBtn = El.New("TextButton", {
Name = "MinBtn",
Size = UDim2.new(0, 24, 0, 24),
Position = UDim2.new(1, -58, 0.5, -12),
BackgroundColor3 = P.Surface,
Text = "—",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 12,
AutoButtonColor = false,
ZIndex = 4,
Corner = 5,
Parent = Topbar,
})
El.Hover(MinBtn, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.SurfaceHover })
local CloseBtn = El.New("TextButton", {
Name = "CloseBtn",
Size = UDim2.new(0, 24, 0, 24),
Position = UDim2.new(1, -30, 0.5, -12),
BackgroundColor3 = P.Surface,
Text = "×",
TextColor3 = P.Text,
Font = FontBold,
TextSize = 15,
AutoButtonColor = false,
ZIndex = 4,
Corner = 5,
Parent = Topbar,
})
El.Hover(CloseBtn, { BackgroundColor3 = P.Surface }, { BackgroundColor3 = P.Red })
maid:Give(El.MakeDraggable(Topbar, MainFrame, {
OnDrop = function(absPos)
if opts.OnMove then
pcall(opts.OnMove, { x = math.floor(absPos.X), y = math.floor(absPos.Y) })
end
end,
}))
local Sidebar = El.New("Frame", {
Name = "Sidebar",
Size = UDim2.new(0, SidebarW, 1, -TopbarH),
Position = UDim2.new(0, 0, 0, TopbarH),
BackgroundColor3 = P.BGAlt,
BorderSizePixel = 0,
ZIndex = 2,
Parent = MainFrame,
}, {
El.New("Frame", {
Size = UDim2.new(0, 1, 1, 0),
Position = UDim2.new(1, -1, 0, 0),
BackgroundColor3 = P.Border,
BorderSizePixel = 0,
ZIndex = 3,
}),
})
local TabList = El.New("ScrollingFrame", {
Name = "TabList",
Size = UDim2.new(1, -10, 1, -34),
Position = UDim2.new(0, 5, 0, 8),
BackgroundTransparency = 1,
ScrollBarThickness = 2,
ScrollBarImageColor3 = P.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(0, 0, 0, 0),
BorderSizePixel = 0,
ZIndex = 3,
ThemeBind = { theme, ScrollBarImageColor3 = "Accent" },
Parent = Sidebar,
})
El.List(TabList, { Padding = 3 })
local SidebarFooter = El.New("Frame", {
Name = "SidebarFooter",
Size = UDim2.new(1, -12, 0, 22),
Position = UDim2.new(0, 6, 1, -24),
BackgroundTransparency = 1,
ZIndex = 3,
Parent = Sidebar,
})
local FPSLabel = El.New("TextLabel", {
Size = UDim2.new(0.5, 0, 1, 0),
BackgroundTransparency = 1,
Text = "FPS: --",
TextColor3 = P.TextMuted,
Font = ThemeMod.Fonts.Mono,
TextSize = 9,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 4,
Parent = SidebarFooter,
})
El.New("TextLabel", {
Size = UDim2.new(0.5, 0, 1, 0),
Position = UDim2.new(0.5, 0, 0, 0),
BackgroundTransparency = 1,
Text = tostring(opts.Subtitle or "SystemUI"),
TextColor3 = P.On,
Font = ThemeMod.Fonts.Mono,
TextSize = 9,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 4,
Parent = SidebarFooter,
})
local Content = El.New("Frame", {
Name = "Content",
Size = UDim2.new(1, -(SidebarW + 2), 1, -(TopbarH + 8)),
Position = UDim2.new(0, SidebarW + 1, 0, TopbarH + 4),
BackgroundTransparency = 1,
ZIndex = 2,
Padding = { L = 8, R = 8, T = 6, B = 4 },
Parent = MainFrame,
})
local SearchRow = El.New("Frame", {
Name = "SearchRow",
Size = UDim2.new(1, 0, 0, 30),
BackgroundTransparency = 1,
Visible = (opts.Search ~= false),
ZIndex = 10,
Parent = Content,
})
local SearchBar = El.New("TextBox", {
Name = "SearchBar",
Size = UDim2.new(1, -124, 1, 0),
BackgroundColor3 = P.OffBG,
PlaceholderText = opts.SearchPlaceholder or "Search...",
PlaceholderColor3 = P.TextMuted,
Text = "",
TextColor3 = P.Text,
Font = Font,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
ZIndex = 10,
Corner = 6,
Padding = { L = 10, R = 28 },
Parent = SearchRow,
})
local searchStroke = El.New("UIStroke", { Color = P.BorderSubtle, Thickness = 1, Parent = SearchBar })
local SearchClear = El.New("TextButton", {
Size = UDim2.new(0, 20, 0, 20),
Position = UDim2.new(1, -24, 0.5, -10),
BackgroundColor3 = Color3.fromRGB(50, 50, 58),
Text = "×",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 13,
AutoButtonColor = false,
Visible = false,
ZIndex = 12,
Corner = 4,
Parent = SearchBar,
})
SearchBar.Focused:Connect(function()
El.Tween(SearchBar, { BackgroundColor3 = P.Surface })
El.Tween(searchStroke, { Color = P.Accent })
end)
SearchBar.FocusLost:Connect(function()
El.Tween(SearchBar, { BackgroundColor3 = P.OffBG })
El.Tween(searchStroke, { Color = P.BorderSubtle })
end)
local FavFilterBtn = El.New("TextButton", {
Size = UDim2.new(0, 56, 1, 0),
Position = UDim2.new(1, -118, 0, 0),
BackgroundColor3 = P.OffBG,
Text = "★ Fav",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 10,
AutoButtonColor = false,
ZIndex = 10,
Corner = 6,
Parent = SearchRow,
})
local favStroke = El.New("UIStroke", { Color = P.BorderSubtle, Thickness = 1, Parent = FavFilterBtn })
local ActiveFilterBtn = El.New("TextButton", {
Size = UDim2.new(0, 58, 1, 0),
Position = UDim2.new(1, -58, 0, 0),
BackgroundColor3 = P.OffBG,
Text = "● ON",
TextColor3 = P.TextSecondary,
Font = FontBold,
TextSize = 10,
AutoButtonColor = false,
ZIndex = 10,
Corner = 6,
Parent = SearchRow,
})
local activeStroke = El.New("UIStroke", { Color = P.BorderSubtle, Thickness = 1, Parent = ActiveFilterBtn })
local topOffset = (opts.Search ~= false) and 38 or 0
local function makeTabScroll(name, visible)
local sc = El.New("ScrollingFrame", {
Name = name,
Size = UDim2.new(1, 0, 1, -topOffset),
Position = UDim2.new(0, 0, 0, topOffset),
BackgroundTransparency = 1,
ScrollBarThickness = 3,
ScrollBarImageColor3 = P.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(0, 0, 0, 0),
BorderSizePixel = 0,
Visible = visible,
ZIndex = 3,
Padding = { T = 2, R = 6 },
ThemeBind = { theme, ScrollBarImageColor3 = "Accent" },
Parent = Content,
})
El.List(sc, { Padding = 5 })
return sc
end
local UnifiedContainer = makeTabScroll("Tab_Unified", false)
local EmptyLabel = El.New("TextLabel", {
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
Text = "No results found.",
TextColor3 = P.TextMuted,
Font = Font,
TextSize = 11,
Visible = false,
LayoutOrder = 99999,
ZIndex = 4,
Parent = UnifiedContainer,
})
local MiniPill = El.New("TextButton", {
Name = "MiniReopenPill",
Size = UDim2.new(0, 108, 0, 28),
Position = UDim2.new(0, 14, 1, -44),
BackgroundColor3 = P.BGAlt,
Text = tostring(opts.Title or "SYSTEM"),
TextColor3 = P.Text,
Font = FontBold,
TextSize = 11,
AutoButtonColor = false,
Visible = false,
ZIndex = 50,
Corner = 14,
Stroke = P.Accent,
Parent = ScreenGui,
})
theme:Bind(MiniPill:FindFirstChildOfClass("UIStroke"), "Color", "Accent")
El.Hover(MiniPill, { BackgroundColor3 = P.BGAlt }, { BackgroundColor3 = P.Surface })
local tabs = {}
local tabOrder = 0
local activeTab = nil
local filterMode = "all"
local items = {}
local subPanels = {}
local panelVisible = true
local minimized = false
local hideSeq = 0
local listeningKeyConn = nil
local win = {
ScreenGui = ScreenGui,
MainFrame = MainFrame,
Theme = theme,
Toast = toast,
Popup = popup,
Tabs = {},
}
local function rebuildSearchBlob(item)
local t = item._label and item._label.Text or item.Id or ""
local d = item._descLabel and item._descLabel.Text or ""
local c = item.Category or ""
item._searchBlob = El.NormalizeText(t .. " " .. d .. " " .. c)
end
local function updateFilterPillStyles()
local isFav = (filterMode == "favorites")
local isAct = (filterMode == "active")
El.Tween(FavFilterBtn, {
BackgroundColor3 = isFav and P.GoldBG or P.OffBG,
TextColor3 = isFav and P.Gold or P.TextSecondary,
})
favStroke.Color = isFav and P.Gold or P.BorderSubtle
El.Tween(ActiveFilterBtn, {
BackgroundColor3 = isAct and P.OnBG or P.OffBG,
TextColor3 = isAct and P.On or P.TextSecondary,
})
activeStroke.Color = isAct and P.On or P.BorderSubtle
end
local function syncSidebarHighlight(isUnified)
for name, t in pairs(tabs) do
local act = (not isUnified) and (name == activeTab)
El.Tween(t.Button, {
BackgroundColor3 = act and P.Surface or P.BGAlt,
TextColor3 = act and P.Text or P.TextSecondary,
})
t.Indicator.Visible = act
end
end
local function applyFilter()
local q = El.NormalizeText(SearchBar.Text)
local unified = (q ~= "") or (filterMode ~= "all")
syncSidebarHighlight(unified)
if unified then
for _, t in pairs(tabs) do t.Container.Visible = false end
UnifiedContainer.Visible = true
local count = 0
for idx, item in ipairs(items) do
local okMode = (filterMode == "all")
or (filterMode == "favorites" and item.Favorite == true)
or (filterMode == "active" and item.Value == true)
local okSearch = (q == "") or (item._searchBlob and item._searchBlob:find(q, 1, true) ~= nil)
if okMode and okSearch then
count += 1
item.Instance.Parent = UnifiedContainer
item.Instance.LayoutOrder = idx
item.Instance.Visible = true
if item._catTag then item._catTag.Visible = true end
else
item.Instance.Parent = item._origParent
item.Instance.LayoutOrder = item.OrigOrder or idx
item.Instance.Visible = false
if item._catTag then item._catTag.Visible = false end
end
end
EmptyLabel.Visible = (count == 0)
else
UnifiedContainer.Visible = false
EmptyLabel.Visible = false
for idx, item in ipairs(items) do
item.Instance.Parent = item._origParent
item.Instance.LayoutOrder = item.OrigOrder or idx
item.Instance.Visible = true
if item._catTag then item._catTag.Visible = false end
end
for name, t in pairs(tabs) do
t.Container.Visible = (name == activeTab)
end
end
end
local function updateBadges()
local counts = {}
local total = 0
for _, item in ipairs(items) do
if item.Value then
total += 1
counts[item.Category] = (counts[item.Category] or 0) + 1
end
end
for name, t in pairs(tabs) do
local n = counts[name] or 0
t.Badge.Text = tostring(n)
t.Badge.Visible = (n > 0)
end
ActiveFilterBtn.Text = (total > 0) and ("● " .. tostring(total)) or "● ON"
if filterMode == "active" then applyFilter() end
end
local winCtx = {
Theme = theme,
Popup = popup,
RefreshFilter = applyFilter,
RebuildSearchBlob = rebuildSearchBlob,
RegisterItem = function(item)
rebuildSearchBlob(item)
table.insert(items, item)
updateBadges()
end,
OnItemStateChanged = function()
updateBadges()
end,
ListenKeybind = function(item, onKeybind)
if listeningKeyConn then listeningKeyConn:Disconnect(); listeningKeyConn = nil end
toast:Notify("Press a key for " .. tostring(item._label.Text) .. " (Esc to clear)", P.Accent, 3)
listeningKeyConn = UserInputService.InputBegan:Connect(function(input, gpe)
if gpe or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if listeningKeyConn then listeningKeyConn:Disconnect(); listeningKeyConn = nil end
if input.KeyCode == Enum.KeyCode.Escape then
item:SetKeybindBadge(nil)
if onKeybind then pcall(onKeybind, nil, item) end
else
local kName = input.KeyCode.Name
item:SetKeybindBadge(kName)
if onKeybind then pcall(onKeybind, kName, item) end
end
end)
end,
}
function win:AddTab(cfg)
if type(cfg) == "string" then cfg = { Title = cfg } end
cfg = cfg or {}
tabOrder += 1
local name = cfg.Id or cfg.Title or ("Tab_" .. tostring(tabOrder))
local isFirst = (activeTab == nil)
if isFirst then activeTab = name end
local btn = El.New("TextButton", {
Name = "TabBtn_" .. name,
Size = UDim2.new(1, 0, 0, 30),
BackgroundColor3 = isFirst and P.Surface or P.BGAlt,
Text = "   " .. tostring(cfg.Title or name),
TextColor3 = isFirst and P.Text or P.TextSecondary,
Font = FontBold,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
LayoutOrder = cfg.Order or tabOrder,
ZIndex = 4,
Corner = 6,
Parent = TabList,
})
local indicator = El.New("Frame", {
Name = "Indicator",
Size = UDim2.new(0, 3, 0, 14),
Position = UDim2.new(0, 2, 0.5, -7),
BackgroundColor3 = P.Accent,
BorderSizePixel = 0,
Visible = isFirst,
ZIndex = 5,
Corner = UDim.new(1, 0),
ThemeBind = { theme, BackgroundColor3 = "Accent" },
Parent = btn,
})
local badge = El.New("TextLabel", {
Name = "ActiveBadge",
Size = UDim2.new(0, 20, 0, 15),
Position = UDim2.new(1, -24, 0.5, -7),
BackgroundColor3 = P.OnBG,
Text = "0",
TextColor3 = P.On,
Font = FontBold,
TextSize = 9,
Visible = false,
ZIndex = 5,
Corner = 4,
Parent = btn,
})
local container = makeTabScroll("Tab_" .. name, isFirst)
local tabApi = {
Name = name,
Title = cfg.Title or name,
Container = container,
Button = btn,
Indicator = indicator,
Badge = badge,
}
WidgetsMod.Attach(tabApi, container, winCtx)
btn.MouseButton1Click:Connect(function() win:SelectTab(name) end)
El.Hover(btn, nil, { BackgroundColor3 = P.SurfaceHover }, function()
return { BackgroundColor3 = (activeTab == name and filterMode == "all" and SearchBar.Text == "") and P.Surface or P.BGAlt }
end)
tabs[name] = tabApi
win.Tabs[name] = tabApi
return tabApi
end
function win:SelectTab(name)
if not tabs[name] then return end
if filterMode ~= "all" or SearchBar.Text ~= "" then
filterMode = "all"
updateFilterPillStyles()
SearchBar.Text = ""
SearchClear.Visible = false
end
activeTab = name
applyFilter()
end
function win:AddTopbarButton(cfg)
cfg = cfg or {}
local btn = El.New("TextButton", {
Size = UDim2.new(0, cfg.Width or 54, 0, 22),
BackgroundColor3 = cfg.Color or P.Surface,
Text = tostring(cfg.Text or "Btn"),
TextColor3 = cfg.TextColor or P.Text,
Font = FontBold,
TextSize = 10,
AutoButtonColor = false,
ZIndex = 5,
Corner = 5,
Parent = TopbarActions,
})
El.Hover(btn, { BackgroundColor3 = cfg.Color or P.Surface }, { BackgroundColor3 = cfg.HoverColor or P.SurfaceHover })
btn.MouseButton1Click:Connect(function()
if cfg.Callback then pcall(cfg.Callback) end
end)
return btn
end
function win:RegisterSubPanel(id, obj)
if id and obj then subPanels[id] = obj end
end
function win:SetVisible(visible)
panelVisible = (visible == true)
hideSeq += 1
local mySeq = hideSeq
local targetScale = getTargetScale()
local subVis = panelVisible and (not minimized)
popup:SetVisible(subVis)
for id, obj in pairs(subPanels) do
if not obj or not obj.Parent then
subPanels[id] = nil
else
pcall(function()
if obj:IsA("ScreenGui") then obj.Enabled = subVis else obj.Visible = subVis end
end)
end
end
if panelVisible then
MainScale.Scale = targetScale * 0.93
MainFrame.Visible = true
MiniPill.Visible = false
El.Tween(MainScale, { Scale = targetScale }, ThemeMod.TweenFast)
else
El.Tween(MainScale, { Scale = targetScale * 0.93 }, ThemeMod.TweenFast)
task.delay(0.14, function()
if mySeq ~= hideSeq or panelVisible then return end
MainFrame.Visible = false
MainScale.Scale = targetScale
if opts.ShowMiniPill ~= false then MiniPill.Visible = true end
end)
end
end
function win:ToggleMinimize()
minimized = not minimized
if minimized then
Sidebar.Visible = false
Content.Visible = false
TopbarActions.Visible = false
El.Tween(MainFrame, { Size = UDim2.new(0, 210, 0, TopbarH) }, ThemeMod.TweenSlow)
else
TopbarActions.Visible = true
El.Tween(MainFrame, { Size = UDim2.new(0, PanelW, 0, PanelH) }, ThemeMod.TweenSlow)
task.delay(0.15, function()
if minimized then return end
Sidebar.Visible = true
Content.Visible = true
applyFilter()
end)
end
popup:SetVisible(panelVisible and not minimized)
end
function win:Notify(msg, color, duration, persistent)
return toast:Notify(msg, color, duration, persistent)
end
function win:ShowPopup(key, title, controls)
return popup:Show(key, title, controls)
end
function win:ClosePopup(key)
return popup:Close(key)
end
function win:ApplyTheme(presetName, transparency)
theme:Apply(presetName, transparency)
end
function win:CreateSubWindow(subOpts)
subOpts = subOpts or {}
local subId = subOpts.Id or subOpts.GuiName or "SubPanel"
local userReg = subOpts.OnRegister
local userUnreg = subOpts.OnUnregister
subOpts.Theme = subOpts.Theme or theme
subOpts.Parent = subOpts.Parent or parentGui
subOpts.OnRegister = function(rootObj)
win:RegisterSubPanel(subId, rootObj)
if userReg then pcall(userReg, rootObj) end
end
subOpts.OnUnregister = function()
subPanels[subId] = nil
if userUnreg then pcall(userUnreg) end
end
return SubWindowMod.Create(subOpts)
end
function win:Confirm(confirmOpts)
return El.ConfirmModal(MainFrame, theme, confirmOpts)
end
function win:AttachTooltip(btn, getTextFn)
return El.AttachTooltip(ScreenGui, theme, btn, getTextFn)
end
function win:Destroy()
if listeningKeyConn then listeningKeyConn:Disconnect(); listeningKeyConn = nil end
popup:Destroy()
theme:Clear()
maid:Clean()
if opts.OnClose then pcall(opts.OnClose) end
pcall(function() ScreenGui:Destroy() end)
end
MinBtn.MouseButton1Click:Connect(function() win:ToggleMinimize() end)
CloseBtn.MouseButton1Click:Connect(function() win:Destroy() end)
MiniPill.MouseButton1Click:Connect(function() win:SetVisible(true) end)
local searchDebounce = nil
SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
SearchClear.Visible = (SearchBar.Text ~= "")
if searchDebounce then pcall(task.cancel, searchDebounce) end
if SearchBar.Text == "" then
searchDebounce = nil
applyFilter()
else
searchDebounce = task.delay(0.04, function()
searchDebounce = nil
applyFilter()
end)
end
end)
SearchClear.MouseButton1Click:Connect(function()
SearchBar.Text = ""
SearchClear.Visible = false
applyFilter()
end)
FavFilterBtn.MouseButton1Click:Connect(function()
filterMode = (filterMode == "favorites") and "all" or "favorites"
updateFilterPillStyles()
applyFilter()
end)
ActiveFilterBtn.MouseButton1Click:Connect(function()
filterMode = (filterMode == "active") and "all" or "active"
updateFilterPillStyles()
applyFilter()
end)
local toggleKey = opts.ToggleKey or Enum.KeyCode.RightControl
local minimizeKey = opts.MinimizeKey or Enum.KeyCode.Insert
maid:Give(UserInputService.InputBegan:Connect(function(input, gpe)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if input.KeyCode == Enum.KeyCode.Escape and SearchBar:IsFocused() then
SearchBar.Text = ""
SearchClear.Visible = false
SearchBar:ReleaseFocus()
applyFilter()
return
end
if gpe or UserInputService:GetFocusedTextBox() then return end
if input.KeyCode == toggleKey then
win:SetVisible(not panelVisible)
elseif input.KeyCode == minimizeKey then
win:ToggleMinimize()
elseif panelVisible and not minimized and opts.Search ~= false then
local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
if (ctrl and input.KeyCode == Enum.KeyCode.F) or input.KeyCode == Enum.KeyCode.Slash then
SearchBar:CaptureFocus()
if input.KeyCode == Enum.KeyCode.Slash then
task.defer(function()
if SearchBar.Text == "/" then SearchBar.Text = "" end
end)
end
end
end
end))
local fpsFrames = 0
local fpsLast = os.clock()
maid:Give(RunService.RenderStepped:Connect(function()
if not MainFrame.Visible or minimized then return end
fpsFrames += 1
local now = os.clock()
if now - fpsLast >= 1 then
local fps = math.floor(fpsFrames / (now - fpsLast) + 0.5)
FPSLabel.Text = "FPS: " .. fps
FPSLabel.TextColor3 = (fps >= 50 and Color3.fromRGB(80, 200, 120))
or (fps >= 30 and Color3.fromRGB(200, 180, 80))
or Color3.fromRGB(255, 80, 80)
fpsFrames = 0
fpsLast = now
end
end))
local initScale = getTargetScale()
MainScale.Scale = initScale * 0.94
MainFrame.Visible = true
El.Tween(MainScale, { Scale = initScale }, ThemeMod.TweenFast)
return win
end
return WindowMod
end
end
__SUI_MODULES["init"] = function()
return function(modules)
local ThemeMod = modules.theme()
local El = modules.el()
local ToastMod = modules.toast(El, ThemeMod)
local PopupMod = modules.popup(El, ThemeMod)
local SubWindowMod = modules.subwindow(El, ThemeMod)
local WidgetsMod = modules.widgets(El, ThemeMod)
local WindowMod = modules.window and modules.window(El, ThemeMod, ToastMod, PopupMod, SubWindowMod, WidgetsMod) or nil
local SystemUI = {
Version = "1.1.0",
Theme = ThemeMod,
Presets = ThemeMod.Presets,
El = El,
Toast = ToastMod,
Popup = PopupMod,
SubWindow = SubWindowMod,
Widgets = WidgetsMod,
}
function SystemUI:CreateWindow(opts)
assert(WindowMod, "SystemUI:CreateWindow is not included in core-slim build")
return WindowMod.Create(opts)
end
function SystemUI:CreateSubWindow(opts)
return SubWindowMod.Create(opts)
end
return SystemUI
end
end
local __SUI_INIT = __SUI_MODULES["init"]()
local __SUI_API = __SUI_INIT({
theme     = __SUI_MODULES["theme"],
el        = __SUI_MODULES["el"],
toast     = function(El, ThemeMod) return __SUI_MODULES["toast"]()(El, ThemeMod) end,
popup     = function(El, ThemeMod) return __SUI_MODULES["popup"]()(El, ThemeMod) end,
subwindow = function(El, ThemeMod) return __SUI_MODULES["subwindow"]()(El, ThemeMod) end,
widgets   = function(El, ThemeMod) return __SUI_MODULES["widgets"]()(El, ThemeMod) end,
window    = function(El, ThemeMod, ToastMod, PopupMod, SubWindowMod, WidgetsMod) return __SUI_MODULES["window"]()(El, ThemeMod, ToastMod, PopupMod, SubWindowMod, WidgetsMod) end,
})
return __SUI_API

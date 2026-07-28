-- Luau Explorer Manager - Roblox Studio风格目录管理器
-- 在Roblox执行器环境运行 | 无TweenService | 使用gethui()

local function GetHui()
    local success, result = pcall(function()
        return gethui()
    end)
    if success then
        return result
    end
    return game:GetService("CoreGui")
end

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Explorer = {}
Explorer.__index = Explorer

local Icons = {
    Folder = "rbxassetid://4809618213",
    Script = "rbxassetid://4809620316",
    LocalScript = "rbxassetid://4809620316",
    ModuleScript = "rbxassetid://4809620316",
    Part = "rbxassetid://4809620687",
    Model = "rbxassetid://4809622669",
    Workspace = "rbxassetid://4809623317",
    Players = "rbxassetid://4809623317",
    Lighting = "rbxassetid://4809621677",
    ReplicatedStorage = "rbxassetid://4809621677",
    ServerScriptService = "rbxassetid://4809618213",
    StarterGui = "rbxassetid://4809622669",
    Sound = "rbxassetid://4809620687",
    ImageLabel = "rbxassetid://4809620687",
    TextLabel = "rbxassetid://4809620687",
    Frame = "rbxassetid://4809620687",
    BillboardGui = "rbxassetid://4809622669",
    SurfaceGui = "rbxassetid://4809622669",
    ScreenGui = "rbxassetid://4809622669",
    Default = "rbxassetid://4809620687",
}

local ClassColors = {
    Script = Color3.fromRGB(206, 188, 125),
    LocalScript = Color3.fromRGB(206, 188, 125),
    ModuleScript = Color3.fromRGB(206, 188, 125),
    Part = Color3.fromRGB(134, 175, 207),
    Model = Color3.fromRGB(207, 207, 207),
    Folder = Color3.fromRGB(207, 207, 207),
    Workspace = Color3.fromRGB(207, 207, 207),
    Players = Color3.fromRGB(207, 207, 207),
}

function Explorer.new()
    local self = setmetatable({}, Explorer)
    
    self.Hui = GetHui()
    self.SelectedObject = nil
    self.ExpandedItems = {}
    self.SearchQuery = ""
    self.DraggingObject = nil
    self.Open = true
    
    self:CreateUI()
    self:SetupAnimations()
    self:SetupInput()
    self:PopulateExplorer()
    
    return self
end

function Explorer:CreateUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ExplorerManager"
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = self.Hui
    
    self.ScreenGui = ScreenGui
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 320, 0, 500)
    MainFrame.Position = UDim2.new(0, 20, 0.5, -250)
    MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MainFrame.BorderColor3 = Color3.fromRGB(60, 60, 60)
    MainFrame.BorderSizePixel = 1
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    
    self.MainFrame = MainFrame
    
    local TopBar = Instance.new("Frame")
    TopBar.Name = "TopBar"
    TopBar.Size = UDim2.new(1, 0, 0, 32)
    TopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    TopBar.BorderColor3 = Color3.fromRGB(60, 60, 60)
    TopBar.BorderSizePixel = 1
    TopBar.Parent = MainFrame
    
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "TitleLabel"
    TitleLabel.Size = UDim2.new(1, -70, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "Explorer"
    TitleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    TitleLabel.TextSize = 14
    TitleLabel.Font = Enum.Font.SourceSansBold
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TopBar
    
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 24, 0, 24)
    CloseButton.Position = UDim2.new(1, -30, 0, 4)
    CloseButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    CloseButton.Text = "×"
    CloseButton.TextColor3 = Color3.fromRGB(220, 220, 220)
    CloseButton.TextSize = 18
    CloseButton.Font = Enum.Font.SourceSansBold
    CloseButton.Parent = TopBar
    
    CloseButton.MouseButton1Click:Connect(function()
        self:Toggle()
    end)
    
    local SearchBar = Instance.new("Frame")
    SearchBar.Name = "SearchBar"
    SearchBar.Size = UDim2.new(1, -16, 0, 24)
    SearchBar.Position = UDim2.new(0, 8, 0, 40)
    SearchBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    SearchBar.BorderColor3 = Color3.fromRGB(70, 70, 70)
    SearchBar.BorderSizePixel = 1
    SearchBar.Parent = MainFrame
    
    local SearchIcon = Instance.new("ImageLabel")
    SearchIcon.Name = "SearchIcon"
    SearchIcon.Size = UDim2.new(0, 16, 0, 16)
    SearchIcon.Position = UDim2.new(0, 6, 0.5, -8)
    SearchIcon.BackgroundTransparency = 1
    SearchIcon.Image = "rbxassetid://4809620687"
    SearchIcon.ImageColor3 = Color3.fromRGB(150, 150, 150)
    SearchIcon.Parent = SearchBar
    
    local SearchTextBox = Instance.new("TextBox")
    SearchTextBox.Name = "SearchTextBox"
    SearchTextBox.Size = UDim2.new(1, -28, 1, 0)
    SearchTextBox.Position = UDim2.new(0, 26, 0, 0)
    SearchTextBox.BackgroundTransparency = 1
    SearchTextBox.Text = ""
    SearchTextBox.PlaceholderText = "Search..."
    SearchTextBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
    SearchTextBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    SearchTextBox.TextSize = 12
    SearchTextBox.Font = Enum.Font.SourceSans
    SearchTextBox.TextXAlignment = Enum.TextXAlignment.Left
    SearchTextBox.ClearTextOnFocus = false
    SearchTextBox.Parent = SearchBar
    
    SearchTextBox:GetPropertyChangedSignal("Text"):Connect(function()
        self.SearchQuery = SearchTextBox.Text:lower()
        self:RefreshExplorer()
    end)
    
    self.SearchTextBox = SearchTextBox
    
    local Toolbar = Instance.new("Frame")
    Toolbar.Name = "Toolbar"
    Toolbar.Size = UDim2.new(1, 0, 0, 28)
    Toolbar.Position = UDim2.new(0, 0, 0, 72)
    Toolbar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Toolbar.BorderColor3 = Color3.fromRGB(60, 60, 60)
    Toolbar.BorderSizePixel = 1
    Toolbar.Parent = MainFrame
    
    local function CreateToolbarButton(name, text, position)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, 24, 0, 22)
        btn.Position = position
        btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        btn.BorderColor3 = Color3.fromRGB(70, 70, 70)
        btn.BorderSizePixel = 1
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        btn.TextSize = 12
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = Toolbar
        return btn
    end
    
    local ExpandAllBtn = CreateToolbarButton("ExpandAll", "+−", UDim2.new(0, 6, 0, 3))
    local RefreshBtn = CreateToolbarButton("Refresh", "⟳", UDim2.new(0, 34, 0, 3))
    local PropertiesBtn = CreateToolbarButton("Properties", "⚙", UDim2.new(1, -54, 0, 3))
    
    ExpandAllBtn.MouseButton1Click:Connect(function()
        self:ToggleExpandAll()
    end)
    
    RefreshBtn.MouseButton1Click:Connect(function()
        self:RefreshExplorer()
    end)
    
    PropertiesBtn.MouseButton1Click:Connect(function()
        self:ToggleProperties()
    end)
    
    local ScrollContainer = Instance.new("Frame")
    ScrollContainer.Name = "ScrollContainer"
    ScrollContainer.Size = UDim2.new(1, 0, 1, -108)
    ScrollContainer.Position = UDim2.new(0, 0, 0, 108)
    ScrollContainer.BackgroundTransparency = 1
    ScrollContainer.ClipsDescendants = true
    ScrollContainer.Parent = MainFrame
    
    self.ScrollContainer = ScrollContainer
    
    local ScrollingFrame = Instance.new("ScrollingFrame")
    ScrollingFrame.Name = "ScrollingFrame"
    ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
    ScrollingFrame.BackgroundTransparency = 1
    ScrollingFrame.BorderSizePixel = 0
    ScrollingFrame.ScrollBarThickness = 6
    ScrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ScrollingFrame.Parent = ScrollContainer
    
    self.ScrollingFrame = ScrollingFrame
    
    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Name = "ListLayout"
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ListLayout.Padding = UDim.new(0, 1)
    ListLayout.Parent = ScrollingFrame
    
    self.ListLayout = ListLayout
    
    local UIPadding = Instance.new("UIPadding")
    UIPadding.PaddingTop = UDim.new(0, 4)
    UIPadding.PaddingBottom = UDim.new(0, 4)
    UIPadding.Parent = ScrollingFrame
    
    local ContextMenu = Instance.new("Frame")
    ContextMenu.Name = "ContextMenu"
    ContextMenu.Size = UDim2.new(0, 160, 0, 0)
    ContextMenu.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    ContextMenu.BorderColor3 = Color3.fromRGB(80, 80, 80)
    ContextMenu.BorderSizePixel = 1
    ContextMenu.Visible = false
    ContextMenu.ZIndex = 100
    ContextMenu.ClipsDescendants = true
    ContextMenu.Parent = ScreenGui
    
    self.ContextMenu = ContextMenu
    
    local ContextMenuLayout = Instance.new("UIListLayout")
    ContextMenuLayout.Name = "ListLayout"
    ContextMenuLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ContextMenuLayout.Parent = ContextMenu
    
    local StatusBar = Instance.new("Frame")
    StatusBar.Name = "StatusBar"
    StatusBar.Size = UDim2.new(1, 0, 0, 20)
    StatusBar.Position = UDim2.new(0, 0, 1, -20)
    StatusBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    StatusBar.BorderColor3 = Color3.fromRGB(60, 60, 60)
    StatusBar.BorderSizePixel = 1
    StatusBar.Parent = MainFrame
    
    local StatusText = Instance.new("TextLabel")
    StatusText.Name = "StatusText"
    StatusText.Size = UDim2.new(1, -10, 1, 0)
    StatusText.Position = UDim2.new(0, 10, 0, 0)
    StatusText.BackgroundTransparency = 1
    StatusText.Text = "Ready"
    StatusText.TextColor3 = Color3.fromRGB(160, 160, 160)
    StatusText.TextSize = 11
    StatusText.Font = Enum.Font.SourceSans
    StatusText.TextXAlignment = Enum.TextXAlignment.Left
    StatusText.Parent = StatusBar
    
    self.StatusText = StatusText
    
    self:CreatePropertiesPanel()
    self:CreateMinimapButton()
end

function Explorer:CreatePropertiesPanel()
    local PropertiesFrame = Instance.new("Frame")
    PropertiesFrame.Name = "PropertiesFrame"
    PropertiesFrame.Size = UDim2.new(0, 280, 0, 400)
    PropertiesFrame.Position = UDim2.new(0, 360, 0.5, -200)
    PropertiesFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    PropertiesFrame.BorderColor3 = Color3.fromRGB(60, 60, 60)
    PropertiesFrame.BorderSizePixel = 1
    PropertiesFrame.Visible = false
    PropertiesFrame.Active = true
    PropertiesFrame.Draggable = true
    PropertiesFrame.ClipsDescendants = true
    PropertiesFrame.Parent = self.ScreenGui
    
    self.PropertiesFrame = PropertiesFrame
    
    local PropTopBar = Instance.new("Frame")
    PropTopBar.Name = "TopBar"
    PropTopBar.Size = UDim2.new(1, 0, 0, 28)
    PropTopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    PropTopBar.BorderColor3 = Color3.fromRGB(60, 60, 60)
    PropTopBar.BorderSizePixel = 1
    PropTopBar.Parent = PropertiesFrame
    
    local PropTitle = Instance.new("TextLabel")
    PropTitle.Name = "Title"
    PropTitle.Size = UDim2.new(1, -40, 1, 0)
    PropTitle.Position = UDim2.new(0, 10, 0, 0)
    PropTitle.BackgroundTransparency = 1
    PropTitle.Text = "Properties"
    PropTitle.TextColor3 = Color3.fromRGB(220, 220, 220)
    PropTitle.TextSize = 13
    PropTitle.Font = Enum.Font.SourceSansBold
    PropTitle.TextXAlignment = Enum.TextXAlignment.Left
    PropTitle.Parent = PropTopBar
    
    local PropCloseBtn = Instance.new("TextButton")
    PropCloseBtn.Name = "CloseButton"
    PropCloseBtn.Size = UDim2.new(0, 22, 0, 22)
    PropCloseBtn.Position = UDim2.new(1, -26, 0, 3)
    PropCloseBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    PropCloseBtn.Text = "×"
    PropCloseBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    PropCloseBtn.TextSize = 16
    PropCloseBtn.Font = Enum.Font.SourceSansBold
    PropCloseBtn.Parent = PropTopBar
    
    PropCloseBtn.MouseButton1Click:Connect(function()
        PropertiesFrame.Visible = false
    end)
    
    local PropScroll = Instance.new("ScrollingFrame")
    PropScroll.Name = "PropScroll"
    PropScroll.Size = UDim2.new(1, 0, 1, -36)
    PropScroll.Position = UDim2.new(0, 0, 0, 36)
    PropScroll.BackgroundTransparency = 1
    PropScroll.ScrollBarThickness = 6
    PropScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    PropScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    PropScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    PropScroll.Parent = PropertiesFrame
    
    self.PropScroll = PropScroll
    
    local PropListLayout = Instance.new("UIListLayout")
    PropListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PropListLayout.Parent = PropScroll
    
    local PropPadding = Instance.new("UIPadding")
    PropPadding.PaddingTop = UDim.new(0, 4)
    PropPadding.PaddingBottom = UDim.new(0, 8)
    PropPadding.Parent = PropScroll
end

function Explorer:CreateMinimapButton()
    local MinimapBtn = Instance.new("TextButton")
    MinimapBtn.Name = "MinimapButton"
    MinimapBtn.Size = UDim2.new(0, 32, 0, 32)
    MinimapBtn.Position = UDim2.new(0, 20, 0, 20)
    MinimapBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    MinimapBtn.BorderColor3 = Color3.fromRGB(70, 70, 70)
    MinimapBtn.BorderSizePixel = 1
    MinimapBtn.Text = "📁"
    MinimapBtn.TextSize = 18
    MinimapBtn.Visible = false
    MinimapBtn.Parent = self.ScreenGui
    
    MinimapBtn.MouseButton1Click:Connect(function()
        self:Toggle()
    end)
    
    self.MinimapButton = MinimapBtn
end

function Explorer:SetupAnimations()
    self.Animations = {}
    
    function self.Animations:FadeIn(obj, duration, targetTransparency)
        duration = duration or 0.15
        targetTransparency = targetTransparency or 0
        local startTransparency = obj.BackgroundTransparency
        local startTime = os.clock()
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = os.clock() - startTime
            local progress = math.min(elapsed / duration, 1)
            local eased = 1 - (1 - progress) * (1 - progress)
            obj.BackgroundTransparency = startTransparency + (targetTransparency - startTransparency) * eased
            if progress >= 1 then
                connection:Disconnect()
            end
        end)
    end
    
    function self.Animations:ColorTween(obj, property, targetColor, duration)
        duration = duration or 0.15
        local startColor = obj[property]
        local startTime = os.clock()
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = os.clock() - startTime
            local progress = math.min(elapsed / duration, 1)
            local eased = 1 - (1 - progress) * (1 - progress)
            local r = startColor.R + (targetColor.R - startColor.R) * eased
            local g = startColor.G + (targetColor.G - startColor.G) * eased
            local b = startColor.B + (targetColor.B - startColor.B) * eased
            obj[property] = Color3.new(r, g, b)
            if progress >= 1 then
                connection:Disconnect()
            end
        end)
    end
    
    function self.Animations:SizeTween(obj, targetSize, duration)
        duration = duration or 0.2
        local startSize = obj.Size
        local startTime = os.clock()
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = os.clock() - startTime
            local progress = math.min(elapsed / duration, 1)
            local eased = 1 - (1 - progress) * (1 - progress)
            local xScale = startSize.X.Scale + (targetSize.X.Scale - startSize.X.Scale) * eased
            local xOffset = startSize.X.Offset + (targetSize.X.Offset - startSize.X.Offset) * eased
            local yScale = startSize.Y.Scale + (targetSize.Y.Scale - startSize.Y.Scale) * eased
            local yOffset = startSize.Y.Offset + (targetSize.Y.Offset - startSize.Y.Offset) * eased
            obj.Size = UDim2.new(xScale, xOffset, yScale, yOffset)
            if progress >= 1 then
                connection:Disconnect()
            end
        end)
    end
end

function Explorer:SetupInput()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.RightControl then
            self:Toggle()
        end
        
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:HideContextMenu()
        end
    end)
end

function Explorer:GetIcon(className)
    return Icons[className] or Icons.Default
end

function Explorer:GetClassColor(className)
    return ClassColors[className] or Color3.fromRGB(207, 207, 207)
end

function Explorer:GetChildren(object)
    local children = {}
    local success, result = pcall(function()
        return object:GetChildren()
    end)
    if success then
        return result
    end
    return {}
end

function Explorer:HasChildren(object)
    local children = self:GetChildren(object)
    return #children > 0
end

function Explorer:ObjectMatchesSearch(object)
    if self.SearchQuery == "" then
        return true
    end
    local name = object.Name:lower()
    local className = object.ClassName:lower()
    return name:find(self.SearchQuery, 1, true) or className:find(self.SearchQuery, 1, true)
end

function Explorer:DescendantMatchesSearch(object)
    if self:ObjectMatchesSearch(object) then
        return true
    end
    local children = self:GetChildren(object)
    for _, child in ipairs(children) do
        if self:DescendantMatchesSearch(child) then
            return true
        end
    end
    return false
end

function Explorer:CreateTreeItem(object, depth, parentFrame)
    depth = depth or 0
    
    local hasChildren = self:HasChildren(object)
    local isExpanded = self.ExpandedItems[object] ~= nil
    
    local ItemFrame = Instance.new("Frame")
    ItemFrame.Name = "Item_" .. object.Name
    ItemFrame.Size = UDim2.new(1, 0, 0, 22)
    ItemFrame.BackgroundTransparency = 1
    ItemFrame.LayoutOrder = depth * 1000 + (#parentFrame:GetChildren() - 1)
    ItemFrame.Parent = parentFrame
    
    local Indent = Instance.new("Frame")
    Indent.Name = "Indent"
    Indent.Size = UDim2.new(0, depth * 16, 1, 0)
    Indent.BackgroundTransparency = 1
    Indent.Parent = ItemFrame
    
    local ExpandButton = Instance.new("TextButton")
    ExpandButton.Name = "ExpandButton"
    ExpandButton.Size = UDim2.new(0, 14, 0, 14)
    ExpandButton.Position = UDim2.new(0, depth * 16 + 2, 0.5, -7)
    ExpandButton.BackgroundTransparency = 1
    ExpandButton.Text = hasChildren and (isExpanded and "▼" or "▶") or ""
    ExpandButton.TextColor3 = Color3.fromRGB(160, 160, 160)
    ExpandButton.TextSize = 9
    ExpandButton.Font = Enum.Font.SourceSansBold
    ExpandButton.Visible = hasChildren
    ExpandButton.Parent = ItemFrame
    
    local IconLabel = Instance.new("ImageLabel")
    IconLabel.Name = "IconLabel"
    IconLabel.Size = UDim2.new(0, 16, 0, 16)
    IconLabel.Position = UDim2.new(0, depth * 16 + 18, 0.5, -8)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Image = self:GetIcon(object.ClassName)
    IconLabel.ImageColor3 = self:GetClassColor(object.ClassName)
    IconLabel.Parent = ItemFrame
    
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Name = "NameLabel"
    NameLabel.Size = UDim2.new(1, -(depth * 16 + 40), 1, 0)
    NameLabel.Position = UDim2.new(0, depth * 16 + 38, 0, 0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = object.Name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    NameLabel.TextSize = 12
    NameLabel.Font = Enum.Font.SourceSans
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = ItemFrame
    
    local SelectionHighlight = Instance.new("Frame")
    SelectionHighlight.Name = "SelectionHighlight"
    SelectionHighlight.Size = UDim2.new(1, 0, 1, 0)
    SelectionHighlight.BackgroundColor3 = Color3.fromRGB(75, 110, 175)
    SelectionHighlight.BackgroundTransparency = 1
    SelectionHighlight.BorderSizePixel = 0
    SelectionHighlight.Parent = ItemFrame
    SelectionHighlight.ZIndex = -1
    
    local ItemButton = Instance.new("TextButton")
    ItemButton.Name = "ItemButton"
    ItemButton.Size = UDim2.new(1, 0, 1, 0)
    ItemButton.BackgroundTransparency = 1
    ItemButton.Text = ""
    ItemButton.ZIndex = 10
    ItemButton.Parent = ItemFrame
    
    ItemButton.MouseEnter:Connect(function()
        if self.SelectedObject ~= object then
            self.Animations:ColorTween(SelectionHighlight, "BackgroundColor3", Color3.fromRGB(60, 60, 60), 0.1)
            SelectionHighlight.BackgroundTransparency = 0.5
        end
    end)
    
    ItemButton.MouseLeave:Connect(function()
        if self.SelectedObject ~= object then
            SelectionHighlight.BackgroundTransparency = 1
        end
    end)
    
    ItemButton.MouseButton1Click:Connect(function()
        self:SelectObject(object)
    end)
    
    ItemButton.MouseButton2Click:Connect(function()
        self:ShowContextMenu(object)
    end)
    
    ExpandButton.MouseButton1Click:Connect(function()
        self:ToggleExpand(object)
    end)
    
    ItemButton.MouseButton1Down:Connect(function()
        self:StartDrag(object, ItemFrame)
    end)
    
    ItemFrame:SetAttribute("Object", object)
    ItemFrame:SetAttribute("Depth", depth)
    ItemFrame:SetAttribute("HasChildren", hasChildren)
    
    if isExpanded and hasChildren then
        self:CreateChildItems(object, depth + 1, parentFrame)
    end
    
    return ItemFrame
end

function Explorer:CreateChildItems(parentObject, depth, parentFrame)
    local children = self:GetChildren(parentObject)
    table.sort(children, function(a, b)
        local aHasChildren = self:HasChildren(a)
        local bHasChildren = self:HasChildren(b)
        if aHasChildren ~= bHasChildren then
            return aHasChildren
        end
        return a.Name:lower() < b.Name:lower()
    end)
    
    for _, child in ipairs(children) do
        if self.SearchQuery == "" or self:DescendantMatchesSearch(child) then
            self:CreateTreeItem(child, depth, parentFrame)
        end
    end
end

function Explorer:PopulateExplorer()
    self:ClearExplorer()
    
    local services = {
        game:GetService("Workspace"),
        game:GetService("Players"),
        game:GetService("Lighting"),
        game:GetService("ReplicatedFirst"),
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("ServerStorage"),
        game:GetService("StarterGui"),
        game:GetService("StarterPack"),
        game:GetService("StarterPlayer"),
        game:GetService("Teams"),
        game:GetService("SoundService"),
        game:GetService("Chat"),
        game:GetService("TextChatService"),
    }
    
    for _, service in ipairs(services) do
        if self.SearchQuery == "" or self:DescendantMatchesSearch(service) then
            self.ExpandedItems[service] = true
            self:CreateTreeItem(service, 0, self.ScrollingFrame)
        end
    end
    
    self:UpdateStatus("Ready - " .. #services .. " services loaded")
end

function Explorer:ClearExplorer()
    for _, child in ipairs(self.ScrollingFrame:GetChildren()) do
        if child:IsA("Frame") and child.Name:sub(1, 5) == "Item_" then
            child:Destroy()
        end
    end
end

function Explorer:RefreshExplorer()
    self:PopulateExplorer()
    if self.SelectedObject then
        self:SelectObject(self.SelectedObject)
    end
end

function Explorer:SelectObject(object)
    self.SelectedObject = object
    
    for _, child in ipairs(self.ScrollingFrame:GetChildren()) do
        if child:IsA("Frame") and child.Name:sub(1, 5) == "Item_" then
            local highlight = child:FindFirstChild("SelectionHighlight")
            if highlight then
                local obj = child:GetAttribute("Object")
                if obj == object then
                    highlight.BackgroundColor3 = Color3.fromRGB(75, 110, 175)
                    highlight.BackgroundTransparency = 0
                    local nameLabel = child:FindFirstChild("NameLabel")
                    if nameLabel then
                        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                else
                    highlight.BackgroundTransparency = 1
                    local nameLabel = child:FindFirstChild("NameLabel")
                    if nameLabel then
                        nameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
                    end
                end
            end
        end
    end
    
    self:UpdateStatus("Selected: " .. object.Name .. " (" .. object.ClassName .. ")")
    self:UpdateProperties(object)
end

function Explorer:ToggleExpand(object)
    if self.ExpandedItems[object] then
        self.ExpandedItems[object] = nil
    else
        self.ExpandedItems[object] = true
    end
    self:RefreshExplorer()
end

function Explorer:ToggleExpandAll()
    local allExpanded = true
    for _, child in ipairs(self.ScrollingFrame:GetChildren()) do
        if child:IsA("Frame") and child:GetAttribute("HasChildren") then
            local obj = child:GetAttribute("Object")
            if obj and not self.ExpandedItems[obj] then
                allExpanded = false
                break
            end
        end
    end
    
    if allExpanded then
        self.ExpandedItems = {}
    else
        local function expandAll(obj)
            if self:HasChildren(obj) then
                self.ExpandedItems[obj] = true
                for _, child in ipairs(self:GetChildren(obj)) do
                    expandAll(child)
                end
            end
        end
        for _, child in ipairs(self.ScrollingFrame:GetChildren()) do
            if child:IsA("Frame") then
                local obj = child:GetAttribute("Object")
                if obj then
                    expandAll(obj)
                end
            end
        end
    end
    self:RefreshExplorer()
end

function Explorer:ShowContextMenu(object)
    local menu = self.ContextMenu
    menu:ClearAllChildren()
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = menu
    
    local menuItems = {
        {Text = "Copy Name", Action = function()
            setclipboard(object.Name)
            self:UpdateStatus("Copied name to clipboard")
        end},
        {Text = "Copy Path", Action = function()
            local path = self:GetObjectPath(object)
            setclipboard(path)
            self:UpdateStatus("Copied path to clipboard")
        end},
        {Text = "Copy ClassName", Action = function()
            setclipboard(object.ClassName)
            self:UpdateStatus("Copied class name to clipboard")
        end},
        {Text = "Separator"},
        {Text = "Rename", Action = function()
            self:PromptRename(object)
        end},
        {Text = "Delete", Action = function()
            self:DeleteObject(object)
        end},
        {Text = "Separator"},
        {Text = "Expand Children", Action = function()
            self:ExpandAllChildren(object)
        end},
        {Text = "Collapse Children", Action = function()
            self:CollapseAllChildren(object)
        end},
        {Text = "Separator"},
        {Text = "View Source", Action = function()
            self:ViewSource(object)
        end},
    }
    
    local order = 0
    for _, item in ipairs(menuItems) do
        if item.Text == "Separator" then
            local sep = Instance.new("Frame")
            sep.Size = UDim2.new(1, 0, 0, 1)
            sep.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            sep.LayoutOrder = order
            order = order + 1
            sep.Parent = menu
        else
            local btn = Instance.new("TextButton")
            btn.Name = "MenuItem_" .. item.Text
            btn.Size = UDim2.new(1, 0, 0, 24)
            btn.BackgroundTransparency = 1
            btn.Text = "  " .. item.Text
            btn.TextColor3 = Color3.fromRGB(220, 220, 220)
            btn.TextSize = 12
            btn.Font = Enum.Font.SourceSans
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.LayoutOrder = order
            order = order + 1
            btn.Parent = menu
            
            btn.MouseEnter:Connect(function()
                btn.BackgroundColor3 = Color3.fromRGB(75, 110, 175)
                btn.BackgroundTransparency = 0
            end)
            
            btn.MouseLeave:Connect(function()
                btn.BackgroundTransparency = 1
            end)
            
            btn.MouseButton1Click:Connect(function()
                self:HideContextMenu()
                item.Action()
            end)
        end
    end
    
    local mouse = UserInputService:GetMouseLocation()
    menu.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
    menu.Visible = true
    menu.Size = UDim2.new(0, 160, 0, order * 24 + (order - 1))
    
    if menu.AbsolutePosition.Y + menu.AbsoluteSize.Y > workspace.CurrentCamera.ViewportSize.Y then
        menu.Position = UDim2.new(0, mouse.X, 0, mouse.Y - menu.AbsoluteSize.Y)
    end
end

function Explorer:HideContextMenu()
    self.ContextMenu.Visible = false
end

function Explorer:GetObjectPath(object)
    local path = object.Name
    local current = object.Parent
    while current and current ~= game do
        path = current.Name .. "." .. path
        current = current.Parent
    end
    return "game." .. path
end

function Explorer:PromptRename(object)
    local success, result = pcall(function()
        return object.Name
    end)
    if not success then
        self:UpdateStatus("Cannot rename this object")
        return
    end
    
    local RenameFrame = Instance.new("Frame")
    RenameFrame.Name = "RenameFrame"
    RenameFrame.Size = UDim2.new(0, 250, 0, 100)
    RenameFrame.Position = UDim2.new(0.5, -125, 0.5, -50)
    RenameFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    RenameFrame.BorderColor3 = Color3.fromRGB(80, 80, 80)
    RenameFrame.BorderSizePixel = 1
    RenameFrame.ZIndex = 200
    RenameFrame.Parent = self.ScreenGui
    
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 28)
    Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Title.Text = "Rename"
    Title.TextColor3 = Color3.fromRGB(220, 220, 220)
    Title.TextSize = 13
    Title.Font = Enum.Font.SourceSansBold
    Title.Parent = RenameFrame
    
    local InputBox = Instance.new("TextBox")
    InputBox.Size = UDim2.new(1, -20, 0, 24)
    InputBox.Position = UDim2.new(0, 10, 0, 40)
    InputBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    InputBox.BorderColor3 = Color3.fromRGB(80, 80, 80)
    InputBox.Text = object.Name
    InputBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    InputBox.TextSize = 12
    InputBox.Font = Enum.Font.SourceSans
    InputBox.ClearTextOnFocus = false
    InputBox.Parent = RenameFrame
    
    local ConfirmBtn = Instance.new("TextButton")
    ConfirmBtn.Size = UDim2.new(0, 80, 0, 24)
    ConfirmBtn.Position = UDim2.new(0.5, -85, 1, -30)
    ConfirmBtn.BackgroundColor3 = Color3.fromRGB(75, 110, 175)
    ConfirmBtn.Text = "OK"
    ConfirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ConfirmBtn.TextSize = 12
    ConfirmBtn.Font = Enum.Font.SourceSansBold
    ConfirmBtn.Parent = RenameFrame
    
    local CancelBtn = Instance.new("TextButton")
    CancelBtn.Size = UDim2.new(0, 80, 0, 24)
    CancelBtn.Position = UDim2.new(0.5, 5, 1, -30)
    CancelBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    CancelBtn.Text = "Cancel"
    CancelBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    CancelBtn.TextSize = 12
    CancelBtn.Font = Enum.Font.SourceSans
    CancelBtn.Parent = RenameFrame
    
    local function close()
        RenameFrame:Destroy()
    end
    
    ConfirmBtn.MouseButton1Click:Connect(function()
        local newName = InputBox.Text
        if newName ~= "" then
            pcall(function()
                object.Name = newName
            end)
            self:RefreshExplorer()
            self:UpdateStatus("Renamed to: " .. newName)
        end
        close()
    end)
    
    CancelBtn.MouseButton1Click:Connect(close)
    InputBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            ConfirmBtn.MouseButton1Click:Fire()
        end
    end)
    
    InputBox:CaptureFocus()
end

function Explorer:DeleteObject(object)
    pcall(function()
        object:Destroy()
    end)
    self.SelectedObject = nil
    self:RefreshExplorer()
    self:UpdateStatus("Object deleted")
end

function Explorer:ExpandAllChildren(object)
    local function expand(obj)
        if self:HasChildren(obj) then
            self.ExpandedItems[obj] = true
            for _, child in ipairs(self:GetChildren(obj)) do
                expand(child)
            end
        end
    end
    expand(object)
    self:RefreshExplorer()
end

function Explorer:CollapseAllChildren(object)
    local function collapse(obj)
        self.ExpandedItems[obj] = nil
        for _, child in ipairs(self:GetChildren(obj)) do
            collapse(child)
        end
    end
    collapse(object)
    self:RefreshExplorer()
end

function Explorer:ViewSource(object)
    if not object:IsA("LuaSourceContainer") then
        self:UpdateStatus("This object has no source code")
        return
    end
    
    local SourceFrame = Instance.new("Frame")
    SourceFrame.Name = "SourceViewer"
    SourceFrame.Size = UDim2.new(0, 500, 0, 400)
    SourceFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
    SourceFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    SourceFrame.BorderColor3 = Color3.fromRGB(70, 70, 70)
    SourceFrame.BorderSizePixel = 1
    SourceFrame.Active = true
    SourceFrame.Draggable = true
    SourceFrame.ZIndex = 150
    SourceFrame.Parent = self.ScreenGui
    
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 30)
    TopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    TopBar.Parent = SourceFrame
    
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -40, 1, 0)
    Title.Position = UDim2.new(0, 10, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "Source: " .. object.Name
    Title.TextColor3 = Color3.fromRGB(220, 220, 220)
    Title.TextSize = 13
    Title.Font = Enum.Font.SourceSansBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TopBar
    
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 24, 0, 24)
    CloseBtn.Position = UDim2.new(1, -28, 0, 3)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    CloseBtn.TextSize = 16
    CloseBtn.Font = Enum.Font.SourceSansBold
    CloseBtn.Parent = TopBar
    
    CloseBtn.MouseButton1Click:Connect(function()
        SourceFrame:Destroy()
    end)
    
    local SourceBox = Instance.new("TextBox")
    SourceBox.Size = UDim2.new(1, -10, 1, -40)
    SourceBox.Position = UDim2.new(0, 5, 0, 35)
    SourceBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SourceBox.BorderColor3 = Color3.fromRGB(60, 60, 60)
    SourceBox.Text = object.Source or "-- No source available"
    SourceBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    SourceBox.TextSize = 12
    SourceBox.Font = Enum.Font.Code
    SourceBox.TextXAlignment = Enum.TextXAlignment.Left
    SourceBox.TextYAlignment = Enum.TextYAlignment.Top
    SourceBox.ClearTextOnFocus = false
    SourceBox.MultiLine = true
    SourceBox.TextWrapped = false
    SourceBox.Parent = SourceFrame
    
    local CopyBtn = Instance.new("TextButton")
    CopyBtn.Size = UDim2.new(0, 60, 0, 22)
    CopyBtn.Position = UDim2.new(1, -70, 1, -27)
    CopyBtn.BackgroundColor3 = Color3.fromRGB(75, 110, 175)
    CopyBtn.Text = "Copy"
    CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CopyBtn.TextSize = 11
    CopyBtn.Font = Enum.Font.SourceSansBold
    CopyBtn.Parent = SourceFrame
    
    CopyBtn.MouseButton1Click:Connect(function()
        setclipboard(SourceBox.Text)
        self:UpdateStatus("Source copied to clipboard")
    end)
end

function Explorer:UpdateProperties(object)
    for _, child in ipairs(self.PropScroll:GetChildren()) do
        if child:IsA("Frame") and child.Name:sub(1, 5) == "Prop_" then
            child:Destroy()
        end
    end
    
    if not object then return end
    
    local properties = {
        {"Name", "string", object.Name},
        {"ClassName", "string", object.ClassName},
        {"Parent", "string", object.Parent and object.Parent.Name or "nil"},
        {"Archivable", "boolean", object.Archivable},
        {"ClassName", "string", object.ClassName},
    }
    
    local success, props = pcall(function()
        local result = {}
        local propsToCheck = {
            "Position", "Size", "Rotation", "Transparency", "Visible",
            "Color", "Material", "Anchored", "CanCollide", "CanTouch",
            "Velocity", "Mass", "BrickColor", "Reflectance", "Transparency",
            "Text", "TextSize", "TextColor3", "Font", "TextWrapped",
            "Image", "ImageColor3", "ImageTransparency",
            "Active", "Draggable", "ZIndexBehavior",
            "AutoLocalize", "RootLocalizationTable",
        }
        for _, propName in ipairs(propsToCheck) do
            local ok, value = pcall(function()
                return object[propName]
            end)
            if ok then
                local valType = typeof(value)
                table.insert(result, {propName, valType, value})
            end
        end
        return result
    end)
    
    if success then
        properties = props
        table.insert(properties, 1, {"Name", "string", object.Name})
        table.insert(properties, 2, {"ClassName", "string", object.ClassName})
    end
    
    local order = 0
    for _, prop in ipairs(properties) do
        local propName = prop[1]
        local propType = prop[2]
        local propValue = prop[3]
        
        local PropFrame = Instance.new("Frame")
        PropFrame.Name = "Prop_" .. propName
        PropFrame.Size = UDim2.new(1, 0, 0, 24)
        PropFrame.BackgroundTransparency = order % 2 == 0 and 1 or 0.92
        PropFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        PropFrame.LayoutOrder = order
        order = order + 1
        PropFrame.Parent = self.PropScroll
        
        local NameLabel = Instance.new("TextLabel")
        NameLabel.Size = UDim2.new(0, 110, 1, 0)
        NameLabel.Position = UDim2.new(0, 6, 0, 0)
        NameLabel.BackgroundTransparency = 1
        NameLabel.Text = propName
        NameLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
        NameLabel.TextSize = 11
        NameLabel.Font = Enum.Font.SourceSans
        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
        NameLabel.Parent = PropFrame
        
        local displayValue = tostring(propValue)
        if propType == "Vector3" then
            displayValue = string.format("%.2f, %.2f, %.2f", propValue.X, propValue.Y, propValue.Z)
        elseif propType == "Vector2" then
            displayValue = string.format("%.2f, %.2f", propValue.X, propValue.Y)
        elseif propType == "Color3" then
            displayValue = string.format("%d, %d, %d", 
                math.floor(propValue.R * 255), 
                math.floor(propValue.G * 255), 
                math.floor(propValue.B * 255))
        elseif propType == "UDim2" then
            displayValue = string.format("%.2f, %.0f, %.2f, %.0f",
                propValue.X.Scale, propValue.X.Offset,
                propValue.Y.Scale, propValue.Y.Offset)
        end
        
        if #displayValue > 50 then
            displayValue = displayValue:sub(1, 47) .. "..."
        end
        
        local ValueLabel = Instance.new("TextLabel")
        ValueLabel.Size = UDim2.new(1, -120, 1, 0)
        ValueLabel.Position = UDim2.new(0, 115, 0, 0)
        ValueLabel.BackgroundTransparency = 1
        ValueLabel.Text = displayValue
        ValueLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        ValueLabel.TextSize = 11
        ValueLabel.Font = Enum.Font.SourceSans
        ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
        ValueLabel.Parent = PropFrame
        
        PropFrame.MouseEnter:Connect(function()
            PropFrame.BackgroundTransparency = 0.8
        end)
        
        PropFrame.MouseLeave:Connect(function()
            PropFrame.BackgroundTransparency = (order - 1) % 2 == 0 and 1 or 0.92
        end)
    end
end

function Explorer:ToggleProperties()
    self.PropertiesFrame.Visible = not self.PropertiesFrame.Visible
    if self.PropertiesFrame.Visible and self.SelectedObject then
        self:UpdateProperties(self.SelectedObject)
    end
end

function Explorer:StartDrag(object, itemFrame)
    self.DraggingObject = object
    local dragConn
    dragConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.DraggingObject = nil
            dragConn:Disconnect()
        end
    end)
end

function Explorer:UpdateStatus(text)
    self.StatusText.Text = text
end

function Explorer:Toggle()
    self.Open = not self.Open
    if self.Open then
        self.MainFrame.Visible = true
        self.MinimapButton.Visible = false
    else
        self.MainFrame.Visible = false
        self.MinimapButton.Visible = true
    end
end

function Explorer:Destroy()
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

local explorer = Explorer.new()

getgenv().ExplorerManager = {
    Toggle = function()
        explorer:Toggle()
    end,
    Refresh = function()
        explorer:RefreshExplorer()
    end,
    Destroy = function()
        explorer:Destroy()
    end,
    GetInstance = function()
        return explorer
    end
}

return explorer

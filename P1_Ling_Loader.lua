-- 凌碎定制 · 模块加载器

local ID_WHITELIST = {
    "cef17ea18ba007ad1fbb08f97e175b6e90b0118ebcb5e40feee6aa64ce450cf1",
}
local ID_WHITELIST_STRICT = false

local function currentHWID()
    local ok, v = pcall(function()
        if type(getHWID) == "function" then return getHWID() end
        if type(gethwid) == "function" then return gethwid() end
        return nil
    end)
    if ok and v ~= nil then return tostring(v) end
    return nil
end

local function idAllowed()
    if #ID_WHITELIST == 0 then return not ID_WHITELIST_STRICT end
    local hw = currentHWID()
    if not hw then return false end
    local target = string.lower(hw)
    for _, id in ipairs(ID_WHITELIST) do
        if string.lower(tostring(id)) == target then return true end
    end
    return false
end

if not idAllowed() then
    warn("[凌碎定制] 当前设备不在白名单内")
    return
end

local BASE = "https://raw.githubusercontent.com/WasKKal/OnlyJumpToOther/main/P1_Modules/"

local function load_module(name)
    local url = BASE .. name .. ".lua"
    local ok, src = pcall(game.HttpGet, game, url, true)
    if not ok or type(src) ~= "string" or #src < 10 then
        error("[凌碎定制] 下载失败: " .. name)
    end
    local fn, cerr = loadstring(src)
    if not fn then error("[凌碎定制] 编译失败: " .. name .. " " .. tostring(cerr)) end
    local ok2, mod = pcall(fn)
    if not ok2 then error("[凌碎定制] 执行失败: " .. name .. " " .. tostring(mod)) end
    return mod
end

local ctx = {}

-- core 先加载（创建窗口）
local coreMod = load_module("core")
if type(coreMod) == "function" then coreMod(ctx) end

-- 其余模块按顺序
for _, name in ipairs({ "player", "main", "equip", "pet", "kill", "tp", "fun", "rest" }) do
    local mod = load_module(name)
    if type(mod) == "function" then
        local ok, err = pcall(mod, ctx)
        if not ok then warn("[凌碎定制] " .. name .. " 加载失败: " .. tostring(err)) end
    end
    task.wait(0.05)
end

-- 最后执行安装
if cxInstallModules then pcall(cxInstallModules) end

print("[凌碎定制] 全部模块加载完成")

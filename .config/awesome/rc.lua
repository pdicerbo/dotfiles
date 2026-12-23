--[[

     Awesome WM configuration template
     github.com/lcpz

--]]

-- {{{ Required libraries
local awesome, client, mouse, screen, tag = awesome, client, mouse, screen, tag
local ipairs, string, os, table, tostring, tonumber, type = ipairs, string, os, table, tostring, tonumber, type

local gears         = require("gears")
local awful         = require("awful")
                      require("awful.autofocus")
local wibox         = require("wibox")
local beautiful     = require("beautiful")
local naughty       = require("naughty")
local lain          = require("lain")
--local menubar       = require("menubar")
local freedesktop   = require("freedesktop")
local hotkeys_popup = require("awful.hotkeys_popup").widget

-- Don't resize/snap a window to half/full screen when it's dragged to a screen
-- edge: with two monitors it makes dragging across the shared edge impossible.
awful.mouse.snap.edge_enabled = false
-- }}}

-- {{{ Error handling
if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "Oops, there were errors during startup!",
                     text = awesome.startup_errors })
end

do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        if in_error then return end
        in_error = true

        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "Oops, an error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end
-- }}}

-- {{{ Autostart windowless processes
-- Each entry is either a command string (process name = its first word) or
-- { name = <process name as shown by pgrep -x>, cmd = <command> } when the
-- process name differs from the command (e.g. full path, 15-char truncation).
local function run_once(cmd_arr)
    for _, entry in ipairs(cmd_arr) do
        local cmd, findme
        if type(entry) == "table" then
            cmd, findme = entry.cmd, entry.name
        else
            cmd = entry
            findme = cmd:match("^(%S+)")
        end
        awful.spawn.with_shell(string.format("pgrep -u $USER -x %s > /dev/null || (%s)", findme, cmd))
    end
end

run_once({
    "picom -b --config=$HOME/.config/picom.conf --no-use-damage",
    "conky --config=$HOME/.config/conky_cfg/aw_conky",
    { name = "polkit-gnome-au", cmd = "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1" },
})

-- }}}

-- {{{ Variable definitions

local themes = {
    "zenburn",         -- 1
}

-- special walls management
local function get_wallpapers_from_dir(dir)
    local files = {}
    local handle = io.popen('ls "' .. dir .. '"')
    for file in handle:lines() do
        local lower = file:lower()
        if lower:match("%.png$") or lower:match("%.jpg$") or lower:match("%.jpeg$") then
            table.insert(files, file)
        end
    end
    handle:close()
    return files
end

local aonix_wall_dir = os.getenv("HOME") .. "/.config/aonix-walls"
local wallpapers_dir = os.getenv("HOME") .. "/.config/wallpapers"
local aonix_walls = get_wallpapers_from_dir(aonix_wall_dir)
local wallpapers = get_wallpapers_from_dir(wallpapers_dir)

local altkey       = "Mod1"
local chosen_theme = themes[1]
local modkey       = "Mod4"
local terminal     = "kitty"
local editor       = "nvim"
local gui_editor   = "gvim"
local browser      = "google-chrome-stable"
local guieditor    = "code"

awful.util.terminal = terminal
-- awful.util.tagnames = { "1", "2", "3", "4", "5" }
awful.util.tagnames = {'🔥', '☢️', '🌎', '⚙️', '⚡', '🛠️', '💾'}
awful.layout.layouts = {
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    awful.layout.suit.floating,
    -- lain.layout.cascade,
    -- lain.layout.cascade.tile,
    --
    -- old layouts
    --
    -- awful.layout.suit.tile.left,
    -- awful.layout.suit.tile.bottom,
    -- awful.layout.suit.tile.top,
    --awful.layout.suit.fair,
    --awful.layout.suit.fair.horizontal,
    --awful.layout.suit.spiral,
    --awful.layout.suit.spiral.dwindle,
    --awful.layout.suit.max,
    --awful.layout.suit.max.fullscreen,
    --awful.layout.suit.magnifier,
    --awful.layout.suit.corner.nw,
    --awful.layout.suit.corner.ne,
    --awful.layout.suit.corner.sw,
    --awful.layout.suit.corner.se,
    --lain.layout.centerwork,
    --lain.layout.centerwork.horizontal,
    --lain.layout.termfair,
    --lain.layout.termfair.center,
}
awful.util.taglist_buttons = gears.table.join(
                    awful.button({ }, 1, function(t) t:view_only() end),
                    awful.button({ modkey }, 1, function(t)
                                              if client.focus then
                                                  client.focus:move_to_tag(t)
                                              end
                                          end),
                    awful.button({ }, 3, awful.tag.viewtoggle),
                    awful.button({ modkey }, 3, function(t)
                                              if client.focus then
                                                  client.focus:toggle_tag(t)
                                              end
                                          end),
                    awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
                    awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end)
                )
awful.util.tasklist_buttons = gears.table.join(
                     awful.button({ }, 1, function (c)
                                              if c == client.focus then
                                                  c.minimized = true
                                              else
                                                  -- Without this, the visibility
                                                  -- check below makes no sense
                                                  c.minimized = false
                                                  local on_selected_tag = false
                                                  for _, t in ipairs(c:tags()) do
                                                      if t.selected then on_selected_tag = true break end
                                                  end
                                                  if not on_selected_tag and c.first_tag then
                                                      c.first_tag:view_only()
                                                  end
                                                  -- This will also un-minimize
                                                  -- the client, if needed
                                                  client.focus = c
                                                  c:raise()
                                              end
                                          end),
                     awful.button({ }, 3, function()
                         local instance = nil

                         return function ()
                             if instance and instance.wibox.visible then
                                 instance:hide()
                                 instance = nil
                             else
                                 instance = awful.menu.clients({ theme = { width = 250 } })
                             end
                        end
                     end),
                     awful.button({ }, 4, function ()
                                              awful.client.focus.byidx(1)
                                          end),
                     awful.button({ }, 5, function ()
                                              awful.client.focus.byidx(-1)
                                          end))

lain.layout.termfair.nmaster           = 3
lain.layout.termfair.ncol              = 1
lain.layout.termfair.center.nmaster    = 3
lain.layout.termfair.center.ncol       = 1
lain.layout.cascade.tile.offset_x      = 2
lain.layout.cascade.tile.offset_y      = 32
lain.layout.cascade.tile.extra_padding = 5
lain.layout.cascade.tile.nmaster       = 5
lain.layout.cascade.tile.ncol          = 2

local theme_path = string.format("%s/.config/awesome/themes/%s/theme.lua", os.getenv("HOME"), chosen_theme)
beautiful.init(theme_path)
-- }}}

-- {{{ Menu
local myawesomemenu = {
    { "hotkeys", function() return false, hotkeys_popup.show_help end },
    { "manual", terminal .. " -e man awesome" },
    { "edit config", string.format("%s -e %s %s", terminal, editor, awesome.conffile) },
    { "restart", awesome.restart },
    { "quit", function() awesome.quit() end }
}
awful.util.mymainmenu = freedesktop.menu.build({
    icon_size = beautiful.menu_height or 16,
    before = {
        { "Awesome", myawesomemenu, beautiful.awesome_icon },
        -- other triads can be put here
    },
    after = {
        { "Open terminal", terminal },
        { "File manager", 'thunar /home/pierluigi/' },
        -- other triads can be put here
    }
})
--menubar.utils.terminal = terminal -- Set the Menubar terminal for applications that require it
-- }}}

-- {{{ Menu
-- Create a laucher widget and a main menu
-- ArchIcon = ".config/awesome/archlinux-artwork/icons/archlinux-icon-crystal-16.svg"

-- myoldawesomemenu =
--    {
--       { "restart awesome", awesome.restart },
--       { "suspend", 'systemctl suspend' },
--       { "quit", awesome.quit },
--       { "poweroff", 'systemctl poweroff' }
--    }

-- myoldmainmenu = awful.menu(
--    { items =
-- 	{
-- 	   { "Awesome", myoldawesomemenu, beautiful.awesome_icon },
-- 	   { "Chromium", 'chromium' },
-- 	   { "Firefox", 'firefox' },
-- 	   { "File Manager", 'thunar /home/pierluigi/' },
-- 	   { "Gimp", 'gimp-2.8' },
-- 	   { "Writer", 'libreoffice --writer' },
-- 	   { "Calc", 'libreoffice --calc' },
-- 	   { "Vlc", 'vlc' },
-- 	},
--      theme = { width = 140 }
-- })

-- mylauncher = awful.widget.launcher({ image = ArchIcon,
--                                      menu = myoldawesomemenu })


-- {{{ Screen
-- Re-set wallpaper when a screen's geometry changes (e.g. different resolution)
screen.connect_signal("property::geometry", function(s)
    -- Wallpaper
    if beautiful.wallpaper then
        local wallpaper = beautiful.wallpaper
        -- If wallpaper is a function, call it with the screen
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.fit(wallpaper, s)
    end
end)
-- Create a wibox for each screen and add it
awful.screen.connect_for_each_screen(function(s) beautiful.at_screen_connect(s) end)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    awful.button({ }, 3, function () awful.util.mymainmenu:toggle() end),
    awful.button({ }, 4, awful.tag.viewnext),
    awful.button({ }, 5, awful.tag.viewprev)
))
-- }}}

-- Define the function to start the terminal with tmux
local function start_terminal_with_tmux()
    local screen = awful.screen.focused()
    local target_tag = screen.tags[4]  -- Change the index to the desired tag number
    if target_tag then
        -- Spawn only if not already running (e.g. after an awesome restart).
        -- pgrep is run directly (no shell), so it can't match itself.
        awful.spawn.easy_async({ "pgrep", "-u", os.getenv("USER"), "-f", "urxvt.*monitor_session" },
            function(_, _, _, exit_code)
                if exit_code == 0 then return end
                awful.spawn("urxvt -geometry 350x100 -e tmux new-session \\; source-file /home/pierluigi/.config/tmux/monitor_session", {
                    floating  = true,
                    tag       = target_tag,
                    placement = awful.placement.centered,
                })
            end)
    end
end

-- Call the function on startup
start_terminal_with_tmux()

-- Spawn your terminals with unique WM_CLASS or window name.
-- cava runs via the cava-launch wrapper: at session start pipewire-pulse is only
-- socket-activated, so a cava that wins the race against WirePlumber's device
-- enumeration dies with "Could not open pulseaudio source: @DEFAULT_SINK@.monitor".
local function spawn_side_terminals()
    awful.spawn('Telegram', { floating = true, tag = awful.screen.focused().tags[3] })
    awful.spawn('kitty --class Unimatrix -e unimatrix -ab -c blue -s 93 -l naASCG')
    awful.spawn('alacritty --class Htop -e htop')
    awful.spawn('kitty --class WorkTerm')
    awful.spawn('kitty --class MainCava -e cava-launch')
    awful.spawn('kitty --class BrowserCava -e cava-launch', { floating = true, tag = awful.screen.focused().tags[3] })
    -- Telegram on tag 3 of the focused screen
end

-- Fixed geometry of the side terminals (applied in the "manage" handler below)
local side_terminal_geometry = {
    Unimatrix   = { x = 3159, y = 1430, width = 665,  height = 651  },
    Htop        = { x = 14,   y = 1430, width = 665,  height = 651  },
    WorkTerm    = { x = 700,  y = 740,  width = 2440, height = 1340 },
    MainCava    = { x = 56,   y = 43,   width = 806,  height = 289  },
    BrowserCava = { x = 22,   y = 43,   width = 806,  height = 289  },
}

--//////////////////////////////////////////////////////////////////////
--                      WALLPAPER SECTION
--//////////////////////////////////////////////////////////////////////
local current_wall_indices = {
    [aonix_wall_dir] = 0,
    [wallpapers_dir] = 0,
}
-- folder of the wallpaper last set by hand, restored when a wallpaper trial ends
local last_wall_folder = wallpapers_dir

function wall_picker_set(folder, path)
    last_wall_folder = folder
    local wall_table = folder == aonix_wall_dir and aonix_walls or wallpapers
    for i, name in ipairs(wall_table) do
        if folder .. "/" .. name == path then
            current_wall_indices[folder] = i
            break
        end
    end
    for s in screen do
        gears.wallpaper.fit(path, s)
    end
end

local default_wall = os.getenv("HOME") .. "/.config/awesome/themes/zenburn/wall.jpg"

-- looked up at call time: wall_trial_accept reassigns these tables
local function walls_of(folder)
    return folder == aonix_wall_dir and aonix_walls or wallpapers
end

local function set_wall_everywhere(path)
    for s in screen do
        gears.wallpaper.fit(path, s)
    end
end

-- idx == 0 (or out of range) means the default wallpaper
local function wall_path_of(folder, idx)
    local name = idx and idx > 0 and walls_of(folder)[idx]
    return name and (folder .. "/" .. name) or default_wall
end

local function notify_wall(title, folder, idx)
    local name = idx and idx > 0 and walls_of(folder)[idx]
    naughty.notify({
        title = title,
        text = name and ("Wallpaper #" .. tostring(idx) .. ": " .. name) or "Default wallpaper",
        timeout = 2
    })
end

local function cycle_wallpaper(folder, wall_table, direction)
    direction = direction or 1
    local idx = (current_wall_indices[folder] + direction) % (#wall_table + 1)
    current_wall_indices[folder] = idx
    last_wall_folder = folder
    set_wall_everywhere(wall_path_of(folder, idx))
    notify_wall("Wallpaper Set", folder, idx)
end

local function prompt_wallpaper(folder, wall_table)
    awful.prompt.run {
        prompt       = "Wallpaper number (0 for default): ",
        textbox      = awful.screen.focused().mypromptbox.widget,
        exe_callback = function(input)
            local idx = tonumber(input)
            if idx and idx >= 0 and idx <= #wall_table then
                current_wall_indices[folder] = idx
                last_wall_folder = folder
                set_wall_everywhere(wall_path_of(folder, idx))
                notify_wall("Wallpaper Set", folder, idx)
            else
                naughty.notify({
                    preset = naughty.config.presets.critical,
                    title = "Invalid wallpaper number",
                    text = "Please enter a number between 0 and " .. tostring(#wall_table)
                })
            end
        end
    }
end

local function restore_wallpaper(folder)
    local idx = current_wall_indices[folder]
    set_wall_everywhere(wall_path_of(folder, idx))
    notify_wall("Wallpaper Restored", folder, idx)
end

local function restore_last_wallpaper() restore_wallpaper(wallpapers_dir) end
local function restore_last_aonix_wallpaper() restore_wallpaper(aonix_wall_dir) end

-- Wallpaper trial: driven by ~/.scripts/wall-trial through awesome-client
local wall_trial = os.getenv("HOME") .. "/.scripts/wall-trial"

function wall_trial_show(path)
    for s in screen do
        gears.wallpaper.fit(path, s)
    end
end

-- an image was just moved into folder: rescan both folders, keeping each one's
-- current wallpaper, and make the accepted image the current one of its folder
function wall_trial_accept(folder, path)
    local function index_of(wall_table, name)
        for i, n in ipairs(wall_table) do
            if n == name then return i end
        end
        return 0
    end
    local old_aonix = aonix_walls[current_wall_indices[aonix_wall_dir]]
    local old_wall = wallpapers[current_wall_indices[wallpapers_dir]]
    aonix_walls = get_wallpapers_from_dir(aonix_wall_dir)
    wallpapers = get_wallpapers_from_dir(wallpapers_dir)
    current_wall_indices[aonix_wall_dir] = index_of(aonix_walls, old_aonix)
    current_wall_indices[wallpapers_dir] = index_of(wallpapers, old_wall)

    local wall_table = folder == aonix_wall_dir and aonix_walls or wallpapers
    current_wall_indices[folder] = index_of(wall_table, path:match("[^/]+$"))
    last_wall_folder = folder
end

function wall_trial_restore()
    if last_wall_folder == aonix_wall_dir then
        restore_last_aonix_wallpaper()
    else
        restore_last_wallpaper()
    end
end

local current_layout = "us"

local function toggle_keyboard_layout()
    if current_layout == "us" then
        awful.spawn.with_shell("it_layout")
        current_layout = "it"
        naughty.notify({ title = "Keyboard Layout", text = "Switched to US International" })
    else
        awful.spawn.with_shell("us_layout")
        current_layout = "us"
        naughty.notify({ title = "Keyboard Layout", text = "Switched to US" })
    end
end

-- {{{ Key bindings
globalkeys = gears.table.join(
    -- Take a screenshot
    -- https://github.com/lcpz/dots/blob/master/bin/screenshot
    awful.key({                   }, "Print", function () awful.spawn("take_screenshot") end,
              {description = "take a screenshot", group = "hotkeys"}),
    awful.key({         "Shift" }, "Print", function () awful.spawn("snipping_tool") end,
              {description = "take a screenshot", group = "hotkeys"}),

    -- toggle keyboard layout
    awful.key({ altkey, "Shift" }, "space", toggle_keyboard_layout, {description = "toggle keyboard layout", group = "hotkeys"}),

    -- cycle back and forth wallpapers
    awful.key({ altkey, "Shift" }, "Right", function() cycle_wallpaper(aonix_wall_dir, aonix_walls, 1) end, {description = "cycle AONIX wallpaper forward", group = "wallpaper"}),
    awful.key({ altkey, "Shift" }, "Left", function() cycle_wallpaper(aonix_wall_dir, aonix_walls, -1) end, {description = "cycle AONIX wallpaper backward", group = "wallpaper"}),
    awful.key({ altkey, "Shift" }, "b", function() cycle_wallpaper(wallpapers_dir, wallpapers, -1) end, {description = "cycle wallpaper backward", group = "wallpaper"}),
    awful.key({ altkey, "Shift" }, "n", function() cycle_wallpaper(wallpapers_dir, wallpapers, 1) end, {description = "cycle wallpaper forward", group = "wallpaper"}),
    awful.key({ altkey, "Shift" }, "p", function() prompt_wallpaper(aonix_wall_dir, aonix_walls) end, {description = "prompt for AONIX wallpaper number", group = "wallpaper"}),
    awful.key({ altkey, "Shift" }, "x", function() prompt_wallpaper(wallpapers_dir, wallpapers) end, {description = "prompt for wallpaper number", group = "wallpaper"}),

    -- Hotkeys
    awful.key({ modkey,           }, "s",      hotkeys_popup.show_help,
              {description = "show help", group="awesome"}),
    -- Tag browsing
    awful.key({ modkey,           }, "Left",   awful.tag.viewprev,
              {description = "view previous", group = "tag"}),
    awful.key({ modkey,           }, "Right",  awful.tag.viewnext,
              {description = "view next", group = "tag"}),
    awful.key({ modkey,           }, "Escape", awful.tag.history.restore,
              {description = "go back", group = "tag"}),

    -- -- Non-empty tag browsing
    -- awful.key({ altkey }, "Left", function () lain.util.tag_view_nonempty(-1) end,
    --           {description = "view  previous nonempty", group = "tag"}),
    -- awful.key({ altkey }, "Right", function () lain.util.tag_view_nonempty(1) end,
    --           {description = "view  previous nonempty", group = "tag"}),

    -- Default client focus
    awful.key({ modkey,           }, "j",
        function ()
            awful.client.focus.byidx( 1)
        end,
        {description = "focus next by index", group = "client"}
    ),
    awful.key({ modkey,           }, "k",
        function ()
            awful.client.focus.byidx(-1)
        end,
        {description = "focus previous by index", group = "client"}
    ),

    -- By direction client focus
    -- awful.key({ modkey }, "j",
    --     function()
    --         awful.client.focus.bydirection("down")
    --         if client.focus then client.focus:raise() end
    --     end,
    --     {description = "focus down", group = "client"}),
    -- awful.key({ modkey }, "k",
    --     function()
    --         awful.client.focus.bydirection("up")
    --         if client.focus then client.focus:raise() end
    --     end,
    --     {description = "focus up", group = "client"}),
    awful.key({ modkey }, "y",
        function()
            awful.client.focus.bydirection("left")
            if client.focus then client.focus:raise() end
        end,
        {description = "focus left", group = "client"}),
    awful.key({ modkey }, "i",
        function()
            awful.client.focus.bydirection("right")
            if client.focus then client.focus:raise() end
        end,
        {description = "focus right", group = "client"}),
    awful.key({ modkey,           }, "w", function () awful.util.mymainmenu:show() end,
              {description = "show main menu", group = "awesome"}),

    -- Layout manipulation
    awful.key({ modkey, "Shift"   }, "j", function () awful.client.swap.byidx(  1)    end,
              {description = "swap with next client by index", group = "client"}),
    awful.key({ modkey, "Shift"   }, "k", function () awful.client.swap.byidx( -1)    end,
              {description = "swap with previous client by index", group = "client"}),
    awful.key({ modkey, "Control" }, "j", function () awful.screen.focus_relative( 1) end,
              {description = "focus the next screen", group = "screen"}),
    awful.key({ modkey, "Control" }, "k", function () awful.screen.focus_relative(-1) end,
              {description = "focus the previous screen", group = "screen"}),
    awful.key({ modkey,           }, "u", awful.client.urgent.jumpto,
              {description = "jump to urgent client", group = "client"}),
    awful.key({ modkey,           }, "Tab",
        function ()
            awful.client.focus.history.previous()
            if client.focus then
                client.focus:raise()
            end
        end,
        {description = "go back", group = "client"}),

    -- Show/Hide Wibox
    awful.key({ modkey }, "b", function ()
            for s in screen do
                s.mywibox.visible = not s.mywibox.visible
                if s.mybottomwibox then
                    s.mybottomwibox.visible = not s.mybottomwibox.visible
                end
            end
        end,
        {description = "toggle wibox", group = "awesome"}),

    awful.key({ altkey, "Shift" }, "w", restore_last_wallpaper,
   {description = "restore last wallpapers_dir wallpaper", group = "wallpaper"}),

    awful.key({ modkey, "Shift" }, "w", restore_last_wallpaper,
   {description = "restore last wallpapers_dir wallpaper", group = "wallpaper"}),

    awful.key({ altkey, "Shift" }, "u", restore_last_aonix_wallpaper,
   {description = "restore last aonix wallpaper", group = "wallpaper"}),

    awful.key({ modkey, "Shift" }, "h", function()
        awful.spawn.with_shell(os.getenv("HOME") .. "/.scripts/wall-picker " .. os.getenv("HOME") .. "/.config/aonix-walls")
    end, {description = "pick aonix wallpaper", group = "wallpaper"}),

    awful.key({ modkey, "Shift" }, "e", function()
        awful.spawn.with_shell(os.getenv("HOME") .. "/.scripts/wall-picker " .. os.getenv("HOME") .. "/.config/wallpapers")
    end, {description = "pick wallpaper", group = "wallpaper"}),

    -- Wallpaper trial (start it with: wall-trial [dir]); these do nothing when no trial is running
    awful.key({ modkey, "Control" }, "y", function() awful.spawn({ wall_trial, "accept", "walls" }) end,
              {description = "trial: keep image in wallpapers", group = "wallpaper trial"}),
    awful.key({ modkey, "Control" }, "h", function() awful.spawn({ wall_trial, "accept", "aonix" }) end,
              {description = "trial: keep image in aonix-walls", group = "wallpaper trial"}),
    awful.key({ modkey, "Control" }, "d", function() awful.spawn({ wall_trial, "reject" }) end,
              {description = "trial: delete image", group = "wallpaper trial"}),
    awful.key({ modkey, "Control" }, "s", function() awful.spawn({ wall_trial, "skip" }) end,
              {description = "trial: skip image", group = "wallpaper trial"}),
    awful.key({ modkey, "Control" }, "Escape", function() awful.spawn({ wall_trial, "abort" }) end,
              {description = "trial: quit and restore wallpaper", group = "wallpaper trial"}),

    -- Dynamic tagging
    awful.key({ modkey, "Shift" }, "n", function () lain.util.add_tag() end,
              {description = "add new tag", group = "tag"}),
    awful.key({ modkey, "Shift" }, "r", function () lain.util.rename_tag() end,
              {description = "rename tag", group = "tag"}),
    awful.key({ modkey, "Shift" }, "Left", function () lain.util.move_tag(-1) end,
              {description = "move tag to the left", group = "tag"}),
    awful.key({ modkey, "Shift" }, "Right", function () lain.util.move_tag(1) end,
              {description = "move tag to the right", group = "tag"}),
    awful.key({ modkey, "Shift" }, "d", function () lain.util.delete_tag() end,
              {description = "delete tag", group = "tag"}),

    -- Standard program
    awful.key({ modkey,           }, "Return", function () awful.spawn(terminal) end,
              {description = "open a terminal", group = "launcher"}),
    awful.key({ modkey }, "x", function () awful.spawn("kitty -o initial_window_width=2500 -o initial_window_height=1500 -o remember_window_size=no", { floating  = true, placement = awful.placement.centered, }) end,
          {description = "open a kitty instance", group = "launcher"}),
    awful.key({ modkey, "Shift" }, "x", function () awful.spawn.with_shell("central_tdrop_toggle") end,
          {description = "toggle centralized urxvt dropdown terminal", group = "launcher"}),
    awful.key({ modkey, "Control" }, "x", spawn_side_terminals,
          {description = "spawn side terminals (Unimatrix/Htop/WorkTerm/Cava)", group = "launcher"}),
    awful.key({ modkey, "Control" }, "r", awesome.restart,
              {description = "reload awesome", group = "awesome"}),
    awful.key({ modkey, "Shift"   }, "q", awesome.quit,
              {description = "quit awesome", group = "awesome"}),

    awful.key({ modkey,           }, "space", function () awful.layout.inc( 1)                end,
              {description = "select next", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "space", function () awful.layout.inc(-1)                end,
              {description = "select previous", group = "layout"}),

    awful.key({ modkey, "Control" }, "n",
              function ()
                  local c = awful.client.restore()
                  -- Focus restored client
                  if c then
                      client.focus = c
                      c:raise()
                  end
              end,
              {description = "restore minimized", group = "client"}),

    -- Dropdown application
    awful.key({ modkey, }, "z", function () awful.screen.focused().quake:toggle() end,
              {description = "dropdown application", group = "launcher"}),

    -- Widgets popups
    awful.key({ modkey, }, "c", function () lain.widget.calendar.show(7) end,
              {description = "show calendar", group = "widgets"}),
    -- awful.key({ altkey, }, "h", function () if beautiful.fs then beautiful.fs.show(7) end end,
    --           {description = "show filesystem", group = "widgets"}),
    -- awful.key({ altkey, }, "w", function () if beautiful.weather then beautiful.weather.show(7) end end,
    --           {description = "show weather", group = "widgets"}),

    -- Brightness
    awful.key({ }, "XF86MonBrightnessUp", function () awful.spawn("xbacklight -inc 10") end,
              {description = "+10%", group = "hotkeys"}),
    awful.key({ }, "XF86MonBrightnessDown", function () awful.spawn("xbacklight -dec 10") end,
              {description = "-10%", group = "hotkeys"}),

    -- ALSA volume control
    awful.key({ }, "XF86AudioRaiseVolume",
        function ()
            os.execute(string.format("amixer -q set %s 1%%+", beautiful.volume.channel))
            beautiful.volume.update()
        end,
        {description = "volume up", group = "hotkeys"}),
    awful.key({ }, "XF86AudioLowerVolume",
        function ()
            os.execute(string.format("amixer -q set %s 1%%-", beautiful.volume.channel))
            beautiful.volume.update()
        end,
        {description = "volume down", group = "hotkeys"}),
    awful.key({ }, "XF86AudioMute",
        function ()
            os.execute(string.format("amixer -q set %s toggle", beautiful.volume.togglechannel or beautiful.volume.channel))
            beautiful.volume.update()
        end,
        {description = "toggle mute", group = "hotkeys"}),
    awful.key({ "Control", "Shift" }, "u",
        function ()
            os.execute(string.format("amixer -q set %s 100%%", beautiful.volume.channel))
            beautiful.volume.update()
        end,
        {description = "volume 100%", group = "hotkeys"}),
    awful.key({ "Control", "Shift" }, "0",
        function ()
            os.execute(string.format("amixer -q set %s 0%%", beautiful.volume.channel))
            beautiful.volume.update()
        end,
        {description = "volume 0%", group = "hotkeys"}),

    -- -- MPD control
    -- awful.key({ altkey, "Control" }, "Up",
    --     function ()
    --         awful.spawn.with_shell("mpc toggle")
    --         beautiful.mpd.update()
    --     end,
    --     {description = "mpc toggle", group = "widgets"}),
    -- awful.key({ altkey, "Control" }, "Down",
    --     function ()
    --         awful.spawn.with_shell("mpc stop")
    --         beautiful.mpd.update()
    --     end,
    --     {description = "mpc stop", group = "widgets"}),
    -- awful.key({ altkey, "Control" }, "Left",
    --     function ()
    --         awful.spawn.with_shell("mpc prev")
    --         beautiful.mpd.update()
    --     end,
    --     {description = "mpc prev", group = "widgets"}),
    -- awful.key({ altkey, "Control" }, "Right",
    --     function ()
    --         awful.spawn.with_shell("mpc next")
    --         beautiful.mpd.update()
    --     end,
    --     {description = "mpc next", group = "widgets"}),
    -- awful.key({ altkey }, "0",
    --     function ()
    --         local common = { text = "MPD widget ", position = "top_middle", timeout = 2 }
    --         if beautiful.mpd.timer.started then
    --             beautiful.mpd.timer:stop()
    --             common.text = common.text .. lain.util.markup.bold("OFF")
    --         else
    --             beautiful.mpd.timer:start()
    --             common.text = common.text .. lain.util.markup.bold("ON")
    --         end
    --         naughty.notify(common)
    --     end,
    --     {description = "mpc on/off", group = "widgets"}),

    -- Copy primary to clipboard (terminals to gtk)
    -- awful.key({ modkey }, "c", function () awful.spawn("xsel | xsel -i -b") end,
    --           {description = "copy terminal to gtk", group = "hotkeys"}),
    -- -- Copy clipboard to primary (gtk to terminals)
    -- awful.key({ modkey }, "v", function () awful.spawn("xsel -b | xsel") end,
    --           {description = "copy gtk to terminal", group = "hotkeys"}),

    -- User programs
    awful.key({ modkey }, "q", function () awful.spawn(browser) end,
              {description = "run browser", group = "launcher"}),
    awful.key({ modkey }, "a", function () awful.spawn(guieditor) end,
              {description = "run gui editor", group = "launcher"}),

    -- Default
    --[[ Menubar
    awful.key({ modkey }, "p", function() menubar.show() end,
              {description = "show the menubar", group = "launcher"})
    --]]
    --[[ dmenu
    awful.key({ modkey }, "x", function ()
        awful.spawn(string.format("dmenu_run -i -fn 'Monospace' -nb '%s' -nf '%s' -sb '%s' -sf '%s'",
        beautiful.bg_normal, beautiful.fg_normal, beautiful.bg_focus, beautiful.fg_focus))
		end,
        {description = "show dmenu", group = "launcher"})
    --]]
    -- Prompt
    awful.key({ modkey }, "r", function () awful.screen.focused().mypromptbox:run() end,
              {description = "run prompt", group = "launcher"}),

    awful.key({ modkey, "Shift" }, "g", function ()
        local c = client.focus
        if c then
            local geo = c:geometry()
            naughty.notify({
                title = c.class or "Window",
                text = string.format("x=%d, y=%d\nwidth=%d, height=%d", geo.x, geo.y, geo.width, geo.height),
                timeout = 10
            })
        end
    end,
    {description = "show focused window geometry", group = "client"})

    -- awful.key({ modkey }, "x",
    --           function ()
    --               awful.prompt.run {
    --                 prompt       = "Run Lua code: ",
    --                 textbox      = awful.screen.focused().mypromptbox.widget,
    --                 exe_callback = awful.util.eval,
    --                 history_path = awful.util.get_cache_dir() .. "/history_eval"
    --               }
    --           end,
    --           {description = "lua execute prompt", group = "awesome"})
    --]]
)

clientkeys = gears.table.join(
    -- awful.key({ altkey, "Shift"   }, "m",      lain.util.magnify_client,
    --           {description = "magnify client", group = "client"}),
    awful.key({ modkey,           }, "f",
        function (c)
            c.fullscreen = not c.fullscreen
            c:raise()
        end,
        {description = "toggle fullscreen", group = "client"}),
    awful.key({ modkey, "Shift"   }, "c",      function (c) c:kill()                         end,
              {description = "close", group = "client"}),
    awful.key({ modkey, "Control" }, "space",  awful.client.floating.toggle                     ,
              {description = "toggle floating", group = "client"}),
    awful.key({ modkey, "Control" }, "Return", function (c) c:swap(awful.client.getmaster()) end,
              {description = "move to master", group = "client"}),
    awful.key({ modkey,           }, "o",      function (c) c:move_to_screen()               end,
              {description = "move to screen", group = "client"}),
    awful.key({ modkey,           }, "t",      function (c) c.ontop = not c.ontop            end,
              {description = "toggle keep on top", group = "client"}),
    awful.key({ modkey,           }, "n",
        function (c)
            -- The client currently has the input focus, so it cannot be
            -- minimized, since minimized clients can't have the focus.
            c.minimized = true
        end ,
        {description = "minimize", group = "client"}),
    awful.key({ modkey,           }, "m",
        function (c)
            c.maximized = not c.maximized
            c:raise()
        end ,
        {description = "maximize", group = "client"})
)

-- Bind all key numbers to tags.
-- Be careful: we use keycodes to make it works on any keyboard layout.
-- This should map on the top row of your keyboard, usually 1 to 9.
for i = 1, 9 do
    -- Hack to only show tags 1 and 9 in the shortcut window (mod+s)
    local descr_view, descr_toggle, descr_move, descr_toggle_focus
    if i == 1 or i == 9 then
        descr_view = {description = "view tag #", group = "tag"}
        descr_toggle = {description = "toggle tag #", group = "tag"}
        descr_move = {description = "move focused client to tag #", group = "tag"}
        descr_toggle_focus = {description = "toggle focused client on tag #", group = "tag"}
    end
    globalkeys = gears.table.join(globalkeys,
        -- View tag only.
        awful.key({ modkey }, "#" .. i + 9,
                  function ()
                        local screen = awful.screen.focused()
                        local tag = screen.tags[i]
                        if tag then
                           tag:view_only()
                        end
                  end,
                  descr_view),
        -- Toggle tag display.
        awful.key({ modkey, "Control" }, "#" .. i + 9,
                  function ()
                      local screen = awful.screen.focused()
                      local tag = screen.tags[i]
                      if tag then
                         awful.tag.viewtoggle(tag)
                      end
                  end,
                  descr_toggle),
        -- Move client to tag.
        awful.key({ modkey, "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:move_to_tag(tag)
                          end
                     end
                  end,
                  descr_move),
        -- Toggle tag on focused client.
        awful.key({ modkey, "Control", "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:toggle_tag(tag)
                          end
                      end
                  end,
                  descr_toggle_focus)
    )
end

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c) client.focus = c; c:raise() end),
    awful.button({ modkey }, 1, awful.mouse.client.move),
    awful.button({ modkey }, 3, awful.mouse.client.resize))

-- Set keys
root.keys(globalkeys)
-- }}}

-- {{{ Rules
-- Rules to apply to new clients (through the "manage" signal).
awful.rules.rules = {
    -- All clients will match this rule.
    { rule = { },
      properties = { border_width = beautiful.border_width,
                     border_color = beautiful.border_normal,
                     focus = awful.client.focus.filter,
                     raise = true,
                     keys = clientkeys,
                     buttons = clientbuttons,
                     screen = awful.screen.preferred,
                     placement = awful.placement.no_overlap+awful.placement.no_offscreen,
                     size_hints_honor = false
     }
    },

    -- Titlebars
    { rule_any = { type = { "dialog", "normal" } },
      properties = { titlebars_enabled = false } },
    --   properties = { titlebars_enabled = true } },

    -- Set Firefox to always map on the first tag on screen 1.
    { rule = { class = "Firefox" },
      properties = { screen = 1, tag = awful.util.tagnames[1] } },

    { rule = { class = "Gimp", role = "gimp-image-window" },
          properties = { maximized = true } },

    { rule = { class = "chromium" },
      properties = { titlebars_enabled = true } },
}
-- }}}

-- {{{ Signals
-- Signal function to execute when a new client appears.
client.connect_signal("manage", function (c)
    -- Place the side terminals
    local geo = side_terminal_geometry[c.class]
    if geo then
        c.floating = true
        c:geometry(geo)
    end

    -- Set the windows at the slave,
    -- i.e. put it at the end of others instead of setting it master.
    -- if not awesome.startup then awful.client.setslave(c) end

    if awesome.startup and
      not c.size_hints.user_position
      and not c.size_hints.program_position then
        -- Prevent clients from being unreachable after screen count changes.
        awful.placement.no_offscreen(c)
    end
end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
    -- Custom
    if beautiful.titlebar_fun then
        beautiful.titlebar_fun(c)
        return
    end

    -- Default
    -- buttons for the titlebar
    local buttons = gears.table.join(
        awful.button({ }, 1, function()
            client.focus = c
            c:raise()
            awful.mouse.client.move(c)
        end),
        awful.button({ }, 3, function()
            client.focus = c
            c:raise()
            awful.mouse.client.resize(c)
        end)
    )

    awful.titlebar(c, {size = 16}) : setup {
        { -- Left
            awful.titlebar.widget.iconwidget(c),
            buttons = buttons,
            layout  = wibox.layout.fixed.horizontal
        },
        { -- Middle
            { -- Title
                align  = "center",
                widget = awful.titlebar.widget.titlewidget(c)
            },
            buttons = buttons,
            layout  = wibox.layout.flex.horizontal
        },
        { -- Right
            awful.titlebar.widget.floatingbutton (c),
            awful.titlebar.widget.maximizedbutton(c),
            awful.titlebar.widget.stickybutton   (c),
            awful.titlebar.widget.ontopbutton    (c),
            awful.titlebar.widget.closebutton    (c),
            layout = wibox.layout.fixed.horizontal()
        },
        layout = wibox.layout.align.horizontal
    }
end)

-- Enable sloppy focus, so that focus follows mouse.
client.connect_signal("mouse::enter", function(c)
    if awful.layout.get(c.screen) ~= awful.layout.suit.magnifier
        and awful.client.focus.filter(c) then
        client.focus = c
    end
end)

-- No border for maximized clients
client.connect_signal("focus",
    function(c)
        if c.maximized then -- no borders if only 1 client visible
            c.border_width = 0
        elseif #awful.screen.focused().clients > 1 then
            c.border_width = beautiful.border_width
            c.border_color = beautiful.border_focus
        end
    end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)
-- }}}

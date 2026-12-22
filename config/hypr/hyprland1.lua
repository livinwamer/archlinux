-- =============================================================================
--  HYPRLAND CONFIGURATION
--  Author : livinwamer
--  Notes  : Reload with `SUPER + SHIFT + R` or `hyprctl reload`
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Constants & Default Applications
-- -----------------------------------------------------------------------------
local APPS = {
    terminal = "kitty",
    files    = "nautilus",
    launcher = "rofi -show drun",
    browser  = "google-chrome-stable",
    monitor  = "resources",
    audio    = "pavucontrol",
    bt       = "blueman-manager",
    network  = "nm-connection-editor",
}

local WALLPAPER = "/home/livinwamer/Pictures/sasuke.jpg"
local SCREENSHOT_DIR = "~/Pictures/Screenshots"

-- -----------------------------------------------------------------------------
-- 2. Display & Environment
-- -----------------------------------------------------------------------------
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@74.97",
    position = "0x0",
    scale    = 1.0,
    bitdepth = 8,
})

local ENV_VARS = {
    XDG_CURRENT_DESKTOP                 = "Hyprland",
    XDG_SESSION_TYPE                    = "wayland",
    GDK_BACKEND                         = "wayland,x11,*",
    QT_QPA_PLATFORMTHEME                = "qt6ct",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
    ELECTRON_OZONE_PLATFORM_HINT        = "auto",
    XCURSOR_THEME                       = "Adwaita",
    XCURSOR_SIZE                        = "24",
}

for key, value in pairs(ENV_VARS) do
    hl.env(key, value)
end

-- -----------------------------------------------------------------------------
-- 3. Core Settings (Layout, Visuals, Input)
-- -----------------------------------------------------------------------------
hl.config({
    general = {
        gaps_in          = 0,
        gaps_out         = 0,
        border_size      = 0,
        resize_on_border = true,
        allow_tearing    = true,
        layout           = "dwindle",
        snap             = { enabled = true },
    },

    dwindle = {
        preserve_split = true,
    },

    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 0.95,
        shadow           = { enabled = true },
        blur = {
            enabled           = true,
            size              = 4,
            passes            = 2,
            new_optimizations = true,
            ignore_opacity    = true,
            special           = true,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        vrr                      = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        middle_click_paste       = false,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    input = {
        kb_layout          = "us",
        numlock_by_default = true,
        repeat_delay       = 250,
        repeat_rate        = 35,
        accel_profile      = "flat",
        scroll_method      = "on_button_down",
        follow_mouse       = 1,
        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor        = 0.5,
        },
    },
})

-- -----------------------------------------------------------------------------
-- 4. Animations & Curves (Material 3)
-- -----------------------------------------------------------------------------
hl.curve("m3_emphasized", { type = "bezier", points = { { 0.2, 0.0 },  { 0.0, 1.0 }  } })
hl.curve("m3_decelerate", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1.0 }  } })
hl.curve("m3_accelerate", { type = "bezier", points = { { 0.3, 0.0 },  { 0.8, 0.15 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 3.0, bezier = "m3_decelerate", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2.5, bezier = "m3_accelerate", style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.0, bezier = "m3_emphasized", style = "slide"     })
hl.animation({ leaf = "fade",        enabled = true, speed = 2.0, bezier = "m3_decelerate"                      })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3.5, bezier = "m3_emphasized", style = "slide"     })

-- -----------------------------------------------------------------------------
-- 5. Autostart Services
-- -----------------------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal'")
    hl.exec_cmd(string.format("sh -c 'awww-daemon & until awww query >/dev/null 2>&1; do sleep 0.2; done; awww img %s'", WALLPAPER))
    hl.exec_cmd("dunst")
    hl.exec_cmd("waybar")
    hl.exec_cmd("sh -c 'pgrep -x hypr-rdp >/dev/null || hypr-rdp'")
end)

-- -----------------------------------------------------------------------------
-- 6. Window Rules
-- -----------------------------------------------------------------------------
local FLOATING_UTILITIES = {
    "pavucontrol",
    "org.pulseaudio.pavucontrol",
    "blueman-manager",
    "Blueman-manager",
    "nm-connection-editor",
}

for _, cls in ipairs(FLOATING_UTILITIES) do
    hl.window_rule({
        match  = { class = cls },
        float  = true,
        center = true,
        size   = "800 600",
    })
end

-- Keep browsers and media players at full opacity
for _, cls in ipairs({ "google-chrome", "mpv" }) do
    hl.window_rule({
        match   = { class = cls },
        opacity = "1.0 1.0",
    })
end

-- Prevent idle/locking while watching fullscreen content
hl.window_rule({
    match        = { fullscreen = true },
    idle_inhibit = "focus",
})

-- Allow immediate tearing in games for lower input latency
for _, cls in ipairs({ "^steam_app_.*$", "gamescope" }) do
    hl.window_rule({
        match     = { class = cls },
        immediate = true,
    })
end

-- -----------------------------------------------------------------------------
-- 7. Helpers (Notifications & Audio)
-- -----------------------------------------------------------------------------
local function notify_cmd(tag, val, msg)
    local value_hint = val and ("-h int:value:" .. val) or ""
    return string.format(
        "notify-send -e -u low -h string:x-canonical-private-synchronous:%s %s '%s'",
        tag, value_hint, msg
    )
end

local function volume_cmd(action)
    return hl.dsp.exec_cmd(string.format(
        [[sh -c '%s && out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@); pct=$(awk "{print int(\$2*100)}" <<<"$out"); case "$out" in *MUTED*) msg="Audio Muted"; val=0;; *) msg="Volume: ${pct}%%"; val=$pct;; esac; notify-send -e -u low -h string:x-canonical-private-synchronous:vol -h int:value:$val "$msg"']],
        action
    ))
end

-- -----------------------------------------------------------------------------
-- 8. Keybindings
-- -----------------------------------------------------------------------------

-- Applications & Bar
hl.bind("SUPER + Return",        hl.dsp.exec_cmd(APPS.terminal))
hl.bind("SUPER + W",             hl.dsp.exec_cmd(APPS.browser))
hl.bind("SUPER + E",             hl.dsp.exec_cmd(APPS.files))
hl.bind("SUPER + R",             hl.dsp.exec_cmd(APPS.launcher))
hl.bind("SUPER + T",             hl.dsp.exec_cmd("pkill -x waybar || waybar"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(APPS.monitor))
hl.bind("SUPER + V",             hl.dsp.exec_cmd(APPS.audio))
hl.bind("SUPER + B",             hl.dsp.exec_cmd(APPS.bt))
hl.bind("SUPER + N",             hl.dsp.exec_cmd(APPS.network))
hl.bind("SUPER + L",             hl.dsp.exec_cmd("hyprlock"))

-- Window Management
hl.bind("SUPER + Q",         hl.dsp.window.close())
hl.bind("SUPER + G",         hl.dsp.window.float())
hl.bind("SUPER + F",         hl.dsp.window.fullscreen())
hl.bind("ALT + Tab",         hl.dsp.window.cycle_next())
hl.bind("SUPER + mouse:272", hl.dsp.window.drag())
hl.bind("SUPER + mouse:273", hl.dsp.window.resize())

-- Session, Reload & Power
hl.bind("SUPER + SHIFT + R",        hl.dsp.exec_cmd("sh -c 'hyprctl reload && notify-send -e -t 1500 Hyprland \"Config reloaded\"'"))
hl.bind("SUPER + CTRL + SHIFT + P", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind("SUPER + CTRL + SHIFT + O", hl.dsp.exec_cmd("systemctl reboot"))
hl.bind("CTRL + SHIFT + L",         hl.dsp.exit())

-- Workspaces (1-10)
for i = 1, 10 do
    local key = (i == 10) and "0" or tostring(i)
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("ALT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

-- Workspace Cycling & Directional Focus
hl.bind("SUPER + Tab",        hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

for key, dir in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
    hl.bind("ALT + " .. key, hl.dsp.focus({ direction = dir }))
end

-- Screenshots
hl.bind("SUPER + Print", hl.dsp.exec_cmd("HYPRSHOT_DIR=" .. SCREENSHOT_DIR .. " hyprshot -m output -s"))
hl.bind("ALT + Print",   hl.dsp.exec_cmd("HYPRSHOT_DIR=" .. SCREENSHOT_DIR .. " hyprshot -m window -s"))
hl.bind("SUPER + A",     hl.dsp.exec_cmd("hyprshot -m region --clipboard-only -s"))

-- Brightness (DDC/CI)
for key, val in pairs({ minus = 0, equal = 50, BackSpace = 100 }) do
    hl.bind("ALT + " .. key, hl.dsp.exec_cmd(
        string.format("sh -c 'ddcutil setvcp 10 %d && %s'", val, notify_cmd("brightness", val, "Brightness: " .. val .. "%"))
    ))
end

-- Media & Volume
for key, action in pairs({ Play = "play-pause", Next = "next", Prev = "previous" }) do
    hl.bind("XF86Audio" .. key, hl.dsp.exec_cmd("playerctl " .. action))
end

local vol_up = volume_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+")
local vol_dn = volume_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")

hl.bind("XF86AudioRaiseVolume", vol_up, { repeating = true })
hl.bind("XF86AudioLowerVolume", vol_dn, { repeating = true })
hl.bind("CTRL + Up",            vol_up, { repeating = true })
hl.bind("CTRL + Down",          vol_dn, { repeating = true })
hl.bind("XF86AudioMute",        volume_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))

-- Audio Output Switcher
hl.bind("ALT + grave", hl.dsp.exec_cmd([[sh -c '
    cur=$(pactl get-default-sink)
    read -r name desc < <(pactl -f json list sinks | jq -r --arg c "$cur" "((map(.name) | index(\$c)) + 1) % length as \$i | .[\$i] | \"\(.name) \(.description)\"")
    [ -n "$name" ] && pactl set-default-sink "$name" && notify-send -e -t 2000 -r 9999 "Audio Output" "$desc"
']]))

-- -----------------------------------------------------------------------------
-- 9. Gestures
-- -----------------------------------------------------------------------------
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "pinchin",    action = "float" })
hl.gesture({ fingers = 3, direction = "pinchout",   action = "float" })

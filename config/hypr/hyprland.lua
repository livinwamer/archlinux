local terminal = "kitty"
local fileManager = "nautilus"
local menu = "rofi -show drun"

-- ============================================================
-- MONITOR
-- ============================================================

hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@74.97",
    position = "0x0",
    scale = 1.0,
    bitdepth = 10,
})

-- ============================================================
-- ENVIRONMENT VARIABLES
-- ============================================================

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")

-- ============================================================
-- LOOK AND FEEL
-- ============================================================

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
        col = {
            active_border = "rgba(000000ff)",
            inactive_border = "rgba(000000ff)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",

        snap = {
            enabled = true,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    group = {
        col = {
            border_active = "rgba(000000ff)",
            border_inactive = "rgba(000000ff)",
            border_locked_active = "rgba(000000ff)",
            border_locked_inactive = "rgba(000000ff)",
        },
    },

    decoration = {
        rounding = 0,
        shadow = {
            enabled = true,
        },
        active_opacity = 1.0,
        inactive_opacity = 0.95,
        fullscreen_opacity = 1.0,

        blur = {
            enabled = true,
            size = 1,
            passes = 3,
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,
            special = true,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        vrr = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        anr_missed_pings = 5,
        allow_session_lock_restore = true,
        middle_click_paste = false,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    input = {
        kb_layout = "us",
        numlock_by_default = true,
        repeat_delay = 250,
        repeat_rate = 35,
        accel_profile = "flat",
        scroll_method = "on_button_down",

        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor = 0.5,
        },

        special_fallthrough = true,
        follow_mouse = 1,
    },
})

-- ============================================================
-- ANIMATIONS
-- ============================================================

hl.curve("m3_emphasized", {
    type = "bezier",
    points = {
        { 0.2, 0.0 },
        { 0.0, 1.0 },
    },
})

hl.curve("m3_decelerate", {
    type = "bezier",
    points = {
        { 0.05, 0.7 },
        { 0.1, 1.0 },
    },
})

hl.curve("m3_accelerate", {
    type = "bezier",
    points = {
        { 0.3, 0.0 },
        { 0.8, 0.15 },
    },
})

hl.curve("liner", {
    type = "bezier",
    points = {
        { 1.0, 1.0 },
        { 1.0, 1.0 },
    },
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 3,
    bezier = "m3_decelerate",
    style = "popin 80%",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 3,
    bezier = "m3_decelerate",
    style = "popin 80%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 2.5,
    bezier = "m3_accelerate",
    style = "popin 85%",
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 3,
    bezier = "m3_emphasized",
    style = "slide",
})

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 1,
    bezier = "liner",
})

hl.animation({
    leaf = "borderangle",
    enabled = true,
    speed = 15,
    bezier = "liner",
    once = true,
})

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 2,
    bezier = "m3_decelerate",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 3.5,
    bezier = "m3_emphasized",
    style = "slide",
})

-- ============================================================
-- AUTOSTART / SERVICES
-- ============================================================

hl.on("hyprland.start", function()
    -- Update environment variables for systemd/dbus
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Restart portals in correct sequence to prevent black screen in OBS
    hl.exec_cmd("systemctl --user stop xdg-desktop-portal xdg-desktop-portal-hyprland")
    hl.exec_cmd("systemctl --user start xdg-desktop-portal-hyprland")
    hl.exec_cmd("systemctl --user start xdg-desktop-portal")

    -- Your existing autostart apps
    hl.exec_cmd("systemctl --user enable --now hyprpolkitagent.service")
    hl.exec_cmd("quickshell")
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("dunst")
end)

-- ============================================================
-- BRIGHTNESS
-- ============================================================

-- Brightness: 0%
hl.bind("ALT + minus", function()
    hl.exec_cmd(
        [[notify-send -e -u low -h string:x-canonical-private-synchronous:brightness_notif -h int:value:0 "🔆 Brightness: 0%" && ddcutil setvcp 10 0]]
    )
end)

-- Brightness: 50%
hl.bind("ALT + equal", function()
    hl.exec_cmd(
        [[notify-send -e -u low -h string:x-canonical-private-synchronous:brightness_notif -h int:value:50 "🔆 Brightness: 50%" && ddcutil setvcp 10 50]]
    )
end)

-- Brightness: 100%
hl.bind("ALT + BackSpace", function()
    hl.exec_cmd(
        [[notify-send -e -u low -h string:x-canonical-private-synchronous:brightness_notif -h int:value:100 "🔆 Brightness: 100%" && ddcutil setvcp 10 100]]
    )
end)

-- ============================================================
-- SCREENSHOTS
-- ============================================================

hl.bind("ALT + Print", hl.dsp.exec_cmd(
    'HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m window -s'
))

hl.bind("SHIFT + Print", hl.dsp.exec_cmd(
    'HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m region -s'
))

hl.bind("SUPER + Print", hl.dsp.exec_cmd(
    'HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m output -s'
))

hl.bind("SUPER + A", hl.dsp.exec_cmd(
    'hyprshot -m region --clipboard-only -s'
))

-- ============================================================
-- KEYBINDS
-- ============================================================

hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + W", hl.dsp.exec_cmd("google-chrome-stable"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + R", hl.dsp.exec_cmd(menu))
hl.bind("SUPER + T", hl.dsp.exec_cmd("pkill -x quickshell || quickshell"))
hl.bind("SUPER + M", hl.dsp.exec_cmd(
    "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"
))

hl.bind("SUPER + G", hl.dsp.window.float())
hl.bind("SUPER + V", hl.dsp.window.pseudo())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())

hl.bind("ALT + Tab", hl.dsp.window.cycle_next())

hl.bind("CTRL + SHIFT + P", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind("CTRL + SHIFT + O", hl.dsp.exec_cmd("systemctl reboot"))
hl.bind("CTRL + SHIFT + L", hl.dsp.exit())

hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("resources"))
hl.bind("SUPER + Y", hl.dsp.exec_cmd("waypaper --random"))

-- Mouse window movement / resizing
hl.bind("SUPER + mouse:272", hl.dsp.window.drag())
hl.bind("SUPER + mouse:273", hl.dsp.window.resize())

-- ============================================================
-- WORKSPACES
-- ============================================================

for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
end

hl.bind("SUPER + 0", hl.dsp.focus({ workspace = 10 }))
hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- ============================================================
-- MOVE WINDOWS TO WORKSPACES
-- ============================================================

for i = 1, 9 do
    hl.bind("ALT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind("ALT + 0", hl.dsp.window.move({ workspace = 10 }))

hl.bind("ALT + Left", hl.dsp.focus({ direction = "l" }))
hl.bind("ALT + Right", hl.dsp.focus({ direction = "r" }))
hl.bind("ALT + Up", hl.dsp.focus({ direction = "u" }))
hl.bind("ALT + Down", hl.dsp.focus({ direction = "d" }))

-- ============================================================
-- AUDIO
-- ============================================================

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"))

hl.bind("CTRL + Up", hl.dsp.exec_cmd(
    "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}' | xargs -I[] notify-send -e -u low -h string:x-canonical-private-synchronous:volume_notif -h int:value:[] \"🔊 Volume: []%\""
), { repeating = true })

hl.bind("CTRL + Down", hl.dsp.exec_cmd(
    "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%- && wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}' | xargs -I[] notify-send -e -u low -h string:x-canonical-private-synchronous:volume_notif -h int:value:[] \"🔉 Volume: []%\""
), { repeating = true })

hl.bind("ALT + grave", function()
    hl.exec_cmd([[
        current="$(pactl get-default-sink)"

        next_sink="$(
            pactl list short sinks |
            awk -v current="$current" '
                {
                    sinks[NR] = $2
                }
                END {
                    for (i = 1; i <= NR; i++) {
                        if (sinks[i] == current) {
                            next_idx = (i % NR) + 1
                            print sinks[next_idx]
                            exit
                        }
                    }
                }
            '
        )"

        pactl set-default-sink "$next_sink"

        description="$(
            pactl --format=json list sinks |
            jq -r --arg sink "$next_sink" '
                .[] |
                select(.name == $sink) |
                .description
            '
        )"

        notify-send \
            -h boolean:transient:true \
            -r 9999 \
            -t 2000 \
            "Audio Output Switched" \
            "$description"
    ]])
end)

-- ============================================================
-- GESTURES
-- ============================================================

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.gesture({
    fingers = 3,
    direction = "pinchin",
    action = "float",
})

hl.gesture({
    fingers = 3,
    direction = "pinchout",
    action = "float",
})

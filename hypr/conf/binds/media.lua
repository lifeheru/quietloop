-- binds/media.lua  -  volume, brightness, playback.
-- The letter-key binds are the real keymap (same on a 60% and on the laptop).
-- The XF86 keys are silent aliases for keyboards that have them.

local mod = require("conf.binds.init").mod

-- locked = also works on the lock screen, repeating = keeps firing while held
local hold = { locked = true, repeating = true }
local once = { locked = true }

local vol_up      = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"   -- -l 1 caps at 100%
local vol_down    = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
local vol_mute    = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
local mic_mute    = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"

-- -e4 = finer steps at low brightness, -n2 = never go fully black
local bright_up   = "brightnessctl -e4 -n2 set 5%+"
local bright_down = "brightnessctl -e4 -n2 set 5%-"

local next_track  = "playerctl next"
local prev_track  = "playerctl previous"
local play_pause  = "playerctl play-pause"

-- Letter keys
hl.bind(mod .. " + bracketright", hl.dsp.exec_cmd(vol_up),   hold)
hl.bind(mod .. " + bracketleft",  hl.dsp.exec_cmd(vol_down), hold)
hl.bind(mod .. " + backslash",    hl.dsp.exec_cmd(vol_mute), once)

hl.bind(mod .. " + SHIFT + bracketright", hl.dsp.exec_cmd(bright_up),   hold)
hl.bind(mod .. " + SHIFT + bracketleft",  hl.dsp.exec_cmd(bright_down), hold)

hl.bind(mod .. " + ALT + bracketright", hl.dsp.exec_cmd(next_track), once)
hl.bind(mod .. " + ALT + bracketleft",  hl.dsp.exec_cmd(prev_track), once)
hl.bind(mod .. " + ALT + backslash",    hl.dsp.exec_cmd(play_pause), once)

-- Hardware keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(vol_up),      hold)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(vol_down),    hold)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(vol_mute),    once)
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd(mic_mute),    once)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(bright_up),   hold)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(bright_down), hold)
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd(next_track),  once)
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd(prev_track),  once)
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd(play_pause),  once)
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd(play_pause),  once)

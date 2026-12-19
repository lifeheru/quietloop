.pragma library

// Colour schemes. Add one here and it shows up in the picker (Super + Shift + W).
// bg = island surface, fg = text, muted = secondary text, accent = highlights,
// accentFg = text/icons drawn on top of the accent, swatches = the six preview dots.

var order = ["anime", "ariadne", "catppuccin", "everblush", "everforest", "gruvbox"];

var all = {
    anime: {
        bg: "#000000", fg: "#f5f7ff", muted: "#8b93a7", accent: "#86a4f5", accentFg: "#0a0d18",
        swatches: ["#f4768f", "#a9d86e", "#e8a96c", "#7fa2f5", "#b48cf2", "#86e0c8"]
    },
    ariadne: {
        bg: "#050a0a", fg: "#e8f5f0", muted: "#7f9a93", accent: "#3ddc97", accentFg: "#04120c",
        swatches: ["#f4768f", "#3ddc97", "#e8c46c", "#6cb4f5", "#b48cf2", "#86e0d8"]
    },
    catppuccin: {
        bg: "#11111b", fg: "#cdd6f4", muted: "#7f849c", accent: "#89b4fa", accentFg: "#11111b",
        swatches: ["#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#cba6f7", "#94e2d5"]
    },
    everblush: {
        bg: "#0f1416", fg: "#dadada", muted: "#8a9496", accent: "#67b0e8", accentFg: "#0f1416",
        swatches: ["#e57474", "#8ccf7e", "#e5c76b", "#67b0e8", "#c47fd5", "#6cbfbf"]
    },
    everforest: {
        bg: "#1e2326", fg: "#d3c6aa", muted: "#859289", accent: "#a7c080", accentFg: "#1e2326",
        swatches: ["#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6", "#83c092"]
    },
    gruvbox: {
        bg: "#1d2021", fg: "#ebdbb2", muted: "#928374", accent: "#fabd2f", accentFg: "#1d2021",
        swatches: ["#fb4934", "#b8bb26", "#fabd2f", "#83a598", "#d3869b", "#8ec07c"]
    }
};

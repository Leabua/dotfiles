-- auto-close + auto-rename html/jsx/svelte tags (all on by default).
-- Loads before the buffer is read: it attaches on FileType, so a later
-- event (e.g. InsertEnter) would skip the file you already have open.
return {
	"windwp/nvim-ts-autotag",
	event = { "BufReadPre", "BufNewFile" },
	opts = {},
}

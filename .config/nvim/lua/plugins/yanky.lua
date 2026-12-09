return {
    "gbprod/yanky.nvim",
    -- Load at startup so yank history is captured from the first yank and
    -- Snacks.picker.yanky is always registered (e.g. for sidekick's <m-y>).
    event = "VeryLazy",
    dependencies = {
        { "folke/snacks.nvim" }
    },
    opts = {
        ring = { storage = "shada"  },
    },
    keys = {
        {
            "<leader>p",
            function()
                Snacks.picker.yanky()
            end,
            mode = { "n", "x" },
            desc = "Open Yank History",
        },
        { "y",     "<Plug>(YankyYank)",        mode = { "n", "x" }, desc = "Yank text" },
        { "p",     "<Plug>(YankyPutAfter)",    mode = { "n", "x" }, desc = "Put yanked text after cursor" },
        { "P",     "<Plug>(YankyPutBefore)",   mode = { "n", "x" }, desc = "Put yanked text before cursor" },
        { "gp",    "<Plug>(YankyGPutAfter)",   mode = { "n", "x" }, desc = "Put yanked text after cursor and leave cursor after" },
        { "gP",    "<Plug>(YankyGPutBefore)",  mode = { "n", "x" }, desc = "Put yanked text before cursor and leave cursor after" },
        { "<m-b>", "<Plug>(YankyPreviousEntry)",                    desc = "Select previous entry through yank history" },
        { "<m-n>", "<Plug>(YankyNextEntry)",                        desc = "Select next entry through yank history" },
        { "]p",    "<Plug>(YankyPutIndentAfterLinewise)",           desc = "Put indented after cursor (linewise)" },
        { "[p",    "<Plug>(YankyPutIndentBeforeLinewise)",          desc = "Put indented before cursor (linewise)" },
        { "]P",    "<Plug>(YankyPutIndentAfterLinewise)",           desc = "Put indented after cursor (linewise)" },
        { "[P",    "<Plug>(YankyPutIndentBeforeLinewise)",          desc = "Put indented before cursor (linewise)" },
        { ">p",    "<Plug>(YankyPutIndentAfterShiftRight)",         desc = "Put and indent right" },
        { "<p",    "<Plug>(YankyPutIndentAfterShiftLeft)",          desc = "Put and indent left" },
        { ">P",    "<Plug>(YankyPutIndentBeforeShiftRight)",        desc = "Put before and indent right" },
        { "<P",    "<Plug>(YankyPutIndentBeforeShiftLeft)",         desc = "Put before and indent left" },
        { "=p",    "<Plug>(YankyPutAfterFilter)",                   desc = "Put after applying a filter" },
        { "=P",    "<Plug>(YankyPutBeforeFilter)",                  desc = "Put before applying a filter" },
    },
}

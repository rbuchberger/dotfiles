return {
	{
		"NeogitOrg/neogit",
		dependencies = {
			"nvim-lua/plenary.nvim", -- required
			"sindrets/diffview.nvim", -- optional - Diff integration

			-- Only one of these is needed.
			"nvim-telescope/telescope.nvim", -- optional
		},

		keys = {
			{ "<leader>gs", "<cmd>Neogit<cr>", desc = "NeoGit" },
		},

		opts = {
			disable_insert_on_commit = true,
		},
	},

	-- {
	-- 	"sindrets/diffview.nvim",
	-- 	opts = {},
	-- 	lazy = false,
	-- 	keys = {
	-- 		{ "<leader>gx", "<cmd>DiffviewClose<cr>", desc = "DiffView close" },
	-- 		{ "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "DiffView open" },
	-- 		{ "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "DiffView file history - current file" },
	-- 		{ "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "DiffView file history - branch" },
	-- 	},
	-- },

	{
		"lewis6991/gitsigns.nvim",
		event = "VeryLazy",
		opts = {
			on_attach = function(bufnr)
				local gitsigns = require("gitsigns")

				local function map(mode, l, r, opts)
					opts = opts or {}
					opts.buffer = bufnr
					vim.keymap.set(mode, l, r, opts)
				end

				-- Navigation
				map("n", "]c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						gitsigns.nav_hunk("next")
					end
				end)

				map("n", "[c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						gitsigns.nav_hunk("prev")
					end
				end)

				-- Actions
				map("n", "<leader>hs", gitsigns.stage_hunk)
				map("n", "<leader>hr", gitsigns.reset_hunk)
				map("v", "<leader>hs", function()
					gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end)
				map("v", "<leader>hr", function()
					gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end)
				map("n", "<leader>hS", gitsigns.stage_buffer)
				map("n", "<leader>hu", gitsigns.undo_stage_hunk)
				map("n", "<leader>hR", gitsigns.reset_buffer)
				map("n", "<leader>hp", gitsigns.preview_hunk)
				map("n", "<leader>hb", function()
					gitsigns.blame_line({ full = true })
				end)
				map("n", "<leader>hd", gitsigns.diffthis)
				map("n", "<leader>hD", function()
					gitsigns.diffthis("~")
				end)
				map("n", "<leader>htd", gitsigns.toggle_deleted)
				map("n", "<leader>hq", function()
					gitsigns.setqflist("all")
				end)

				-- Text object
				map({ "o", "x" }, "ih", "<Cmd><C-U>Gitsigns select_hunk<CR>")
			end,
		},
	},

	{
		"pwntester/octo.nvim",
		cmd = "Octo",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		keys = {
			{ "<leader>op", "<cmd>Octo pr list<cr>", desc = "Octo: list PRs" },
			{ "<leader>os", "<cmd>Octo search is:pr is:open review-requested:@me<cr>", desc = "Octo: PRs awaiting my review" },
			{ "<leader>or", "<cmd>Octo review<cr>", desc = "Octo: start/resume review" },
			{ "<leader>oS", "<cmd>Octo review submit<cr>", desc = "Octo: submit review" },
			{ "<leader>oc", "<cmd>Octo review close<cr>", desc = "Octo: close review window" },
		},
		opts = function()
			-- Octo resolves mapping actions by name from this table, so a custom one can be added.
			require("octo.mappings").mark_viewed_and_advance = function()
				local layout = require("octo.reviews").get_current_layout()
				if not layout then
					return
				end
				local file = layout.file_panel:get_file_at_cursor()
				local was_viewed = file.viewed_state == "VIEWED"
				file:toggle_viewed()
				if not was_viewed then
					layout:select_next_unviewed_file()
				end
			end

			-- Buffer maps live under <leader>o, steering clear of the global <leader>o{p,s,r,S,c}
			-- above so those don't wait on timeoutlen. Ctrl-key maps moved off redo/scroll.
			local comments = {
				add_comment = { lhs = "<leader>oma" },
				add_reply = { lhs = "<leader>omr" },
				delete_comment = { lhs = "<leader>omd" },
				comment_edits = { lhs = "<leader>ome" },
				reference_in_new_issue = { lhs = "<leader>omi" },
			}
			local reactions = {
				react_hooray = { lhs = "<leader>oep" },
				react_heart = { lhs = "<leader>oeh" },
				react_eyes = { lhs = "<leader>oee" },
				react_thumbs_up = { lhs = "<leader>oe+" },
				react_thumbs_down = { lhs = "<leader>oe-" },
				react_rocket = { lhs = "<leader>oer" },
				react_laugh = { lhs = "<leader>oel" },
				react_confused = { lhs = "<leader>oec" },
			}
			local threads = {
				resolve_thread = { lhs = "<leader>otr" },
				unresolve_thread = { lhs = "<leader>otu" },
			}
			local issue_actions = {
				close_issue = { lhs = "<leader>oic" },
				reopen_issue = { lhs = "<leader>oio" },
				list_issues = { lhs = "<leader>oil" },
				goto_issue = { lhs = "<leader>ogi" },
				add_assignee = { lhs = "<leader>oaa" },
				remove_assignee = { lhs = "<leader>oad" },
				create_label = { lhs = "<leader>olc" },
				add_label = { lhs = "<leader>ola" },
				remove_label = { lhs = "<leader>old" },
				reload = { lhs = "<leader>oR" },
			}
			local browser = {
				open_in_browser = { lhs = "<leader>oo" },
				copy_url = { lhs = "<leader>oy" },
			}
			local file_navigation = {
				focus_files = { lhs = "<leader>of" },
				toggle_files = { lhs = "<leader>ob" },
				toggle_viewed = { lhs = "" },
				mark_viewed_and_advance = { lhs = "<leader>ovv", desc = "toggle viewed, then next unviewed file" },
				review_commits = { lhs = "<leader>oC" },
				copy_sha = { lhs = "<leader>oY" },
				submit_review = { lhs = "<leader>ovs" },
				discard_review = { lhs = "<leader>ovd" },
			}
			local extend = function(...)
				return vim.tbl_extend("error", ...)
			end

			return {
				picker = "telescope",
				enable_builtin = true,
				mappings = {
					discussion = extend(comments, reactions, browser, {
						add_label = { lhs = "<leader>ola" },
						remove_label = { lhs = "<leader>old" },
					}),
					issue = extend(comments, reactions, browser, issue_actions),
					pull_request = extend(comments, reactions, browser, issue_actions, threads, {
						checkout_pr = { lhs = "<leader>oPo" },
						merge_pr = { lhs = "<leader>oPm" },
						squash_and_merge_pr = { lhs = "<leader>oPsm" },
						rebase_and_merge_pr = { lhs = "<leader>oPrm" },
						merge_pr_stack = { lhs = "<leader>oPk" },
						merge_pr_queue = { lhs = "<leader>oPq" },
						squash_and_merge_queue = { lhs = "<leader>oPsq" },
						rebase_and_merge_queue = { lhs = "<leader>oPrq" },
						list_commits = { lhs = "<leader>oPc" },
						list_changed_files = { lhs = "<leader>oPf" },
						show_pr_diff = { lhs = "<leader>oPd" },
						add_reviewer = { lhs = "<leader>ova" },
						remove_reviewer = { lhs = "<leader>ovd" },
						approve_pr = { lhs = "<leader>ovA" },
						review = { lhs = "<leader>ove" },
						review_start = { lhs = "<leader>ovs" },
						review_resume = { lhs = "<leader>ovr" },
						copy_sha = { lhs = "<leader>oY" },
						goto_check = { lhs = "<leader>okg" },
						toggle_checks = { lhs = "<leader>okt" },
					}),
					review_thread = extend(comments, reactions, threads, {
						goto_issue = { lhs = "<leader>ogi" },
						add_suggestion = { lhs = "<leader>oms" },
					}),
					review_diff = extend(file_navigation, {
						add_review_comment = { lhs = "<leader>oma" },
						add_review_suggestion = { lhs = "<leader>oms" },
					}),
					file_panel = file_navigation,
					notification = {
						read = { lhs = "<leader>onr" },
						done = { lhs = "<leader>ond" },
						unsubscribe = { lhs = "<leader>onu" },
					},
					repo = extend(browser, {
						create_issue = { lhs = "<leader>oin" },
						create_discussion = { lhs = "<leader>odn" },
						contributing_guidelines = { lhs = "<leader>ogg" },
					}),
					release = { open_in_browser = { lhs = "<leader>oo" } },
				},
			}
		end,
	},
}

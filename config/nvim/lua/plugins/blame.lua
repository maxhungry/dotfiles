local lines = {}
local max_idx = 0
local color_pending = false
local ns = vim.api.nvim_create_namespace("blame_age_bg")

-- Hue 0 is red, hue 120 is green. Ratio 0 is the oldest commit in the file.
local function heat_hex(ratio, s, l)
  local h = (120 * ratio) / 360
  local function channel(n)
    local k = (n + h * 12) % 12
    local a = s * math.min(l, 1 - l)
    local c = l - a * math.max(-1, math.min(k - 3, 9 - k, 1))
    return math.floor(c * 255 + 0.5)
  end
  return string.format("#%02x%02x%02x", channel(0), channel(8), channel(4))
end

-- Pale on a light background, deep on a dark one, so the normal text color still reads.
local function heat_bg(ratio)
  if vim.o.background == "light" then
    return heat_hex(ratio, 0.45, 0.90)
  end
  return heat_hex(ratio, 0.40, 0.22)
end

local function find_blame_buf()
  local best
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "blame" and vim.api.nvim_buf_line_count(buf) >= max_idx then
      if not best or buf > best then
        best = buf
      end
    end
  end
  return best
end

local function apply_age_colors()
  local oldest, newest
  for i = 1, max_idx do
    local entry = lines[i]
    if type(entry) == "table" then
      oldest = oldest and math.min(oldest, entry.time) or entry.time
      newest = newest and math.max(newest, entry.time) or entry.time
    end
  end
  if not oldest then
    lines, max_idx = {}, 0
    return true
  end

  local buf = find_blame_buf()
  if not buf then
    return false
  end

  local span = newest - oldest
  local groups = {}
  local function group_for(entry)
    local group = groups[entry.hash]
    if not group then
      local ratio = span > 0 and (entry.time - oldest) / span or 1
      group = "BlameAge" .. entry.hash
      vim.api.nvim_set_hl(0, group, { bg = heat_bg(ratio) })
      groups[entry.hash] = group
    end
    return group
  end

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local carried
  for i = 1, vim.api.nvim_buf_line_count(buf) do
    local entry = lines[i]
    if entry == false then
      carried = nil
    elseif type(entry) == "table" then
      carried = entry
    end
    if carried then
      vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, {
        line_hl_group = group_for(carried),
      })
    end
  end

  lines, max_idx = {}, 0
  return true
end

local function schedule_age_colors()
  if color_pending then
    return
  end
  color_pending = true
  local attempts = 0
  local function later()
    if apply_age_colors() or attempts >= 5 then
      color_pending = false
      if attempts >= 5 then
        lines, max_idx = {}, 0
      end
      return
    end
    attempts = attempts + 1
    vim.schedule(later)
  end
  vim.schedule(later)
end

return {
  {
    "FabijanZulj/blame.nvim",
    cmd = { "BlameToggle" },
    keys = {
      { "<leader>gha", "<cmd>BlameToggle<cr>", desc = "Git Annotate" },
    },
    opts = {
      date_format = "%Y-%m-%d",
      merge_consecutive = true,
      focus_blame = false,
      format_fn = function(line_porcelain, config, idx)
        local hash = string.sub(line_porcelain.hash, 0, 7)
        max_idx = math.max(max_idx, idx)
        if hash == "0000000" then
          lines[idx] = false
          schedule_age_colors()
          return {
            idx = idx,
            values = { { textValue = "Not commited", hl = "Comment" } },
            format = "%s",
          }
        end

        lines[idx] = {
          hash = hash,
          time = line_porcelain.committer_time or line_porcelain.author_time or 0,
        }
        schedule_age_colors()

        local date = require("blame.utils").format_time(config.date_format, line_porcelain.committer_time)
        return {
          idx = idx,
          values = {
            { textValue = date },
            { textValue = line_porcelain.author },
          },
          format = "%s  %s",
        }
      end,
    },
  },
}

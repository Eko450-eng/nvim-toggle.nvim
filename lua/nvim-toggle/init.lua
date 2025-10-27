local M = {}

local function manipulate_word_case(opts)
  local original_word = vim.fn.expand("<cword>")

  if original_word == '' then
    return
  end

  local manipulated_word = original_word
  local new_word = nil
  local swap_map = opts.swap_map

  -- local swap_map = {
  --   ["width"] = "height",
  --   ["true"] = "false",
  --   ["left"] = "right",
  --   ["up"] = "down",
  --   ["top"] = "bottom",
  --   ["min"] = "max",
  --   ["get"] = "set",
  -- }



  local lower_original = original_word:lower()

  for first_word, second_word in pairs(swap_map) do
    local cap_first = first_word:gsub("^%l", string.upper)
    local cap_second = second_word:gsub("^%l", string.upper)

    if lower_original:find(first_word) then
      manipulated_word = manipulated_word:gsub(first_word, second_word)
      manipulated_word = manipulated_word:gsub(cap_first, cap_second)
    elseif lower_original:find(second_word) then
      manipulated_word = manipulated_word:gsub(second_word, first_word)
      manipulated_word = manipulated_word:gsub(cap_second, cap_first)
    end
  end

  if new_word then
    local first_char = original_word:sub(1, 1)
    if first_char == first_char:upper() then
      manipulated_word = new_word:gsub("^%l", string.upper)
    else
      manipulated_word = new_word
    end
  end

  local replacement_keys = "ciw" .. manipulated_word .. "<Esc>"

  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes(replacement_keys, true, true, true),
    "n",
    false
  )
end

local function setup_user_commands(opts)
  vim.api.nvim_create_user_command("MM", function()
    manipulate_word_case(opts)
  end, {})
end


M.setup = function(opts)
  setup_user_commands(opts)
end


return M

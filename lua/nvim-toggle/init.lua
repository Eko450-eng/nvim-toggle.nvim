local M = {}

local function manipulate_word_case()
  local original_word = vim.fn.expand("<cword>")

  if original_word == '' then
    return
  end

  local manipulated_word = original_word
  local new_word = nil
  local lower_word = original_word:lower()

  local swap_map = {
    ["width"] = "height",
    ["true"] = "false",
    ["left"] = "right",
    ["up"] = "down",
    ["top"] = "bottom",
    ["min"] = "max",
    ["get"] = "set",
  }

  -- We check for matches against the lower-cased version to decide direction,
  -- but perform substitutions on the original word to preserve casing context.
  local lower_original = original_word:lower()

  -- Iterate over every pair in the map
  for first_word, second_word in pairs(swap_map) do
    -- Create capitalized versions for substitution to preserve case (e.g., 'Left', 'Right')
    local cap_first = first_word:gsub("^%l", string.upper)
    local cap_second = second_word:gsub("^%l", string.upper)

    local matched = false

    -- Check 1: Does the word contain the 'first_word' (e.g., 'left')?
    if lower_original:find(first_word) then
      -- If found, perform the swap in the KEY -> VALUE direction (e.g., left -> right)
      manipulated_word = manipulated_word:gsub(first_word, second_word)
      manipulated_word = manipulated_word:gsub(cap_first, cap_second)
      matched = true

      -- Check 2: Does the word contain the 'second_word' (e.g., 'right')?
      -- Only check this if it didn't match the 'first_word' already!
    elseif lower_original:find(second_word) then
      -- If found, perform the swap in the VALUE -> KEY direction (e.g., right -> left)
      manipulated_word = manipulated_word:gsub(second_word, first_word)
      manipulated_word = manipulated_word:gsub(cap_second, cap_first)
      matched = true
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
  local target_file = opts.target_file or "todo.md"
  vim.api.nvim_create_user_command("MM", function()
    manipulate_word_case()
  end, {})
end


M.setup = function(opts)
  setup_user_commands(opts)
end


return M

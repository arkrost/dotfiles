local terminal = "com.superlogical.terminal"
local session, source = rex.session_id, rex.block_id
local target = { session_id = session, block_id = source }

local function copied_text(event, method)
  if event.text then return event.text end
  if not event.id then return end

  local parts, offset = {}, 0
  while true do
    local part, err = rex.block.call(terminal, method, {
      session_id = session, block_id = source, id = event.id, offset = offset, max_bytes = 65536,
    })
    if not part then error(err, 0) end
    parts[#parts + 1] = part.data
    if part.eof then return table.concat(parts) end
    if #part.data == 0 then return end
    offset = offset + #part.data
  end
end

local function accepts_bracketed_paste()
  local info, err = rex.block.call(terminal, "modes", target)
  if not info then error(err, 0) end
  for _, mode in ipairs(info.modes or {}) do
    if mode.name == "bracketed_paste" then return mode.set end
  end
end

local function foreground_pid()
  local process = rex.block.call(terminal, "process", target)
  return process and process.foreground and process.foreground.pid
end

local function annotate(ctx, event, method)
  if ctx.block_id ~= source then return end
  local pid = foreground_pid()
  if not pid then return end
  if not accepts_bracketed_paste() then return end

  local text = copied_text(event, method)
  if not text then return end
  text = text:gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("[%z\1-\8\11-\31\127]", ""):gsub("\n+$", "")
  if not text:match("%S") then return end

  local quote = "\n> " .. text:gsub("\n", "\n> ") .. "\n\n"
  if foreground_pid() ~= pid then return end
  local _, err = rex.call("block.event", {
    session_id = session,
    block_id = source,
    event = { type = "paste", payload = { text = quote } },
  })
  if err then error(err, 0) end
end

rex.on("terminal.clipboard_written", function(ctx, event)
  annotate(ctx, event, "clipboard_read")
end)

rex.on("terminal.selection_copied", function(ctx, event)
  annotate(ctx, event, "blob_read")
end)

rex.on("block_closed", function(_, event)
  if event.block_id == source then rex.stop() end
end)

rex.on("terminal.child_exited", function(ctx)
  if ctx.block_id == source then rex.stop() end
end)

rex.on("keymap_changed", function() rex.stop() end)

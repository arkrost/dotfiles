local directory = debug.getinfo(1, "S").source:match("^(.*/)")
local watcher = directory .. "annotate.lua"
local terminal = "com.superlogical.terminal"
local active = {}

local function rex_binary()
  local result = rex.exec({ "which", "rex" })
  if result and result.ok then return result.stdout:match("[^\r\n]+") end
  return os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/"
    .. "RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
end

rex.action{
  name = "annotate_mode",
  title = "Toggle Annotation Mode",
  description = "Paste selections as quotes into the same terminal pane.",
  category = "Annotate",
  run = function(ctx)
    if ctx.server or not ctx.block_id then
      error("Focus a local terminal pane first.", 0)
    end

    for block_id, handle in pairs(active) do
      if not handle:running() then active[block_id] = nil end
    end
    local current = active[ctx.block_id]
    if current then
      current:kill()
      active[ctx.block_id] = nil
      return { enabled = false }
    end

    local process = rex.block.call(terminal, "process", { block_id = ctx.block_id })
    if not process or not process.foreground then
      error("The focused pane has no running terminal program.", 0)
    end

    local bin = rex_binary()
    local handle, err = rex.exec.start({
      bin, "--autostart=false", "do", "-s", ctx.session_id, "-b", ctx.block_id, watcher,
    }, { detach = true })
    if not handle then error(err, 0) end
    active[ctx.block_id] = handle
    return { enabled = true }
  end,
}

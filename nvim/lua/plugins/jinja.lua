-- Jinja: filetype detection (highlighting via treesitter, LSP via jinja_lsp) and a rendered preview
vim.filetype.add {
  extension = { j2 = 'jinja', jinja = 'jinja', jinja2 = 'jinja' },
  -- foo.py.j2 / foo.yaml.j2: use the underlying language so its highlighting works
  pattern = {
    ['.*%.[^.]+%.j2'] = function(path)
      return (vim.filetype.match { filename = path:gsub('%.j2$', '') })
    end,
    ['.*%.[^.]+%.jinja2?'] = function(path)
      return (vim.filetype.match { filename = path:gsub('%.jinja2?$', '') })
    end,
  },
}

return {
  dir = vim.fn.stdpath 'config',
  name = 'jinja-local',
  ft = 'jinja',
  config = function()
    -- :JinjaPreview [vars.json|vars.yaml] renders the current buffer in a split (uses uv to provide jinja2/pyyaml, else needs them in python3)
    vim.api.nvim_create_user_command('JinjaPreview', function(opts)
      local script = [[
import sys, json
from jinja2 import Environment, DebugUndefined
ctx = {}
if len(sys.argv) > 1:
    with open(sys.argv[1]) as f:
        if sys.argv[1].endswith(('.yml', '.yaml')):
            import yaml
            ctx = yaml.safe_load(f) or {}
        else:
            ctx = json.load(f)
print(Environment(undefined=DebugUndefined, keep_trailing_newline=True).from_string(sys.stdin.read()).render(**ctx), end='')
]]
      local args = { 'python3', '-c', script }
      if vim.fn.executable 'uv' == 1 then
        args = { 'uv', 'run', '--quiet', '--with', 'jinja2', '--with', 'pyyaml', 'python', '-c', script }
      end
      if opts.args ~= '' then
        table.insert(args, vim.fn.expand(opts.args))
      end
      local src = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
      local result = vim.system(args, { stdin = src, text = true }):wait()
      local out = result.code == 0 and result.stdout or result.stderr
      vim.cmd 'vnew'
      vim.bo.buftype = 'nofile'
      vim.bo.bufhidden = 'wipe'
      vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(out, '\n'))
    end, { nargs = '?', complete = 'file' })
    vim.keymap.set('n', '<leader>jp', '<cmd>JinjaPreview<cr>', { desc = '[J]inja [P]review' })
  end,
}

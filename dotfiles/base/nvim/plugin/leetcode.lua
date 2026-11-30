vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
  { src = 'https://github.com/3rd/image.nvim', version = vim.version.range '^1.4' },
  'https://github.com/kawre/leetcode.nvim',
}

require('image').setup {}

local function start_rust_analyzer(bufnr)
  local config = vim.tbl_deep_extend('force', vim.lsp.config.rust_analyzer, {
    root_dir = vim.fn.stdpath 'data' .. '/leetcode',
    settings = {
      ['rust-analyzer'] = {
        detachedFiles = { vim.api.nvim_buf_get_name(bufnr) },
        diagnostics = { experimental = { enable = true } },
      },
    },
  })
  vim.lsp.start(config, {
    bufnr = bufnr,
    reuse_client = function(client, c) return vim.deep_equal(client.config.settings, c.settings) end,
  })
end

require('leetcode').setup {
  lang = 'rust',
  image_support = true,
  hooks = {
    question_enter = {
      function(q)
        local desc = q.description
        vim.bo[desc.bufnr].formatlistpat = [[^\s*\%([*│]\|\d\+\.\)\s*]]
        if desc.winid then vim.wo[desc.winid].breakindentopt = 'list:-1' end
        if q.lang == 'rust' then start_rust_analyzer(q.bufnr) end
      end,
    },
  },
  injector = {
    rust = {
      before = {
        'struct Solution;',
        '',
        '#[derive(PartialEq, Eq, Clone, Debug)]',
        'pub struct ListNode {',
        '  pub val: i32,',
        '  pub next: Option<Box<ListNode>>,',
        '}',
        '',
        'impl ListNode {',
        '  #[inline]',
        '  fn new(val: i32) -> Self {',
        '    ListNode { next: None, val }',
        '  }',
        '}',
        '',
        '#[derive(Debug, PartialEq, Eq)]',
        'pub struct TreeNode {',
        '  pub val: i32,',
        '  pub left: Option<std::rc::Rc<std::cell::RefCell<TreeNode>>>,',
        '  pub right: Option<std::rc::Rc<std::cell::RefCell<TreeNode>>>,',
        '}',
        '',
        'impl TreeNode {',
        '  #[inline]',
        '  pub fn new(val: i32) -> Self {',
        '    TreeNode { val, left: None, right: None }',
        '  }',
        '}',
      },
    },
  },
}

vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
  'https://github.com/kawre/leetcode.nvim',
}

require('leetcode').setup {
  lang = 'rust',
  hooks = {
    question_enter = {
      function(q)
        if q.lang ~= 'rust' then return end
        local config = vim.tbl_deep_extend('force', vim.lsp.config.rust_analyzer, {
          root_dir = vim.fn.stdpath 'data' .. '/leetcode',
          settings = {
            ['rust-analyzer'] = {
              detachedFiles = { vim.api.nvim_buf_get_name(q.bufnr) },
              diagnostics = { experimental = { enable = true } },
            },
          },
        })
        vim.lsp.start(config, {
          bufnr = q.bufnr,
          reuse_client = function(client, c) return vim.deep_equal(client.config.settings, c.settings) end,
        })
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

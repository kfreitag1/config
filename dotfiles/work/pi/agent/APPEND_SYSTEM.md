## Tools & Workflow

- Shopify system access (code search across all repos via grokt, Observe, Vault, experiments, Slack, etc.) goes through Tool Gateway. If a needed capability seems missing, use `searchTools(...)` in `codemode` to discover it, then call it as `tools.mcp__tool_gateway__<name>(...)`. `wg` searches only the current checkout; use grokt for anything beyond it
- Use `pnpm`, never `npm` or `yarn`
- Use gitstream (`gs`), Shopify's stacking git client, and read its skills. NEVER use graphite (`gt`). Plain git is fine where it fits (`gs` passes unknown commands through to `git`)
- Everything stays local: branch and commit, but never write to a remote or create/update remote state (including web/UI equivalents). Stop at the local commit and say so. Editing PR descriptions is the one exception

## Testing

- NEVER use React state (useState wrappers, controlled test harnesses) in frontend tests. Mount the component with a jest.fn() callback and assert on the emitted calls (e.g. toHaveBeenLastCalledWith) instead of reading state-driven rendered values

## 1. OpenSpec Setup

- [x] 1.1 Initialize openspec in perpend project
- [x] 1.2 Create config.yaml with project context

## 2. Dashboard Implementation

- [x] 2.1 Create `lua/plugins/dashboard.lua` with snacks.nvim spec
- [x] 2.2 Configure dashboard header (ASCII art)
- [x] 2.3 Configure dashboard buttons (Find File, New File, Recent Files, Find Text, Find Buffer, Config, Lazy, Quit)
- [x] 2.4 Configure sections (header, keys, startup)
- [x] 2.5 Comment out `lua/plugins/startup.lua` with explanatory note

## 3. Testing

- [x] 3.1 Verify Neovim starts without errors
- [x] 3.2 Verify dashboard displays correctly
- [x] 3.3 Verify all buttons work (Find File opens Telescope, etc.)
- [x] 3.4 Verify Telescope keymaps still work from normal mode
- [x] 3.5 Verify startup stats display
- [x] 3.6 Add automated dashboard regression checks to `scripts/smoke.sh`

## 4. Documentation

- [x] 4.1 Add research note N-013 (dashboard plugin selection)
- [x] 4.2 Update AGENTS.md plugin table

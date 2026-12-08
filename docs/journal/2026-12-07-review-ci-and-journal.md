# 2026-12-07 — CI, convention checks, and the reviewer agent

## Release verification wrote into the real data directory

- **PR:** none
- **Status:** applied
- **Severity:** medium
- **Commit:** f2d606c
- **Rule:** AGENTS.md — Installer contract; Documentation is part of the product
- **Finding:** Step 6 of the release checklist scoped only `XDG_CONFIG_HOME` to `TMP_ROOT`, so `install.sh` created `~/.local/share/nvim/undo` and the headless boot installed plugins and parsers into the maintainer's real data directory. CI scoped `XDG_DATA_HOME`; the handbook did not.
- **Fix:** export both `XDG_CONFIG_HOME` and `XDG_DATA_HOME` for the whole block.
- **Where:** `docs/handbook/release-process.md:142` (`6. Verify the tagged installation`)
- **Verified:** `grep -n 'XDG_DATA_HOME' docs/handbook/release-process.md`

## The installer's new flags were undocumented

- **PR:** none
- **Status:** applied
- **Severity:** medium
- **Commit:** f2d606c
- **Rule:** AGENTS.md — Documentation is part of the product
- **Finding:** `install.sh` gained `--source DIR` and `--dry-run`, the changelog announced them, and the release checklist depended on `--source`, but the README installer section listed neither while the updater section documented both.
- **Fix:** added both flags to the installer list and changed the manual-install snippet to `bash install.sh --source .`.
- **Where:** `README.md:209` (`The installer`)
- **Verified:** `grep -n -- '--source\|--dry-run' README.md`

## The journal validator only checked the first entry

- **PR:** none
- **Status:** applied
- **Severity:** medium
- **Commit:** f2d606c
- **Rule:** `docs/journal/README.md` — one file per pull request, one entry per finding
- **Finding:** The journal is documented as one file per pull request with several entries, but the validator took only the first `Status` and `Severity` and required each field once anywhere in the file, so a malformed later entry passed. A copied template also passed.
- **Fix:** split each file on `##` headings, validate every section, and reject the literal template placeholders.
- **Where:** `scripts/check-journal.sh:66` (`validate_entry`)
- **Verified:** `bash scripts/check-journal.sh` against a two-entry fixture whose second entry has `Status: bogus`

## The release process misstated when `-dev` is rejected

- **PR:** none
- **Status:** applied
- **Severity:** low
- **Commit:** f2d606c
- **Rule:** AGENTS.md — Documentation is part of the product; ADR-006
- **Finding:** The release process said `verify-release.sh` refuses a `-dev` version, but it refuses only outside `--consistency` mode, and CI verifies `0.2.0-dev` on every push.
- **Fix:** qualified the sentence to `--pre-tag` and full modes.
- **Where:** `docs/handbook/release-process.md:29` (`VERSIONING`)
- **Verified:** `bash scripts/verify-release.sh --consistency` with `VERSION=0.2.0-dev`

## An applied journal entry cannot record its own commit

- **PR:** none
- **Status:** applied
- **Severity:** low
- **Commit:** f2d606c
- **Rule:** `docs/journal/README.md` — `Commit` required when applied
- **Finding:** The workflow asked for the SHA of the fixing commit and to commit the entry together with that fix. A commit cannot contain its own hash, so every applied entry would carry a wrong or stale SHA.
- **Fix:** defined `Commit` as the SHA of the fix commit and moved the entry to a follow-up commit.
- **Where:** `docs/journal/README.md:66` (`Who writes it`)
- **Verified:** `bash scripts/check-journal.sh`

## `--dry-run` claimed it wrote nothing

- **PR:** none
- **Status:** applied
- **Severity:** low
- **Commit:** f2d606c
- **Rule:** AGENTS.md — Documentation is part of the product
- **Finding:** The README, `install.sh`, and `update.sh` said `--dry-run` writes nothing, but without `--source` the installer clones the repository into a temporary directory before printing the plan.
- **Fix:** changed the wording to "without changing the install directory" in the README, both usage texts, both runtime dry-run messages, and the changelog.
- **Where:** `README.md:215` (`The installer`)
- **Verified:** `bash install.sh --help`

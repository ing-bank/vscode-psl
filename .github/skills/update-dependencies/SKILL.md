---
name: update-dependencies
description: Update all npm dependencies, GitHub Actions and the workflow Node.js version to their latest (LTS) versions, run npm audit fix, then verify with lint, test and build. Use when asked to update, upgrade or bump dependencies, actions or Node.
---

# Update dependencies to latest

Uses `npm-check-updates` (`ncu`) to bump version ranges in `package.json` (including major versions), `npm audit fix` for leftover vulnerabilities, and updates GitHub Actions and the Node.js version in `.github/workflows`.

## Steps

1. Ensure the working tree is clean (`git status --short`). If not, ask the user before continuing.
2. **Ask the user first** whether to raise `engines.vscode` (a breaking change for users on older VS Code, mostly corporate machines that update slowly). Show the current minimum from `package.json` and the latest VS Code release. Default is **no**. `engines.vscode` does not affect security patching of dependencies, so only raise it when the user explicitly agrees.
   - **No:** keep `engines.vscode` and `@types/vscode` as is, and apply ncu with `--reject @types/vscode` in the next steps. Keep `@types/node` on the major matching the Node bundled with the current minimum `engines.vscode`.
   - **Yes:** bump `engines.vscode` and `@types/vscode` together (they must match, otherwise `vsce package` fails), align `@types/node` with the Node bundled in the new minimum VS Code, and add a `CHANGELOG.md` note about the new minimum VS Code version.
3. Preview npm updates: `npx --yes npm-check-updates` (add `--reject @types/vscode` if the answer was no).
4. Apply: `npx --yes npm-check-updates -u` (same `--reject` if applicable), then `npm install` to refresh the lockfile.
5. Fix leftover vulnerabilities: `npm audit fix` (never `--force` without asking the user).
6. Update GitHub Actions in `.github/workflows/*.yml`:
   - List every `uses: owner/repo@ref`.
   - Find the latest release: `gh api repos/<owner>/<repo>/releases/latest --jq .tag_name`.
   - Bump to the latest major tag (e.g. `@v6`), keeping the existing tag style. Check release notes for major bumps (changed inputs, required runner versions).
7. Update the Node.js version used in the workflows (`node-version`):
   - Use the latest **Active LTS** (even-numbered) release, never an odd-numbered "Current" release. Check https://nodejs.org/en/about/previous-releases or `https://nodejs.org/dist/index.json`.
   - Node in CI only runs the build, lint and tests; it does not determine the runtime of the shipped code. VS Code extensions run on the Node bundled with VS Code's Electron, so there is no hard dependency between the CI Node version and VS Code.
   - Keep `@types/node` on the major of the **oldest runtime consumers support** (the Node bundled with the minimum `engines.vscode` of the consuming extension, or `engines.node` in `package.json`), not necessarily the CI Node version. Never use APIs newer than that runtime. If unsure, ask the user.
   - Keep all workflows on the same Node version.
8. Verify: `npm run lint && npm test && npm run compile && npm run vsix` (`npm test` is currently a stub but will run automatically once implemented; `vsix` cleans, runs the production build and packages the extension with `vsce`; the `.vsix` is gitignored).
9. If something fails:
   - Read the changelog/release notes of the offending package and fix the code for breaking changes.
   - If a fix is not reasonable, hold that package back (`git checkout package.json package-lock.json`, then rerun `npx npm-check-updates -u --reject <pkg>` and `npm install`) and report it.
   - Peer dependency conflicts (e.g. `typescript` newer than `typescript-eslint` supports, `@eslint/js` newer than `eslint`) mean the package must be held back.
10. Run `npm audit` and report remaining vulnerabilities.
11. If `package.json` dependencies changed (any `dependencies`/`devDependencies` version bump), update `CHANGELOG.md` (Keep a Changelog format, entries are bullets like `* Updated dependencies ...`; mention the new minimum VS Code version if `engines.vscode` was raised). Skip if nothing changed.
    - If `## [Unreleased]` is empty: bump the patch version with `npm version patch --no-git-tag-version` (updates `package.json` and `package-lock.json` without committing or tagging) and add a new `## [vX.Y.Z] - YYYY-MM-DD` section for that version (today's date), directly below `## [Unreleased]`, containing the entry.
    - If `## [Unreleased]` already has content: do **not** bump the version; add an additional entry to the `## [Unreleased]` section.
12. Summarize: packages and actions updated (old → new, flag major bumps), Node version change, new package version (or "unchanged, added to Unreleased"), anything held back and why, and the audit result. Do not commit unless asked.

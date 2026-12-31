# Local Development Setup

This guide explains how to test changes across the vscode-psl extension and its dependencies without publishing to npm.

## Directory Structure

The local development setup assumes all four repositories are siblings:

```text
repos/
├── vscode-psl/
├── psl-linter/
├── psl-parser/
└── profile-connector/
```

## Quick Start

Run the automated setup script:

```bash
cd vscode-psl
./dev-setup.sh
```

This script will:
1. Build `psl-parser`
2. Link `psl-parser` in `psl-linter` and build it
3. Build `profile-connector`
4. Link all three dependencies in `vscode-psl` and compile the extension

## Manual Setup (if you prefer)

If you want to understand or control each step:

```bash
# 1. Build the base parser
cd psl-parser
npm run build

# 2. Link parser in linter, then build linter
cd ../psl-linter
npm run local-dev-setup

# 3. Build profile-connector
cd ../profile-connector
npm run build

# 4. Link dependencies in extension and compile
cd ../vscode-psl
npm run local-dev-setup
```

## Development Workflow

After the initial setup, use this workflow when making changes.

### Changing Parser Code

```bash
cd psl-parser
npm run build              # Regenerates dist/
cd ../vscode-psl
npm run compile            # Rebundles with new parser
# Test with F5 in VS Code
```

### Changing Linter Code

```bash
cd psl-linter
npm run build              # Regenerates dist/
cd ../vscode-psl
npm run compile            # Rebundles with new linter
# Test with F5 in VS Code
```

### Changing Profile Connector Code

```bash
cd profile-connector
npm run build              # Regenerates dist/
cd ../vscode-psl
npm run compile            # Rebundles with new connector
# Test with F5 in VS Code
```

### Changing Extension Code

```bash
cd vscode-psl
npm run compile            # Rebundles (no dependency rebuild needed)
# Test with F5 in VS Code
```

## How It Works

The setup uses `npm link` to create symlinks to the `dist/` folders of each dependency:

- `npm link` creates a symlink in the global npm prefix pointing to `psl-parser/dist`
- `npm link ../psl-parser/dist` in another project symlinks that global reference locally
- When you run `npm run build` in a dependency, it regenerates the files in `dist/`
- These changes are immediately available to consumers via the symlink
- No need to change `package.json` or commit lock files

## Restoring Registry Dependencies

To restore the original npm registry dependencies (useful before committing or running tests):

```bash
npm ci                     # Removes local links and restores from package-lock.json
```

Do this in each project where you ran the setup.

## Troubleshooting

### npm link permission denied (EACCES)

If you encounter `Error: EACCES: permission denied, mkdir '/usr/local/lib/node_modules/@profile-psl'`:

npm is trying to create a symlink in the global npm directory but you don't have write permissions. Fix this by configuring npm to use a directory you own:

```bash
mkdir -p ~/.npm-global/bin ~/.npm-global/lib/node_modules
npm config set prefix '~/.npm-global'
```

This is all you need for `npm link` to work. Optionally, add this to your shell profile for access to global CLI tools:

```bash
# Add to ~/.zshrc or ~/.bash_profile (optional)
export PATH=~/.npm-global/bin:$PATH
```

The PATH export is only needed if you want to run global npm packages from the command line. For local development with `npm run` scripts, the prefix configuration alone is sufficient.

### "Cannot find module" errors after changes

- Ensure you ran `npm run build` in the dependency repo (not just editing the source)
- Run `npm run compile` in vscode-psl to rebundle

### TypeScript errors that weren't there before

- Run `npm run check-types` in vscode-psl to verify type checking
- The issue might be in the dependency's types

### Extension loads old code

- Make sure the linked packages are built (`npm run build`)
- Try F5 (reload in debugger) or restart the Extension Host
- Check VS Code's extension output for any errors

### Need to debug the linking setup

Run the setup script with verbose output:
```bash
bash -x ./dev-setup.sh
```

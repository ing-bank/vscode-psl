#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(dirname "${SCRIPT_DIR}")"

echo "Setting up local development environment for vscode-psl..."
echo ""

# Check if sibling directories exist
if [ ! -d "${WORKSPACE_ROOT}/psl-parser" ]; then
  echo "❌ Error: psl-parser not found at ${WORKSPACE_ROOT}/psl-parser"
  echo "Please ensure all repos are checked out as siblings."
  exit 1
fi

if [ ! -d "${WORKSPACE_ROOT}/psl-linter" ]; then
  echo "❌ Error: psl-linter not found at ${WORKSPACE_ROOT}/psl-linter"
  echo "Please ensure all repos are checked out as siblings."
  exit 1
fi

if [ ! -d "${WORKSPACE_ROOT}/profile-connector" ]; then
  echo "❌ Error: profile-connector not found at ${WORKSPACE_ROOT}/profile-connector"
  echo "Please ensure all repos are checked out as siblings."
  exit 1
fi

# Step 1: Build psl-parser
echo "📦 Building psl-parser..."
cd "${WORKSPACE_ROOT}/psl-parser"
npm run build
echo "✅ psl-parser built"
echo ""

# Step 2: Link and build psl-linter
echo "📦 Linking psl-parser in psl-linter and building..."
cd "${WORKSPACE_ROOT}/psl-linter"
npm run local-dev-setup
echo "✅ psl-linter built with local psl-parser"
echo ""

# Step 3: Build profile-connector
echo "📦 Building profile-connector..."
cd "${WORKSPACE_ROOT}/profile-connector"
npm run build
echo "✅ profile-connector built"
echo ""

# Step 4: Link dependencies in vscode-psl and compile
echo "📦 Linking local dependencies in vscode-psl and compiling..."
cd "${SCRIPT_DIR}"
npm run local-dev-setup
echo "✅ vscode-psl compiled with local dependencies"
echo ""

echo "🎉 Local development environment setup complete!"
echo ""
echo "To test changes:"
echo "  1. Make changes in one of the dependency repos (psl-parser, psl-linter, profile-connector)"
echo "  2. Run 'npm run build' in that repo to rebuild its dist/"
echo "  3. Run 'npm run compile' in vscode-psl to rebundle"
echo "  4. Test the extension with F5 in VS Code"
echo ""
echo "To restore npm registry dependencies:"
echo "  Run 'npm ci' in each project"

# Git AI Workflow - The No-Gitignore Development Pattern 🧠

A radical git workflow designed for AI-assisted development that gives AI tools complete visibility while maintaining security.

## 🤔 The Problem

When working with AI coding assistants (Cursor, Aider, Serena, etc.), they need to see your ENTIRE codebase to be effective - including:
- Environment variables
- Config files  
- Local development scripts
- Test data
- Database schemas
- API keys during development

But we also need to keep secrets OUT of our git repositories.

Traditional solution: Complex `.gitignore` files that hide important context from AI tools.

## 💡 The Solution

**Two branches, two purposes:**
- `dev` branch: NO .gitignore - AI sees everything
- `main` branch: Filtered during merge - secrets never leave your machine

```mermaid
graph LR
    A[dev branch<br/>no .gitignore] -->|git-merge-clean| B[main branch<br/>filtered & clean]
    B --> C[GitHub<br/>no secrets]
    A -.->|AI tools see everything| D[Maximum Context]
```

## 🚀 Quick Start

### Installation

1. **For Fish shell users:**
```bash
# Download the workflow file
curl -o ~/.config/fish/git-ai-workflow.fish \
  https://raw.githubusercontent.com/yourusername/git-ai-workflow/main/git-ai-workflow.fish

# Add to your config.fish
echo "source ~/.config/fish/git-ai-workflow.fish" >> ~/.config/fish/config.fish

# Reload shell
exec fish
```

2. **Initialize in your repo:**
```bash
cd your-project
git-ai-init
```

3. **Start working:**
```bash
# Work in dev branch - commit everything
git checkout dev
git add .
git commit -m "Add database config and API keys"

# Merge to main - automatically filters secrets
git-merge-clean
git commit -m "Update features (filtered)"

# Push clean code to GitHub
git push origin main
```

## 📚 Commands

| Command | Description |
|---------|-------------|
| `git-ai-init` | Initialize the workflow in current repo |
| `git-merge-clean` | Merge dev→main with automatic filtering |
| `git-merge-preview` | Preview what will be excluded |
| `git-scan-secrets` | Scan for potential secrets |
| `git-ai-status` | Show workflow status |
| `git-ai-help` | Show help |

### Aliases
- `gmc` → `git-merge-clean`
- `gmp` → `git-merge-preview`

## 🔒 What Gets Filtered?

By default, these patterns are excluded from main:
- `.env*`, `*.env`
- `local-dev/`, `*.local`
- `secret*`, `*_SECRET*`
- `*.key`, `*.pem`, `*.cert`
- Database files (`*.sqlite`, `*.db`)
- Cache directories (`__pycache__/`, `node_modules/`)
- Virtual environments (`.venv/`, `venv/`)
- IDE configs (`.vscode/`, `.idea/`)

### Custom Exclusions

Add your own patterns to `.git-ai-exclude`:
```bash
# .git-ai-exclude
config/production.yml
deployment/secrets/
*.private
```

## 🎯 Why This Works

1. **AI gets full context**: No more "I can't see that file" errors
2. **Secrets stay local**: Filtering happens at merge time, not commit time
3. **Simple workflow**: Just two branches, one command
4. **No accidents**: Pre-push hook prevents pushing dev branch
5. **Version control everything**: Even your local scripts and test data

## 🛡️ Safety Features

- ✅ Pre-push hook prevents accidentally pushing dev branch
- ✅ Merge process shows all excluded files for review
- ✅ Scans for potential secrets before merge
- ✅ Requires clean working tree before merge
- ✅ Confirmation prompts for suspicious files

## 📖 Real-World Example

```bash
# Morning: Start new feature
git checkout dev
echo "OPENAI_KEY=sk-abc123" > .env
echo "DB_PASSWORD=supersecret" >> .env

# AI assistant can now see your .env file and help configure the app properly
# Work with Cursor/Aider/Serena - they see EVERYTHING

git add .
git commit -m "Add OpenAI integration with API keys"

# Evening: Ready to push to GitHub
git-merge-clean

# Output:
# 📊 Merge Statistics:
#    • Total files from dev: 47
#    • Files excluded: 3
#    • Files to commit: 44
# 
# 🚫 Excluded:
#    ✗ .env (1 file)
#    ✗ local-dev/ (2 files)
#
# ✅ Ready to commit to main

git commit -m "Add OpenAI integration"
git push origin main  # Clean! No secrets!
```

## 🤝 Contributing

This workflow is MIT licensed - steal it, modify it, make it yours!

### Ideas for improvement:
- [ ] Bash/Zsh versions
- [ ] Git hooks installer
- [ ] Secret scanner integration
- [ ] Auto-commit message generation
- [ ] GitHub Action for verification

## ⚠️ Warnings

1. **NEVER** push the dev branch to a public remote
2. **ALWAYS** review the merge before committing
3. **BACKUP** your local dev branch (it has everything!)

## 📝 License

MIT - Because good ideas should be free.

## 🙏 Credits

Created by developers who were tired of explaining to AI why it can't see the config files.

Special thanks to Serena, Cursor, and all the AI assistants who need to see our messy development files to actually help us.

---

*"In dev we trust, in main we push"* - Ancient DevOps Proverb
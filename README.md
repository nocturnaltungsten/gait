# ⚠️ CRITICAL UPDATE - December 2024 ⚠️

**If you installed GAIT before December 14, 2024, UPDATE IMMEDIATELY. The initial version had critical bugs that would expose ALL your secrets to GitHub. See [Release Notes](https://github.com/nocturnaltungsten/gait/releases) for details.**

---

# GAIT - Git gate for AI dev 🧠🚪

> Because your AI should see everything, but GitHub shouldn't see your secrets

A git workflow that keeps your secrets while giving AI tools complete transparency. 

## 🤔 The Problem

When working with AI coding assistants (Cursor, Aider, Serena, Claude, etc.), they need to see your ENTIRE codebase to be effective - including:
- Environment variables
- Config files  
- Local development scripts
- Test data
- Database schemas

But we also need to keep secrets OUT of our remote repos.

Traditional solution: Complex `.gitignore` files that hide important context from AI tools.

## 💡 The GAIT Solution

**Two branches, two purposes:**
- `dev` branch: local only, NO .gitignore - AI sees everything
- `main` (or some other /feature) branch: Filtered during merge - secrets never leave your machine

```mermaid
graph LR
    A[dev branch<br/>no .gitignore] -->|gait-merge| B[main branch<br/>filtered & clean]
    B --> C[GitHub<br/>no secrets]
    A -.->|AI tools see everything| D[Maximum Context]
    style A fill:#f9f,stroke:#333,stroke-width:2px
    style B fill:#9f9,stroke:#333,stroke-width:2px
```

## 🚀 Quick Start

### Installation

1. **For Fish shell users:**
```bash
# Download GAIT
curl -o ~/.config/fish/gait.fish \
  https://raw.githubusercontent.com/nocturnaltungsten/gait/main/gait.fish

# Add to your config.fish
echo "source ~/.config/fish/gait.fish" >> ~/.config/fish/config.fish

# Reload shell
exec fish
```

2. **Initialize in your repo:**
```bash
cd your-project
gait-init
```

3. **Start working:**
```bash
# Work in dev branch - commit everything
git checkout dev
git add .
git commit -m "Add database config and API keys"

# Merge to main - GAIT filters secrets automatically
gait-merge
git commit -m "Update features (filtered)"

# Push clean code to GitHub
git push origin main
```

## 📚 Commands

| Command | Description |
|---------|-------------|
| `gait-init` | Initialize GAIT workflow in current repo |
| `gait-merge` | Merge dev→main with automatic filtering |
| `gait-preview` | Preview what will be excluded |
| `gait-scan` | Scan for potential secrets |
| `gait-status` | Show workflow status |
| `gait-help` | Show help |

## 🔒 What Gets Filtered?

GAIT acts as a gate, filtering these patterns by default:
- `.env*`, `*.env` - Environment variables
- `local-dev/`, `*.local` - Local development files
- `secret*`, `*_SECRET*` - Obviously secret stuff
- `*.key`, `*.pem`, `*.cert` - Certificates and keys
- Database files (`*.sqlite`, `*.db`)
- Cache directories (`__pycache__/`, `node_modules/`)
- Virtual environments (`.venv/`, `venv/`)
- IDE configs (`.vscode/`, `.idea/`)

### Custom Exclusions

Add your own patterns to `.gait-exclude`:
```bash
# .gait-exclude
config/production.yml
deployment/secrets/
*.private
my-secret-stuff/
```

## 🎯 Why GAIT Works

1. **AI gets full context**: No more "I can't see that file" errors, or worse (and more likely), model assuming it CAN see everything when it can't.
2. **Secrets stay local**: Filtering happens at merge time, not commit time
3. **Simple workflow**: Just two branches, one command
4. **No accidents**: Pre-push hook prevents pushing dev branch
5. **Version control everything**: Even your local scripts and test data

## 🛡️ GAIT Safety Features

- ✅ Pre-push hook acts as a gate preventing dev branch pushes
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

# AI assistant can now see your .env file and help configure the app
# Work with Cursor/Aider/Serena - they see EVERYTHING

git add .
git commit -m "Add OpenAI integration with API keys"

# Evening: Ready to push to GitHub
gait-merge

# GAIT Output:
# 📊 GAIT Merge Statistics:
#    • Total files from dev: 47
#    • Files excluded: 3
#    • Files to commit: 44
# 
# 🚫 GAIT filtering:
#    ✗ .env (1 file)
#    ✗ local-dev/ (2 files)
#
# ✅ GAIT merge ready

git commit -m "Add OpenAI integration"
git push origin main  # Clean! No secrets!
```

## 🏗️ Project Structure

With GAIT, your project structure looks like:
```
your-project/
├── .gait-exclude      # Custom exclude patterns
├── .git/
│   └── hooks/
│       └── pre-push   # GAIT protection hook
├── dev branch:
│   ├── .env           # ✅ Tracked (AI sees it)
│   ├── secrets/       # ✅ Tracked (AI sees it)
│   └── [no .gitignore]
└── main branch:
    ├── .gitignore     # ✅ Present (for GitHub)
    └── [no secrets]   # 🔒 Filtered by GAIT
```

## 🤝 Contributing

GAIT is MIT licensed - steal it, modify it, make it yours!

### Ideas for improvement:
- [ ] Bash/Zsh versions
- [ ] VS Code extension
- [ ] Secret scanner integration
- [ ] Auto-commit message generation
- [ ] GitHub Action for verification
- [ ] Support for multiple AI/local branches, multiple remote branche... (Move past hardcoded branch names)
- [ ] More sophisticated implementation for secret detection (again, something other than hardcoding everything)

## ⚠️ Warnings

1. **NEVER** push the dev branch to a public remote
2. **ALWAYS** review the merge before committing
3. **BACKUP** your local dev branch (it has everything!)

---

*"Your secrets shall not pass"* - GAIT, probably
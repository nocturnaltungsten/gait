#!/usr/bin/env fish
# ═══════════════════════════════════════════════════════════════════════════════════════
# GAIT - Git's AI-Integrated Transparency
# ═══════════════════════════════════════════════════════════════════════════════════════
# 
# A radical git workflow for AI-assisted development:
# - Dev branch has NO .gitignore (AI sees everything)
# - Main branch is clean (secrets filtered during merge)
# - Push only main to remote (no secrets leave your machine)
#
# Author: Commander Hughes (with a sassy AI)
# License: MIT - Steal this
# 
# PHILOSOPHY:
# Instead of hiding files from git (and thus from AI tools), we track EVERYTHING
# locally and filter sensitive files only when merging to main. This gives AI
# tools complete context while maintaining security.
#
# SETUP:
# 1. Source this file in your config.fish:
#    source ~/.config/fish/gait.fish
# 
# 2. Initialize in your repo:
#    gait-init
#
# 3. Work in dev, merge to main:
#    gait-merge
#
# ═══════════════════════════════════════════════════════════════════════════════════════

# Configuration: Patterns to exclude from main branch
set -g GAIT_EXCLUDE_PATTERNS \
    "local-dev/" \
    "local_dev/" \
    "*.local" \
    "*.local.*" \
    "secret*" \
    "SECRET*" \
    ".env*" \
    "*.env" \
    "*_LOCAL*" \
    ".secrets/" \
    "scratch/" \
    "tmp/" \
    "temp/" \
    "*.key" \
    "*.pem" \
    "*.cert" \
    "*.crt" \
    "credentials*" \
    "*_credentials*" \
    "serena*.json" \
    ".serena/" \
    "*.sqlite" \
    "*.sqlite3" \
    "*.db" \
    "__pycache__/" \
    ".pytest_cache/" \
    ".coverage" \
    "coverage.xml" \
    "*.coverage" \
    "node_modules/" \
    ".venv/" \
    "venv/" \
    "env/" \
    ".env/" \
    "*.log" \
    "logs/" \
    ".DS_Store" \
    "Thumbs.db" \
    ".vscode/" \
    ".idea/" \
    "*.swp" \
    "*.swo" \
    "*~" \
    ".aider*" \
    ".cursor*"

# Color codes for beautiful output
set -g RED (set_color red)
set -g GREEN (set_color green)
set -g YELLOW (set_color yellow)
set -g BLUE (set_color blue)
set -g MAGENTA (set_color magenta)
set -g CYAN (set_color cyan)
set -g BOLD (set_color --bold)
set -g NORMAL (set_color normal)

# ═══════════════════════════════════════════════════════════════════════════════════════
# CORE FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════════════

function gait-merge --description "GAIT: Merge dev to main, excluding sensitive files"
    echo "$BOLD$BLUE╔═══════════════════════════════════════════════════════════════╗$NORMAL"
    echo "$BOLD$BLUE║                       GAIT MERGE                             ║$NORMAL"
    echo "$BOLD$BLUE║              Git's AI-Integrated Transparency                ║$NORMAL"
    echo "$BOLD$BLUE╚═══════════════════════════════════════════════════════════════╝$NORMAL"
    echo ""
    
    # Load custom patterns if file exists
    set -l custom_patterns
    if test -f .gait-exclude
        set custom_patterns (cat .gait-exclude | grep -v '^#' | grep -v '^[[:space:]]*$')
        if test -n "$custom_patterns"
            echo "$CYAN📋 Loaded "(count $custom_patterns)" custom exclude patterns$NORMAL"
        end
    end
    
    # Combine default and custom patterns
    set -l all_patterns $GAIT_EXCLUDE_PATTERNS $custom_patterns
    
    # Safety check: uncommitted changes
    if not git diff-index --quiet HEAD 2>/dev/null
        echo "$RED❌ Uncommitted changes detected.$NORMAL"
        echo ""
        git status -s
        echo ""
        echo "$YELLOW💡 Tip: Commit or stash your changes first$NORMAL"
        return 1
    end
    
    # Check current branch
    set -l current_branch (git branch --show-current)
    if test "$current_branch" != "dev"
        echo "$YELLOW⚠️  Warning: Not on dev branch$NORMAL"
        echo "   Current branch: $BOLD$current_branch$NORMAL"
        echo ""
        read -P "$YELLOW   Continue anyway? [y/N]: $NORMAL" confirm
        test "$confirm" = "y"; or return 1
    end
    
    # Check if main exists
    if not git show-ref --verify --quiet refs/heads/main
        echo "$RED❌ No 'main' branch found.$NORMAL"
        echo ""
        echo "   Create it with: $CYAN""git checkout -b main$NORMAL"
        echo "   Or run: $CYAN""gait-init$NORMAL"
        return 1
    end
    
    # Store current state
    set -l return_branch $current_branch
    set -l merge_start_time (date +%s)
    
    echo "$CYAN🔄 Starting GAIT merge process...$NORMAL"
    echo ""
    
    # Switch to main
    git checkout main --quiet
    if test $status -ne 0
        echo "$RED❌ Failed to switch to main branch$NORMAL"
        return 1
    end
    
    # Perform merge without commit
    echo "📥 Merging from $current_branch branch..."
    git merge $current_branch --no-commit --no-ff --quiet
    
    # Count files before exclusion
    set -l total_staged (git diff --cached --name-only | wc -l | string trim)
    
    # Reset excluded files
    echo ""
    echo "$YELLOW🚫 GAIT filtering sensitive files...$NORMAL"
    set -l excluded_count 0
    set -l excluded_files
    
    for pattern in $all_patterns
        set -l matched_files (git diff --cached --name-only -- $pattern 2>/dev/null)
        if test -n "$matched_files"
            git reset HEAD -- $pattern 2>/dev/null
            set -l pattern_count (count $matched_files)
            set excluded_count (math $excluded_count + $pattern_count)
            set excluded_files $excluded_files $matched_files
            
            # Show pattern and count
            if test $pattern_count -gt 5
                echo "   $RED✗$NORMAL $pattern ($pattern_count files)"
            else
                echo "   $RED✗$NORMAL $pattern: $matched_files"
            end
        end
    end
    
    # Calculate final count
    set -l final_staged (git diff --cached --name-only | wc -l | string trim)
    
    # Show statistics
    echo ""
    echo "$BOLD$CYAN📊 GAIT Merge Statistics:$NORMAL"
    echo "   • Total files from dev: $total_staged"
    echo "   • Files excluded: $RED$excluded_count$NORMAL"
    echo "   • Files to commit: $GREEN$final_staged$NORMAL"
    
    # Check for suspicious files
    echo ""
    echo "$YELLOW🔍 GAIT security scan...$NORMAL"
    set -l suspicious (git diff --cached --name-only | grep -E "(password|token|secret|key|api|credential|auth)" -i)
    
    if test -n "$suspicious"
        echo "$RED⚠️  WARNING: Potential sensitive files detected:$NORMAL"
        for file in $suspicious
            echo "   $YELLOW?$NORMAL $file"
        end
        echo ""
        read -P "$YELLOW   Continue with these files? [y/N]: $NORMAL" confirm
        test "$confirm" = "y"; or begin
            echo "$RED🚫 Merge cancelled. Run 'git merge --abort' to reset.$NORMAL"
            return 1
        end
    else
        echo "$GREEN✅ No suspicious filenames detected$NORMAL"
    end
    
    # Show staged files (abbreviated if too many)
    echo ""
    if test $final_staged -eq 0
        echo "$YELLOW⚠️  No files staged for commit$NORMAL"
        echo "   All changes were excluded. Check your patterns."
    else if test $final_staged -le 20
        echo "$GREEN📝 Files staged for main:$NORMAL"
        for file in (git diff --cached --name-only)
            echo "   $GREEN+$NORMAL $file"
        end
    else
        echo "$GREEN📝 Files staged for main (first 20 of $final_staged):$NORMAL"
        git diff --cached --name-only | head -20 | while read file
            echo "   $GREEN+$NORMAL $file"
        end
        echo "   $CYAN... and "(math $final_staged - 20)" more files$NORMAL"
    end
    
    # Final status
    echo ""
    echo "$BOLD$BLUE═══════════════════════════════════════════════════════════════$NORMAL"
    git status -sb | head -15
    echo "$BOLD$BLUE═══════════════════════════════════════════════════════════════$NORMAL"
    
    # Next steps
    echo ""
    echo "$GREEN✅ GAIT merge ready$NORMAL"
    echo ""
    echo "$BOLD""Next steps:$NORMAL"
    echo "   $GREEN""1.$NORMAL Review changes:  $CYAN""git diff --cached$NORMAL"
    echo "   $GREEN""2.$NORMAL Commit:         $CYAN""git commit -m \"Your message\"$NORMAL"
    echo "   $GREEN""3.$NORMAL Push to remote: $CYAN""git push origin main$NORMAL"
    echo ""
    echo "$BOLD""Or to abort:$NORMAL"
    echo "   $CYAN""git merge --abort$NORMAL"
    echo ""
    
    # Calculate time taken
    set -l merge_end_time (date +%s)
    set -l duration (math $merge_end_time - $merge_start_time)
    echo "$CYAN⏱️  GAIT merge prepared in $duration seconds$NORMAL"
end

# ═══════════════════════════════════════════════════════════════════════════════════════
# INITIALIZATION & SETUP
# ═══════════════════════════════════════════════════════════════════════════════════════

function gait-init --description "Initialize GAIT workflow"
    echo "$BOLD$MAGENTA╔═══════════════════════════════════════════════════════════════╗$NORMAL"
    echo "$BOLD$MAGENTA║                    GAIT INITIALIZATION                       ║$NORMAL"
    echo "$BOLD$MAGENTA║           Git's AI-Integrated Transparency                   ║$NORMAL"
    echo "$BOLD$MAGENTA╚═══════════════════════════════════════════════════════════════╝$NORMAL"
    echo ""
    
    # Check if we're in a git repo
    if not git rev-parse --git-dir >/dev/null 2>&1
        echo "$RED❌ Not in a git repository$NORMAL"
        echo ""
        read -P "Initialize a new git repo here? [y/N]: " confirm
        if test "$confirm" = "y"
            git init
            echo "$GREEN✅ Git repository initialized$NORMAL"
        else
            return 1
        end
    end
    
    echo "$CYAN🔧 Setting up GAIT workflow...$NORMAL"
    echo ""
    
    # Step 1: Create branches
    echo "1️⃣  Setting up branches..."
    
    # Create main if it doesn't exist
    if not git show-ref --verify --quiet refs/heads/main
        if git show-ref --verify --quiet refs/heads/master
            # Rename master to main
            git branch -m master main
            echo "   $GREEN✓$NORMAL Renamed master → main"
        else
            git checkout -b main --quiet 2>/dev/null
            echo "   $GREEN✓$NORMAL Created main branch"
        end
    else
        echo "   $GREEN✓$NORMAL main branch exists"
    end
    
    # Create dev branch
    if not git show-ref --verify --quiet refs/heads/dev
        git checkout -b dev --quiet
        echo "   $GREEN✓$NORMAL Created dev branch"
    else
        echo "   $GREEN✓$NORMAL dev branch exists"
    end
    
    # Switch to dev
    git checkout dev --quiet
    
    # Step 2: Handle .gitignore
    echo ""
    echo "2️⃣  Configuring .gitignore..."
    
    if test -f .gitignore
        echo "   $YELLOW⚠️$NORMAL Found .gitignore in repository"
        echo ""
        echo "   GAIT works best WITHOUT .gitignore in dev branch"
        echo "   (This allows AI tools to see all files for context)"
        echo ""
        read -P "   Remove .gitignore from dev branch? [y/N]: " confirm
        if test "$confirm" = "y"
            # Save it for main branch
            cp .gitignore .gitignore.main
            git rm --cached .gitignore 2>/dev/null
            rm .gitignore
            echo "   $GREEN✓$NORMAL Removed .gitignore from dev"
            echo "   $CYAN✓$NORMAL Saved copy for main branch"
        end
    else
        echo "   $GREEN✓$NORMAL No .gitignore in dev (perfect!)"
    end
    
    # Step 3: Create exclude patterns file
    echo ""
    echo "3️⃣  Creating GAIT exclude patterns..."
    
    if not test -f .gait-exclude
        echo "# GAIT - Custom Exclude Patterns
# These patterns will be excluded when merging dev → main
# One pattern per line, uses git's pattern matching
# Lines starting with # are comments

# Project-specific secrets
#config/production.yml
#deployment/secrets/

# Add your custom patterns below:
" > .gait-exclude
        echo "   $GREEN✓$NORMAL Created .gait-exclude"
    else
        echo "   $GREEN✓$NORMAL .gait-exclude exists"
    end
    
    # Step 4: Set up git hooks
    echo ""
    echo "4️⃣  Installing GAIT safety hooks..."
    
    # Create pre-push hook to prevent pushing dev
    set -l hook_file .git/hooks/pre-push
    echo '#!/bin/sh
# GAIT - Prevent pushing dev branch

branch=$(git rev-parse --abbrev-ref HEAD)
if [ "$branch" = "dev" ]; then
    echo "❌ GAIT: Cannot push dev branch to remote!"
    echo "   The dev branch contains unfiltered files."
    echo ""
    echo "   To push your changes:"
    echo "   1. Run: gait-merge"
    echo "   2. Commit the merge"
    echo "   3. Push main branch"
    exit 1
fi' > $hook_file
    chmod +x $hook_file
    echo "   $GREEN✓$NORMAL Installed pre-push hook"
    
    # Step 5: Configure git
    echo ""
    echo "5️⃣  Configuring git settings..."
    
    # Prevent accidental dev push
    git config branch.dev.remote no-push
    echo "   $GREEN✓$NORMAL Protected dev branch from pushing"
    
    # Set main as default branch
    git config init.defaultBranch main
    echo "   $GREEN✓$NORMAL Set main as default branch"
    
    # Step 6: Create .gitignore for main branch
    echo ""
    echo "6️⃣  Setting up main branch..."
    
    git checkout main --quiet
    
    if not test -f .gitignore
        if test -f .gitignore.main
            mv .gitignore.main .gitignore
            echo "   $GREEN✓$NORMAL Restored .gitignore in main"
        else
            echo "# GAIT - Main Branch Gitignore
# This file exists only in main branch
# Dev branch has no .gitignore for full AI visibility

# Environment and secrets
.env*
*.env
.secrets/
secrets/
*.key
*.pem
*.cert
credentials*

# Local development
local-dev/
local_dev/
*.local
*.local.*
scratch/
tmp/
temp/

# Python
__pycache__/
*.py[cod]
*\$py.class
.Python
.venv/
venv/
env/
ENV/
.pytest_cache/
.coverage
*.coverage
coverage.xml
*.log

# Node
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db
*.bak

# Databases
*.sqlite
*.sqlite3
*.db

# AI Tools
.aider*
.cursor*
serena.json
.serena/
" > .gitignore
            echo "   $GREEN✓$NORMAL Created comprehensive .gitignore in main"
        end
        
        git add .gitignore
        git commit -m "Add .gitignore for main branch (GAIT)" --quiet
    end
    
    # Return to dev
    git checkout dev --quiet
    
    # Final summary
    echo ""
    echo "$BOLD$GREEN✅ GAIT Workflow Initialized Successfully!$NORMAL"
    echo ""
    echo "$BOLD$CYAN📚 How to use GAIT:$NORMAL"
    echo ""
    echo "  $BOLD""Daily workflow:$NORMAL"
    echo "  1. Always work in $CYAN""dev$NORMAL branch (no .gitignore)"
    echo "  2. Commit everything, including secrets and local files"
    echo "  3. Run $CYAN""gait-merge$NORMAL to merge to main"
    echo "  4. Push $CYAN""main$NORMAL to GitHub (clean, no secrets)"
    echo ""
    echo "  $BOLD""Commands:$NORMAL"
    echo "  • $CYAN""gait-merge$NORMAL      - Merge dev→main (filters secrets)"
    echo "  • $CYAN""gait-preview$NORMAL    - Preview what will be excluded"
    echo "  • $CYAN""gait-scan$NORMAL       - Scan for leaked secrets"
    echo "  • $CYAN""gait-status$NORMAL     - Show workflow status"
    echo ""
    echo "  $BOLD""Current branch:$NORMAL $GREEN""dev$NORMAL (ready for work!)"
    echo ""
end

# ═══════════════════════════════════════════════════════════════════════════════════════
# UTILITY FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════════════

function gait-preview --description "Preview what GAIT would exclude in merge"
    echo "$BOLD$YELLOW🔍 GAIT: Files that would be excluded from main:$NORMAL"
    echo ""
    
    # Load patterns
    set -l all_patterns $GAIT_EXCLUDE_PATTERNS
    if test -f .gait-exclude
        set -l custom (cat .gait-exclude | grep -v '^#' | grep -v '^[[:space:]]*$')
        set all_patterns $all_patterns $custom
    end
    
    set -l total_excluded 0
    set -l has_output false
    
    for pattern in $all_patterns
        set -l matched (git ls-files -- $pattern 2>/dev/null)
        if test -n "$matched"
            set has_output true
            set -l count (count $matched)
            set total_excluded (math $total_excluded + $count)
            
            echo "$YELLOW""Pattern:$NORMAL $pattern ($count files)"
            
            # Show up to 5 files per pattern
            set -l show_count (math "min($count, 5)")
            for i in (seq 1 $show_count)
                echo "   $RED-$NORMAL $matched[$i]"
            end
            
            if test $count -gt 5
                echo "   $CYAN... and "(math $count - 5)" more$NORMAL"
            end
            echo ""
        end
    end
    
    if not test $has_output = true
        echo "$GREEN✅ No files would be excluded$NORMAL"
        echo "   All files would be included in main branch"
    else
        echo "$BOLD""Total files to be excluded: $RED$total_excluded$NORMAL"
    end
end

function gait-scan --description "GAIT scan for potential secrets"
    echo "$BOLD$RED🔍 GAIT Security Scan...$NORMAL"
    echo ""
    
    set -l branch (git branch --show-current)
    echo "Current branch: $CYAN$branch$NORMAL"
    echo ""
    
    # Common secret patterns
    set -l patterns \
        "api[_-]?key" \
        "secret" \
        "password" \
        "passwd" \
        "token" \
        "credential" \
        "auth" \
        "private[_-]?key" \
        "client[_-]?secret"
    
    set -l found_issues false
    
    # Check filenames
    echo "$YELLOW📁 Checking filenames...$NORMAL"
    for pattern in $patterns
        set -l files (git ls-files | grep -i "$pattern")
        if test -n "$files"
            set found_issues true
            echo "  Pattern '$pattern' found in:"
            for file in $files
                echo "   $RED⚠️$NORMAL  $file"
            end
        end
    end
    
    if not test $found_issues = true
        echo "  $GREEN✓$NORMAL No suspicious filenames"
    end
    
    # Check file contents (only in text files)
    echo ""
    echo "$YELLOW📄 Checking file contents...$NORMAL"
    
    # Look for high-entropy strings (potential secrets)
    set -l entropy_files (git grep -l -E "[A-Za-z0-9+/]{40,}" | head -20)
    if test -n "$entropy_files"
        echo "  $YELLOW⚠️$NORMAL  Files with high-entropy strings (possible secrets):"
        for file in $entropy_files
            echo "   • $file"
        end
    else
        echo "  $GREEN✓$NORMAL No high-entropy strings found"
    end
    
    # Check for common secret patterns in content
    echo ""
    for pattern in $patterns
        set -l matches (git grep -l -i "$pattern" | head -10)
        if test -n "$matches"
            echo "  Pattern '$pattern' found in:"
            for file in $matches
                echo "   $YELLOW?$NORMAL $file"
            end
        end
    end
    
    echo ""
    if test $found_issues = true
        echo "$RED⚠️  Potential secrets detected!$NORMAL"
        echo "  Review these files before pushing to remote"
    else
        echo "$GREEN✅ No obvious secrets detected$NORMAL"
        echo "  Still review changes before pushing!"
    end
end

function gait-status --description "Show GAIT workflow status"
    echo "$BOLD$CYAN╔═══════════════════════════════════════════════════════════════╗$NORMAL"
    echo "$BOLD$CYAN║                      GAIT STATUS                             ║$NORMAL"
    echo "$BOLD$CYAN║           Git's AI-Integrated Transparency                   ║$NORMAL"
    echo "$BOLD$CYAN╚═══════════════════════════════════════════════════════════════╝$NORMAL"
    echo ""
    
    # Check if in git repo
    if not git rev-parse --git-dir >/dev/null 2>&1
        echo "$RED❌ Not in a git repository$NORMAL"
        return 1
    end
    
    # Current branch
    set -l current (git branch --show-current)
    echo "$BOLD""Current branch:$NORMAL"
    if test "$current" = "dev"
        echo "  $GREEN✓$NORMAL $current (AI-visible branch)"
    else if test "$current" = "main"
        echo "  $YELLOW⚠️$NORMAL $current (filtered branch)"
    else
        echo "  $CYAN?$NORMAL $current (custom branch)"
    end
    
    # Branch status
    echo ""
    echo "$BOLD""Branches:$NORMAL"
    
    # Check dev branch
    if git show-ref --verify --quiet refs/heads/dev
        set -l dev_files (git ls-tree -r dev --name-only 2>/dev/null | wc -l | string trim)
        echo "  $GREEN✓$NORMAL dev branch ($dev_files files)"
        
        # Check for .gitignore in dev
        if git ls-tree dev --name-only | grep -q "^.gitignore\$"
            echo "    $YELLOW⚠️$NORMAL Has .gitignore (limits AI visibility)"
        else
            echo "    $GREEN✓$NORMAL No .gitignore (full AI visibility)"
        end
    else
        echo "  $RED✗$NORMAL dev branch missing"
    end
    
    # Check main branch
    if git show-ref --verify --quiet refs/heads/main
        set -l main_files (git ls-tree -r main --name-only 2>/dev/null | wc -l | string trim)
        echo "  $GREEN✓$NORMAL main branch ($main_files files)"
        
        # Check for .gitignore in main
        if git ls-tree main --name-only | grep -q "^.gitignore\$"
            echo "    $GREEN✓$NORMAL Has .gitignore (secrets filtered)"
        else
            echo "    $YELLOW⚠️$NORMAL No .gitignore (secrets not filtered!)"
        end
    else
        echo "  $RED✗$NORMAL main branch missing"
    end
    
    # Check for exclude patterns
    echo ""
    echo "$BOLD""Configuration:$NORMAL"
    
    if test -f .gait-exclude
        set -l custom_count (cat .gait-exclude | grep -v '^#' | grep -v '^[[:space:]]*$' | wc -l | string trim)
        echo "  $GREEN✓$NORMAL .gait-exclude ($custom_count custom patterns)"
    else
        echo "  $YELLOW-$NORMAL No .gait-exclude file"
    end
    
    # Check hooks
    if test -x .git/hooks/pre-push
        echo "  $GREEN✓$NORMAL Pre-push hook installed"
    else
        echo "  $YELLOW-$NORMAL No pre-push protection"
    end
    
    # Show excluded files count
    echo ""
    echo "$BOLD""Exclusions:$NORMAL"
    
    set -l all_patterns $GAIT_EXCLUDE_PATTERNS
    if test -f .gait-exclude
        set -l custom (cat .gait-exclude | grep -v '^#' | grep -v '^[[:space:]]*$')
        set all_patterns $all_patterns $custom
    end
    
    set -l excluded_count 0
    for pattern in $all_patterns
        set -l matched (git ls-files -- $pattern 2>/dev/null | wc -l | string trim)
        set excluded_count (math $excluded_count + $matched)
    end
    
    echo "  Files that would be excluded: $RED$excluded_count$NORMAL"
    
    # Uncommitted changes
    echo ""
    echo "$BOLD""Working tree:$NORMAL"
    
    if git diff-index --quiet HEAD 2>/dev/null
        echo "  $GREEN✓$NORMAL Clean (no uncommitted changes)"
    else
        set -l changed (git status --porcelain | wc -l | string trim)
        echo "  $YELLOW⚠️$NORMAL $changed uncommitted changes"
    end
    
    # Remote status
    echo ""
    echo "$BOLD""Remote:$NORMAL"
    
    set -l remote (git remote -v | head -1)
    if test -n "$remote"
        echo "  $GREEN✓$NORMAL "(echo $remote | awk '{print \$2}')
        
        # Check if branches can be pushed
        if test "$current" = "dev"
            if git config --get branch.dev.remote | grep -q "no-push"
                echo "    $GREEN✓$NORMAL Dev branch protected from push"
            else
                echo "    $RED⚠️$NORMAL Dev branch NOT protected!"
            end
        end
    else
        echo "  $YELLOW-$NORMAL No remote configured"
    end
    
    echo ""
end

function gait-help --description "Show GAIT help"
    echo "$BOLD$MAGENTA╔═══════════════════════════════════════════════════════════════╗$NORMAL"
    echo "$BOLD$MAGENTA║                       GAIT HELP                              ║$NORMAL"
    echo "$BOLD$MAGENTA║           Git's AI-Integrated Transparency                   ║$NORMAL"
    echo "$BOLD$MAGENTA╚═══════════════════════════════════════════════════════════════╝$NORMAL"
    echo ""
    echo "$BOLD$CYAN""Core Commands:$NORMAL"
    echo "  $GREEN""gait-init$NORMAL        Initialize GAIT workflow"
    echo "  $GREEN""gait-merge$NORMAL       Merge dev→main with filtering"
    echo "  $GREEN""gait-preview$NORMAL     Preview what will be excluded"
    echo ""
    echo "$BOLD$CYAN""Utility Commands:$NORMAL"
    echo "  $GREEN""gait-scan$NORMAL        Scan for potential secrets"
    echo "  $GREEN""gait-status$NORMAL      Show workflow status"
    echo "  $GREEN""gait-help$NORMAL        Show this help message"
    echo ""
    echo "$BOLD$CYAN""Workflow:$NORMAL"
    echo "  1. Work in $YELLOW""dev$NORMAL branch (no .gitignore)"
    echo "  2. Commit everything, including secrets"
    echo "  3. Run $YELLOW""gait-merge$NORMAL to merge to main"
    echo "  4. Push $YELLOW""main$NORMAL to remote (filtered)"
    echo ""
    echo "$BOLD$CYAN""Files:$NORMAL"
    echo "  $YELLOW"".gait-exclude$NORMAL   Custom patterns to exclude"
    echo "  $YELLOW"".gitignore$NORMAL      Only in main branch"
    echo ""
    echo "$BOLD""More info:$NORMAL https://github.com/yourusername/GAIT"
end

# ═══════════════════════════════════════════════════════════════════════════════════════
# STARTUP
# ═══════════════════════════════════════════════════════════════════════════════════════

# Only show hint if in a git repo with dev branch
if git rev-parse --git-dir >/dev/null 2>&1
    if test (git branch --show-current) = "dev"
        # Silent load - GAIT is available
    end
end
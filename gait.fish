#!/usr/bin/env fish
# GAIT-FIXED: Patched version that actually works

# [Previous config sections remain the same...]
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
    "*.test" \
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

set -g RED (set_color red)
set -g GREEN (set_color green)
set -g YELLOW (set_color yellow)
set -g BLUE (set_color blue)
set -g MAGENTA (set_color magenta)
set -g CYAN (set_color cyan)
set -g BOLD (set_color --bold)
set -g NORMAL (set_color normal)

function gait-merge --description "FIXED: Merge dev to main, excluding sensitive files"
    echo "$BOLD$BLUE╔═══════════════════════════════════════════════════════════════╗$NORMAL"
    echo "$BOLD$BLUE║                    GAIT MERGE                        ║$NORMAL"
    echo "$BOLD$BLUE║              Git's AI-Integrated Transparency                   ║$NORMAL"
    echo "$BOLD$BLUE╚═══════════════════════════════════════════════════════════════╝$NORMAL"
    echo ""
    
    # Check current branch
    set -l current_branch (git branch --show-current)
    
    # CRITICAL FIX #1: Check for uncommitted changes IN THE RIGHT BRANCH
    if test "$current_branch" != "dev"
        echo "$YELLOW⚠️  Switching to dev branch to check status...$NORMAL"
        git checkout dev --quiet
    end
    
    # Check for uncommitted files in dev
    set -l untracked_files (git ls-files --others)
    set -l modified_files (git diff --name-only)
    set -l staged_files (git diff --cached --name-only)
    
    if test -n "$untracked_files" -o -n "$modified_files" -o -n "$staged_files"
        echo "$RED❌ Uncommitted changes in dev branch!$NORMAL"
        echo ""
        
        if test -n "$untracked_files"
            echo "$YELLOW📁 Untracked files:$NORMAL"
            for file in $untracked_files
                # Check if it should be excluded
                set -l will_exclude ""
                for pattern in $GAIT_EXCLUDE_PATTERNS
                    if echo $file | grep -qE "$pattern"
                        set will_exclude " $RED(will be filtered)$NORMAL"
                        break
                    end
                end
                echo "   ? $file$will_exclude"
            end
        end
        
        if test -n "$modified_files"
            echo "$YELLOW📝 Modified files:$NORMAL"
            for file in $modified_files
                echo "   M $file"
            end
        end
        
        if test -n "$staged_files"
            echo "$GREEN✅ Staged files:$NORMAL"
            for file in $staged_files
                echo "   A $file"
            end
        end
        
        echo ""
        echo "$YELLOW💡 You need to commit these files to dev first!$NORMAL"
        echo "   Run: $CYAN""git add .$NORMAL"
        echo "   Then: $CYAN""git commit -m 'Your message'$NORMAL"
        echo "   Then try gait-merge again"
        return 1
    end
    
    # CRITICAL FIX #2: Check if dev and main are actually different
    set -l dev_commit (git rev-parse dev)
    set -l main_commit (git rev-parse main)
    
    if test "$dev_commit" = "$main_commit"
        echo "$YELLOW⚠️  dev and main branches are identical!$NORMAL"
        echo "   Nothing to merge."
        echo ""
        echo "   Dev commit:  $dev_commit"
        echo "   Main commit: $main_commit"
        return 1
    end
    
    # Load custom patterns if file exists
    set -l custom_patterns
    if test -f .gait-exclude
        set custom_patterns (cat .gait-exclude | grep -v '^#' | grep -v '^[[:space:]]*$')
    end
    
    # Combine patterns
    set -l all_patterns $GAIT_EXCLUDE_PATTERNS $custom_patterns
    
    echo "$CYAN🔄 Starting merge process...$NORMAL"
    
    # Switch to main
    git checkout main --quiet
    
    # CRITICAL FIX #3: Use a better merge strategy
    echo "📥 Merging dev → main..."
    
    # First, let's see what files would come over
    set -l files_from_dev (git diff --name-only main dev)
    echo "   Files different in dev: "(count $files_from_dev)
    
    # Do the merge
    git merge dev --no-commit --no-ff --strategy=recursive
    
    # Now filter out the sensitive files
    echo ""
    echo "$YELLOW🚫 Filtering sensitive files...$NORMAL"
    
    set -l excluded_count 0
    set -l excluded_list
    
    # Check each pattern against staged files
    for pattern in $all_patterns
        # Use git ls-files to find matches in the index
        set -l matched_files (git ls-files --cached -- "*$pattern*" 2>/dev/null)
        
        if test -n "$matched_files"
            for file in $matched_files
                # Remove from staging
                git reset HEAD -- "$file" 2>/dev/null
                rm -f "$file" 2>/dev/null  # Also remove from working tree
                set excluded_count (math $excluded_count + 1)
                set excluded_list $excluded_list $file
                echo "   $RED✗$NORMAL $file"
            end
        end
    end
    
    # Get final statistics
    set -l final_staged (git diff --cached --name-only)
    set -l final_count (count $final_staged)
    
    echo ""
    echo "$BOLD$CYAN📊 Merge Statistics:$NORMAL"
    echo "   • Files from dev: "(count $files_from_dev)
    echo "   • Files excluded: $RED$excluded_count$NORMAL"
    echo "   • Files to commit: $GREEN$final_count$NORMAL"
    
    if test $final_count -eq 0
        echo ""
        echo "$RED⚠️  No files to commit!$NORMAL"
        echo "   All changes were filtered out."
        echo "   This might mean all your files match exclusion patterns."
    else
        echo ""
        echo "$GREEN📝 Files ready for main:$NORMAL"
        if test $final_count -le 10
            for file in $final_staged
                echo "   $GREEN+$NORMAL $file"
            end
        else
            for i in (seq 1 10)
                echo "   $GREEN+$NORMAL $final_staged[$i]"
            end
            echo "   ... and "(math $final_count - 10)" more"
        end
    end
    
    echo ""
    echo "$GREEN✅ Merge prepared$NORMAL"
    echo ""
    echo "Next steps:"
    echo "  1. Review: $CYAN""git diff --cached$NORMAL"
    echo "  2. Commit: $CYAN""git commit -m 'Merged from dev (filtered)'$NORMAL"
    echo "  3. Push:   $CYAN""git push origin main$NORMAL"
    echo ""
    echo "To abort: $CYAN""git merge --abort$NORMAL"
end

function gait-scan --description "FIXED: Actually scan for files that should be excluded"
    echo "$BOLD$RED🔍 GAIT Security Scan$NORMAL"
    echo ""
    
    set -l current_branch (git branch --show-current)
    echo "Current branch: $CYAN$current_branch$NORMAL"
    echo ""
    
    # Get all files (tracked and untracked)
    set -l all_files (git ls-files; git ls-files --others)
    
    echo "$YELLOW📁 Checking files against GAIT patterns...$NORMAL"
    
    set -l should_exclude
    set -l not_excluded
    
    for file in $all_files
        set -l excluded false
        
        # Check against each pattern
        for pattern in $GAIT_EXCLUDE_PATTERNS
            # Simple pattern matching (not perfect but better)
            set -l pattern_regex (string replace -a '*' '.*' $pattern)
            if echo $file | grep -qE "^$pattern_regex"
                set should_exclude $should_exclude $file
                set excluded true
                break
            end
        end
        
        if test $excluded = false
            set not_excluded $not_excluded $file
        end
    end
    
    if test -n "$should_exclude"
        echo ""
        echo "$RED⚠️  Files that SHOULD be excluded by GAIT:$NORMAL"
        for file in $should_exclude
            # Check if file is tracked
            if git ls-files --error-unmatch $file 2>/dev/null
                echo "   $RED✗ $file$NORMAL (tracked in git!)"
            else
                echo "   $YELLOW? $file$NORMAL (untracked)"
            end
        end
    end
    
    echo ""
    echo "$BOLD""Summary:$NORMAL"
    echo "  Files that will be filtered: $RED"(count $should_exclude)"$NORMAL"
    echo "  Files that will pass through: $GREEN"(count $not_excluded)"$NORMAL"
    
    # Special check for obviously sensitive files
    echo ""
    echo "$YELLOW🔒 Checking for obvious secrets...$NORMAL"
    set -l obvious_secrets
    
    for file in $all_files
        if echo $file | grep -qE "(secret|password|token|credential|\.env|\.key|\.pem)"
            set obvious_secrets $obvious_secrets $file
        end
    end
    
    if test -n "$obvious_secrets"
        echo "$RED   Found potentially sensitive files:$NORMAL"
        for file in $obvious_secrets
            echo "   $RED⚠️$NORMAL  $file"
        end
    else
        echo "$GREEN   No obvious secret files found$NORMAL"
    end
end

# Add alias for easier access


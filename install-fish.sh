#!/usr/bin/env fish
# Install script for Git AI Workflow (Fish shell)

echo "🚀 Installing Git AI Workflow for Fish..."

# Check if fish config directory exists
if not test -d ~/.config/fish
    echo "❌ Fish config directory not found"
    echo "   Are you sure you're using Fish shell?"
    exit 1
end

# Copy the workflow file
echo "📦 Installing git-ai-workflow.fish..."
cp git-ai-workflow.fish ~/.config/fish/

# Check if already sourced in config.fish
if grep -q "git-ai-workflow.fish" ~/.config/fish/config.fish
    echo "✅ Already configured in config.fish"
else
    echo "📝 Adding to config.fish..."
    echo "" >> ~/.config/fish/config.fish
    echo "# Git AI Workflow - No .gitignore development" >> ~/.config/fish/config.fish
    echo "source ~/.config/fish/git-ai-workflow.fish" >> ~/.config/fish/config.fish
    echo "✅ Added to config.fish"
end

echo ""
echo "✨ Installation complete!"
echo ""
echo "🎯 Next steps:"
echo "1. Restart your shell: exec fish"
echo "2. Navigate to a project: cd your-project"
echo "3. Initialize workflow: git-ai-init"
echo "4. Start developing with full AI visibility!"
echo ""
echo "📚 For help: git-ai-help"
#!/usr/bin/env fish
# GAIT Installer for Fish Shell

echo "🚀 Installing GAIT - Git's AI-Integrated Transparency"
echo ""

# Check if fish config directory exists
if not test -d ~/.config/fish
    echo "❌ Fish config directory not found"
    echo "   Are you sure you're using Fish shell?"
    exit 1
end

# Copy GAIT to fish config
echo "📦 Installing GAIT..."
cp gait.fish ~/.config/fish/gait.fish

# Check if already sourced
if grep -q "source.*gait.fish" ~/.config/fish/config.fish
    echo "✅ GAIT already configured in config.fish"
else
    echo "📝 Adding to config.fish..."
    echo "" >> ~/.config/fish/config.fish
    echo "# GAIT - Git's AI-Integrated Transparency" >> ~/.config/fish/config.fish
    echo "source ~/.config/fish/gait.fish" >> ~/.config/fish/config.fish
    echo "✅ Added GAIT to config.fish"
end

echo ""
echo "✨ GAIT Installation Complete!"
echo ""
echo "🎯 Next steps:"
echo "1. Restart your shell: exec fish"
echo "2. Navigate to a project: cd your-project"
echo "3. Initialize GAIT: gait-init"
echo "4. Start developing with full AI visibility!"
echo ""
echo "📚 Commands:"
echo "   • gait-init    - Initialize GAIT workflow"
echo "   • gait-merge   - Merge dev→main (filtered)"
echo "   • gait-status  - Show workflow status"
echo "   • gait-help    - Show all commands"
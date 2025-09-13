#!/bin/bash

# CallAI Tracker - Git Repository Setup Script
# This script helps you initialize and push your project to GitHub

echo "🚀 CallAI Tracker - Git Setup"
echo "=============================="

# Check if git is available
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Please install Git first."
    exit 1
fi

# Initialize git repository if not already done
if [ ! -d ".git" ]; then
    echo "📂 Initializing Git repository..."
    git init
    git branch -M main
else
    echo "✅ Git repository already initialized"
fi

# Add all files
echo "📁 Adding files to Git..."
git add .

# Create initial commit
echo "💾 Creating initial commit..."
git commit -m "Initial commit: CallAI Tracker with GitHub Actions"

# Check if remote origin exists
if git remote get-url origin &> /dev/null; then
    echo "✅ Remote origin already configured"
else
    echo ""
    echo "🔗 To push to GitHub, you need to add a remote origin."
    echo "First, create a new repository on GitHub, then run:"
    echo ""
    echo "git remote add origin https://github.com/yourusername/call-ai-tracker.git"
    echo "git push -u origin main"
    echo ""
    echo "Replace 'yourusername' with your actual GitHub username"
fi

echo ""
echo "✅ Git setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Create a new repository on GitHub"
echo "2. Add the remote origin (see command above)"
echo "3. Push your code: git push -u origin main"
echo "4. GitHub Actions will automatically build APKs on every push!"
echo ""
echo "🎯 To create a release:"
echo "git tag v1.0.0"
echo "git push origin v1.0.0"
echo ""
#!/bin/bash
# setup-chrome-devtools-mcp.sh
# Setup script for Chrome DevTools MCP

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Chrome DevTools MCP Setup Script${NC}"
echo "========================================"

# Function to print status
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check prerequisites
echo "Checking prerequisites..."

# Check Node.js
if command -v node &> /dev/null; then
    node_version=$(node --version | cut -d'v' -f2)
    node_major=$(echo $node_version | cut -d'.' -f1)
    if [ "$node_major" -ge 20 ]; then
        print_status "Node.js $node_version (>= v20.19 required)"
    else
        print_error "Node.js $node_version found, but v20.19 or newer is required"
        exit 1
    fi
else
    print_error "Node.js not found. Please install Node.js v20.19 or newer"
    exit 1
fi

# Check npm
if command -v npm &> /dev/null; then
    print_status "npm $(npm --version)"
else
    print_error "npm not found"
    exit 1
fi

# Check Chrome
if command -v google-chrome &> /dev/null; then
    print_status "Google Chrome found"
elif command -v chrome &> /dev/null; then
    print_status "Chrome found"
elif command -v chromium-browser &> /dev/null; then
    print_status "Chromium found"
else
    print_warning "Chrome/Chromium not found in PATH. Some features may not work."
    echo "  You may need to install Chrome or add it to your PATH."
fi

# Install mcporter globally
echo ""
echo "Installing mcporter..."
if npm install -g mcporter; then
    print_status "mcporter installed successfully"
else
    print_error "Failed to install mcporter"
    exit 1
fi

# Verify mcporter installation
if command -v mcporter &> /dev/null; then
    mcporter_version=$(mcporter --version 2>/dev/null || echo "unknown")
    print_status "mcporter $mcporter_version installed"
else
    print_error "mcporter not found in PATH after installation"
    exit 1
fi

# Configure chrome-devtools-mcp
echo ""
echo "Configuring chrome-devtools-mcp..."

# Remove existing configuration if it exists
if mcporter list 2>/dev/null | grep -q "chrome-devtools"; then
    echo "Removing existing chrome-devtools configuration..."
    mcporter config remove chrome-devtools 2>/dev/null || true
fi

# Ask for configuration mode
echo ""
echo "Select configuration mode:"
echo "1) Standard mode (opens Chrome with UI)"
echo "2) Auto-connect mode (Chrome 144+ with remote debugging)"
echo "3) Connect to existing Chrome instance"
echo "4) Headless mode (no UI, for automation)"
echo "5) Custom configuration"
echo ""
read -p "Enter choice [1-5]: " config_choice

case $config_choice in
    1)
        # Standard mode
        config_name="chrome-devtools"
        config_args='["-y", "chrome-devtools-mcp@latest"]'
        print_status "Configuring standard mode..."
        ;;
    2)
        # Auto-connect mode
        config_name="chrome-devtools-autoconnect"
        config_args='["-y", "chrome-devtools-mcp@latest", "--autoConnect"]'
        print_status "Configuring auto-connect mode..."
        print_warning "Note: Enable remote debugging in Chrome at chrome://inspect/#remote-debugging"
        ;;
    3)
        # Connect to existing instance
        config_name="chrome-devtools-connected"
        config_args='["-y", "chrome-devtools-mcp@latest", "--browser-url=http://127.0.0.1:9222"]'
        print_status "Configuring connection to existing Chrome instance..."
        print_warning "Note: Start Chrome with: google-chrome --remote-debugging-port=9222"
        ;;
    4)
        # Headless mode
        config_name="chrome-devtools-headless"
        config_args='["-y", "chrome-devtools-mcp@latest", "--headless"]'
        print_status "Configuring headless mode..."
        ;;
    5)
        # Custom configuration
        read -p "Enter configuration name: " config_name
        read -p "Enter additional arguments (e.g., --headless --no-sandbox): " custom_args
        if [ -n "$custom_args" ]; then
            # Convert space-separated args to JSON array
            IFS=' ' read -ra args_array <<< "$custom_args"
            json_args='["-y", "chrome-devtools-mcp@latest"'
            for arg in "${args_array[@]}"; do
                json_args="$json_args, \"$arg\""
            done
            json_args="$json_args]"
            config_args="$json_args"
        else
            config_args='["-y", "chrome-devtools-mcp@latest"]'
        fi
        print_status "Configuring custom mode: $config_name"
        ;;
    *)
        print_error "Invalid choice. Using standard mode."
        config_name="chrome-devtools"
        config_args='["-y", "chrome-devtools-mcp@latest"]'
        ;;
esac

# Create the configuration
echo "Creating configuration: $config_name"
if mcporter config add "$config_name" --command npx --args "$config_args"; then
    print_status "Configuration created successfully"
else
    print_error "Failed to create configuration"
    exit 1
fi

# Test the configuration
echo ""
echo "Testing configuration..."

# List MCP servers
if mcporter list | grep -q "$config_name"; then
    print_status "Configuration found in mcporter list"
else
    print_error "Configuration not found in mcporter list"
    exit 1
fi

# Test basic functionality (skip if headless and no display)
if [ "$config_choice" != "4" ] || [ -n "$DISPLAY" ]; then
    echo "Testing basic functionality..."
    
    # Try to list pages (may fail if Chrome not running, that's OK)
    if mcporter call "$config_name".list_pages 2>/dev/null; then
        print_status "Basic functionality test passed"
    else
        print_warning "Could not list pages (Chrome may not be running)"
        print_warning "This is normal if Chrome isn't started yet"
    fi
else
    print_warning "Skipping functionality test (headless mode without display)"
fi

# Create example script
echo ""
echo "Creating example automation script..."

cat > example-automation.sh << 'EOF'
#!/bin/bash
# Example automation script for Chrome DevTools MCP

set -e

echo "Starting Chrome DevTools MCP automation example..."

# Configuration
CONFIG_NAME="chrome-devtools"  # Change this to your configuration name

# Test connection
echo "Testing connection to $CONFIG_NAME..."
if mcporter list | grep -q "$CONFIG_NAME"; then
    echo "✓ Connection available"
else
    echo "✗ Connection not available. Check your configuration."
    exit 1
fi

# List open pages
echo "Listing open pages..."
mcporter call "$CONFIG_NAME".list_pages

# Navigate to example.com
echo "Navigating to example.com..."
mcporter call "$CONFIG_NAME".navigate_page url="https://example.com"

# Wait for page to load
echo "Waiting for page to load..."
mcporter call "$CONFIG_NAME".wait_for text='["Example Domain"]' timeout="10000"

# Take screenshot
echo "Taking screenshot..."
mcporter call "$CONFIG_NAME".take_screenshot filePath="example-screenshot.png"

# Get page title
echo "Getting page title..."
title_result=$(mcporter call "$CONFIG_NAME".evaluate_script function="() => document.title")
title=$(echo "$title_result" | grep -o '"result":"[^"]*"' | cut -d'"' -f4)
echo "Page title: $title"

echo "Automation example completed successfully!"
EOF

chmod +x example-automation.sh
print_status "Created example-automation.sh"

# Create quick reference
cat > quick-reference.md << 'EOF'
# Chrome DevTools MCP Quick Reference

## Basic Commands

### Configuration
```bash
# List configurations
mcporter list

# Test connection
mcporter call chrome-devtools.list_pages

# Get tool schema
mcporter list chrome-devtools --schema
```

### Navigation
```bash
# Navigate to URL
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Go back/forward
mcporter call chrome-devtools.navigate_page type="back"
mcporter call chrome-devtools.navigate_page type="forward"

# Reload
mcporter call chrome-devtools.navigate_page type="reload"
```

### Interaction
```bash
# Take snapshot (get element UIDs)
mcporter call chrome-devtools.take_snapshot

# Click element
mcporter call chrome-devtools.click uid="element-uid"

# Fill form field
mcporter call chrome-devtools.fill uid="input-uid" value="text"
```

### Content
```bash
# Take screenshot
mcporter call chrome-devtools.take_screenshot

# Execute JavaScript
mcporter call chrome-devtools.evaluate_script function="() => document.title"

# Wait for text
mcporter call chrome-devtools.wait_for text='["Loading"]' timeout="10000"
```

## Common Issues

1. **Connection failed**: Ensure Chrome is running with remote debugging
2. **Element not found**: Take a fresh snapshot after page changes
3. **Timeout errors**: Increase timeout parameter
4. **Chrome not starting**: Check Chrome installation and permissions

## Getting Help

- Run `mcporter list chrome-devtools --tools` to see all available tools
- Check the SKILL.md file for detailed documentation
- See references/ directory for examples and configuration guides
EOF

print_status "Created quick-reference.md"

# Final instructions
echo ""
echo -e "${GREEN}Setup completed successfully!${NC}"
echo ""
echo "Next steps:"
echo "1. Review the configuration:"
echo "   mcporter list"
echo ""
echo "2. Run the example script:"
echo "   ./example-automation.sh"
echo ""
echo "3. Check the documentation:"
echo "   cat quick-reference.md"
echo ""
echo "4. For detailed examples, see the references/ directory"
echo ""
echo "Note: If using auto-connect or connected mode, ensure Chrome is"
echo "      running with remote debugging enabled."
echo ""
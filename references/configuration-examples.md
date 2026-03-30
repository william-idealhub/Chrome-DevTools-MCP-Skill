# Chrome DevTools MCP Configuration Examples

## Basic Configuration

### Standard Configuration (UI Mode)
```bash
# Configure with default settings (opens Chrome with UI)
mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest"]'
```

### Configuration File
```json
{
  "mcpServers": {
    "chrome-devtools": {
      "command": "npx",
      "args": [
        "[\"-y\", \"chrome-devtools-mcp@latest\"]"
      ]
    }
  }
}
```

## Connection Modes

### 1. Auto-Connect Mode (Recommended for Chrome 144+)
Connect to Chrome with remote debugging already enabled via chrome://inspect/#remote-debugging.

```bash
# Configure auto-connect
mcporter config add chrome-devtools-autoconnect --command npx --args '["-y", "chrome-devtools-mcp@latest", "--autoConnect"]'
```

**Setup Steps:**
1. Open Chrome and go to `chrome://inspect/#remote-debugging`
2. Enable "Discover USB devices" and "Discover network targets"
3. Configure as above
4. The MCP server will automatically connect to available Chrome instances

### 2. Connect to Existing Chrome Instance
Connect to Chrome already running with remote debugging.

```bash
# Start Chrome with remote debugging
google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/chrome-profile

# Configure connection to existing instance
mcporter config add chrome-devtools-connected --command npx --args '["-y", "chrome-devtools-mcp@latest", "--browser-url=http://127.0.0.1:9222"]'
```

**Configuration File:**
```json
{
  "mcpServers": {
    "chrome-devtools-connected": {
      "command": "npx",
      "args": [
        "[\"-y\", \"chrome-devtools-mcp@latest\", \"--browser-url=http://127.0.0.1:9222\"]"
      ]
    }
  }
}
```

### 3. Headless Mode
Run Chrome without UI (for automated testing).

```bash
# Configure headless mode
mcporter config add chrome-devtools-headless --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless"]'
```

**With Additional Options:**
```bash
# Headless with specific window size
mcporter config add chrome-devtools-headless-custom --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless", "--window-size=1920,1080"]'

# Headless with GPU disabled (for some environments)
mcporter config add chrome-devtools-headless-nogpu --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless", "--disable-gpu"]'
```

### 4. Isolated Context Mode
Create isolated browser contexts (separate cookies/storage).

```bash
# Configure with isolated context
mcporter config add chrome-devtools-isolated --command npx --args '["-y", "chrome-devtools-mcp@latest", "--isolated"]'
```

## Advanced Configuration Examples

### With Custom Chrome Executable
```bash
# Specify custom Chrome path
mcporter config add chrome-devtools-custom --command npx --args '["-y", "chrome-devtools-mcp@latest", "--chrome-executable=/usr/bin/google-chrome-stable"]'
```

### With Proxy Settings
```bash
# Configure with proxy
mcporter config add chrome-devtools-proxy --command npx --args '["-y", "chrome-devtools-mcp@latest", "--proxy-server=http://proxy.example.com:8080"]'

# With authentication
mcporter config add chrome-devtools-proxy-auth --command npx --args '["-y", "chrome-devtools-mcp@latest", "--proxy-server=http://user:pass@proxy.example.com:8080"]'
```

### With User Data Directory
Persist browser data across sessions.

```bash
# Configure with persistent profile
mcporter config add chrome-devtools-persistent --command npx --args '["-y", "chrome-devtools-mcp@latest", "--user-data-dir=/home/user/chrome-profile"]'
```

### With Additional Chrome Flags
```bash
# Disable sandbox (for some Docker/container environments)
mcporter config add chrome-devtools-nosandbox --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox"]'

# Disable extensions
mcporter config add chrome-devtools-noextensions --command npx --args '["-y", "chrome-devtools-mcp@latest", "--disable-extensions"]'

# Disable GPU (for headless on some systems)
mcporter config add chrome-devtools-nogpu --command npx --args '["-y", "chrome-devtools-mcp@latest", "--disable-gpu"]'

# Multiple flags
mcporter config add chrome-devtools-flags --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox", "--disable-dev-shm-usage", "--disable-gpu"]'
```

## Environment-Specific Configurations

### Docker Container Configuration
```bash
# Typical Docker configuration
mcporter config add chrome-devtools-docker --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox", "--disable-dev-shm-usage", "--headless"]'
```

**Dockerfile Example:**
```dockerfile
FROM node:20-alpine

# Install Chrome and dependencies
RUN apk add --no-cache \
    chromium \
    nss \
    freetype \
    harfbuzz \
    ca-certificates \
    ttf-freefont

# Install mcporter
RUN npm install -g mcporter

# Configure chrome-devtools-mcp
RUN mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox", "--disable-dev-shm-usage", "--headless"]'
```

### CI/CD Pipeline Configuration
```yaml
# GitHub Actions example
jobs:
  browser-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          
      - name: Install dependencies
        run: |
          npm install -g mcporter
          sudo apt-get update
          sudo apt-get install -y wget --no-install-recommends
          wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
          sudo sh -c 'echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google.list'
          sudo apt-get update
          sudo apt-get install -y google-chrome-stable --no-install-recommends
          
      - name: Configure mcporter
        run: |
          mcporter config add chrome-devtools-ci --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox", "--disable-dev-shm-usage", "--headless"]'
          
      - name: Run browser tests
        run: |
          # Your test commands here
          mcporter list
          mcporter call chrome-devtools.navigate_page url="https://example.com"
```

### Development vs Production Configurations

**Development Configuration:**
```bash
# Development - with UI for debugging
mcporter config add chrome-devtools-dev --command npx --args '["-y", "chrome-devtools-mcp@latest"]'
```

**Production Configuration:**
```bash
# Production - headless with stability flags
mcporter config add chrome-devtools-prod --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless", "--no-sandbox", "--disable-dev-shm-usage"]'
```

## Multiple Configuration Management

### Listing Configurations
```bash
# List all MCP servers
mcporter list

# List specific server details
mcporter list chrome-devtools --schema
```

### Switching Between Configurations
```bash
# Remove existing configuration
mcporter config remove chrome-devtools

# Add new configuration
mcporter config add chrome-devtools-new --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless"]'
```

### Testing Configuration
```bash
# Test basic functionality
mcporter call chrome-devtools.list_pages

# Test navigation
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Test screenshot
mcporter call chrome-devtools.take_screenshot
```

## Troubleshooting Configuration Issues

### Common Configuration Problems

1. **Connection Refused**
   ```bash
   # Check if Chrome is running with remote debugging
   ps aux | grep chrome
   
   # Check if port is listening
   netstat -tlnp | grep 9222
   
   # Start Chrome correctly
   google-chrome --remote-debugging-port=9222
   ```

2. **Chrome Not Found**
   ```bash
   # Check Chrome installation
   which google-chrome
   which chrome
   
   # Specify custom path
   mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest", "--chrome-executable=/usr/bin/google-chrome-stable"]'
   ```

3. **Permission Errors**
   ```bash
   # Run with no-sandbox flag
   mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox"]'
   
   # Or adjust system permissions
   sudo chmod 755 /home/user/.config/google-chrome
   ```

### Configuration Validation Script
```bash
#!/bin/bash
# validate-config.sh

set -e

echo "Validating Chrome DevTools MCP configuration..."

# Check mcporter installation
if ! command -v mcporter &> /dev/null; then
    echo "Error: mcporter not found. Install with: npm install -g mcporter"
    exit 1
fi

# Check Chrome installation
if ! command -v google-chrome &> /dev/null && ! command -v chrome &> /dev/null; then
    echo "Warning: Chrome not found in PATH. Some configurations may fail."
fi

# List configured servers
echo "Configured MCP servers:"
mcporter list

# Test connection if chrome-devtools is configured
if mcporter list | grep -q "chrome-devtools"; then
    echo "Testing chrome-devtools connection..."
    if mcporter call chrome-devtools.list_pages > /dev/null 2>&1; then
        echo "✓ Connection successful"
    else
        echo "✗ Connection failed"
    fi
else
    echo "Note: chrome-devtools not configured. Run:"
    echo "  mcporter config add chrome-devtools --command npx --args '[\"-y\", \"chrome-devtools-mcp@latest\"]'"
fi

echo "Validation complete"
```

## Best Practices for Configuration

1. **Use Descriptive Names**: Name configurations based on their purpose
   ```bash
   mcporter config add chrome-devtools-dev-ui
   mcporter config add chrome-devtools-prod-headless
   mcporter config add chrome-devtools-test-autoconnect
   ```

2. **Document Configurations**: Keep notes on what each configuration is for
3. **Test After Changes**: Always test configuration after modifying
4. **Version Control**: Consider storing common configurations in version control
5. **Environment Variables**: Use environment variables for sensitive data
   ```bash
   # Instead of hardcoding in configuration
   export CHROME_PROFILE="/path/to/profile"
   mcporter config add chrome-devtools --command npx --args "[\"-y\", \"chrome-devtools-mcp@latest\", \"--user-data-dir=$CHROME_PROFILE\"]"
   ```

6. **Regular Updates**: Keep chrome-devtools-mcp updated
   ```bash
   # Update to latest version
   npx -y chrome-devtools-mcp@latest --help
   # Then reconfigure if needed
   ```
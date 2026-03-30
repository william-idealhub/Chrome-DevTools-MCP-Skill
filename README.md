# Chrome DevTools MCP Skill

A skill for browser automation using Chrome DevTools Protocol (CDP) via the chrome-devtools-mcp server and mcporter CLI.

## Overview

This skill provides a comprehensive framework for automating browser interactions across any website using Chrome MCP Server. It includes setup instructions, common workflows, and examples for AI-controlled browser automation.

## Features

- **Browser Automation**: Navigate, click, fill forms, take screenshots
- **Content Extraction**: Extract text, HTML, and structured data from web pages
- **Performance Testing**: Run performance traces and Lighthouse audits
- **Debugging Tools**: Monitor console messages and network requests
- **Multiple Connection Modes**: Standard, auto-connect, headless, and more
- **Cross-Platform**: Works on Linux, macOS, and Windows (with Chrome installed)

## Quick Start

### Prerequisites
1. Chrome Browser (latest stable version)
2. Node.js v20.19 or newer
3. mcporter CLI: `npm install -g mcporter`

### Basic Setup
```bash
# Install mcporter
npm install -g mcporter

# Configure chrome-devtools-mcp
mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest"]'

# Test connection
mcporter list
mcporter call chrome-devtools.list_pages
```

### Using the Setup Script
```bash
# Run the interactive setup script
./scripts/setup-chrome-devtools-mcp.sh

# Or run specific configuration
./scripts/setup-chrome-devtools-mcp.sh --auto-connect
```

## Directory Structure

```
chrome-devtools-mcp/
├── SKILL.md                    # Main skill documentation
├── README.md                   # This file
├── scripts/                    # Automation scripts
│   ├── setup-chrome-devtools-mcp.sh    # Interactive setup script
│   ├── test-basic-functionality.sh     # Basic functionality tests
│   └── browser-automation-example.py   # Python automation examples
└── references/                 # Detailed references
    ├── tool-reference.md       # Complete tool reference
    ├── configuration-examples.md # Configuration examples
    └── workflow-examples.md    # Workflow examples
```

## Common Use Cases

### 1. Website Navigation and Screenshots
```bash
# Navigate to website
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Take screenshot
mcporter call chrome-devtools.take_screenshot filePath="screenshot.png"

# Get page title
mcporter call chrome-devtools.evaluate_script function="() => document.title"
```

### 2. Form Automation
```bash
# Fill form fields
mcporter call chrome-devtools.fill uid="username-field" value="testuser"
mcporter call chrome-devtools.fill uid="password-field" value="testpass"

# Submit form
mcporter call chrome-devtools.click uid="submit-button"
```

### 3. Data Extraction
```bash
# Extract structured data
mcporter call chrome-devtools.evaluate_script function="() => {
  const products = Array.from(document.querySelectorAll('.product'));
  return products.map(p => ({
    name: p.querySelector('.name').innerText,
    price: p.querySelector('.price').innerText
  }));
}"
```

## Configuration Modes

### Standard Mode (with UI)
```bash
mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest"]'
```

### Auto-Connect Mode (Chrome 144+)
```bash
mcporter config add chrome-devtools-autoconnect --command npx --args '["-y", "chrome-devtools-mcp@latest", "--autoConnect"]'
```

### Headless Mode (no UI)
```bash
mcporter config add chrome-devtools-headless --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless"]'
```

### Connect to Existing Chrome
```bash
# Start Chrome with remote debugging
google-chrome --remote-debugging-port=9222

# Configure connection
mcporter config add chrome-devtools-connected --command npx --args '["-y", "chrome-devtools-mcp@latest", "--browser-url=http://127.0.0.1:9222"]'
```

## Troubleshooting

### Common Issues

1. **Connection Failed**
   ```bash
   # Check Chrome installation
   which google-chrome
   
   # Check if Chrome is running with remote debugging
   ps aux | grep chrome
   
   # Test basic connection
   mcporter list
   ```

2. **Element Not Found**
   ```bash
   # Always take fresh snapshot after navigation
   mcporter call chrome-devtools.take_snapshot
   
   # Element UIDs change after page updates
   ```

3. **Timeout Errors**
   ```bash
   # Increase timeout
   mcporter call chrome-devtools.navigate_page url="https://example.com" timeout="60000"
   mcporter call chrome-devtools.wait_for text='["Loading"]' timeout="30000"
   ```

4. **Permission Errors**
   ```bash
   # Use no-sandbox flag for some environments
   mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest", "--no-sandbox"]'
   ```

## Examples

### Run Basic Test
```bash
./scripts/test-basic-functionality.sh
```

### Run Python Example
```bash
python3 scripts/browser-automation-example.py
```

### Create Daily Report Script
```bash
#!/bin/bash
# daily-report.sh

# Navigate to dashboard
mcporter call chrome-devtools.navigate_page url="https://admin.example.com"

# Take screenshot
mcporter call chrome-devtools.take_screenshot filePath="daily-report-$(date +%Y%m%d).png"

# Extract metrics
metrics=$(mcporter call chrome-devtools.evaluate_script function="() => {
  return {
    visitors: document.querySelector('.visitor-count').innerText,
    sales: document.querySelector('.sales-count').innerText,
    timestamp: new Date().toISOString()
  };
}")

echo "Daily Report:"
echo "$metrics" | jq '.result'
```

## Best Practices

1. **Always Take Snapshots**: Element UIDs change with page updates
2. **Add Realistic Delays**: Avoid rapid-fire commands that look like bots
3. **Error Handling**: Check command outputs and handle failures
4. **Session Management**: Use persistent profiles for logged-in sessions
5. **Resource Cleanup**: Close pages and browsers when done

## Security Notes

- Never hardcode credentials in scripts
- Use environment variables for sensitive data
- Be cautious with remote debugging ports
- Review chrome-devtools-mcp privacy settings
- Respect website terms of service and robots.txt

## Resources

- [Chrome DevTools Protocol Documentation](https://chromedevtools.github.io/devtools-protocol/)
- [chrome-devtools-mcp GitHub](https://github.com/modelcontextprotocol/servers/tree/main/src/chrome-devtools-mcp)
- [MCP Specification](https://spec.modelcontextprotocol.io/)
- [mcporter Documentation](https://github.com/modelcontextprotocol/mcporter)

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review the detailed references in `references/`
3. Check the mcporter and chrome-devtools-mcp documentation
4. Ensure Chrome and Node.js are up to date

---

**Note**: Always use browser automation responsibly and in accordance with website terms of service.
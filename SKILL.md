---
name: chrome-devtools-mcp
description: Use chrome-devtools-mcp via mcporter for general browser automation and Chrome DevTools Protocol integration. This skill provides setup instructions, common workflows, and mcporter commands for automating browser interactions across any website using Chrome MCP Server.
---

# Chrome DevTools MCP Skill

## Overview

This skill enables browser automation using Chrome DevTools Protocol (CDP) via the chrome-devtools-mcp server and mcporter CLI. It provides a structured approach to automate browser interactions for any website through AI-controlled browser automation.

## Quick Start

### Prerequisites

1. **Chrome Browser** - Latest stable version
2. **Node.js** - v20.19 or newer
3. **mcporter CLI** - Install via npm: `npm install -g mcporter`
4. **chrome-devtools-mcp** - Will be installed via npx when needed

### Installation Steps

1. **Install Required Packages**:
   ```bash
   npm install -g mcporter
   ```

2. **Configure mcporter with chrome-devtools-mcp**:
   ```bash
   # Option 1: Standard mode (with UI)
   mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest"]'
   
   # Option 2: Connect to existing Chrome instance
   # First, start Chrome with remote debugging:
   # google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/chrome-profile
   # Then configure:
   mcporter config add chrome-devtools-connected --command npx --args '["-y", "chrome-devtools-mcp@latest", "--browser-url=http://127.0.0.1:9222"]'
   
   # Option 3: Auto-connect (Chrome 144+ with remote debugging enabled via chrome://inspect/#remote-debugging)
   mcporter config add chrome-devtools-autoconnect --command npx --args '["-y", "chrome-devtools-mcp@latest", "--autoConnect"]'
   
   # Option 4: Headless mode (for automated testing)
   mcporter config add chrome-devtools-headless --command npx --args '["-y", "chrome-devtools-mcp@latest", "--headless"]'
   ```

## Core Workflows

### 1. Setup and Connection

**Verify Connection**:
```bash
# List available MCP servers
mcporter list

# Check chrome-devtools-mcp tools
mcporter list chrome-devtools --schema
```

**Test Basic Browser Control**:
```bash
# Open a website
mcporter call chrome-devtools.navigate_page url="https://example.com"

# List open pages
mcporter call chrome-devtools.list_pages

# Take screenshot
mcporter call chrome-devtools.take_screenshot
```

### 2. Browser Automation Fundamentals

**Basic Navigation**:
```bash
# Navigate to URL
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Navigate back/forward
mcporter call chrome-devtools.navigate_page type="back"
mcporter call chrome-devtools.navigate_page type="forward"

# Reload page
mcporter call chrome-devtools.navigate_page type="reload"

# Open new tab
mcporter call chrome-devtools.new_page url="https://another-example.com"
```

**Element Interaction**:
```bash
# Take snapshot to get element UIDs
mcporter call chrome-devtools.take_snapshot

# Click element by UID
mcporter call chrome-devtools.click uid="element-uid-from-snapshot"

# Fill form field
mcporter call chrome-devtools.fill uid="input-uid" value="text to enter"

# Hover over element
mcporter call chrome-devtools.hover uid="element-uid"

# Double click
mcporter call chrome-devtools.click uid="element-uid" dblClick=true
```

**Content Extraction**:
```bash
# Evaluate JavaScript on page
mcporter call chrome-devtools.evaluate_script function="() => document.title"

# Extract all text content
mcporter call chrome-devtools.evaluate_script function="() => document.body.innerText"

# Extract specific elements
mcporter call chrome-devtools.evaluate_script function="() => Array.from(document.querySelectorAll('h1, h2, h3')).map(h => h.innerText).join('\n')"

# Get page HTML
mcporter call chrome-devtools.evaluate_script function="() => document.documentElement.outerHTML"
```

### 3. Advanced Automation Patterns

**Form Automation**:
```bash
# Fill multiple form fields
mcporter call chrome-devtools.fill_form elements='["input-uid-1:value1", "input-uid-2:value2", "select-uid:option-value"]'

# Handle file uploads
mcporter call chrome-devtools.upload_file uid="file-input-uid" filePath="/path/to/file.jpg"

# Handle dialogs
mcporter call chrome-devtools.handle_dialog action="accept"
mcporter call chrome-devtools.handle_dialog action="dismiss"
```

**Waiting and Timing**:
```bash
# Wait for text to appear
mcporter call chrome-devtools.wait_for text='["Loading complete", "Success"]' timeout="10000"

# Wait for element (using JavaScript)
mcporter call chrome-devtools.evaluate_script function="() => new Promise(resolve => { const check = () => { if (document.querySelector('.target-element')) { resolve(true); } else { setTimeout(check, 100); } }; check(); })"
```

**Performance and Debugging**:
```bash
# Start performance trace
mcporter call chrome-devtools.performance_start_trace

# ... perform actions ...

# Stop and analyze trace
mcporter call chrome-devtools.performance_stop_trace
mcporter call chrome-devtools.performance_analyze_insight insightSetId="trace-id" insightName="DocumentLatency"

# Get console messages
mcporter call chrome-devtools.list_console_messages

# Monitor network requests
mcporter call chrome-devtools.list_network_requests
```

**Browser Emulation**:
```bash
# Emulate mobile device
mcporter call chrome-devtools.emulate viewport="375x812x3,mobile,touch"

# Emulate network conditions
mcporter call chrome-devtools.emulate networkConditions="Slow 3G"

# Emulate geolocation
mcporter call chrome-devtools.emulate geolocation="37.7749x-122.4194"

# Emulate dark mode
mcporter call chrome-devtools.emulate colorScheme="dark"
```

### 4. Common Use Cases

**Web Scraping Workflow**:
```bash
# Navigate to target site
mcporter call chrome-devtools.navigate_page url="https://target-site.com"

# Wait for content
mcporter call chrome-devtools.wait_for text='["Products", "Items"]' timeout="5000"

# Extract data
mcporter call chrome-devtools.evaluate_script function="() => { const items = Array.from(document.querySelectorAll('.product-item')); return items.map(item => ({ name: item.querySelector('.name')?.innerText, price: item.querySelector('.price')?.innerText })); }"

# Take screenshot for verification
mcporter call chrome-devtools.take_screenshot
```

**Form Submission Workflow**:
```bash
# Navigate to form
mcporter call chrome-devtools.navigate_page url="https://example.com/form"

# Fill form
mcporter call chrome-devtools.fill uid="name-input" value="John Doe"
mcporter call chrome-devtools.fill uid="email-input" value="john@example.com"
mcporter call chrome-devtools.fill uid="message-input" value="Test message"

# Submit form
mcporter call chrome-devtools.click uid="submit-button"

# Wait for confirmation
mcporter call chrome-devtools.wait_for text='["Thank you", "Success"]' timeout="10000"

# Verify submission
mcporter call chrome-devtools.take_screenshot
```

**Multi-page Navigation**:
```bash
# Open first page
mcporter call chrome-devtools.navigate_page url="https://site1.com"

# Extract data from first page
mcporter call chrome-devtools.evaluate_script function="() => document.title"

# Open second page in new tab
mcporter call chrome-devtools.new_page url="https://site2.com" background=true

# Switch between tabs (by listing and selecting)
mcporter call chrome-devtools.list_pages
# Note: Use page IDs from list_pages to switch context

# Close tab
mcporter call chrome-devtools.close_page pageId=2
```

## Troubleshooting

### Common Issues

1. **Connection Failed**:
   - Ensure Chrome is installed and up to date
   - Check Node.js version: `node --version` (must be v20.19+)
   - Verify chrome-devtools-mcp can start: `npx -y chrome-devtools-mcp@latest --help`

2. **mcporter Not Recognizing Server**:
   ```bash
   # Reset and reconfigure
   mcporter config remove chrome-devtools
   mcporter config add chrome-devtools --command npx --args '["-y", "chrome-devtools-mcp@latest"]'
   
   # Test connection
   mcporter list
   ```

3. **Browser Not Starting**:
   - Ensure Chrome is not already running with remote debugging
   - Try headless mode: add `--headless` to args
   - Check for Chrome installation: `which google-chrome` or `which chrome`

4. **Permission Issues**:
   - If connecting to existing Chrome, ensure it's started with remote debugging:
     ```bash
     google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/chrome-profile
     ```
   - Use `--autoConnect` flag for Chrome 144+ with remote debugging enabled via chrome://inspect/#remote-debugging

### Debugging Commands

```bash
# Check server status
mcporter list

# Test basic tool
mcporter call chrome-devtools.list_pages

# Get detailed tool schema
mcporter list chrome-devtools --schema --output json

# Test with simple navigation
mcporter call chrome-devtools.navigate_page url="https://example.com"
mcporter call chrome-devtools.take_screenshot

# Check available tools
mcporter list chrome-devtools --tools
```

## Security Notes

- **Credentials**: Never hardcode credentials in scripts or commands
- **Session Management**: Use `--isolated` flag for clean sessions, or `--autoConnect` for existing sessions
- **Local Processing**: All automation happens locally on your machine
- **Remote Debugging**: Be cautious with `--remote-debugging-port` - it exposes browser control
- **Data Privacy**: Review chrome-devtools-mcp privacy settings and usage statistics options

## Best Practices

### General Practices
1. **Start Simple**: Test basic navigation before complex workflows
2. **Use Snapshots**: Always take snapshots to get current element UIDs
3. **Add Waits**: Use `wait_for` for dynamic content with realistic timeouts
4. **Error Handling**: Check command outputs and handle failures gracefully
5. **Session Management**: 
   - Use `--autoConnect` for production with existing logged-in sessions
   - Use `--user-data-dir` for persistent profiles to maintain login state
   - Use `--isolated` for testing to ensure clean sessions
6. **Performance**: Use realistic timing - don't rush actions
7. **Testing**: Test workflows thoroughly before production use

### Anti-Bot Considerations
For sites with anti-bot protection:
1. **Avoid headless mode** when possible
2. **Use existing sessions** with logged-in state
3. **Add human-like delays** between actions
4. **Mimic human behavior patterns**
5. **Rotate user agents** if needed

## Example Scripts

### Basic Automation Script
```bash
#!/bin/bash
# basic-automation.sh

set -e

echo "Starting browser automation..."

# Navigate to site
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Take snapshot
mcporter call chrome-devtools.take_snapshot

# Extract page title
title=$(mcporter call chrome-devtools.evaluate_script function="() => document.title" | jq -r '.result')
echo "Page title: $title"

# Take screenshot
mcporter call chrome-devtools.take_screenshot filePath="screenshot.png"

echo "Automation completed"
```

### Form Automation Script
```bash
#!/bin/bash
# form-automation.sh

set -e

echo "Starting form automation..."

# Navigate to form page
mcporter call chrome-devtools.navigate_page url="https://example.com/contact"

# Wait for form to load
mcporter call chrome-devtools.wait_for text='["Contact Us", "Get in Touch"]' timeout="5000"

# Take snapshot to get element UIDs
mcporter call chrome-devtools.take_snapshot

# Fill form (replace UIDs with actual values from snapshot)
mcporter call chrome-devtools.fill uid="name-field" value="Test User"
mcporter call chrome-devtools.fill uid="email-field" value="test@example.com"
mcporter call chrome-devtools.fill uid="message-field" value="This is a test message"

# Submit form
mcporter call chrome-devtools.click uid="submit-button"

# Wait for confirmation
mcporter call chrome-devtools.wait_for text='["Thank you", "Message sent"]' timeout="10000"

# Take confirmation screenshot
mcporter call chrome-devtools.take_screenshot filePath="confirmation.png"

echo "Form submission completed"
```

## Resources

### Official Documentation
- [Chrome DevTools Protocol](https://chromedevtools.github.io/devtools-protocol/)
- [chrome-devtools-mcp GitHub](https://github.com/modelcontextprotocol/servers/tree/main/src/chrome-devtools-mcp)
- [MCP Specification](https://spec.modelcontextprotocol.io/)

### Related Tools
- **mcporter**: CLI for MCP server management
- **Chrome DevTools**: Built-in browser developer tools
- **Puppeteer**: Node.js library for browser automation
- **Playwright**: Cross-browser automation library

---

**Note**: Always respect website terms of service and robots.txt when automating browser interactions. Use this skill responsibly for legitimate automation tasks.
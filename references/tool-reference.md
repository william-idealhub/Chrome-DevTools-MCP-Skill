# Chrome DevTools MCP Tool Reference

## Core Navigation Tools

### `navigate_page`
Navigate to a URL, or go back/forward/reload.
```bash
# Navigate to URL
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Go back
mcporter call chrome-devtools.navigate_page type="back"

# Go forward
mcporter call chrome-devtools.navigate_page type="forward"

# Reload page
mcporter call chrome-devtools.navigate_page type="reload"

# Reload ignoring cache
mcporter call chrome-devtools.navigate_page type="reload" ignoreCache=true

# Navigate with timeout
mcporter call chrome-devtools.navigate_page url="https://example.com" timeout="30000"
```

### `new_page`
Open a new tab with a URL.
```bash
# Open in foreground (default)
mcporter call chrome-devtools.new_page url="https://example.com"

# Open in background
mcporter call chrome-devtools.new_page url="https://example.com" background=true

# Open in isolated context
mcporter call chrome-devtools.new_page url="https://example.com" isolatedContext="test-context"

# With timeout
mcporter call chrome-devtools.new_page url="https://example.com" timeout="15000"
```

### `list_pages`
List all open pages/tabs.
```bash
mcporter call chrome-devtools.list_pages
```

### `close_page`
Close a page by its ID.
```bash
mcporter call chrome-devtools.close_page pageId=2
```

## Element Interaction Tools

### `take_snapshot`
Take a text snapshot of the page with element UIDs.
```bash
# Basic snapshot
mcporter call chrome-devtools.take_snapshot

# Verbose snapshot with all details
mcporter call chrome-devtools.take_snapshot verbose=true

# Save to file
mcporter call chrome-devtools.take_snapshot filePath="snapshot.txt"
```

### `click`
Click on an element by UID.
```bash
# Single click
mcporter call chrome-devtools.click uid="element-uid"

# Double click
mcporter call chrome-devtools.click uid="element-uid" dblClick=true

# Click with snapshot
mcporter call chrome-devtools.click uid="element-uid" includeSnapshot=true
```

### `fill`
Fill a form field.
```bash
# Fill input field
mcporter call chrome-devtools.fill uid="input-uid" value="text value"

# Fill with snapshot
mcporter call chrome-devtools.fill uid="input-uid" value="text value" includeSnapshot=true
```

### `fill_form`
Fill multiple form fields at once.
```bash
# Fill multiple fields
mcporter call chrome-devtools.fill_form elements='["uid1:value1", "uid2:value2", "uid3:value3"]'

# With snapshot
mcporter call chrome-devtools.fill_form elements='["uid1:value1", "uid2:value2"]' includeSnapshot=true
```

### `hover`
Hover over an element.
```bash
mcporter call chrome-devtools.hover uid="element-uid"
```

### `drag`
Drag and drop elements.
```bash
mcporter call chrome-devtools.drag from_uid="drag-element" to_uid="drop-target"
```

### `type_text`
Type text using keyboard.
```bash
# Type text
mcporter call chrome-devtools.type_text text="Hello World"

# Type with Enter key
mcporter call chrome-devtools.type_text text="Search query" submitKey="Enter"

# Type with Tab key
mcporter call chrome-devtools.type_text text="Field 1" submitKey="Tab"
```

## Content Extraction Tools

### `evaluate_script`
Execute JavaScript on the page.
```bash
# Get page title
mcporter call chrome-devtools.evaluate_script function="() => document.title"

# Get all text
mcporter call chrome-devtools.evaluate_script function="() => document.body.innerText"

# Extract specific elements
mcporter call chrome-devtools.evaluate_script function="() => Array.from(document.querySelectorAll('a')).map(a => ({href: a.href, text: a.innerText}))"

# With arguments
mcporter call chrome-devtools.evaluate_script function="(selector) => document.querySelector(selector).innerText" args='[".title"]'

# Async function
mcporter call chrome-devtools.evaluate_script function="async () => { const response = await fetch('/api/data'); return response.json(); }"
```

### `take_screenshot`
Take a screenshot of the page.
```bash
# PNG screenshot (default)
mcporter call chrome-devtools.take_screenshot

# JPEG with quality
mcporter call chrome-devtools.take_screenshot format="jpeg" quality=90

# WebP format
mcporter call chrome-devtools.take_screenshot format="webp"

# Screenshot of specific element
mcporter call chrome-devtools.take_screenshot uid="element-uid"

# Full page screenshot
mcporter call chrome-devtools.take_screenshot fullPage=true

# Save to file
mcporter call chrome-devtools.take_screenshot filePath="screenshot.png"
```

## Dialog and File Tools

### `handle_dialog`
Handle browser dialogs (alert, confirm, prompt).
```bash
# Accept dialog
mcporter call chrome-devtools.handle_dialog action="accept"

# Dismiss dialog
mcporter call chrome-devtools.handle_dialog action="dismiss"

# Accept with prompt text
mcporter call chrome-devtools.handle_dialog action="accept" promptText="response text"
```

### `upload_file`
Upload a file through file input.
```bash
mcporter call chrome-devtools.upload_file uid="file-input-uid" filePath="/path/to/file.jpg"
```

## Waiting Tools

### `wait_for`
Wait for text to appear on page.
```bash
# Wait for single text
mcporter call chrome-devtools.wait_for text='["Loading complete"]'

# Wait for any of multiple texts
mcporter call chrome-devtools.wait_for text='["Success", "Complete", "Done"]'

# With timeout
mcporter call chrome-devtools.wait_for text='["Loading"]' timeout="10000"
```

## Debugging and Monitoring Tools

### `list_console_messages`
List console messages.
```bash
# All messages
mcporter call chrome-devtools.list_console_messages

# Limited messages
mcporter call chrome-devtools.list_console_messages pageSize=10

# Filter by type
mcporter call chrome-devtools.list_console_messages types='["error", "warn"]'

# With preserved messages
mcporter call chrome-devtools.list_console_messages includePreservedMessages=true
```

### `get_console_message`
Get specific console message.
```bash
mcporter call chrome-devtools.get_console_message msgid=123
```

### `list_network_requests`
List network requests.
```bash
# All requests
mcporter call chrome-devtools.list_network_requests

# Limited requests
mcporter call chrome-devtools.list_network_requests pageSize=20

# Filter by type
mcporter call chrome-devtools.list_network_requests resourceTypes='["xhr", "fetch"]'

# With preserved requests
mcporter call chrome-devtools.list_network_requests includePreservedRequests=true
```

### `get_network_request`
Get specific network request.
```bash
# Get by ID
mcporter call chrome-devtools.get_network_request reqid=456

# Save request/response bodies
mcporter call chrome-devtools.get_network_request reqid=456 requestFilePath="request.json" responseFilePath="response.json"
```

## Performance Tools

### `performance_start_trace`
Start performance tracing.
```bash
mcporter call chrome-devtools.performance_start_trace
```

### `performance_stop_trace`
Stop performance tracing.
```bash
mcporter call chrome-devtools.performance_stop_trace
```

### `performance_analyze_insight`
Analyze performance insights.
```bash
mcporter call chrome-devtools.performance_analyze_insight insightSetId="trace-123" insightName="DocumentLatency"
```

### `lighthouse_audit`
Run Lighthouse audit.
```bash
# Navigation audit
mcporter call chrome-devtools.lighthouse_audit mode="navigation"

# Snapshot audit
mcporter call chrome-devtools.lighthouse_audit mode="snapshot"

# Mobile device audit
mcporter call chrome-devtools.lighthouse_audit device="mobile"

# Save reports to directory
mcporter call chrome-devtools.lighthouse_audit outputDirPath="./lighthouse-reports"
```

## Browser Emulation Tools

### `emulate`
Emulate various browser conditions.
```bash
# Emulate network conditions
mcporter call chrome-devtools.emulate networkConditions="Slow 3G"
mcporter call chrome-devtools.emulate networkConditions="Fast 4G"
mcporter call chrome-devtools.emulate networkConditions="Offline"

# CPU throttling
mcporter call chrome-devtools.emulate cpuThrottlingRate=4

# Geolocation
mcporter call chrome-devtools.emulate geolocation="37.7749x-122.4194"

# User agent
mcporter call chrome-devtools.emulate userAgent="Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.0 Mobile/15E148 Safari/604.1"

# Color scheme
mcporter call chrome-devtools.emulate colorScheme="dark"
mcporter call chrome-devtools.emulate colorScheme="light"

# Viewport (mobile)
mcporter call chrome-devtools.emulate viewport="375x812x3,mobile,touch"

# Viewport (desktop)
mcporter call chrome-devtools.emulate viewport="1920x1080x1"

# Multiple emulations
mcporter call chrome-devtools.emulate networkConditions="Slow 3G" cpuThrottlingRate=4 viewport="375x812x3,mobile,touch"
```

## Common Patterns

### Getting Element UIDs
Always take a snapshot first to get current element UIDs:
```bash
# Take snapshot
mcporter call chrome-devtools.take_snapshot

# Look for element UIDs in the output
# Then use them in other commands
mcporter call chrome-devtools.click uid="button-abc123"
```

### Waiting for Dynamic Content
Combine `wait_for` with other actions:
```bash
# Wait for page to load
mcporter call chrome-devtools.wait_for text='["Welcome", "Home Page"]' timeout="10000"

# Take snapshot
mcporter call chrome-devtools.take_snapshot

# Interact with elements
mcporter call chrome-devtools.click uid="login-button"
```

### Error Handling in Scripts
```bash
#!/bin/bash
set -e

# Test connection
if ! mcporter list | grep -q "chrome-devtools"; then
    echo "Error: chrome-devtools server not found"
    exit 1
fi

# Try navigation with error check
if ! output=$(mcporter call chrome-devtools.navigate_page url="https://example.com" 2>&1); then
    echo "Navigation failed: $output"
    exit 1
fi

echo "Success"
```

### Batch Operations
```bash
# Sequence of operations
mcporter call chrome-devtools.navigate_page url="https://example.com"
mcporter call chrome-devtools.wait_for text='["Page loaded"]' timeout="5000"
mcporter call chrome-devtools.take_snapshot
mcporter call chrome-devtools.click uid="button-uid"
mcporter call chrome-devtools.wait_for text='["Next page"]' timeout="5000"
mcporter call chrome-devtools.take_screenshot filePath="result.png"
```

## Tool Availability Notes

- All tools require an active chrome-devtools-mcp connection
- Element UIDs are valid only for the current page state (refresh after navigation)
- Some tools may not work in headless mode (file uploads, certain dialogs)
- Performance tools require page to be idle for accurate measurements
- Network monitoring tools only capture requests after connection is established
#!/bin/bash
# test-basic-functionality.sh
# Test basic Chrome DevTools MCP functionality

set -e

# Configuration
CONFIG_NAME="${1:-chrome-devtools}"
TEST_URL="https://httpbin.org/html"  # Simple, reliable test page

echo "Testing Chrome DevTools MCP functionality with config: $CONFIG_NAME"
echo "Test URL: $TEST_URL"
echo ""

# Function to run test with error handling
run_test() {
    local test_name="$1"
    local command="$2"
    
    echo "Test: $test_name"
    echo "  Command: $command"
    
    if output=$(eval "$command" 2>&1); then
        echo "  Result: ✓ PASS"
        return 0
    else
        echo "  Result: ✗ FAIL"
        echo "  Error: $output"
        return 1
    fi
}

# Test 1: Check if configuration exists
echo "=== Test 1: Configuration Check ==="
if mcporter list 2>/dev/null | grep -q "$CONFIG_NAME"; then
    echo "✓ Configuration '$CONFIG_NAME' found"
else
    echo "✗ Configuration '$CONFIG_NAME' not found"
    echo "Available configurations:"
    mcporter list 2>/dev/null || true
    exit 1
fi

# Test 2: List pages (basic connectivity)
echo ""
echo "=== Test 2: Basic Connectivity ==="
run_test "List pages" "mcporter call '$CONFIG_NAME'.list_pages"

# Test 3: Navigate to test page
echo ""
echo "=== Test 3: Navigation ==="
run_test "Navigate to test page" "mcporter call '$CONFIG_NAME'.navigate_page url='$TEST_URL' timeout='30000'"

# Test 4: Wait for page content
echo ""
echo "=== Test 4: Wait for Content ==="
run_test "Wait for page content" "mcporter call '$CONFIG_NAME'.wait_for text='[\"Herman Melville\", \"Moby-Dick\"]' timeout='15000'"

# Test 5: Take screenshot
echo ""
echo "=== Test 5: Screenshot ==="
SCREENSHOT_FILE="test-screenshot-$(date +%Y%m%d-%H%M%S).png"
run_test "Take screenshot" "mcporter call '$CONFIG_NAME'.take_screenshot filePath='$SCREENSHOT_FILE'"

if [ -f "$SCREENSHOT_FILE" ]; then
    echo "  Screenshot saved: $SCREENSHOT_FILE"
    file_size=$(stat -f%z "$SCREENSHOT_FILE" 2>/dev/null || stat -c%s "$SCREENSHOT_FILE" 2>/dev/null)
    echo "  File size: $((file_size / 1024)) KB"
else
    echo "  Warning: Screenshot file not created"
fi

# Test 6: Evaluate JavaScript
echo ""
echo "=== Test 6: JavaScript Execution ==="
run_test "Get page title" "mcporter call '$CONFIG_NAME'.evaluate_script function='() => document.title'"

# Test 7: Extract page content
echo ""
echo "=== Test 7: Content Extraction ==="
content_test=$(mcporter call "$CONFIG_NAME".evaluate_script function="() => {
  const h1 = document.querySelector('h1');
  return {
    hasH1: !!h1,
    h1Text: h1 ? h1.innerText : 'No H1 found',
    bodyTextLength: document.body.innerText.length
  };
}" 2>/dev/null || true)

if [ -n "$content_test" ]; then
    echo "✓ Content extraction test completed"
    # Parse JSON output (simplified)
    if echo "$content_test" | grep -q '"hasH1":true'; then
        echo "  Found H1 element"
    fi
else
    echo "✗ Content extraction failed"
fi

# Test 8: Take snapshot
echo ""
echo "=== Test 8: Page Snapshot ==="
SNAPSHOT_FILE="test-snapshot-$(date +%Y%m%d-%H%M%S).txt"
run_test "Take page snapshot" "mcporter call '$CONFIG_NAME'.take_snapshot filePath='$SNAPSHOT_FILE'"

if [ -f "$SNAPSHOT_FILE" ]; then
    echo "  Snapshot saved: $SNAPSHOT_FILE"
    line_count=$(wc -l < "$SNAPSHOT_FILE")
    echo "  Lines: $line_count"
    
    # Check if snapshot contains element UIDs
    if grep -q "uid=" "$SNAPSHOT_FILE"; then
        echo "  Contains element UIDs (good)"
    else
        echo "  Warning: No element UIDs found in snapshot"
    fi
else
    echo "  Warning: Snapshot file not created"
fi

# Summary
echo ""
echo "=== Test Summary ==="
echo "Configuration: $CONFIG_NAME"
echo "Test URL: $TEST_URL"
echo "Timestamp: $(date)"
echo ""
echo "Generated files:"
ls -la test-*.png test-*.txt 2>/dev/null || echo "  (no test files found)"
echo ""
echo "To clean up test files:"
echo "  rm -f test-*.png test-*.txt"
echo ""
echo "For more advanced testing, see the workflow examples in references/"

# Optional: Test cleanup
read -p "Clean up test files? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f test-*.png test-*.txt 2>/dev/null
    echo "Test files cleaned up"
fi
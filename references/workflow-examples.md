# Chrome DevTools MCP Workflow Examples

## Basic Workflows

### 1. Website Navigation and Screenshot
```bash
#!/bin/bash
# navigate-and-screenshot.sh

echo "Starting website navigation workflow..."

# Navigate to website
mcporter call chrome-devtools.navigate_page url="https://example.com"

# Wait for page to load
mcporter call chrome-devtools.wait_for text='["Example Domain", "Welcome"]' timeout="10000"

# Take screenshot
mcporter call chrome-devtools.take_screenshot filePath="example-homepage.png"

# Get page title
title=$(mcporter call chrome-devtools.evaluate_script function="() => document.title" | jq -r '.result')
echo "Page title: $title"

echo "Workflow completed successfully"
```

### 2. Form Submission Workflow
```bash
#!/bin/bash
# form-submission.sh

echo "Starting form submission workflow..."

# Navigate to form page
mcporter call chrome-devtools.navigate_page url="https://example.com/contact"

# Wait for form
mcporter call chrome-devtools.wait_for text='["Contact Us", "Get in Touch"]' timeout="8000"

# Take snapshot to get element UIDs
snapshot=$(mcporter call chrome-devtools.take_snapshot)
echo "Snapshot taken. Analyze to find element UIDs."

# Fill form (replace with actual UIDs from snapshot)
mcporter call chrome-devtools.fill uid="name-field-uid" value="John Doe"
mcporter call chrome-devtools.fill uid="email-field-uid" value="john@example.com"
mcporter call chrome-devtools.fill uid="message-field-uid" value="This is a test message from automation."

# Submit form
mcporter call chrome-devtools.click uid="submit-button-uid"

# Wait for confirmation
mcporter call chrome-devtools.wait_for text='["Thank you", "Message sent", "Success"]' timeout="15000"

# Take confirmation screenshot
mcporter call chrome-devtools.take_screenshot filePath="form-confirmation.png"

echo "Form submission workflow completed"
```

### 3. Data Extraction Workflow
```bash
#!/bin/bash
# data-extraction.sh

echo "Starting data extraction workflow..."

# Navigate to data source
mcporter call chrome-devtools.navigate_page url="https://example.com/products"

# Wait for products to load
mcporter call chrome-devtools.wait_for text='["Products", "Items", "Catalog"]' timeout="10000"

# Extract product data
products_json=$(mcporter call chrome-devtools.evaluate_script function="() => {
  const products = Array.from(document.querySelectorAll('.product-item'));
  return products.map(product => ({
    name: product.querySelector('.product-name')?.innerText || '',
    price: product.querySelector('.product-price')?.innerText || '',
    description: product.querySelector('.product-description')?.innerText || '',
    link: product.querySelector('a')?.href || ''
  }));
}")

# Save extracted data
echo "$products_json" | jq '.result' > products.json
echo "Extracted $(echo "$products_json" | jq '.result | length') products"

# Take screenshot of products page
mcporter call chrome-devtools.take_screenshot filePath="products-page.png"

echo "Data extraction workflow completed"
```

## Intermediate Workflows

### 4. Multi-Page Navigation and Data Collection
```bash
#!/bin/bash
# multi-page-collection.sh

echo "Starting multi-page data collection..."

# Array of pages to visit
pages=(
  "https://example.com/page1"
  "https://example.com/page2" 
  "https://example.com/page3"
)

results=()

for page in "${pages[@]}"; do
  echo "Processing: $page"
  
  # Navigate to page
  mcporter call chrome-devtools.navigate_page url="$page"
  
  # Wait for content
  mcporter call chrome-devtools.wait_for text='["Content", "Page"]' timeout="8000"
  
  # Extract page data
  page_data=$(mcporter call chrome-devtools.evaluate_script function="() => ({
    url: window.location.href,
    title: document.title,
    h1: document.querySelector('h1')?.innerText || '',
    timestamp: new Date().toISOString()
  })")
  
  # Add to results
  results+=("$page_data")
  
  # Take screenshot
  safe_name=$(echo "$page" | sed 's/[^a-zA-Z0-9]/_/g')
  mcporter call chrome-devtools.take_screenshot filePath="screenshot_${safe_name}.png"
  
  # Brief pause between pages
  sleep 2
done

# Save all results
echo "${results[@]}" | jq -s '.' > collected_pages.json
echo "Collected data from ${#pages[@]} pages"

echo "Multi-page collection completed"
```

### 5. Login Automation Workflow
```bash
#!/bin/bash
# login-automation.sh

# Configuration (use environment variables in production)
USERNAME="${TEST_USERNAME:-testuser}"
PASSWORD="${TEST_PASSWORD:-testpass}"

echo "Starting login automation..."

# Navigate to login page
mcporter call chrome-devtools.navigate_page url="https://example.com/login"

# Wait for login form
mcporter call chrome-devtools.wait_for text='["Login", "Sign In", "Username"]' timeout="10000"

# Take snapshot for element UIDs
mcporter call chrome-devtools.take_snapshot

# Fill credentials (replace UIDs with actual values)
mcporter call chrome-devtools.fill uid="username-field-uid" value="$USERNAME"
mcporter call chrome-devtools.fill uid="password-field-uid" value="$PASSWORD"

# Submit login
mcporter call chrome-devtools.click uid="login-button-uid"

# Wait for successful login
mcporter call chrome-devtools.wait_for text='["Dashboard", "Welcome", "Home"]' timeout="15000"

# Verify login by checking for user-specific content
login_check=$(mcporter call chrome-devtools.evaluate_script function="() => {
  const bodyText = document.body.innerText;
  return bodyText.includes('$USERNAME') || bodyText.includes('Dashboard');
}")

if echo "$login_check" | jq -r '.result' | grep -q "true"; then
  echo "✓ Login successful"
  
  # Take screenshot of dashboard
  mcporter call chrome-devtools.take_screenshot filePath="dashboard-after-login.png"
  
  # Extract user info
  user_info=$(mcporter call chrome-devtools.evaluate_script function="() => {
    return {
      pageTitle: document.title,
      userElement: document.querySelector('.user-info')?.innerText || 'Not found',
      timestamp: new Date().toISOString()
    };
  }")
  
  echo "User info: $(echo "$user_info" | jq '.result')"
else
  echo "✗ Login may have failed"
  
  # Take screenshot for debugging
  mcporter call chrome-devtools.take_screenshot filePath="login-failure.png"
  
  # Check for error messages
  errors=$(mcporter call chrome-devtools.evaluate_script function="() => {
    const errorElements = document.querySelectorAll('.error, .alert-danger, .login-error');
    return Array.from(errorElements).map(el => el.innerText).join(' | ');
  }")
  
  echo "Error messages: $(echo "$errors" | jq -r '.result')"
fi

echo "Login automation completed"
```

### 6. File Download and Processing Workflow
```bash
#!/bin/bash
# file-download-workflow.sh

echo "Starting file download workflow..."

# Navigate to download page
mcporter call chrome-devtools.navigate_page url="https://example.com/downloads"

# Wait for downloads section
mcporter call chrome-devtools.wait_for text='["Downloads", "Files", "Reports"]' timeout="10000"

# Find download links
download_links=$(mcporter call chrome-devtools.evaluate_script function="() => {
  const links = Array.from(document.querySelectorAll('a[href$=\".csv\"], a[href$=\".xlsx\"], a[href$=\".pdf\"]'));
  return links.map(link => ({
    text: link.innerText,
    href: link.href,
    filename: link.href.split('/').pop()
  }));
}")

echo "Found $(echo "$download_links" | jq '.result | length') download links"

# Process each download link
echo "$download_links" | jq -c '.result[]' | while read link; do
  filename=$(echo "$link" | jq -r '.filename')
  href=$(echo "$link" | jq -r '.href')
  link_text=$(echo "$link" | jq -r '.text')
  
  echo "Processing: $link_text -> $filename"
  
  # Navigate to download link (this will trigger download in Chrome)
  mcporter call chrome-devtools.navigate_page url="$href"
  
  # Wait briefly for download to start
  sleep 3
  
  # Go back to downloads page
  mcporter call chrome-devtools.navigate_page type="back"
  
  # Wait for page to reload
  mcporter call chrome-devtools.wait_for text='["Downloads"]' timeout="5000"
done

echo "File download workflow completed"
echo "Note: Downloaded files will be in Chrome's default download directory"
```

## Advanced Workflows

### 7. E-commerce Price Monitoring
```bash
#!/bin/bash
# price-monitoring.sh

echo "Starting e-commerce price monitoring..."

# Product URLs to monitor
declare -A products=(
  ["product1"]="https://example.com/products/123"
  ["product2"]="https://example.com/products/456"
  ["product3"]="https://example.com/products/789"
)

monitoring_results="[]"

for product_name in "${!products[@]}"; do
  product_url="${products[$product_name]}"
  
  echo "Checking: $product_name"
  
  # Navigate to product page
  mcporter call chrome-devtools.navigate_page url="$product_url"
  
  # Wait for product page
  mcporter call chrome-devtools.wait_for text='["Product", "Price", "Buy"]' timeout="10000"
  
  # Extract product information
  product_data=$(mcporter call chrome-devtools.evaluate_script function="() => {
    return {
      name: document.querySelector('.product-title')?.innerText || document.title,
      price: document.querySelector('.price, .product-price')?.innerText || 'Not found',
      availability: document.querySelector('.availability, .stock')?.innerText || 'Unknown',
      url: window.location.href,
      timestamp: new Date().toISOString()
    };
  }")
  
  # Add to results
  monitoring_results=$(echo "$monitoring_results" | jq --argjson new "$(echo "$product_data" | jq '.result')" '. + [$new]')
  
  # Take screenshot
  safe_name=$(echo "$product_name" | sed 's/[^a-zA-Z0-9]/_/g')
  mcporter call chrome-devtools.take_screenshot filePath="product_${safe_name}_$(date +%Y%m%d_%H%M%S).png"
  
  # Brief pause between products
  sleep 3
done

# Save monitoring results
echo "$monitoring_results" > price_monitoring_$(date +%Y%m%d_%H%M%S).json
echo "Price monitoring completed. Results saved."

# Generate summary
total_products=$(echo "$monitoring_results" | jq 'length')
echo "Monitored $total_products products"

echo "$monitoring_results" | jq -c '.[]' | while read product; do
  name=$(echo "$product" | jq -r '.name')
  price=$(echo "$product" | jq -r '.price')
  echo "  - $name: $price"
done
```

### 8. Social Media Post Monitoring
```bash
#!/bin/bash
# social-media-monitoring.sh

echo "Starting social media monitoring..."

# Navigate to social media page
mcporter call chrome-devtools.navigate_page url="https://example-social.com/profile"

# Wait for profile to load
mcporter call chrome-devtools.wait_for text='["Posts", "Timeline", "Profile"]' timeout="15000"

# Scroll to load more posts (simulated by evaluating JavaScript)
mcporter call chrome-devtools.evaluate_script function="() => {
  window.scrollTo(0, document.body.scrollHeight);
  return 'Scrolled to bottom';
}"

# Wait for new content to load
sleep 3

# Extract posts
posts_data=$(mcporter call chrome-devtools.evaluate_script function="() => {
  const posts = Array.from(document.querySelectorAll('.post, .tweet, .status'));
  return posts.map((post, index) => ({
    id: index + 1,
    text: post.querySelector('.post-text, .tweet-text')?.innerText || '',
    time: post.querySelector('.time, .timestamp')?.innerText || '',
    likes: post.querySelector('.likes, .favorites')?.innerText || '0',
    shares: post.querySelector('.shares, .retweets')?.innerText || '0',
    hasMedia: !!post.querySelector('img, video'),
    elementText: post.innerText.substring(0, 200) + '...'
  }));
}")

# Save posts data
echo "$posts_data" | jq '.result' > social_posts_$(date +%Y%m%d_%H%M%S).json

# Take screenshot of timeline
mcporter call chrome-devtools.take_screenshot filePath="social_timeline_$(date +%Y%m%d_%H%M%S).png"

# Analyze posts
total_posts=$(echo "$posts_data" | jq '.result | length')
echo "Found $total_posts posts"

if [ "$total_posts" -gt 0 ]; then
  # Find most engaged post
  most_likes=$(echo "$posts_data" | jq '.result | max_by(.likes | gsub(\"[^0-9]\"; \"\") | tonumber)')
  top_post_text=$(echo "$most_likes" | jq -r '.text' | head -c 100)
  top_post_likes=$(echo "$most_likes" | jq -r '.likes')
  
  echo "Most liked post: \"$top_post_text...\" ($top_post_likes likes)"
fi

echo "Social media monitoring completed"
```

### 9. Performance Testing Workflow
```bash
#!/bin/bash
# performance-testing.sh

echo "Starting performance testing workflow..."

# URL to test
TEST_URL="https://example.com"

echo "Testing: $TEST_URL"

# Start performance trace
echo "Starting performance trace..."
mcporter call chrome-devtools.performance_start_trace

# Navigate to test URL
echo "Navigating to test URL..."
mcporter call chrome-devtools.navigate_page url="$TEST_URL"

# Wait for page to load
echo "Waiting for page to load..."
mcporter call chrome-devtools.wait_for text='["Example", "Welcome", "Home"]' timeout="30000"

# Interact with page (simulate user actions)
echo "Simulating user interactions..."
mcporter call chrome-devtools.evaluate_script function="() => {
  // Click on a link
  const firstLink = document.querySelector('a');
  if (firstLink) firstLink.click();
  return 'Clicked first link';
}"

# Wait for navigation
sleep 2

# Go back
mcporter call chrome-devtools.navigate_page type="back"

# Wait for page
sleep 2

# Stop performance trace
echo "Stopping performance trace..."
mcporter call chrome-devtools.performance_stop_trace

# Get performance insights
echo "Analyzing performance..."
performance_data=$(mcporter call chrome-devtools.performance_analyze_insight insightSetId="latest" insightName="DocumentLatency")

# Run Lighthouse audit
echo "Running Lighthouse audit..."
lighthouse_results=$(mcporter call chrome-devtools.lighthouse_audit mode="navigation")

# Take final screenshot
mcporter call chrome-devtools.take_screenshot filePath="performance_test_final.png"

# Save performance data
echo "$performance_data" > performance_metrics_$(date +%Y%m%d_%H%M%S).json
echo "$lighthouse_results" > lighthouse_audit_$(date +%Y%m%d_%H%M%S).json

echo "Performance testing completed"
echo "Results saved to JSON files"
```

### 10. Automated Testing Suite
```bash
#!/bin/bash
# automated-test-suite.sh

echo "Starting automated test suite..."
echo "Timestamp: $(date)"

# Test results array
test_results=()

# Function to run a test
run_test() {
  local test_name="$1"
  local test_command="$2"
  
  echo "Running test: $test_name"
  echo "Command: $test_command"
  
  local start_time=$(date +%s)
  
  # Run the test command
  if eval "$test_command" > "test_${test_name}_output.txt" 2>&1; then
    local result="PASS"
    echo "✓ $test_name: PASS"
  else
    local result="FAIL"
    echo "✗ $test_name: FAIL"
    # Take screenshot on failure
    mcporter call chrome-devtools.take_screenshot filePath="test_failure_${test_name}_$(date +%Y%m%d_%H%M%S).png"
  fi
  
  local end_time=$(date +%s)
  local duration=$((end_time - start_time))
  
  # Add to results
  test_results+=("{\"test\": \"$test_name\", \"result\": \"$result\", \"duration\": $duration}")
}

# Test 1: Basic navigation
run_test "basic_navigation" "
  mcporter call chrome-devtools.navigate_page url='https://example.com' &&
  mcporter call chrome-devtools.wait_for text='[\"Example\"]' timeout='10000'
"

# Test 2: Screenshot capability
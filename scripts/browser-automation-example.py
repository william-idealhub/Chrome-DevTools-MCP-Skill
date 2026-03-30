#!/usr/bin/env python3
"""
Browser Automation Example using Chrome DevTools MCP
This script demonstrates how to use mcporter for browser automation tasks.
"""

import subprocess
import json
import time
import os
from typing import Dict, List, Any, Optional

class ChromeDevToolsAutomation:
    """Wrapper for Chrome DevTools MCP automation"""
    
    def __init__(self, config_name: str = "chrome-devtools"):
        self.config_name = config_name
        self.current_page_id = None
        
    def run_command(self, tool: str, **kwargs) -> Dict[str, Any]:
        """Run an mcporter command and return parsed JSON output"""
        # Build command arguments
        args = []
        for key, value in kwargs.items():
            if value is None:
                continue
            if isinstance(value, bool):
                args.append(f"{key}={str(value).lower()}")
            elif isinstance(value, (int, float)):
                args.append(f"{key}={value}")
            elif isinstance(value, list):
                # Handle list arguments (like text arrays)
                if key == "text":
                    args.append(f'{key}={json.dumps(value)}')
                else:
                    args.append(f'{key}={json.dumps(value)}')
            else:
                args.append(f'{key}="{value}"')
        
        # Build full command
        cmd = ["mcporter", "call", f"{self.config_name}.{tool}"] + args
        
        print(f"Running: {' '.join(cmd[:3])}...")  # Don't print full args for security
        
        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=30  # 30 second timeout
            )
            
            if result.returncode != 0:
                print(f"Command failed: {result.stderr}")
                return {"error": result.stderr}
            
            # Try to parse JSON output
            try:
                return json.loads(result.stdout)
            except json.JSONDecodeError:
                # If not JSON, return as text
                return {"output": result.stdout.strip()}
                
        except subprocess.TimeoutExpired:
            return {"error": "Command timed out after 30 seconds"}
        except Exception as e:
            return {"error": str(e)}
    
    def list_pages(self) -> List[Dict[str, Any]]:
        """List all open pages/tabs"""
        result = self.run_command("list_pages")
        if "pages" in result:
            return result["pages"]
        return []
    
    def navigate(self, url: str, timeout: int = 30000) -> bool:
        """Navigate to a URL"""
        result = self.run_command("navigate_page", url=url, timeout=timeout)
        return "error" not in result
    
    def take_screenshot(self, file_path: str = None, full_page: bool = False) -> Optional[str]:
        """Take a screenshot"""
        kwargs = {"fullPage": full_page}
        if file_path:
            kwargs["filePath"] = file_path
        
        result = self.run_command("take_screenshot", **kwargs)
        if "error" not in result:
            return file_path
        return None
    
    def evaluate_script(self, script: str, args: List[str] = None) -> Any:
        """Evaluate JavaScript on the page"""
        kwargs = {"function": script}
        if args:
            kwargs["args"] = args
        
        result = self.run_command("evaluate_script", **kwargs)
        return result.get("result")
    
    def wait_for_text(self, texts: List[str], timeout: int = 10000) -> bool:
        """Wait for text to appear on page"""
        result = self.run_command("wait_for", text=texts, timeout=timeout)
        return "error" not in result
    
    def take_snapshot(self, file_path: str = None) -> Optional[str]:
        """Take a page snapshot"""
        kwargs = {}
        if file_path:
            kwargs["filePath"] = file_path
        
        result = self.run_command("take_snapshot", **kwargs)
        if "error" not in result:
            return file_path
        return None
    
    def click(self, element_uid: str) -> bool:
        """Click on an element by UID"""
        result = self.run_command("click", uid=element_uid)
        return "error" not in result
    
    def fill(self, element_uid: str, value: str) -> bool:
        """Fill a form field"""
        result = self.run_command("fill", uid=element_uid, value=value)
        return "error" not in result

def example_website_navigation():
    """Example: Basic website navigation and screenshot"""
    print("=== Example 1: Website Navigation ===")
    
    automation = ChromeDevToolsAutomation()
    
    # List current pages
    print("Listing current pages...")
    pages = automation.list_pages()
    print(f"Found {len(pages)} pages")
    
    # Navigate to example website
    print("Navigating to example.com...")
    if automation.navigate("https://example.com"):
        print("Navigation successful")
    else:
        print("Navigation failed")
        return
    
    # Wait for page to load
    print("Waiting for page content...")
    if automation.wait_for_text(["Example Domain", "This domain"]):
        print("Page loaded successfully")
    else:
        print("Timeout waiting for page")
    
    # Take screenshot
    screenshot_file = f"example-com-{int(time.time())}.png"
    print(f"Taking screenshot: {screenshot_file}")
    if automation.take_screenshot(screenshot_file):
        print(f"Screenshot saved to {screenshot_file}")
    else:
        print("Failed to take screenshot")
    
    # Get page title
    print("Getting page title...")
    title = automation.evaluate_script("() => document.title")
    print(f"Page title: {title}")
    
    print("Example 1 completed\n")

def example_content_extraction():
    """Example: Extract content from a webpage"""
    print("=== Example 2: Content Extraction ===")
    
    automation = ChromeDevToolsAutomation()
    
    # Navigate to a page with structured content
    print("Navigating to httpbin.org/html...")
    if not automation.navigate("https://httpbin.org/html"):
        print("Navigation failed")
        return
    
    # Wait for content
    print("Waiting for content...")
    automation.wait_for_text(["Herman Melville", "Moby-Dick"])
    
    # Extract structured data
    print("Extracting page content...")
    content = automation.evaluate_script("""
        () => {
            const data = {
                title: document.title,
                h1: document.querySelector('h1')?.innerText || 'No H1',
                h2: document.querySelector('h2')?.innerText || 'No H2',
                paragraphs: Array.from(document.querySelectorAll('p')).map(p => p.innerText),
                allLinks: Array.from(document.querySelectorAll('a')).map(a => ({
                    text: a.innerText,
                    href: a.href
                })),
                timestamp: new Date().toISOString()
            };
            return data;
        }
    """)
    
    print(f"Page Title: {content.get('title')}")
    print(f"H1: {content.get('h1')}")
    print(f"Number of paragraphs: {len(content.get('paragraphs', []))}")
    print(f"Number of links: {len(content.get('allLinks', []))}")
    
    # Save extracted data
    output_file = f"extracted-content-{int(time.time())}.json"
    with open(output_file, 'w') as f:
        json.dump(content, f, indent=2)
    
    print(f"Content saved to {output_file}")
    print("Example 2 completed\n")

def example_form_interaction():
    """Example: Form interaction (simulated)"""
    print("=== Example 3: Form Interaction ===")
    
    automation = ChromeDevToolsAutomation()
    
    # Note: This is a simulated example since we need actual form UIDs
    # In practice, you would:
    # 1. Navigate to a form page
    # 2. Take a snapshot to get element UIDs
    # 3. Use those UIDs to interact with form elements
    
    print("This example shows the pattern for form interaction:")
    print("1. Navigate to form page")
    print("2. Take snapshot to get element UIDs")
    print("3. Fill form fields using UIDs")
    print("4. Submit form")
    print("")
    
    # Simulated workflow
    print("Simulated workflow:")
    
    # Step 1: Navigate
    print("  Step 1: Navigate to form page")
    # automation.navigate("https://example.com/form")
    
    # Step 2: Take snapshot
    print("  Step 2: Take snapshot")
    snapshot_file = automation.take_snapshot(f"form-snapshot-{int(time.time())}.txt")
    if snapshot_file:
        print(f"    Snapshot saved to {snapshot_file}")
    
    # Step 3: Fill form (with example UIDs)
    print("  Step 3: Fill form fields")
    print("    automation.fill(uid='name-field-123', value='John Doe')")
    print("    automation.fill(uid='email-field-456', value='john@example.com')")
    
    # Step 4: Submit
    print("  Step 4: Submit form")
    print("    automation.click(uid='submit-button-789')")
    
    print("Example 3 completed (simulated)\n")

def example_performance_testing():
    """Example: Performance testing"""
    print("=== Example 4: Performance Testing ===")
    
    automation = ChromeDevToolsAutomation()
    
    print("Performance testing workflow:")
    print("1. Start performance trace")
    print("2. Navigate to website")
    print("3. Interact with page")
    print("4. Stop trace and analyze")
    print("")
    
    # This would require actual performance tool calls
    # For demonstration, we'll show the commands
    
    print("Example commands:")
    print("  # Start trace")
    print("  automation.run_command('performance_start_trace')")
    print("")
    print("  # Navigate and interact")
    print("  automation.navigate('https://example.com')")
    print("  automation.wait_for_text(['Example'])")
    print("")
    print("  # Stop trace")
    print("  automation.run_command('performance_stop_trace')")
    print("")
    print("  # Analyze results")
    print("  result = automation.run_command('performance_analyze_insight',")
    print("              insightSetId='latest',")
    print("              insightName='DocumentLatency')")
    
    print("Example 4 completed (conceptual)\n")

def main():
    """Main function to run examples"""
    print("Chrome DevTools MCP Automation Examples")
    print("=" * 50)
    print("")
    
    # Check if mcporter is available
    try:
        subprocess.run(["mcporter", "--version"], 
                      capture_output=True, check=True)
        print("✓ mcporter is available")
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("✗ mcporter not found. Please install it first.")
        print("  Run: npm install -g mcporter")
        return
    
    # Check configuration
    try:
        result = subprocess.run(["mcporter", "list"], 
                              capture_output=True, text=True)
        if "chrome-devtools" in result.stdout:
            print("✓ chrome-devtools configuration found")
        else:
            print("⚠ chrome-devtools configuration not found")
            print("  Available configurations:")
            print(result.stdout)
    except Exception as e:
        print(f"Error checking configuration: {e}")
    
    print("")
    
    # Run examples
    try:
        example_website_navigation()
        example_content_extraction()
        example_form_interaction()
        example_performance_testing()
        
        print("All examples completed!")
        print("")
        print("Generated files:")
        for file in os.listdir('.'):
            if file.startswith(('example-com-', 'extracted-content-', 'form-snapshot-')):
                print(f"  {file}")
        
    except KeyboardInterrupt:
        print("\nExamples interrupted by user")
    except Exception as e:
        print(f"\nError running examples: {e}")

if __name__ == "__main__":
    main()
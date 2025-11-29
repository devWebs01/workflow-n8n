# Auto-Tag WordPress Posts with AI - Complete Workflow Documentation

## Overview
This n8n workflow automatically generates and assigns relevant tags to WordPress posts using AI, while maintaining synchronization with Google Sheets for centralized tag management and tracking.

---

## Workflow Architecture

### Flow Diagram
```
Manual Trigger → Get WordPress Posts → Filter Untagged Posts → Read Google Sheets Tags
                                                                          ↓
Success Message ← Track in Sheets ← Assign Tags ← Merge Tag IDs ← Check WP Tags
                                                        ↑
                                                   Create Tags (if needed)
                                                        ↑
                                        AI Generate Tags → Process Tags → Add to Sheets (if new)
```

---

## Node-by-Node Breakdown

### 1. **Manual Trigger**
- **Purpose**: Initiates the workflow execution
- **Type**: Manual trigger
- **Configuration**: None required
- **Usage**: Click "Execute Workflow" button to start processing

### 2. **Get All WordPress Posts**
- **Purpose**: Retrieves all published posts from WordPress
- **Type**: WordPress Node (GET)
- **Resource**: Post
- **Operation**: Get All
- **Configuration**:
  - `returnAll`: true (retrieves all posts, not paginated)
  - Requires WordPress API credentials
- **Output**: Array of WordPress post objects with fields like `id`, `title`, `content`, `tags`, etc.

### 3. **Filter Posts Without Tags**
- **Purpose**: Identifies posts that have no tags assigned
- **Type**: Filter Node
- **Conditions**: 
  - Tags array is empty OR
  - Tags field doesn't exist
- **Output**: Only posts without tags

### 4. **Read Existing Tags from Sheets**
- **Purpose**: Loads existing tag library from Google Sheets
- **Type**: Google Sheets Node (Read)
- **Configuration**:
  - Sheet Name: "Sheet1"
  - Range: "A:B" (Column A: Tag Name, Column B: Tag ID)
  - Execute Once: true (only runs once per workflow execution)
- **Output**: Array of existing tags from Google Sheets

### 5. **Prepare Post Data**
- **Purpose**: Consolidates post data and existing sheet tags for processing
- **Type**: Set Node
- **Fields Assigned**:
  - `existing_sheet_tags`: Array of tag names from Google Sheets (lowercase)
  - `post_id`: WordPress post ID
  - `post_title`: Post title (rendered)
  - `post_content`: Post content (rendered HTML)
  - `post_excerpt`: Post excerpt (if available)

### 6. **AI Generate Tags**
- **Purpose**: Uses AI to generate relevant tags based on post content
- **Type**: OpenAI Node (or compatible AI provider)
- **Configuration**:
  - Model: `gpt-4o-mini` (fast and cost-effective)
  - Temperature: 0.7 (balanced creativity)
  - Max Tokens: 200
  - System Prompt: Instructs AI to return 3-5 tags as comma-separated lowercase text
  - User Prompt: Sends post title, content (first 2000 chars), and excerpt
- **Output**: AI response with comma-separated tags
- **Note**: Content is stripped of HTML tags for cleaner analysis

### 7. **Process Generated Tags**
- **Purpose**: Parses AI response and identifies new tags for Google Sheets
- **Type**: Code Node (JavaScript)
- **Logic**:
  - Extracts tags from AI response
  - Converts to lowercase and trims whitespace
  - Compares with existing Google Sheets tags
  - Identifies tags that need to be added to Sheets
- **Output**:
  - `generated_tags`: All AI-generated tags
  - `new_tags_for_sheet`: Tags not in Google Sheets
  - `has_new_sheet_tags`: Boolean flag

### 8. **Check New Sheet Tags**
- **Purpose**: Determines if Google Sheets needs updating
- **Type**: IF Node
- **Condition**: `has_new_sheet_tags` is true
- **Branches**:
  - **True**: Proceed to add tags to Google Sheets
  - **False**: Skip to WordPress tag processing

### 9. **Split New Tags**
- **Purpose**: Converts tag array into individual items for Google Sheets insertion
- **Type**: Split Out Node
- **Configuration**: Splits `new_tags_for_sheet` array into separate executions

### 10. **Add Tags to Google Sheets**
- **Purpose**: Appends new tags to the Google Sheets tag library
- **Type**: Google Sheets Node (Append)
- **Configuration**:
  - Sheet Name: "Sheet1"
  - Columns:
    - Tag: The tag name
    - TagID: Empty (will be filled after WordPress tag creation)
- **Output**: Confirmation of added rows

### 11. **Merge Paths**
- **Purpose**: Reunites workflow branches (whether sheets were updated or not)
- **Type**: Set Node
- **Configuration**: Passes through post and tag data

### 12. **Get WordPress Tags**
- **Purpose**: Retrieves all existing tags from WordPress
- **Type**: WordPress Node (GET)
- **Resource**: Tag
- **Operation**: Get All
- **Configuration**:
  - `returnAll`: true
  - Execute Once: true (single execution for all posts)
- **Output**: Array of WordPress tag objects with `id`, `name`, `slug`

### 13. **Check WordPress Tag Existence**
- **Purpose**: Compares generated tags with existing WordPress tags
- **Type**: Code Node (JavaScript)
- **Logic**:
  - Converts tag names to slugs (lowercase, spaces to hyphens)
  - Matches generated tags against WordPress tag slugs
  - Identifies tags that need creation
  - Collects IDs of existing tags
- **Output**:
  - `tags_to_create`: Tags not in WordPress
  - `existing_tag_ids`: IDs of matching tags
  - `needs_tag_creation`: Boolean flag

### 14. **Check Tag Creation Needed**
- **Purpose**: Determines if new tags need to be created in WordPress
- **Type**: IF Node
- **Condition**: `needs_tag_creation` is true
- **Branches**:
  - **True**: Create new tags
  - **False**: Use existing tags only

### 15. **Split Tags to Create**
- **Purpose**: Converts tag array into individual items for WordPress creation
- **Type**: Split Out Node
- **Configuration**: Splits `tags_to_create` array

### 16. **Create WordPress Tags**
- **Purpose**: Creates new tags in WordPress
- **Type**: WordPress Node (POST)
- **Resource**: Tag
- **Operation**: Create
- **Configuration**:
  - Name: Tag name as provided
  - Slug: Lowercase with hyphens (e.g., "machine learning" → "machine-learning")
- **Output**: Created tag objects with assigned IDs

### 17. **Aggregate New Tag IDs**
- **Purpose**: Collects all newly created tag IDs into an array
- **Type**: Aggregate Node
- **Configuration**: Aggregates `id` field into `new_tag_ids` array

### 18. **Use Existing Tags Only**
- **Purpose**: Handles cases where all tags already exist (no creation needed)
- **Type**: Code Node
- **Output**: Post data with existing tag IDs

### 19. **Merge All Tag IDs**
- **Purpose**: Combines existing and newly created tag IDs
- **Type**: Code Node
- **Logic**: Merges `existing_tag_ids` and `new_tag_ids` arrays
- **Output**: Complete list of tag IDs to assign to the post

### 20. **Assign Tags to Post**
- **Purpose**: Updates the WordPress post with the generated tags
- **Type**: WordPress Node (UPDATE)
- **Resource**: Post
- **Operation**: Update
- **Configuration**:
  - Post ID: From post data
  - Tags: Comma-separated tag IDs
- **Output**: Updated post object

### 21. **Track Post in Google Sheets**
- **Purpose**: Records the tagging operation in a tracking sheet
- **Type**: Google Sheets Node (Append)
- **Configuration**:
  - Sheet Name: "PostTracking"
  - Columns:
    - PostID: WordPress post ID
    - PostTitle: Post title
    - AssignedTags: Comma-separated tag names
    - UpdatedAt: ISO timestamp
- **Output**: Confirmation of tracking entry

### 22. **Success Message**
- **Purpose**: Generates a success message for the completed operation
- **Type**: Set Node
- **Output**: 
  - Status: "success"
  - Message: Details of post ID and assigned tags

---

## Google Sheets Structure

### Sheet 1: Tag Library ("Sheet1")
| Column | Name   | Description                    | Example            |
|--------|--------|--------------------------------|--------------------|
| A      | Tag    | Tag name (lowercase)           | machine learning   |
| B      | TagID  | WordPress tag ID (optional)    | 42                 |

**Setup Instructions**:
1. Create a new Google Sheet
2. Name the first sheet "Sheet1"
3. Add headers in row 1: "Tag" (A1), "TagID" (B1)
4. Pre-populate with existing tags if desired

### Sheet 2: Post Tracking ("PostTracking")
| Column | Name          | Description                      | Example                  |
|--------|---------------|----------------------------------|--------------------------|
| A      | PostID        | WordPress post ID                | 123                      |
| B      | PostTitle     | Post title                       | Getting Started with AI  |
| C      | AssignedTags  | Comma-separated tag names        | ai, machine learning     |
| D      | UpdatedAt     | ISO timestamp                    | 2025-11-26T10:30:00.000Z |

**Setup Instructions**:
1. Add a new sheet named "PostTracking"
2. Add headers in row 1 as shown above
3. This sheet will be automatically populated

---

## Credential Setup

### 1. WordPress API Credentials
**Steps**:
1. In n8n, go to **Credentials** → **New**
2. Select **WordPress API**
3. Fill in:
   - **URL**: Your WordPress site URL (e.g., `https://yourblog.com`)
   - **Username**: WordPress admin username
   - **Password**: Application password (not regular password)
     - To create: WordPress Admin → Users → Profile → Application Passwords
     - Generate new password and copy it
4. Test the connection
5. Save with name "WordPress Account"

### 2. Google Sheets API Credentials
**Steps**:
1. In n8n, go to **Credentials** → **New**
2. Select **Google Sheets OAuth2 API**
3. Click **Connect my account**
4. Follow OAuth flow to authorize n8n
5. Save with name "Google Sheets Account"

### 3. OpenAI API Credentials
**Steps**:
1. Get API key from https://platform.openai.com/api-keys
2. In n8n, go to **Credentials** → **New**
3. Select **OpenAI API**
4. Paste API key
5. Save with name "OpenAI Account"

**Alternative AI Providers**:
- Replace OpenAI node with:
  - **Anthropic Claude**: Use `@n8n/n8n-nodes-langchain.anthropic`
  - **Google Gemini**: Use `@n8n/n8n-nodes-langchain.google-gemini`
  - **Local LLM**: Use `@n8n/n8n-nodes-langchain.lmChatOllama`

---

## Configuration Checklist

Before importing, replace these placeholders in the JSON:

1. **WordPress Credentials**:
   - Replace `{{YOUR_WORDPRESS_CREDENTIAL_ID}}` with your credential ID
   - Or reconnect in n8n after import

2. **Google Sheets ID**:
   - Replace `{{YOUR_GOOGLE_SHEET_ID}}` with your actual Sheet ID
   - Find in URL: `https://docs.google.com/spreadsheets/d/[SHEET_ID]/edit`

3. **Google Sheets Credentials**:
   - Replace `{{YOUR_GOOGLE_SHEETS_CREDENTIAL_ID}}` with your credential ID
   - Or reconnect after import

4. **OpenAI Credentials**:
   - Replace `{{YOUR_OPENAI_CREDENTIAL_ID}}` with your credential ID
   - Or reconnect after import

---

## Error Handling

### Built-in Safeguards
1. **Empty Tag Prevention**: Filter node ensures only untagged posts are processed
2. **Duplicate Prevention**: 
   - Google Sheets tags are checked before insertion
   - WordPress tags are verified before creation
3. **Path Merging**: Workflow handles both "new tags" and "existing tags" scenarios
4. **Execution Logging**: Settings save all execution data for debugging

### Common Issues and Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| "Authentication failed" | Invalid WordPress credentials | Regenerate application password |
| "Spreadsheet not found" | Wrong Sheet ID | Check Google Sheets URL |
| "Rate limit exceeded" | Too many AI requests | Add delay node or reduce batch size |
| "Tag already exists" | Duplicate tag creation attempt | Workflow should prevent this; check tag comparison logic |
| No posts returned | All posts have tags | Expected behavior; workflow completes successfully |

### Advanced Error Handling

To add retry logic and error notifications:

1. **Add Error Trigger**:
   - Create new workflow with "Error Trigger" node
   - Configure to catch errors from this workflow
   - Add notification (email/Slack) on failure

2. **Add Retry Logic**:
   - In node settings → "Node Execution" → Enable "Retry on fail"
   - Set retry attempts: 3
   - Set retry interval: 5 seconds

3. **Add Logging**:
   - Insert "Set" nodes after critical operations
   - Log to external service (e.g., Sentry, LogRocket)

---

## Testing Recommendations

### Pre-Production Testing

#### Phase 1: Component Testing (Test Each Section)
1. **Test Post Retrieval**:
   - Execute up to "Filter Posts Without Tags"
   - Verify correct posts are identified
   - Check: Do untagged posts appear?

2. **Test Google Sheets Integration**:
   - Execute "Read Existing Tags from Sheets"
   - Verify tags are loaded correctly
   - Add test tag manually and re-run

3. **Test AI Generation**:
   - Execute "AI Generate Tags" with a single post
   - Verify tags are relevant and properly formatted
   - Check: Are tags comma-separated and lowercase?

4. **Test WordPress Tag Creation**:
   - Execute "Create WordPress Tags" with a test tag
   - Verify tag appears in WordPress admin
   - Check: Is slug correctly formatted?

#### Phase 2: Integration Testing
1. **Single Post Test**:
   - Manually trigger with ONE untagged post
   - Monitor each node execution
   - Verify:
     - Tags generated by AI
     - Tags added to Google Sheets (if new)
     - Tags created in WordPress (if needed)
     - Tags assigned to post
     - Tracking entry created

2. **Multiple Posts Test**:
   - Test with 3-5 untagged posts
   - Monitor execution time
   - Check for any timeouts or rate limits

3. **Edge Case Testing**:
   - Post with very short content (< 50 words)
   - Post with very long content (> 5000 words)
   - Post with special characters in title
   - Post with existing partial tags

#### Phase 3: Production Validation
1. **Dry Run Mode**:
   - Comment out "Assign Tags to Post" node
   - Run full workflow
   - Manually verify suggested tags are appropriate
   - Enable node once satisfied

2. **Batch Testing**:
   - Start with 10 posts
   - Review results in WordPress and Google Sheets
   - Scale to 50, then 100+ posts

3. **Monitoring**:
   - Check execution time (should be < 5 minutes for 100 posts)
   - Monitor OpenAI API costs
   - Verify Google Sheets quota isn't exceeded

### Test Checklist
- [ ] WordPress API connection successful
- [ ] Google Sheets reading tags correctly
- [ ] OpenAI generating relevant tags (3-5 per post)
- [ ] New tags added to Google Sheets
- [ ] Tags created in WordPress when needed
- [ ] Tags assigned to posts correctly
- [ ] Tracking sheet updated
- [ ] No duplicate tags created
- [ ] Workflow handles posts with no content gracefully
- [ ] Execution completes without errors

---

## Performance Optimization

### For Large Sites (1000+ Posts)

1. **Batch Processing**:
   - Add "Split In Batches" node after "Filter Posts Without Tags"
   - Set batch size: 10-20 posts
   - This prevents timeout and rate limiting

2. **Rate Limiting**:
   - Add "Wait" node after AI generation
   - Set delay: 2-3 seconds
   - Prevents OpenAI rate limits

3. **Caching**:
   - Store WordPress tags in n8n static data
   - Refresh every 24 hours instead of every execution
   - Reduces API calls

4. **Parallel Execution**:
   - Enable "Parallel Execution" in workflow settings
   - Process multiple posts simultaneously
   - Caution: May hit rate limits faster

### Cost Optimization

1. **AI Model Selection**:
   - Use `gpt-4o-mini` instead of `gpt-4` (90% cheaper)
   - Consider local LLM (Ollama) for zero API costs
   - Use Claude 3 Haiku for cost-effective alternative

2. **Reduce Token Usage**:
   - Limit content to first 1000 characters (currently 2000)
   - Use excerpt only if available
   - Adjust in "AI Generate Tags" node prompt

3. **Execution Frequency**:
   - Schedule workflow (e.g., daily at 2 AM) instead of manual
   - Use "Webhook" trigger for new posts only
   - Reduces unnecessary executions

---

## Scheduling & Automation

### Option 1: Schedule Trigger
Replace "Manual Trigger" with "Schedule Trigger":
```json
{
  "parameters": {
    "rule": {
      "interval": [
        {
          "field": "cronExpression",
          "expression": "0 2 * * *"
        }
      ]
    }
  },
  "type": "n8n-nodes-base.scheduleTrigger"
}
```
This runs daily at 2:00 AM.

### Option 2: Webhook Trigger
Trigger on new WordPress posts:
1. Add "Webhook" node as trigger
2. In WordPress, install "WP Webhooks" plugin
3. Configure webhook to send POST request on new post publish
4. Workflow processes only the new post

### Option 3: WordPress Webhook (Native)
Use WordPress REST API hooks in `functions.php`:
```php
add_action('publish_post', function($post_id) {
    wp_remote_post('https://your-n8n-instance.com/webhook/wordpress-tags', [
        'body' => json_encode(['post_id' => $post_id])
    ]);
});
```

---

## Maintenance & Updates

### Monthly Tasks
- [ ] Review generated tags for quality
- [ ] Clean up duplicate/unused tags in WordPress
- [ ] Update Google Sheets with manually created tags
- [ ] Check OpenAI API usage and costs

### Quarterly Tasks
- [ ] Review AI prompt effectiveness
- [ ] Update AI model if better options available
- [ ] Optimize workflow based on execution logs
- [ ] Backup Google Sheets data

### As Needed
- [ ] Update credentials if expired
- [ ] Adjust tag generation rules
- [ ] Add new tag categories to Google Sheets
- [ ] Scale infrastructure if processing > 1000 posts

---

## Troubleshooting Guide

### Workflow Doesn't Start
- Check if Manual Trigger is connected
- Verify workflow is activated (toggle in top-right)
- Check n8n console for errors

### No Posts Retrieved
- Verify WordPress credentials are valid
- Check WordPress site is accessible
- Test WordPress API: `curl https://yoursite.com/wp-json/wp/v2/posts`

### AI Not Generating Tags
- Check OpenAI API key is valid
- Verify API credits available
- Test with shorter content
- Check AI response in execution log

### Tags Not Created in WordPress
- Verify WordPress credentials have permission to create tags
- Check if tags already exist with different formatting
- Review "Create WordPress Tags" node output

### Google Sheets Not Updating
- Check Google Sheets API credentials
- Verify sheet name matches exactly
- Check sheet ID is correct
- Ensure sheet has proper permissions

### Duplicate Tags
- Clear Google Sheets tag library
- Re-run "Get WordPress Tags" to rebuild
- Check case sensitivity in comparison logic

---

## Advanced Customizations

### Custom AI Prompts
Modify system prompt in "AI Generate Tags" node:
```javascript
// For technical blogs
"You are a technical content expert. Generate 3-5 technical tags including programming languages, frameworks, and concepts. Return only comma-separated lowercase tags."

// For e-commerce blogs
"You are an e-commerce expert. Generate 3-5 product-related tags including categories, features, and benefits. Return only comma-separated lowercase tags."

// For news blogs
"You are a news editor. Generate 3-5 tags including topics, locations, and key themes. Return only comma-separated lowercase tags."
```

### Tag Validation Rules
Add after "Process Generated Tags":
```javascript
const validTags = generatedTags.filter(tag => {
  return tag.length >= 3 && // Minimum 3 characters
         tag.length <= 30 && // Maximum 30 characters
         !/[^a-z0-9\s-]/.test(tag) && // Only alphanumeric, spaces, hyphens
         tag.split(' ').length <= 3; // Maximum 3 words
});
```

### Multi-Language Support
Modify AI prompt to support languages:
```javascript
"Generate 3-5 relevant tags in [LANGUAGE] for this blog post. Return only comma-separated lowercase tags."
```

### Category-Based Tagging
Add category-specific prompts:
```javascript
const category = $json.categories[0]; // Get post category
let systemPrompt = "Generate 3-5 relevant tags...";

if (category === "Technology") {
  systemPrompt = "Generate technical tags focusing on tools and concepts...";
} else if (category === "Lifestyle") {
  systemPrompt = "Generate lifestyle tags focusing on activities and themes...";
}
```

---

## Security Best Practices

1. **Credentials**:
   - Never share workflow JSON with embedded credentials
   - Use environment variables for sensitive data
   - Rotate API keys quarterly

2. **API Access**:
   - Use application passwords, not admin passwords
   - Limit WordPress user permissions to necessary operations
   - Enable 2FA on WordPress admin account

3. **Data Privacy**:
   - Don't send sensitive post content to external AI
   - Review AI provider's data retention policy
   - Consider self-hosted LLM for confidential content

4. **Execution Limits**:
   - Set maximum execution time (10 minutes)
   - Limit concurrent executions (5 maximum)
   - Monitor for unusual activity

---

## Support & Resources

### n8n Resources
- Official Docs: https://docs.n8n.io/
- Community Forum: https://community.n8n.io/
- Node Reference: https://docs.n8n.io/integrations/builtin/

### WordPress API
- REST API Docs: https://developer.wordpress.org/rest-api/
- Authentication: https://developer.wordpress.org/rest-api/using-the-rest-api/authentication/

### AI Providers
- OpenAI: https://platform.openai.com/docs/
- Anthropic Claude: https://docs.anthropic.com/
- Google Gemini: https://ai.google.dev/docs

### Google Sheets API
- API Reference: https://developers.google.com/sheets/api/reference/rest
- Quotas & Limits: https://developers.google.com/sheets/api/limits

---

## Version History

- **v1.0** (2025-11-26): Initial complete workflow with full automation
- Includes: WordPress integration, AI tagging, Google Sheets sync, tag creation, post assignment

---

## License & Attribution

This workflow is provided as-is for use with n8n. Modify as needed for your use case.

**Created**: 2025-11-26  
**Author**: Droid AI Assistant  
**Platform**: n8n (Fair-code licensed workflow automation)

---

## Next Steps

1. Import `Auto-Tag-WordPress-Posts-Complete.json` into n8n
2. Configure all credentials (WordPress, Google Sheets, OpenAI)
3. Update placeholders in workflow JSON
4. Set up Google Sheets with proper structure
5. Run test execution with 1-2 posts
6. Review generated tags for quality
7. Scale to full post library
8. Set up scheduled execution

**Estimated Setup Time**: 30-45 minutes  
**Estimated First Run**: 2-5 minutes for 10 posts

---

For questions or issues, refer to the Troubleshooting Guide or consult the n8n community forum.

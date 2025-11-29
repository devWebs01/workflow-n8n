# Quick Setup Guide - Auto-Tag WordPress Posts with AI

## 5-Minute Setup

### Step 1: Import Workflow (2 minutes)
1. Open your n8n instance
2. Click **Workflows** → **Import from File**
3. Select `Auto-Tag-WordPress-Posts-Complete.json`
4. Click **Import**

### Step 2: Configure Credentials (2 minutes)

#### WordPress API
1. Go to WordPress Admin → Users → Your Profile
2. Scroll to **Application Passwords**
3. Name: "n8n Automation"
4. Click **Add New Application Password**
5. Copy the generated password
6. In n8n workflow, click any WordPress node
7. Click **Create New Credential**
8. Enter:
   - URL: `https://yoursite.com`
   - Username: Your WordPress username
   - Password: Application password from step 5
9. Test connection → Save

#### Google Sheets API
1. In n8n workflow, click any Google Sheets node
2. Click **Create New Credential**
3. Click **Connect my account**
4. Log in with Google
5. Allow n8n access
6. Save

#### OpenAI API
1. Visit https://platform.openai.com/api-keys
2. Click **Create new secret key**
3. Copy the key
4. In n8n workflow, click "AI Generate Tags" node
5. Click **Create New Credential**
6. Paste API key
7. Save

### Step 3: Set Up Google Sheets (1 minute)

#### Create Google Sheet
1. Go to Google Sheets → New Spreadsheet
2. Rename to "WordPress Tag Manager"

#### Sheet 1: Tag Library
- Rename first sheet to "Sheet1"
- Add headers in row 1:
  - A1: `Tag`
  - B1: `TagID`

#### Sheet 2: Post Tracking
- Create new sheet named "PostTracking"
- Add headers in row 1:
  - A1: `PostID`
  - B1: `PostTitle`
  - C1: `AssignedTags`
  - D1: `UpdatedAt`

#### Get Sheet ID
- Copy Sheet ID from URL: `https://docs.google.com/spreadsheets/d/[THIS_IS_THE_ID]/edit`

### Step 4: Update Workflow Configuration (30 seconds)

In n8n workflow, update these nodes:

1. **All Google Sheets nodes**:
   - Click node → Document → Select your sheet from dropdown
   - Or paste Sheet ID if not showing

2. **All WordPress nodes**:
   - Click node → Credentials → Select your WordPress credential

3. **AI Generate Tags node**:
   - Click node → Credentials → Select your OpenAI credential

### Step 5: Test Run (30 seconds)
1. Click **Execute Workflow** button
2. Watch nodes execute (they'll turn green when complete)
3. Check:
   - WordPress posts retrieved
   - Tags generated
   - Tags appear in Google Sheets
   - Tags assigned to WordPress posts

---

## Verification Checklist

After first run, verify:

- [ ] Green checkmarks on all executed nodes
- [ ] New tags in Google Sheets "Sheet1"
- [ ] Post entries in Google Sheets "PostTracking"
- [ ] Tags visible on WordPress posts
- [ ] No error messages in n8n execution log

---

## Common First-Run Issues

### "No items returned" on WordPress node
**Solution**: All your posts already have tags! Create a test post without tags.

### "Authentication failed" on WordPress
**Solution**: 
1. Regenerate application password
2. Make sure to copy full password (including spaces)
3. Don't use your regular WordPress password

### "Spreadsheet not found"
**Solution**: 
1. Check Sheet ID is correct
2. Verify Google account has access to the sheet
3. Make sure credential is connected

### "Rate limit exceeded" on OpenAI
**Solution**:
1. Check API key is valid
2. Verify billing is set up at OpenAI
3. Add "Wait" node with 3-second delay after AI node

---

## Next Steps After Setup

### For Daily Use
Set up automatic scheduling:
1. Replace "Manual Trigger" with "Schedule Trigger"
2. Set frequency: Daily at 2 AM
3. Activate workflow

### For Testing
1. Create 2-3 test posts without tags
2. Run workflow manually
3. Review generated tags in WordPress admin
4. Adjust AI prompt if needed

### For Production
1. Test with 10 posts first
2. Review tag quality
3. Adjust AI model temperature if needed (0.5 = more focused, 0.9 = more creative)
4. Scale to all posts

---

## Quick Tips

**Improve Tag Quality**:
- Edit the system prompt in "AI Generate Tags" node
- Use `gpt-4o` for better quality (more expensive)
- Provide example tags in the prompt

**Reduce Costs**:
- Use `gpt-4o-mini` (current default)
- Limit content to first 500 characters
- Process posts in batches weekly instead of daily

**Speed Up Execution**:
- Enable "Parallel Execution" in workflow settings
- Reduce "Max Tokens" in AI node to 100
- Cache WordPress tags in static data

---

## Support

- Full documentation: See `WORKFLOW-DOCUMENTATION.md`
- n8n Community: https://community.n8n.io/
- Workflow issues: Check n8n execution logs

---

**Setup Time**: ~5 minutes  
**First Execution**: ~30 seconds for 10 posts  
**Cost**: ~$0.01 per 10 posts (with gpt-4o-mini)

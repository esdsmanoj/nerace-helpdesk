# HelpDeskZ — Server Setup & Migration Guide

Version: 2.0.2 | Based on current `support.nerace.in` deployment

---

## Requirements

- PHP >= 7.4 (currently using `ea-php74`)
- MySQL database
- Apache with `mod_rewrite` enabled
- PHP extensions: `ext-intl`, `ext-fileinfo`, `ext-iconv`, `ext-imap`, `ext-mbstring`

---

## Step 1 — Upload Files

Upload all project files to your server's public directory.

Example target path: `/public_html/support`

Ensure the following folders are **writable** by the web server:

```
hdz/writable/attachments/
hdz/writable/cache/
hdz/writable/logs/
hdz/writable/session/
hdz/writable/uploads/
upload/
upload/attachments/
```

---

## Step 2 — Configure `hdz/app/Config/Helpdesk.php`

This is the **primary config file**. All other config files (`Database.php`, `App.php`) inherit from it automatically.

```php
# Database host
const DB_HOST = 'your-db-host';          // e.g. localhost or 10.x.x.x

# Database credentials
const DB_USER = 'your-db-username';
const DB_PASSWORD = 'your-db-password';
const DB_NAME = 'your-db-name';

# Table prefix — keep as-is unless you have a conflict
const DB_PREFIX = 'hdz_';

# Database port — change only if non-standard
const DB_PORT = 3306;

# Full URL of your helpdesk (trailing slash required)
const SITE_URL = 'https://your-domain.com/support/';

# Notification API endpoint (update to your new API server)
const NOTIFICATION_URL = 'https://your-api-domain.com/api/v16/users/send_notification_dynamic';

# Upload path — no change needed (uses FCPATH automatically)
const UPLOAD_PATH = FCPATH.'upload';

# Default language
const DEFAULT_LANG = 'en';

# Staff panel URI segment
const STAFF_URI = 'staff';
```

> Staff panel will be accessible at: `https://your-domain.com/support/staff`

---

## Step 3 — Configure `.htaccess` (root)

Update the hardcoded domain in the HTTPS redirect rule:

```apache
# Change this line:
RewriteCond %{HTTP_HOST} ^support\.nerace\.in$ [NC]

# To your new domain:
RewriteCond %{HTTP_HOST} ^your-new-domain\.com$ [NC]
```

If your server uses a different PHP version, update the handler:

```apache
# Current (PHP 7.4 on cPanel):
AddHandler application/x-httpd-ea-php74 .php .php7 .phtml

# Change to match your server's PHP version, e.g. PHP 8.2:
AddHandler application/x-httpd-ea-php82 .php .php7 .phtml
```

---

## Step 4 — Set Up the Database

### Option A — Fresh Install
1. Create a new MySQL database and user with full privileges.
2. Open `https://your-domain.com/support/install` in your browser.
3. Follow the on-screen installer steps.
4. **Delete the `/hdz/install/` folder** from the server after installation.

### Option B — Migrate Existing Database
1. Export the database from the current server (e.g. `nerace_support`).
2. Create a new database on the new server.
3. Import the SQL dump into the new database.
4. Update `Helpdesk.php` with the new DB credentials (Step 2).

> Table prefix used: `hdz_`  
> Default tables created: `hdz_api`, `hdz_config`, `hdz_departments`, `hdz_emails`, `hdz_staff`, `hdz_tickets`, `hdz_tickets_messages`, `hdz_users`, and more.

---

## Step 5 — Verify Writable Permissions

Run the following on your server (Linux):

```bash
chmod -R 755 hdz/writable/
chmod -R 755 upload/
```

---

## Step 6 — Email Piping (Optional)

If using email piping, update the cron job path to point to the new server:

```bash
/usr/bin/php /path/to/public_html/support/pipe.php
```

For IMAP fetching, configure credentials via:  
**Staff Panel → Setup → Emails → Incoming (IMAP)**

---

## Step 7 — Final Checks

| Check | URL |
|-------|-----|
| Helpdesk frontend | `https://your-domain.com/support/` |
| Staff login panel | `https://your-domain.com/support/staff` |
| PHP info (remove after check) | `https://your-domain.com/support/info.php` |

> Remove `info.php`, `dbtest.php`, and `test_db.php` from the root after verifying the setup.

---

## Files Changed Summary

| File | What to Update |
|------|----------------|
| `hdz/app/Config/Helpdesk.php` | DB host, user, password, name, `SITE_URL`, `NOTIFICATION_URL` |
| `.htaccess` | Domain in HTTPS redirect rule, PHP handler version |

---

## Upgrade SQL Scripts (if migrating from older version)

Located in `hdz/install/`:

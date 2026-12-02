# Application control checklist

A short review list for a small web application. Written for this lab; for the full
list of common web risks see the OWASP Top 10 (https://owasp.org/www-project-top-ten/).

Mark each item Yes, No or N/A, and add a note for every No.

| # | Area | Check | Yes / No / N/A | Note |
|---|---|---|---|---|
| 1 | Input validation | Every value from the user is checked on the server against an allowed type, length and format. | | |
| 2 | Input validation | Database queries use parameters, never strings joined with user input. | | |
| 3 | Output handling | Data shown back in pages is encoded for where it lands (HTML, attribute, URL, script). | | |
| 4 | Authentication | Passwords are stored only as salted hashes made with a slow, purpose-built algorithm. | | |
| 5 | Authentication | Repeated failed logins are slowed down or locked, and MFA is offered for admin users. | | |
| 6 | Authorisation | Each request checks that this user may access this specific record, not only that they are logged in. | | |
| 7 | Session handling | Session cookies are set Secure, HttpOnly and SameSite, and a new session ID is issued at login. | | |
| 8 | Session handling | Sessions expire after inactivity and on logout, on the server side. | | |
| 9 | Error handling | Users see a plain error message; stack traces and internal details stay in server logs. | | |
| 10 | Headers | The headers in `config/nginx-security-headers.conf` are returned (check with `curl -I`). | | |
| 11 | Transport | Login and any personal data travel only over HTTPS in a real deployment. | | |
| 12 | Secrets | No passwords, keys or tokens in the code or repo; they come from the environment or a secret store. | | |
| 13 | Logging | Logins, failed logins, permission denials and admin actions are logged with time and user, without logging passwords. | | |
| 14 | Dependencies | Third-party libraries are listed with versions and updated on a regular schedule. | | |
| 15 | Dependencies | Unused packages, sample pages and debug modes are removed before release. | | |
| 16 | File uploads | Uploads are limited by type and size and stored outside the web root. | | |

Reviewer: ______  Application: ______  Date: ______

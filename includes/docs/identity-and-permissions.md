# Users identity and permission model

## Class hierarchy

```text
LibertyContent
└── LibertyMime
    └── BitUser
        └── BitPermUser
```

`BitUser` is both an identity/domain object and Liberty content. `BitPermUser`
adds effective group, role, and permission behavior. Authentication adapters
extend `BaseAuth`; social/third-party providers are coordinated by
`BitHybridAuthManager`.

## Request initialization

`users/includes/bit_setup_inc.php` selects and loads the configured user class,
starts/continues the session, and establishes `$gBitUser`. Three cases must
remain distinct:

1. A registered identity restored from session.
2. A login/authentication attempt that resolves credentials.
3. The anonymous user with anonymous group/role permissions.

Post-load setup derives effective groups, permissions, preferences, locale, and
template-visible identity state. Code must not assume that an object in
`$gBitUser` is registered; call `isRegistered()`.

## Authentication adapters

Adapters under `auth/*/auth.php` extend `BaseAuth`. The checkout includes native,
LDAP, IMAP, locate, and multisite-oriented adapters. Configuration selects the
active mechanism.

Authentication answers who supplied valid credentials. It does not grant
package or content authorization. Keep password verification, account lookup,
and permission evaluation separate.

Do not log passwords, reset tokens, OAuth secrets, session identifiers, or
complete authentication responses.

## Failed login throttling

`BitUser::login()` counts wrong passwords per client address in
`sys_get_temp_dir()/users-loginfail/<sha256 of address>` (one timestamp per
line, 10-minute window) and site-wide in `users-loginfail-global` beside it
(per-minute buckets). Both live in the PHP worker's temp directory, so they
are per host. A successful login clears that address's file.

- `users_login_fail_ip_max` (default 30): at this count the address is
  refused without a password check. The redirect is the same
  `signin.php?error=` URL as a wrong password, including HTTPS prefixing,
  and the address is not stamped again.
- `users_login_captcha_after` (default 2) and `users_login_captcha_global`
  (default 100): at that address count, or above that site-wide count,
  sign in needs a Cloudflare Turnstile token (`cf-turnstile-response`). This
  applies only when the Turnstile site and secret keys are set. A missing or
  invalid token records a failure and returns the same `signin.php?error=`
  redirect as a wrong password, and the password is not checked.
  `BitSystem::getConfig()` treats `0` as unset, so these keys fall back to
  the defaults; raise the number to loosen the threshold.
- The gate applies only to callers that pass the fifth `login()` argument
  (`validate.php`, both its plain and hybrid `auth_login` branches). The
  default `FALSE` skips it for cron, API, checkout and post-registration
  logins, which have no form that can show the widget.
- `BitUser::loginCaptchaRequired()` decides by address alone, never by cookie
  or session. Every form that posts to `validate.php` renders the widget
  through `templates/login_captcha_inc.tpl`, which loads `api.js` once per
  page (`$cfTurnstileScript`, shared with `captcha.tpl`).
- `captcha.tpl` Turnstile honors `params.id` and `params.style` so a caller
  can hide the widget until login is shown.

## Sessions

The session carries identity continuity, not authoritative user data. Reload
mutable account/permission state through the established user path. On login,
logout, privilege changes, and sensitive recovery transitions:

- Regenerate or terminate the session as appropriate.
- Clear stale identity and permission state.
- Preserve only explicitly safe return URLs/state.
- Prevent session fixation and cross-user cache reuse.

Login cookies (`getCookieFlags()`) are HttpOnly, SameSite=Lax, and Secure
on HTTPS. Logout expires the host-only cookie and, when Remember me is on,
the domain cookie from `cookie_path` / `cookie_domain` as well.

Kernel closes the session before final display in normal response flow to
reduce session-lock contention. Long-running/background work must not retain
the session lock.

## Groups, roles, and permissions

`BitPermUser` computes effective permission state from membership and registered
permission definitions. Anonymous membership is real permission context, not
the absence of a user object.

Use:

- `hasPermission()` for a boolean decision.
- `verifyPermission()` when the established failure path is desired.
- Kernel's `verifyPermission()`/`fatalPermission()` wrappers when controller
  presentation should follow system conventions.

Liberty content permissioning can narrow or extend object access. A global
package permission is not sufficient when the object has content-specific
policy.

Roles and groups can also provide home-page/layout behavior. Do not treat a
role identifier as interchangeable with a group identifier.

### Group admin (`admin/edit_group.php`)

- The list shows member, logged-in-last-30-days and permission counts per
  group. `getGroupMemberStats()` counts every group in one grouped query;
  sorting by a count is done in PHP after `getAllGroups()`.
- `?members=<group_id>` pages members with `getGroupMembers()` (find,
  `last_login` = month / year / older / never, sort, `max_records`). Members
  who never logged in sort last. A site-wide group can hold every user, so
  never list a group with the unpaged `getGroupUsers()` in a page.
- The edit form saves settings and permissions together. The hidden
  `perms_shown` field gates the permission update, so a save from a form
  without the check boxes leaves permissions alone.
- Permission counts and check boxes cover active packages only, as
  `getGroupPermissions()` filters them.
- The form ticket is checked on POST, `confirm` and the permission
  `action` links only. Paging, sorting and finding are plain GETs; a
  parameter-count ticket rule breaks the pagination links.
- An id that names no group answers 404 before any branch runs.

## Registration and confirmation

`register.php` and `includes/register_inc.php` coordinate account creation.
Confirmation and validation controllers complete email or administrator-driven
activation flows. Registration must validate:

- Login uniqueness and normalization.
- Email syntax and policy.
- Password policy and confirmation.
- CAPTCHA/challenge state when enabled.
- Terms or site-required fields.
- Activation/approval state.

Error messages should not disclose whether a sensitive account exists beyond
the product's intentional account-recovery policy.

## Password recovery and changes

`remind_password.php`, `change_password.php`, `confirm.php`, and `validate.php`
participate in recovery/validation paths. Tokens must be single-purpose,
time-bounded where supported, unpredictable, and invalidated after use.

Password changes require current identity or a valid recovery capability and
must invalidate stale authentication/session state as established by the
implementation.

## Hybrid authentication

`BitHybridAuthManager` loads enabled providers and connects external provider
identity to local accounts. Treat provider profile fields as untrusted input.
State/nonce validation and redirect URI restrictions are security boundaries.

Sign-in uses the vendored Hybridauth 3.13 tree in `includes/hybridauth3/`.
The callback stays `hauth/?hauth.done=<Provider>`. A profile from Hybridauth 3
is copied onto `Hybrid_User_Profile` before account matching. Google requests
openid, email, and profile. Facebook uses the Hybridauth Graph client at
v25.0 and does not load `facebook/graph-sdk`. Instagram Basic Display is not
offered from this endpoint.

Disconnect must not leave an account without an intended usable authentication
method.

## User content and preferences

Because `BitUser` extends `LibertyMime`, profiles have shared content identity,
permissions, and optional attachment/avatar behavior. User preferences are
separate from system/package configuration; callers must use the user
preference APIs and respect whose preferences are being changed.

## Controller checklist

1. Determine registered versus anonymous state explicitly.
2. Verify global permission and Liberty object permission where applicable.
3. Verify challenge/CSRF state for mutations.
4. Normalize login/email once, consistently.
5. Avoid account enumeration in public errors.
6. Rebuild permission/session state after membership changes.
7. Never trust a return URL without local-target validation.

# Users security notes

## Direct HTTP access

The entire `includes/` subtree is private implementation material. The
package-level `.htaccess` denies Apache access recursively and explicitly
protects both `.htaccess` and `web.config`. The package-level `web.config`
denies all IIS users.

Nginx and Caddy do not consume directory-local access files. Their site
configuration must deny any URI path segment named `includes`:

### Nginx

```nginx
location ~ (^|/)includes(?:/|$) {
    deny all;
    return 403;
}
```

### Caddy

```caddyfile
@packageIncludes path_regexp packageIncludes (^|/)includes(?:/|$)
respond @packageIncludes 403
```

After deployment, request a known file beneath this package's `includes/`
directory and require HTTP 403 or 404. A PHP 500 response is a failure because
it proves that the server executed a directly requested implementation file.

## Application trust boundaries

- Request, cookie, header, upload, webhook, and API data are untrusted.
- Authentication does not imply authorization.
- Content-level access can be stricter than a global package permission.
- Identifiers must be validated before use in SQL, paths, redirects, or object
  construction.
- Secrets and credentials must remain in protected configuration, never in
  templates, responses, logs, or these documents.
- File operations must use validated storage helpers and must prevent traversal.
- Controllers never hand `$_REQUEST` to `BitUser::store()`, `register()` or `storeImages()`. Registration (`register.php`, the users API, callers in other packages) uses `BitUser::getRegistrationRequest()`, an allowlist of the form fields, three `prefs` keys and the auth method fields. Logged in account edits (`preferences.php`, `edit_personal_page.php`) use `getAccountRequest()`, which drops `user_store`, ids, dates and the attachment hashes. `storeImages()` builds its upload hashes from `$_FILES` only; `CUSTOM[...]` stores only the site's `custom_user_fields`.

## Package boundary

Does not own content-specific access rules implemented by Liberty services.

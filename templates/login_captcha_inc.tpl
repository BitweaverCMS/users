{* Cloudflare Turnstile for a sign in form, shown when BitUser::loginCaptchaRequired() is true for this address. Pass horizontal=1 inside a form-horizontal form.
   Pass fieldname="..." when the form also holds the registration {captcha} widget, so the two tokens do not share cf-turnstile-response; the handler must read that field. *}
{if $gBitUser->loginCaptchaRequired()}
	{capture assign=cfTurnstileWidget}
		<div class="cf-turnstile" data-sitekey="{$gBitSystem->getConfig('users_register_cfturnstile_site_key')|escape}"{if $fieldname} data-response-field-name="{$fieldname|escape}"{/if}></div>
		{if !$cfTurnstileScript}
			{assign var=cfTurnstileScript value=1 scope=global}
			<script src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>
		{/if}
	{/capture}
	{if $horizontal}
		<div class="form-group">
			{formlabel label="" for=""}
			{forminput}
				{$cfTurnstileWidget}
			{/forminput}
		</div>
	{else}
		<div class="form-group">
			{$cfTurnstileWidget}
		</div>
	{/if}
{/if}

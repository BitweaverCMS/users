{* Cloudflare Turnstile for a sign in form, shown when BitUser::loginCaptchaRequired() is true for this address. Pass horizontal=1 inside a form-horizontal form. *}
{if $gBitUser->loginCaptchaRequired()}
	{capture assign=cfTurnstileWidget}
		<div class="cf-turnstile" data-sitekey="{$gBitSystem->getConfig('users_register_cfturnstile_site_key')|escape}"></div>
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

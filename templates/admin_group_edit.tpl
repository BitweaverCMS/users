{* $Header$ *}
{strip}
<div class="admin users groups">
	<div class="header">
		{if $groupInfo.group_id}
			<a class="btn btn-default pull-right" href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?members={$groupInfo.group_id}">{booticon iname="fa-users"} {$groupInfo.num_members|default:0|number_format} {tr}Members{/tr}</a>
		{/if}
		<ol class="breadcrumb" style="background:none;padding:0;margin:0 0 .25em">
			<li><a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php">{tr}Groups{/tr}</a></li>
			<li class="active">{if $groupInfo.group_id}{$groupInfo.group_name|escape}{else}{tr}New Group{/tr}{/if}</li>
		</ol>
		<h1>{if $groupInfo.group_id}{tr}Edit Group{/tr}: {$groupInfo.group_name|escape}{else}{tr}Create New Group{/tr}{/if}</h1>
	</div>

	<div class="body">
		{formfeedback success=$successMsg error=$errorMsg}

		{form}
			<input type="hidden" name="group_id" value="{$groupInfo.group_id}" />
			<input type="hidden" name="perms_shown" value="1" />

			<div class="row">
			<div class="col-md-6">
			<div class="form-group">
				{formlabel label="Name" for="groups_group"}
				{forminput}
					<input type="text" class="form-control" name="name" id="groups_group" maxlength="30" value="{$groupInfo.group_name|escape}" required="required" />
				{/forminput}
			</div>

			<div class="form-group">
				{formlabel label="Description" for="group_desc"}
				{forminput}
					<textarea rows="2" class="form-control" name="desc" id="group_desc">{$groupInfo.group_desc|escape}</textarea>
				{/forminput}
			</div>

			<div class="form-group">
				{formlabel label="Home Page" for="group_home"}
				{forminput}
					<input type="text" class="form-control" name="home" id="group_home" value="{$groupInfo.group_home|escape}" />
					{formhelp note="Where members land after login: a content id, a wiki page name or a path. Used when the site home page is set to Group Home." link="kernel/admin/index.php?page=features/General Settings"}
				{/forminput}
			</div>

			<div class="form-group">
				{formlabel label="After Registration Page" for="after_registration_page"}
				{forminput}
					<input type="text" class="form-control" name="after_registration_page" id="after_registration_page" value="{$groupInfo.after_registration_page|escape}" />
					{formhelp note="Where new members go after registering, in the same format as Home Page. Blank uses the normal after-login page."}
				{/forminput}
			</div>

			<div class="form-group">
				{formlabel label="Options"}
				{forminput label="checkbox"}
					<input type="checkbox" name="is_default" value="y" {if $groupInfo.is_default eq 'y'}checked="checked"{/if} id="is_default" />{tr}New users join this group{/tr}
				{/forminput}
				{forminput label="checkbox"}
					<input type="checkbox" name="is_public" value="y" {if $groupInfo.is_public eq 'y'}checked="checked"{/if} id="is_public" />{tr}Users can pick this group at registration{/tr}
				{/forminput}
				{forminput label="checkbox"}
					<input type="checkbox" id="default_home" name="default_home_group" {if $groupInfo.group_id && $groupInfo.group_id eq $defaultGroupId}checked="checked"{/if} value="y" />{tr}Use this group's home page for users in several groups{/tr}
					{formhelp note="Only one group can be the default home. With none, users/my.php is used."}
				{/forminput}
			</div>

			</div>

			<div class="col-md-6">
			<div id="group-perms-view" class="btn-group btn-group-sm pull-right" role="group" aria-label="{tr}Permissions shown{/tr}" style="margin-top:.4em">
				<button type="button" class="btn btn-default" data-perm-view="assigned">{tr}Assigned{/tr}</button>
				<button type="button" class="btn btn-default" data-perm-view="all">{tr}All{/tr}</button>
			</div>
			<h2 id="group-perms" style="margin-top:0">{tr}Permissions{/tr} <span class="text-muted" style="font-size:.7em">{$groupInfo.perms|@count} {tr}checked{/tr}</span></h2>
			<p id="group-perms-none" class="text-muted" style="display:none">{tr}No permissions are assigned. Choose All to add some.{/tr}</p>
			{foreach from=$permsByPackage key=pkg item=pkgPerms}
				<details class="panel panel-default group-perm-pkg" style="margin-bottom:.5em"{if $pkgPerms.checked} open="open"{/if}>
					<summary class="panel-heading" style="cursor:pointer">
						<strong>{$pkgPerms.name|escape}</strong>
						<span class="pull-right text-muted">{$pkgPerms.checked} {tr}of{/tr} {$pkgPerms.perms|@count}</span>
					</summary>
					<div class="panel-body">
						{foreach from=$pkgPerms.perms key=permName item=perm}
							<div class="checkbox group-perm" style="margin:0 0 .4em">
								<label title="{$permName}">
									<input type="checkbox" name="perm[{$permName}]" value="y"{if $groupInfo.perms.$permName} checked="checked"{/if} />
									{tr}{$perm.perm_desc|default:$permName}{/tr} <span class="text-muted">({$permName})</span>
								</label>
							</div>
						{/foreach}
					</div>
				</details>
			{/foreach}
			</div>
			</div>

			<div class="form-group submit" style="margin-top:1.5em">
				<input type="submit" class="btn btn-primary" name="save" value="{if $groupInfo.group_id}{tr}Save Group{/tr}{else}{tr}Create Group{/tr}{/if}" />
				&nbsp;<input type="submit" class="btn btn-default" name="cancel" value="{tr}Cancel{/tr}" formnovalidate="formnovalidate" />
				{if $groupInfo.group_id}
					<span class="pull-right">
						{if $groupInfo.group_id ne $smarty.const.ANONYMOUS_GROUP_ID}
							<a class="btn btn-default" href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?batch_assign={$groupInfo.group_id}">{tr}Add All Users To Group{/tr}</a>
							&nbsp;<input type="submit" class="btn btn-danger" name="delete" value="{tr}Delete Group{/tr}" formnovalidate="formnovalidate" />
						{/if}
					</span>
				{/if}
			</div>
		{/form}
		<script>{literal}
		( function() {
			var pkgs = document.querySelectorAll( '.group-perm-pkg' ),
				buttons = document.querySelectorAll( '[data-perm-view]' ),
				none = document.getElementById( 'group-perms-none' );
			/* Assigned hides what is unchecked at the moment of switching, so a box unticked in that view stays until the next switch */
			function show( view ) {
				var anyChecked = false;
				pkgs.forEach( function( pkg ) {
					var rows = pkg.querySelectorAll( '.group-perm' ), pkgChecked = false;
					rows.forEach( function( row ) {
						var checked = row.querySelector( 'input' ).checked;
						pkgChecked = pkgChecked || checked;
						row.style.display = ( view == 'assigned' && !checked ) ? 'none' : '';
					} );
					anyChecked = anyChecked || pkgChecked;
					pkg.style.display = ( view == 'assigned' && !pkgChecked ) ? 'none' : '';
					pkg.open = pkgChecked;
				} );
				none.style.display = ( view == 'assigned' && !anyChecked ) ? '' : 'none';
				buttons.forEach( function( b ) {
					var on = b.getAttribute( 'data-perm-view' ) == view;
					b.classList.toggle( 'active', on );
					b.setAttribute( 'aria-pressed', on ? 'true' : 'false' );
				} );
			}
			buttons.forEach( function( b ) {
				b.addEventListener( 'click', function() { show( b.getAttribute( 'data-perm-view' ) ); } );
			} );
			show( document.querySelector( '.group-perm input:checked' ) ? 'assigned' : 'all' );
		} )();
		{/literal}</script>
	</div><!-- end .body -->
</div><!-- end .users -->
{/strip}

{strip}
<div class="listing users groups">
	<div class="header">
		<a class="btn btn-default pull-right" href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?group_id={$groupInfo.group_id}">{booticon iname="fa-pencil"} {tr}Edit Group{/tr}</a>
		<ol class="breadcrumb" style="background:none;padding:0;margin:0 0 .25em">
			<li><a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php">{tr}Groups{/tr}</a></li>
			<li class="active">{$groupInfo.group_name|escape}</li>
		</ol>
		<h1>{$groupInfo.group_name|escape}</h1>
		{if $groupInfo.group_desc}<p class="text-muted">{$groupInfo.group_desc|escape}</p>{/if}
	</div>

	<div class="body">
		{formfeedback success=$successMsg error=$errorMsg}

		{assign var=membersUrl value="`$smarty.const.USERS_PKG_URL`admin/edit_group.php?members=`$groupInfo.group_id`"}
		<ul class="list-inline well well-sm">
			<li style="margin-right:2em"><a href="{$membersUrl}"><strong style="display:block;font-size:1.5em">{$memberStats.members|default:0|number_format}</strong>{tr}Members{/tr}</a></li>
			<li style="margin-right:2em"><a href="{$membersUrl}&amp;last_login=month"><strong style="display:block;font-size:1.5em">{$memberStats.active_month|default:0|number_format}</strong>{tr}Logged In, Last 30 Days{/tr}</a></li>
			<li style="margin-right:2em"><a href="{$membersUrl}&amp;last_login=year"><strong style="display:block;font-size:1.5em">{$memberStats.active_year|default:0|number_format}</strong>{tr}Logged In, Last Year{/tr}</a></li>
			<li style="margin-right:2em"><a href="{$membersUrl}&amp;last_login=never"><strong style="display:block;font-size:1.5em">{$memberStats.never_logged_in|default:0|number_format}</strong>{tr}Never Logged In{/tr}</a></li>
			<li><a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?group_id={$groupInfo.group_id}#group-perms"><strong style="display:block;font-size:1.5em">{$groupInfo.perms|@count}</strong>{tr}Permissions{/tr}</a></li>
		</ul>

		{form class="form-inline" method="get"}
			<input type="hidden" name="members" value="{$groupInfo.group_id}" />
			<div class="form-group">
				<input type="search" class="form-control" name="find" value="{$listInfo.find|escape}" placeholder="{tr}Find by name, login or email{/tr}" aria-label="{tr}Find by name, login or email{/tr}" />
			</div>
			&nbsp;<div class="form-group">
				<select name="last_login" class="form-control" aria-label="{tr}Last Login{/tr}" onchange="this.form.submit()">
					<option value="">{tr}Any Last Login{/tr}</option>
					<option value="month"{if $lastLogin eq 'month'} selected="selected"{/if}>{tr}Last 30 Days{/tr}</option>
					<option value="year"{if $lastLogin eq 'year'} selected="selected"{/if}>{tr}Last Year{/tr}</option>
					<option value="older"{if $lastLogin eq 'older'} selected="selected"{/if}>{tr}Over A Year Ago{/tr}</option>
					<option value="never"{if $lastLogin eq 'never'} selected="selected"{/if}>{tr}Never{/tr}</option>
				</select>
			</div>
			&nbsp;<input type="submit" class="btn btn-default" value="{tr}Find{/tr}" />
			{if $listInfo.find || $lastLogin}&nbsp;<a class="btn btn-link" href="{$membersUrl}">{tr}Show All{/tr}</a>{/if}
		{/form}

		<div class="table-responsive">
		<table class="table table-hover">
			<thead>
				<tr>
					<th>{smartlink ititle="Name" isort="login" members=$groupInfo.group_id find=$listInfo.find last_login=$lastLogin}</th>
					<th>{smartlink ititle="Email" isort="email" members=$groupInfo.group_id find=$listInfo.find last_login=$lastLogin}</th>
					<th class="text-right">{smartlink ititle="Registered" isort="registration_date" iorder="desc" members=$groupInfo.group_id find=$listInfo.find last_login=$lastLogin}</th>
					<th class="text-right">{smartlink ititle="Last Login" isort="last_login" iorder="desc" idefault=1 members=$groupInfo.group_id find=$listInfo.find last_login=$lastLogin}</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{foreach from=$groupMembers key=userId item=member}
					<tr>
						<td>{displayname hash=$member}</td>
						<td>{$member.email|escape}</td>
						<td class="text-right">{$member.registration_date|bit_short_date}</td>
						<td class="text-right">{if $member.last_login}{$member.last_login|bit_short_date}{else}<span class="text-muted">{tr}Never{/tr}</span>{/if}</td>
						<td class="text-right" style="white-space:nowrap">
							{if $gBitSystem->isPackageActive('bitcommerce')}<a href="{$smarty.const.BITCOMMERCE_PKG_URL}admin/list_orders.php?user_id={$userId}" title="{tr}Orders{/tr}">{booticon iname="fa-shopping-cart" iexplain="Orders"}</a>&nbsp;&nbsp;{/if}
							<a href="{$smarty.const.LIBERTY_PKG_URL}list_content.php?user_id={$userId}{if $gBitSystem->isPackageActive('bitcommerce')}&amp;content_type_guid=bitproduct{/if}" title="{tr}Content{/tr}">{booticon iname="fa-square-list" iexplain="Content"}</a>
							&nbsp;&nbsp;<a href="{$smarty.const.USERS_PKG_URL}admin/user_activity.php?user_id={$userId}" title="{tr}Activity{/tr}">{booticon iname="fa-bolt" iexplain="Activity"}</a>
							{if $member.user_id != $smarty.const.ANONYMOUS_USER_ID && $groupInfo.group_id != $smarty.const.ANONYMOUS_GROUP_ID}
								&nbsp;&nbsp;<a href="{$smarty.const.USERS_PKG_URL}admin/assign_user.php?action=removegroup&amp;group_id={$groupInfo.group_id}&amp;assign_user={$member.user_id}" title="{tr}Remove From Group{/tr}">{booticon iname="fa-remove-circle" iexplain="Remove From Group"}</a>
							{/if}
						</td>
					</tr>
				{foreachelse}
					<tr><td colspan="5">{if $listInfo.find || $lastLogin}{tr}No members match.{/tr}{else}{tr}The group has no members.{/tr}{/if}</td></tr>
				{/foreach}
			</tbody>
		</table>
		</div>
		{pagination members=$groupInfo.group_id last_login=$lastLogin}
	</div><!-- end .body -->
</div>
{/strip}

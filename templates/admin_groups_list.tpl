{strip}
<div class="listing users groups">
	<div class="header">
		<a class="btn btn-primary pull-right" href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?action=create">{booticon iname="fa-user-group"} {tr}New Group{/tr}</a>
		<h1>{tr}Groups{/tr}</h1>
	</div>

	<div class="body">
		{formfeedback success=$successMsg error=$errorMsg}

		<ul class="list-inline well well-sm">
			<li style="margin-right:2em"><strong style="display:block;font-size:1.5em">{$groupSummary.groups|number_format}</strong>{tr}Groups{/tr}</li>
			<li style="margin-right:2em"><strong style="display:block;font-size:1.5em">{$groupSummary.users|number_format}</strong>{tr}Users{/tr}</li>
			<li style="margin-right:2em"><strong style="display:block;font-size:1.5em">{$groupSummary.active_month|number_format}</strong>{tr}Logged In, Last 30 Days{/tr}</li>
			<li style="margin-right:2em"><strong style="display:block;font-size:1.5em">{$groupSummary.auto_groups|number_format}</strong>{tr}Auto-Join Groups{/tr}</li>
			<li><strong style="display:block;font-size:1.5em">{$groupSummary.empty_groups|number_format}</strong>{tr}Empty Groups{/tr}</li>
		</ul>

		{form class="form-inline" method="get"}
			<div class="form-group">
				<input type="search" class="form-control" name="find" value="{$smarty.request.find|escape}" placeholder="{tr}Find a group by name{/tr}" aria-label="{tr}Find a group by name{/tr}" />
			</div>
			&nbsp;<input type="submit" class="btn btn-default" value="{tr}Find{/tr}" />
			{if $smarty.request.find}&nbsp;<a class="btn btn-link" href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php">{tr}Show All{/tr}</a>{/if}
		{/form}

		<div class="table-responsive">
		<table class="table table-hover">
			<thead>
				<tr>
					<th>{smartlink ititle="Group" isort="group_name" isort_mode=$sortMode idefault=1 find=$smarty.request.find}</th>
					<th>{tr}Description{/tr}</th>
					<th class="text-right">{smartlink ititle="Members" isort="members" isort_mode=$sortMode iorder="desc" find=$smarty.request.find}</th>
					<th class="text-right">{smartlink ititle="Active 30 Days" isort="active_month" isort_mode=$sortMode iorder="desc" find=$smarty.request.find}</th>
					<th class="text-right">{smartlink ititle="Permissions" isort="num_perms" isort_mode=$sortMode iorder="desc" find=$smarty.request.find}</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{foreach from=$groupList key=groupId item=grp}
					<tr>
						<td>
							<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?group_id={$groupId}"><strong>{$grp.group_name|escape}</strong></a>
							{if $grp.is_default eq 'y'} <span class="label label-success" title="{tr}New users join this group{/tr}">{tr}Auto-Join{/tr}</span>{/if}
							{if $groupId eq $defaultGroupId} <span class="label label-info">{tr}Default Home Page{/tr}</span>{/if}
							{if $grp.is_public eq 'y'} <span class="label label-default" title="{tr}Users can pick this group at registration{/tr}">{tr}Public{/tr}</span>{/if}
						</td>
						<td class="text-muted">{$grp.group_desc|escape}</td>
						<td class="text-right" style="white-space:nowrap">
							<div class="progress" style="display:inline-block;width:6em;height:8px;margin:0 .75em 0 0;vertical-align:middle" title="{$grp.members|number_format}">
								<div class="progress-bar" style="width:{$grp.bar_pct}%"></div>
							</div>
							{if $grp.members}
								<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?members={$groupId}" style="display:inline-block;min-width:4.5em">{$grp.members|number_format}</a>
							{else}
								<span class="text-muted" style="display:inline-block;min-width:4.5em">0</span>
							{/if}
						</td>
						<td class="text-right">
							{if $grp.active_month}
								<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?members={$groupId}&amp;last_login=month">{$grp.active_month|number_format}</a>
							{else}
								<span class="text-muted">0</span>
							{/if}
						</td>
						<td class="text-right">
							<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?group_id={$groupId}#group-perms">{$grp.num_perms}</a>
						</td>
						<td class="text-right" style="white-space:nowrap">
							<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?group_id={$groupId}">{tr}Edit{/tr}</a>
							&nbsp;&nbsp;<a href="{$smarty.const.USERS_PKG_URL}admin/edit_group.php?members={$groupId}">{tr}Members{/tr}</a>
						</td>
					</tr>
				{foreachelse}
					<tr><td colspan="6">{tr}No groups match.{/tr}</td></tr>
				{/foreach}
			</tbody>
		</table>
		</div>
	</div><!-- end .body -->
</div><!-- end .users -->
{/strip}

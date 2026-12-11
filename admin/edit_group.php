<?php
// $Header$
// Copyright (c) 2002-2003, Luis Argerich, Garland Foster, Eduardo Polidor, et. al.
// All Rights Reserved. See below for details and a complete list of authors.
// Licensed under the GNU LESSER GENERAL PUBLIC LICENSE. See http://www.gnu.org/copyleft/lesser.html for details.
// Initialization
require_once( '../../kernel/includes/setup_inc.php' );

// PERMISSIONS: NEEDS admin
$gBitSystem->verifyPermission( 'p_users_admin' );

$successMsg = NULL;
$errorMsg = NULL;

// anything that changes data carries the form ticket; paging, sorting and finding are plain GETs
if( !empty( $_POST ) || isset( $_REQUEST['confirm'] ) || in_array( BitBase::getParameter( $_REQUEST, 'action' ), array( 'remove', 'assign' ))) {
	$gBitUser->verifyTicket();
}

$isCreate = ( BitBase::getParameter( $_REQUEST, 'action' ) == 'create' );

// every permission of the active packages; a group's own permissions are in $groupInfo['perms']
$allPerms = array();
if( !empty( $_REQUEST['group_id'] ) || $isCreate || isset( $_REQUEST['save'] )) {
	$allPerms = $gBitUser->getGroupPermissions( array(
		'sort_mode' => 'up.perm_name_asc',
		'package' => !empty( $_REQUEST['package'] ) ? $_REQUEST['package'] : NULL,
	));
}

// an id that names no group stops here instead of rendering an empty group
foreach( array( 'group_id', 'members', 'batch_assign' ) as $idParam ) {
	if( !empty( $_REQUEST[$idParam] ) && !$gBitUser->getGroupNameFromId( $_REQUEST[$idParam] )) {
		$gBitSystem->fatalError( tra( 'Unknown Group' ), NULL, NULL, HttpStatusCodes::HTTP_NOT_FOUND );
	}
}

if( !empty( $_REQUEST["cancel"] ) ) {
	bit_redirect( USERS_PKG_URL.'admin/edit_group.php' );
} elseif( isset( $_REQUEST["batch_assign"] ) ) {
	$groupInfo = $gBitUser->getGroupInfo( $_REQUEST['batch_assign'] );
	if( isset( $_REQUEST["confirm"] ) ) {
		$gBitUser->batchAssignUsersToGroup( $_REQUEST['batch_assign'] );
		bit_redirect( USERS_PKG_URL.'admin/edit_group.php?group_id='.(int)$_REQUEST['batch_assign'] );
	} else {
		$gBitSystem->setBrowserTitle( tra( 'Confirm Batch Group Assignment' ) );
		$formHash['batch_assign'] = $_REQUEST["batch_assign"];
		$msgHash = array(
			'label' => tra( 'Add All Users To Group' ),
			'confirm_item' => $groupInfo['group_name'],
			'warning' => tra( 'This will assign every user on the site to the group' ).' <strong>'.$groupInfo['group_name'].'</strong>',
		);
		$gBitSystem->confirmDialog( $formHash,$msgHash );
	}
} elseif( isset($_REQUEST["members"] ) ) {
	$groupId = (int)$_REQUEST['members'];
	$groupInfo = $gBitUser->getGroupInfo( $groupId );
	$memberStats = $gBitUser->getGroupMemberStats( $groupId );
	$gBitSmarty->assign( 'memberStats', !empty( $memberStats[$groupId] ) ? $memberStats[$groupId] : array() );

	$listHash = array(
		'group_id' => $groupId,
		'find' => BitBase::getParameter( $_REQUEST, 'find' ),
		'last_login' => BitBase::getParameter( $_REQUEST, 'last_login' ),
		'sort_mode' => BitBase::getParameter( $_REQUEST, 'sort_mode' ),
		'max_records' => $gBitSystem->getConfig( 'max_records', 50 ),
	);
	$groupMembers = $gBitUser->getGroupMembers( $listHash );
	$gBitSmarty->assign( 'groupInfo', $groupInfo );
	$gBitSmarty->assign( 'groupMembers', $groupMembers );
	$gBitSmarty->assign( 'listInfo', $listHash['listInfo'] );
	$gBitSmarty->assign( 'lastLogin', $listHash['last_login'] );
	$mid = "bitpackage:users/group_list_members.tpl";
	$gBitSystem->setBrowserTitle( tra( 'Group Members' ).': '.$groupInfo['group_name'] );
} elseif( isset($_REQUEST["save"] ) ) {
	if( empty($_REQUEST["name"] ) && !empty( $_REQUEST["olgroup"] )) {
		$_REQUEST["name"] = $_REQUEST["olgroup"];
	}

	$_REQUEST['user_id'] = ROOT_USER_ID;
	if( $gBitUser->storeGroup( $_REQUEST ) ) {
		// the permission check boxes are on the same form; only touch them when the form showed them
		if( !empty( $_REQUEST['perms_shown'] ) && @BitBase::verifyId( $_REQUEST['group_id'] )) {
			$groupPerms = $gBitUser->getGroupPermissions( array( 'group_id' => $_REQUEST['group_id'] ));
			foreach( array_keys( $allPerms ) as $perm ) {
				if( !empty( $_REQUEST['perm'][$perm] )) {
					if( empty( $groupPerms[$perm] )) {
						$gBitUser->assignPermissionToGroup( $perm, $_REQUEST['group_id'] );
					}
				} elseif( !empty( $groupPerms[$perm] )) {
					$gBitUser->removePermissionFromGroup( $perm, $_REQUEST['group_id'] );
				}
			}
		}
		$successMsg = tra( "Group changes were saved." );
		if( !empty( $_REQUEST['default_home_group'] ) ) {
			$gBitSystem->storeConfig( 'default_home_group', $_REQUEST['group_id'], USERS_PKG_NAME );
		} elseif( $_REQUEST['group_id'] == $gBitSystem->getConfig( 'default_home_group' ) ) {
			// the default home group was unchecked.
			$gBitSystem->storeConfig( 'default_home_group', NULL, USERS_PKG_NAME );
		}
	} else {
		$errorMsg = $gBitUser->mErrors['groups'];
	}
} elseif( isset( $_REQUEST['delete'] ) ) {
	// Process a form to remove a group
	$formHash['group_id'] = $_REQUEST['group_id'];
	$formHash['delete'] = 1;
	$groupInfo = $gBitUser->getGroupInfo( $_REQUEST['group_id'] );
	if( isset( $_REQUEST["confirm"] ) ) {
		$gBitUser->verifyTicket();
		if( $_REQUEST['group_id'] == $gBitSystem->getConfig( 'default_home_group' ) ) {
			$gBitSystem->storeConfig( 'default_home_group', NULL, USERS_PKG_NAME );
		}
		$gBitUser->expungeGroup( $_REQUEST['group_id'] );
		$successMsg = tra( "The group was deleted" ).': '.$groupInfo['group_name'];
		unset( $_REQUEST['group_id'] );
	} else {
		$gBitSystem->setBrowserTitle( tra('Delete Group') );
		$msgHash = array(
			'confirm_item' => tra( 'Are you sure you want to permanently remove the group' )." <strong>$groupInfo[group_name]</strong>".'?',
			'warning' => tra( 'This cannot be undone.' ),
		);
		$gBitSystem->confirmDialog( $formHash,$msgHash );
	}
} elseif( isset( $_REQUEST['updateperms'] )) {
	foreach( array_keys( $allPerms ) as $perm ) {
		if( !empty( $_REQUEST['perm'][$perm] )) {
			$gBitUser->assignPermissionToGroup( $perm, $_REQUEST['group_id'] );
		} else {
			// we have a selected perm that is now UNselected
			$gBitUser->removePermissionFromGroup( $perm, $_REQUEST['group_id'] );
		}
	}
} elseif( isset( $_REQUEST["action"] )) {
	if ($_REQUEST["action"] == 'remove') {
		$gBitUser->removePermissionFromGroup( $_REQUEST["permission"], $_REQUEST['group_id'] );
		$successMsg = tra( 'The permission was removed' ).': '.htmlspecialchars( $_REQUEST['permission'] );
	} elseif( $_REQUEST["action"] == 'create' ) {
		$mid = 'bitpackage:users/admin_group_edit.tpl';
		$gBitSystem->setBrowserTitle( tra( 'Create New Group' ) );
	} elseif ($_REQUEST["action"] == 'assign') {
		$gBitUser->assignPermissionToGroup($_REQUEST["perm"], $_REQUEST['group_id']);
	}
}

if( empty( $mid ) || $isCreate ) {
	if( !empty( $_REQUEST['group_id'] ) || $isCreate ) {
		// edit or create: permissions grouped by package
		$groupInfo = !empty( $_REQUEST['group_id'] ) ? $gBitUser->getGroupInfo( $_REQUEST['group_id'] ) : array( 'perms' => array() );
		$permsByPackage = array();
		foreach( $allPerms as $permName => $perm ) {
			$pkg = $perm['package'];
			if( empty( $permsByPackage[$pkg] )) {
				$permsByPackage[$pkg] = array(
					'name' => ucwords( str_replace( '_', ' ', !empty( $gBitSystem->mPackages[$pkg]['name'] ) ? $gBitSystem->mPackages[$pkg]['name'] : $pkg )),
					'perms' => array(),
					'checked' => 0,
				);
			}
			$permsByPackage[$pkg]['perms'][$permName] = $perm;
			if( !empty( $groupInfo['perms'][$permName] )) {
				$permsByPackage[$pkg]['checked']++;
			}
		}
		uasort( $permsByPackage, function( $a, $b ) { return strcasecmp( $a['name'], $b['name'] ); } );

		$gBitSmarty->assign( 'defaultGroupId', $gBitSystem->getConfig( 'default_home_group' ));
		$gBitSmarty->assign( 'groupInfo', $groupInfo );
		$gBitSmarty->assign( 'permsByPackage', $permsByPackage );

		$gBitSystem->setBrowserTitle( $isCreate ? tra( 'Create New Group' ) : tra( 'Edit Group' ).': '.$groupInfo['group_name'] );
		$mid = 'bitpackage:users/admin_group_edit.tpl';
	} else {
		// group list with member counts
		$sortMode = BitBase::getParameter( $_REQUEST, 'sort_mode', 'group_name_asc' );
		$listHash = array( 'sort_mode' => 'group_name_asc', 'find' => BitBase::getParameter( $_REQUEST, 'find' ));
		$groupList = $gBitUser->getAllGroups( $listHash );
		$memberStats = $gBitUser->getGroupMemberStats();
		$summary = $gBitUser->getUserLoginSummary();
		$summary['groups'] = count( $groupList );
		$summary['empty_groups'] = 0;
		$summary['auto_groups'] = 0;
		$maxMembers = 0;
		foreach( $groupList as $groupId => $grp ) {
			$stats = !empty( $memberStats[$groupId] ) ? $memberStats[$groupId] : array();
			$groupList[$groupId]['members'] = (int)BitBase::getParameter( $stats, 'members', 0 );
			$groupList[$groupId]['active_month'] = (int)BitBase::getParameter( $stats, 'active_month', 0 );
			$groupList[$groupId]['num_perms'] = count( $grp['perms'] );
			$maxMembers = max( $maxMembers, $groupList[$groupId]['members'] );
			if( empty( $groupList[$groupId]['members'] )) {
				$summary['empty_groups']++;
			}
			if( $grp['is_default'] == 'y' ) {
				$summary['auto_groups']++;
			}
		}
		// bar width on a log scale so small groups still show next to the site-wide group
		foreach( $groupList as $groupId => $grp ) {
			$groupList[$groupId]['bar_pct'] = $grp['members'] ? max( 3, round( 100 * log10( $grp['members'] + 1 ) / log10( $maxMembers + 1 ))) : 0;
		}
		if( preg_match( '/^(members|active_month|num_perms)_(asc|desc)$/', $sortMode, $m )) {
			uasort( $groupList, function( $a, $b ) use ( $m ) {
				$cmp = $a[$m[1]] <=> $b[$m[1]];
				return $m[2] == 'desc' ? -$cmp : $cmp;
			} );
		} elseif( $sortMode == 'group_name_desc' ) {
			$groupList = array_reverse( $groupList, TRUE );
		} else {
			$sortMode = 'group_name_asc';
		}

		$gBitSmarty->assign( 'groupList', $groupList );
		$gBitSmarty->assign( 'groupSummary', $summary );
		$gBitSmarty->assign( 'sortMode', $sortMode );
		$gBitSmarty->assign( 'defaultGroupId', $gBitSystem->getConfig( 'default_home_group' ));
		$gBitSystem->setBrowserTitle( tra( 'Groups' ) );
		$mid = 'bitpackage:users/admin_groups_list.tpl';
	}
}

$gBitSmarty->assign('successMsg',$successMsg);
$gBitSmarty->assign('errorMsg',$errorMsg);

// Display the template for group administration
$gBitSystem->display( $mid , NULL, array( 'display_mode' => 'edit' ));

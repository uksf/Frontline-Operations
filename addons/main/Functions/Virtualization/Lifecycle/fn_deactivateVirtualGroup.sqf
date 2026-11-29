/*
 * Function: FLO_fnc_deactivateVirtualGroup
 * Author: Frontline Operations Development Group
 * Description:
 * Deactivates a virtual group by removing it from the game world but keeping its virtual status.
 *
 * Arguments:
 * 0: Group ID <STRING> - Unique identifier for the virtual group
 * 1: Group Data <HASHMAP> - HashMap containing group data
 *
 * Return Value:
 * Success <BOOLEAN>
 *
 * Example:
 * ["vgroup_1", _groupData] call FLO_fnc_deactivateVirtualGroup;
 */

params ["_groupId", "_groupData"];

if (!isServer) exitWith { false };
if (canSuspend) exitWith {
    private _result = false;
    private _failure = [];
    isNil {
        try { _result = _this call FLO_fnc_deactivateVirtualGroup; } catch { _failure = [_exception]; };
    };
    if (_failure isNotEqualTo []) then { throw (_failure select 0) };
    _result
};

if (!(_groupData isEqualType createHashMap)) exitWith {
    ["VIRTUALIZATION", 1, format [
        "Invalid deactivateVirtualGroup call for %1 - missing group data",
        _groupId
    ]] call FLO_fnc_log;
    false
};

if !(_groupData get "isActive") exitWith { false };

private _realGroup = _groupData get "realGroup";
if (isNull _realGroup) exitWith {
    [_groupId] call FLO_fnc_virtualizationRepairOrphanedActiveGroup
};

// Keep occupied vehicles physical, including all mounted FLO passenger groups.
private _blocks = missionNamespace getVariable "FLO_VirtDeactivationBlocks";
if (isNil "_blocks") then {
    _blocks = createHashMap;
    missionNamespace setVariable ["FLO_VirtDeactivationBlocks", _blocks];
};
private _block = [_groupData, _realGroup] call FLO_fnc_virtualizationGetDeactivationBlock;
if (_block != "") exitWith {
    (_blocks getOrDefault [_groupId, [0, "", -1e10]]) params ["", "_lastBlock", "_loggedAt"];
    if (_block != _lastBlock || {diag_tickTime - _loggedAt >= 60}) then {
        ["VIRTUALIZATION", 2, format ["Deactivation of %1 blocked: %2", _groupId, _block]] call FLO_fnc_log;
        _loggedAt = diag_tickTime;
    };
    _blocks set [_groupId, [diag_tickTime + 10, _block, _loggedAt]];
    false
};
_blocks deleteAt _groupId;

[_groupId, _groupData, _realGroup] call FLO_fnc_virtualizationConvertAssetCrewToInfantryRemnant;

private _realUnitCount = count units _realGroup;
if (_realUnitCount <= 0) then {
    ["VIRTUALIZATION", 2, format [
        "Deactivating active group %1 (%2) with an empty realGroup (missionLock=%3 replacementState=%4 transportRole=%5 attachedTo=%6 mountedIn=%7 attachedGroups=%8 trackedVehicles=%9 objective=%10 pos=%11)",
        _groupId,
        _groupData get "groupType",
        _groupData get "missionLock",
        _groupData get "replacementState",
        _groupData get "transportRole",
        [_groupData] call FLO_fnc_virtualizationGetTransportAttachment,
        [_groupData] call FLO_fnc_virtualizationGetMountedTransport,
        count ([_groupData] call FLO_fnc_virtualizationGetTransportPassengers),
        count (_groupData get "realVehicles"),
        _groupData get "objective",
        _groupData get "position"
    ]] call FLO_fnc_log;
};

[_groupId, _groupData, _realGroup] call FLO_fnc_virtualizationCaptureRealGroupPosition;
[_groupId, _groupData, _realGroup] call FLO_fnc_virtualizationCaptureRealGroupWaypoints;
[_groupData, _realGroup] call FLO_fnc_virtualizationCaptureRealGroupRuntimeState;

private _syncResult = [_groupId, _groupData, _realGroup] call FLO_fnc_virtualizationSyncRealGroupOutcome;
_syncResult params ["_tracksAssets", "_syncedCount"];

[_groupId, _groupData] call FLO_fnc_virtualizationDeactivateMountedPassengers;
[_groupData, _realGroup, true] call FLO_fnc_virtualizationDeleteRealGroupAssets;
private _groupType = _groupData get "groupType";

if (_syncedCount <= 0) exitWith {
    ["VIRTUALIZATION", 3, format["Deactivated group %1 lost all remaining %2 strength - removing", _groupId, _groupType]] call FLO_fnc_log;
    [_groupId] call FLO_fnc_virtualizationRemoveGroup;
    true
};

[_groupData] call FLO_fnc_virtualizationResetTransportCommands;

// Update virtualization state
[_groupData] call FLO_fnc_virtualizationClearRealGroup;
[_groupData] call FLO_fnc_virtualizationClearRealVehicles;
_groupData set ["isActive", false];
_groupData set ["lastStateChangeTime", diag_tickTime];
_groupData set ["lastMoveTime", diag_tickTime];
_groupData set ["virtualMoveCarryMeters", 0];
_groupData set ["nextProcessAt", 0];
[_groupData] call FLO_fnc_virtualizationRefreshCurrentWaypointSpeed;

[_groupData, _groupId] call FLO_fnc_virtualizationValidateGroup;
call FLO_fnc_virtualizationTouchRegistry;

[
    "FLO_Virtualization_GroupDeactivated",
    [_groupId, [_groupId] call FLO_fnc_virtualizationSnapshotGroup]
] call CBA_fnc_localEvent;
["VIRTUALIZATION", 3, format["Deactivated virtual group: %1", _groupId]] call FLO_fnc_log;

true

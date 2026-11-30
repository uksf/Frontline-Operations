/*
 * Function: FLO_fnc_zeusSetPlayerExcluded
 * Description:
 *   Server-side. Adds a player to, or removes a player from, the Zeus exclusion list.
 *   A listed player never activates AI, wherever the player is. The list is keyed by
 *   player UID, so it survives respawn and reconnect for the rest of the mission.
 *   Only a machine with an assigned Zeus can change the list.
 *
 * Arguments:
 * 0: Player unit <OBJECT>
 * 1: Excluded <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit, true] remoteExecCall ["FLO_fnc_zeusSetPlayerExcluded", 2];
 */

params [["_unit", objNull, [objNull]], ["_excluded", true, [true]]];

if (!isServer) exitWith {};
if (remoteExecutedOwner > 2 && {(allCurators findIf {owner getAssignedCuratorUnit _x == remoteExecutedOwner}) < 0}) exitWith {
    ["OBJECTIVES", 2, format ["Rejected Zeus player exclusion change from non-Zeus owner %1", remoteExecutedOwner]] call FLO_fnc_log;
};

private _uid = getPlayerUID _unit;
if (_uid == "") exitWith {
    ["OBJECTIVES", 2, format ["Ignored Zeus player exclusion change for non-player %1", _unit]] call FLO_fnc_log;
};

private _uids = (missionNamespace getVariable ["FLO_ZeusExcludedPlayerUids", []]) - [_uid];
if (_excluded) then { _uids pushBack _uid };
missionNamespace setVariable ["FLO_ZeusExcludedPlayerUids", _uids, true];

["OBJECTIVES", 3, format ["Zeus %1 player %2 (%3) %4 AI spawning", ["included", "excluded"] select _excluded, name _unit, _uid, ["in", "from"] select _excluded]] call FLO_fnc_log;

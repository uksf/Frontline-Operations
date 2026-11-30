/*
 * Function: FLO_fnc_virtualizationCachePlayers
 * Description:
 *   Caches [position, inAir, excluded, lowAir] for each connected player. Players inside
 *   an exclusion area are flagged excluded: they do not activate AI, but still
 *   count for spawn-position clearance. lowAir marks a player in an aircraft that is
 *   landed or hovering: it holds already-active AI and counts for spawn clearance.
 *   A player who enters an exclusion area is excluded at once and stays excluded until
 *   FLO_VirtExclusionExitMargin metres (default 100) outside every area. A player that
 *   Zeus put on FLO_ZeusExcludedPlayerUids is excluded wherever the player is.
 */

private _lowAirMaxHeight = missionNamespace getVariable ["FLO_VirtLowAirMaxHeight", 100];
private _lowAirMaxSpeed = missionNamespace getVariable ["FLO_VirtLowAirMaxSpeed", 60];
private _exitMargin = missionNamespace getVariable ["FLO_VirtExclusionExitMargin", 100];
private _excludedPlayers = FLO_VirtUpdate getOrDefaultCall ["excludedPlayerUids", {createHashMap}, true];
private _zeusExcludedUids = missionNamespace getVariable ["FLO_ZeusExcludedPlayerUids", []];
private _seen = createHashMap;
private _cached = [];
{
    if (
        (side group _x) in [east, west, independent]
    ) then {
        private _veh = vehicle _x;
        private _inAir = (_veh != _x) && {_veh isKindOf "Air"};
        private _lowAir = _inAir && {((getPos _veh) select 2) < _lowAirMaxHeight} && {(speed _veh) < _lowAirMaxSpeed};
        private _pos = getPosATL _x;
        private _uid = getPlayerUID _x;
        private _inArea = if (_uid in _excludedPlayers) then {
            [_pos, _exitMargin] call FLO_fnc_objectivePositionExcluded
        } else {
            [_pos] call FLO_fnc_objectivePositionExcluded
        };
        if (_inArea) then { _excludedPlayers set [_uid, true] } else { _excludedPlayers deleteAt _uid };
        _seen set [_uid, true];
        _cached pushBack [_pos, _inAir, _inArea || {_uid in _zeusExcludedUids}, _lowAir];
    };
} forEach ([] call FLO_fnc_getConnectedHumanPlayers);

{
    if !(_x in _seen) then { _excludedPlayers deleteAt _x };
} forEach (keys _excludedPlayers);

[_cached] call FLO_fnc_virtualizationSetCachedPlayers;
FLO_VirtUpdate set ["lastPlayerCacheTime", diag_tickTime];

_cached

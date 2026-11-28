/*
 * Function: FLO_fnc_virtualizationSetCachedPlayers
 * Description:
 *   Stores the player cache and, for each of the eight lookup modes of
 *   FLO_fnc_virtualizationGetNearestCachedPlayerDistance, the positions that
 *   mode counts. The nearest-player lookup runs for every group pass, so it
 *   reads these prefiltered lists instead of filtering every player each call.
 *   Mode index = includeAir * 4 + includeExcluded * 2 + includeLowAir.
 *
 * Arguments:
 * 0: Cached players, each [position, inAir, excluded, lowAir] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[]] call FLO_fnc_virtualizationSetCachedPlayers;
 */

params [["_cached", [], [[]]]];

private _lists = [];
{
    _x params ["_includeAir", "_includeExcluded", "_includeLowAir"];
    _lists pushBack ((_cached select {
        _x params ["", "_inAir", ["_excluded", false], ["_lowAir", false]];
        (!_inAir || {_includeAir} || {_includeLowAir && {_lowAir}}) && {!_excluded || {_includeExcluded}}
    }) apply { _x select 0 });
} forEach [
    [false, false, false], [false, false, true], [false, true, false], [false, true, true],
    [true, false, false], [true, false, true], [true, true, false], [true, true, true]
];

FLO_VirtUpdate set ["cachedPlayerPositions", _cached];
FLO_VirtUpdate set ["cachedPlayerLists", _lists];

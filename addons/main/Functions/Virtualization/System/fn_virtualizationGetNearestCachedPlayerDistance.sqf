/*
 * Function: FLO_fnc_virtualizationGetNearestCachedPlayerDistance
 * Description:
 *   Distance to the nearest cached player. Players in an exclusion area are
 *   skipped unless _includeExcluded is set, which spawn-clearance checks use.
 *   Players in a landed or hovering aircraft count when _includeLowAir is set,
 *   which deactivation holds and spawn-clearance checks use.
 *   Reads the per-mode position lists that FLO_fnc_virtualizationSetCachedPlayers builds.
 */

params ["_pos", ["_includeAirPlayers", false, [true]], ["_includeExcluded", false, [true]], ["_includeLowAir", false, [true]]];

private _positions = (FLO_VirtUpdate get "cachedPlayerLists") select (
    ([0, 4] select _includeAirPlayers) + ([0, 2] select _includeExcluded) + ([0, 1] select _includeLowAir)
);
if (_positions isEqualTo []) exitWith { 999999 };

selectMin (_positions apply { _pos distance2D _x })

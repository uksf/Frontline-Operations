/*
 * Function: FLO_fnc_moduleZeusExclusion
 * Description:
 *   Init handler of the Zeus exclusion zone module. The server registers the module as a
 *   circular exclusion area around the module. The radius is the module class's
 *   floExclusionRadius config value. The area follows the module when Zeus moves it, and stops counting when Zeus
 *   deletes it. The server publishes the zones as FLO_ZeusExclusionZones so that Zeus
 *   machines can draw them on the Zeus map.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_logic] call FLO_fnc_moduleZeusExclusion;
 */

params ["_logic"];

if (!isServer || {!(missionNamespace getVariable ["FLO_MissionEnabled", false])}) exitWith {};

for "_i" from (count FLO_ObjectiveExclusionAreas - 1) to 0 step -1 do {
    if (isNull ((FLO_ObjectiveExclusionAreas select _i) select 0)) then {
        FLO_ObjectiveExclusionAreas deleteAt _i;
    };
};

private _radius = getNumber (configOf _logic >> "floExclusionRadius");
FLO_ObjectiveExclusionAreas pushBack [_logic, [_radius, _radius, 0, false]];

FLO_ZeusExclusionZones = (FLO_ObjectiveExclusionAreas select {(typeOf (_x select 0)) == "FLO_ModuleZeusExclusion"}) apply {[_x select 0, (_x select 1) select 0]};
publicVariable "FLO_ZeusExclusionZones";

[{
    params ["_logic", "_radius"];
    ["OBJECTIVES", 3, format ["Registered Zeus exclusion zone at %1 with radius %2m", getPosATL _logic, _radius]] call FLO_fnc_log;
}, [_logic, _radius]] call CBA_fnc_execNextFrame;

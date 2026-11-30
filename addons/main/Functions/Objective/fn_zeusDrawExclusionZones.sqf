/*
 * Function: FLO_fnc_zeusDrawExclusionZones
 * Description:
 *   Each time the Zeus interface opens, adds a Draw handler to the Zeus map that outlines
 *   every Zeus exclusion zone in FLO_ZeusExclusionZones. The map draws only while it is
 *   open, so the circles cost nothing in the 3D view and players never see them. A deleted
 *   zone is skipped.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call FLO_fnc_zeusDrawExclusionZones;
 */

if (!hasInterface || {!(missionNamespace getVariable ["FLO_MissionEnabled", false])}) exitWith {};

["zen_curatorDisplayLoaded", {
    params ["_display"];
    (_display displayCtrl 50) ctrlAddEventHandler ["Draw", {
        params ["_map"];
        {
            _x params ["_logic", "_radius"];
            if (isNull _logic) then { continue };
            _map drawEllipse [getPosATL _logic, _radius, _radius, 0, [0.9, 0.1, 0.1, 1], ""];
            _map drawEllipse [getPosATL _logic, _radius, _radius, 0, [0.9, 0.1, 0.1, 0.15], "#(rgb,8,8,3)color(1,1,1,1)"];
        } forEach (missionNamespace getVariable ["FLO_ZeusExclusionZones", []]);
    }];
}] call CBA_fnc_addEventHandler;

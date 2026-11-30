/*
 * Function: FLO_fnc_zeusRegisterContextActions
 * Description:
 *   Adds a FLOPS group to the ZEN context menu, with actions that exclude a hovered player
 *   from AI spawning, or include the player again. The group shows only when one of its
 *   actions applies. Does nothing without ZEN or on a machine with no interface.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call FLO_fnc_zeusRegisterContextActions;
 */

if (!hasInterface || {!(missionNamespace getVariable ["FLO_MissionEnabled", false])} || {isNil "zen_context_menu_fnc_addAction"}) exitWith {};

private _flopsPath = [["FLO_Flops", "FLOPS", ""] call zen_context_menu_fnc_createAction, [], 0] call zen_context_menu_fnc_addAction;

{
    _x params ["_name", "_label", "_excluded"];
    private _action = [
        _name,
        _label,
        "",
        {
            params ["", "", "", "", "", "_hoveredEntity", "_excluded"];
            [_hoveredEntity, _excluded] remoteExecCall ["FLO_fnc_zeusSetPlayerExcluded", 2];
            [["%1 now spawns AI", "%1 no longer spawns AI"] select _excluded, name _hoveredEntity] call zen_common_fnc_showMessage;
        },
        {
            params ["", "", "", "", "", "_hoveredEntity", "_excluded"];
            _hoveredEntity isEqualType objNull
                && {_hoveredEntity isKindOf "CAManBase"}
                && {isPlayer _hoveredEntity}
                && {((getPlayerUID _hoveredEntity) in (missionNamespace getVariable ["FLO_ZeusExcludedPlayerUids", []])) isNotEqualTo _excluded}
        },
        _excluded
    ] call zen_context_menu_fnc_createAction;
    [_action, _flopsPath, 0] call zen_context_menu_fnc_addAction;
} forEach [
    ["FLO_ExcludePlayerFromAI", "Exclude from AI spawning", true],
    ["FLO_IncludePlayerInAI", "Include in AI spawning", false]
];

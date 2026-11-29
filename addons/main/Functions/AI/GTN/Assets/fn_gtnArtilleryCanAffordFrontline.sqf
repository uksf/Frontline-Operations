/*
 * Function: FLO_fnc_gtnArtilleryCanAffordFrontline
 * Description:
 *   Checks, without reserving anything, whether a side has a ready battery and
 *   can pay for one frontline fire mission above its commander operating reserve.
 *   GTN calls it before it admits or requests frontline artillery, so a side
 *   that cannot fire does not raise intents that are certain to be refused.
 *
 * Arguments:
 * 0: Artillery Manager <HASHMAP>
 * 1: Request Side <SIDE>
 * 2: Rounds <NUMBER>
 *
 * Return Value:
 * Array - [canFire <BOOL>, reason <STRING>]
 *
 * Example:
 * [_manager, west, 6] call FLO_fnc_gtnArtilleryCanAffordFrontline;
 */

params ["_manager", ["_requestSide", sideUnknown], ["_rounds", 0, [0]]];

if (([_manager, _requestSide] call FLO_fnc_gtnArtilleryGetAvailableGroups) isEqualTo []) exitWith {
    [false, "NO_READY_BATTERY"]
};

private _treasuryCost = ([_manager, _rounds] call FLO_fnc_gtnArtilleryCalculateMissionCost) select 0;
private _treasury = FLO_SideResources get ([_requestSide] call FLO_fnc_sideKey);
private _decision = [
    _treasury,
    _treasuryCost,
    "ARTILLERY",
    "OPERATIONAL",
    createHashMapFromArray [
        ["strategic", true],
        ["commitment", false],
        ["reserved", false],
        ["referenceId", "FRONTLINE_PRECHECK"]
    ]
] call FLO_fnc_commanderSpendingEvaluate;

if (_decision get "allowed") exitWith { [true, ""] };
[false, format ["SPEND_%1:cost=%2 available=%3 reserve=%4",
    _decision get "reason",
    _treasuryCost,
    (_decision get "postSpendAvailable") + _treasuryCost,
    _decision get "requiredReserve"
]]

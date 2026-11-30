/*
 * Function: FLO_fnc_gtnArtilleryCanAffordFrontline
 * Description:
 *   Checks, without reserving anything, whether a side has a ready battery that
 *   is inside secured logistics reach with a connected Local Supplies source, and
 *   can pay for one frontline fire mission above its commander operating reserve.
 *   These are the checks FLO_fnc_gtnArtilleryAuthorizeMission makes before it spends.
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

private _batteries = [_manager, _requestSide] call FLO_fnc_gtnArtilleryGetAvailableGroups;
if (_batteries isEqualTo []) exitWith {
    [false, "NO_READY_BATTERY"]
};

([_manager, _rounds] call FLO_fnc_gtnArtilleryCalculateMissionCost) params ["_treasuryCost", "_localSupplyCost"];
private _sideKey = [_requestSide] call FLO_fnc_sideKey;
private _network = FLO_Logistics_Networks get _sideKey;
private _inReach = 0;
private _supplied = _batteries findIf {
    _x params ["", "_groupData"];
    private _batteryObjectiveId = [
        _network,
        _groupData get "position",
        _groupData get "homeObjective"
    ] call FLO_fnc_logisticsNetworkResolveNodeObjective;
    _batteryObjectiveId != "" && {
        _inReach = _inReach + 1;
        ([_network, _batteryObjectiveId, [], _localSupplyCost] call FLO_fnc_logisticsNetworkFindSupplySourceObjective) != ""
    }
};
if (_supplied < 0) exitWith {
    [false, [
        "OUTSIDE_LOGISTICS_REACH",
        format ["NO_SUPPLY_SOURCE:%1", _localSupplyCost]
    ] select (_inReach > 0)]
};

private _treasury = FLO_SideResources get _sideKey;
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

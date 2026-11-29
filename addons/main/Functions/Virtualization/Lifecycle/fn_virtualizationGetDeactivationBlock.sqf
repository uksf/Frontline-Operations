/* Return why this virtual force cannot be removed from the world, or "" when every entity
   being removed belongs to it. A player in the force, or a player or a unit of another
   group in one of its vehicles, blocks removal. */
params ["_groupData", "_realGroup", ["_includeMountedPassengers", true, [true]]];

private _ownedUnits = units _realGroup;
if (_includeMountedPassengers) then {
    private _carrierId = _groupData get "id";
    {
        private _passenger = [_x] call FLO_fnc_virtualizationRequireGroup;
        if ((_passenger get "mountedIn") == _carrierId) then {
            _ownedUnits append (units (_passenger get "realGroup"));
        };
    } forEach (_groupData get "attachedGroups");
};
private _playerIndex = _ownedUnits findIf { isPlayer _x };
if (_playerIndex >= 0) exitWith {
    format ["player %1 is in the group", name (_ownedUnits select _playerIndex)]
};

private _vehicles = +(_groupData get "realVehicles");
_vehicles append ([_realGroup] call FLO_fnc_virtualizationCollectRealGroupVehicles);
_vehicles = _vehicles arrayIntersect _vehicles;
private _block = "";
{
    private _vehicle = _x;
    private _foreign = (crew _vehicle) select { isPlayer _x || {!(_x in _ownedUnits)} };
    if (_foreign isNotEqualTo []) exitWith {
        _block = format ["%1 holds %2", typeOf _vehicle, _foreign apply {
            [
                (group _x) getVariable ["FLO_VirtualGroupId", groupId group _x],
                ["AI", "player"] select (isPlayer _x),
                assignedVehicleRole _x
            ]
        }];
    };
} forEach _vehicles;

_block

class Objective {
    file = "\z\flo\addons\main\Functions\Objective";

    class objectiveConfig {};
    class buildObjectiveLinks {};
    class moduleObjectiveExclusion {};
    class moduleZeusExclusion {};
    class zeusDrawExclusionZones {postInit = 1;};
    class zeusRegisterContextActions {postInit = 1;};
    class zeusSetPlayerExcluded {};
    class objectiveCollectMapLocations {};
    class objectiveIndexer {};
    class objectivePositionExcluded {};
    class dbscanCluster {};
    class dbscanGetNeighbors {};
    class buildObjectiveGraph {};
    class flipObjective {};
    class seedObjectiveOwnership {};
    class monitorObjectiveDominance {};
    class collectVirtualObjectiveCounts {};
    class updateObjectiveDominance {};
};

class ObjectiveUtilities {
    file = "\z\flo\addons\main\Functions\Objective\Utilities";

    class buildObjectiveRuntimeRecord {};
    class buildObjectiveRuntimeState {};
    class getRandomObjectivePos {};
    class getNearestObjective {};
    class initObjectiveRuntimeStateEvents {};

    class getObjectivePosition {};
    class isPositionInObjective {};
    class objectiveOwnerAtPosition {};
    class createObjectiveMarker {};
    class publishObjectiveRuntimeState {};
    class refreshRespawnMarkersByTerritory {};
    class syncObjectiveRuntimeState {};
    class updateObjectiveCaptureState {};
    class objectiveRestoreCaptureTimers {};
};

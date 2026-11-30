class CfgFactionClasses {
    class FLO_Modules {
        displayName = "Frontline Operations";
        priority = 2;
        side = 7;
    };
};

class CBA_Extended_EventHandlers_base;

class CfgVehicles {
    class Logic;
    class Module_F : Logic {
        class AttributesBase;
        class ModuleDescription;
    };

    class FLO_ModuleObjectiveExclusion : Module_F {
        scope = 2;
        scopeCurator = 0;
        is3DEN = 1;
        displayName = "Exclusion Area";
        icon = "A3\Modules_F\Data\portraitsector_ca.paa";
        portrait = "A3\Modules_F\Data\portraitsector_ca.paa";
        category = "FLO_Modules";
        function = "FLO_fnc_moduleObjectiveExclusion";
        functionPriority = 25;
        isGlobal = 0;
        isDisposable = 0;
        canSetArea = 1;
        canSetAreaHeight = 0;
        canSetAreaShape = 1;

        class AttributeValues {
            size3[] = {500, 500, -1};
            isRectangle = 0;
        };

        class AttributesBase : AttributesBase {
            class ModuleDescription : ModuleDescription {};
        };
        class ModuleDescription : ModuleDescription {};
    };

    class FLO_ModuleZeusExclusion : Module_F {
        scope = 1;
        scopeCurator = 2;
        displayName = "AI Spawn Exclusion Zone (200 m)";
        floExclusionRadius = 200;
        icon = "A3\Modules_F\Data\portraitsector_ca.paa";
        portrait = "A3\Modules_F\Data\portraitsector_ca.paa";
        category = "FLO_Modules";
        function = "";
        class EventHandlers {
            init = "_this call FLO_fnc_moduleZeusExclusion";
            class CBA_Extended_EventHandlers : CBA_Extended_EventHandlers_base {};
        };
    };
};

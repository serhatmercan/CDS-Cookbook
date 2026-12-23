# CDS-Cookbook — entry file for AI assistants

CDS-Cookbook is a library of CDS and AMDP recipes for lookup. A recipe is a pattern to adapt, not code to paste.

Generated from the tables "Pattern Categories" and "Repository Map" of `README.md` of CDS-Cookbook (https://github.com/serhatmercan/CDS-Cookbook) by `tools/build_agents_map.py`; do not edit by hand.

## 1 Rules

This file has no rules of its own. CDS sources in the recipes follow the CDS rules of CDSGuide (https://github.com/serhatmercan/CDSGuide); import CDSGuide's `ai/AGENTS.md` next to this file and cite its rules by number (CDS Rule 7.1). ABAP and AMDP code follows the ABAP rules of ABAPGuide (https://github.com/serhatmercan/ABAPGuide), in ABAPGuide's `ai/AGENTS.md`.

## 2 Where to look

Paths are relative to the root of CDS-Cookbook. In a project that imports this file, read them under `../CDS-Cookbook/` when the cookbook is cloned next to the project, or under https://github.com/serhatmercan/CDS-Cookbook/blob/master/. `**` stands for a whole folder, `<MODULE>` for any module folder.

### By mechanism

- Associations, filtered paths (`[1: … ]`), joins: `Standard/**`, `Custom/SD`, `Util/LeftOuterJoin.abap`
- Aggregation & grouping: `Util/Max.abap`, `Util/Min.abap`, `Util/Sum.abap`, `Standard/PM`, `Standard/MM`
- Parameters (`$parameters`): `Util/Parameters.abap`, `Custom/ValueHelp/ZSM_I_UserStatusVH.abap`, `AMDP/Function.abap`
- Session variables, client handling: `Standard/**` (`$session.system_language`), `AMDP/**` (client parameter)
- Extensions & appends: `Extension/**`
- Virtual elements & SADL exits: `Extension/PM/C_ObjPgMaintOrderAndOperation.abap`, `Extension/PM/C_RSHMaintSchedSmltdOp.abap`, `Util/Class.abap`
- Value helps: `Custom/ValueHelp/**`, `Util/ValueHelp.abap`, `Standard/ValueHelp.txt`
- Table functions & AMDP: `AMDP/Function.abap` (contracts), `AMDP/Class.abap` (SQLScript)
- Custom entity + query provider: `Custom/Implementation/**`

### By folder

- `Standard/<MODULE>/`: **User-authored reference notes on SAP standard CDS artifacts; not SAP source.** See `Standard/README.md`
- `Standard/ValueHelp.txt`: DDIC key field → CDS value-help entity index
- `Custom/SD/`: Order → delivery → invoice chain (genericised)
- `Custom/ValueHelp/`: Custom value helps + a consumption-annotation snippet
- `Custom/Implementation/`: Custom entity and its query-provider class
- `Custom/BASIS/`: User master reporting view (privacy boundary documented)
- `Extension/<MODULE>/`: CDS view extensions; two files pair an extension with its exit class
- `AMDP/`: `Function.abap` = table-function contracts, `Class.abap` = SQLScript implementations
- `Util/`: Reusable building blocks
- `Util/List.abap`: Loose ABAP SQL snippet

## 3 Labels to respect

Read the header of a recipe before you use it.

- `CLASSIC BUT STILL RELEVANT`: classic `define view` and `extend view` recipes are kept on purpose for on-premise systems. Do not rewrite them into view-entity syntax for style. For new work, follow CDSGuide: view entities are the default.
- `VERSION-DEPENDENT: <feature>`: the feature depends on the release. Check the named feature in the target system before you reuse the recipe. `P_` and `R_` artifacts always carry this section.
- `// configuration` (`-- configuration` in SQLScript): the literal is an organisational or Customizing value of one installation. Replace it with a value of the target system; never copy it as it is.
- `Activation`: says where the recipe was activated, which stand-ins it needed, or why it was not activated. A recipe that was not activated needs the named objects or fields first.
- `ZZ_*` fields are placeholders for append fields on SAP tables; the target system needs its own appends.
- `CDSGuide`: names the CDS rule and the CDSGuide chapter that explain the trap the recipe avoids. Read them before you change the recipe.
- No DCL roles ship with the recipes. `#CHECK` restricts nothing until a DCL role exists.

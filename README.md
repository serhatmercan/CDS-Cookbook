# CDS Cookbook — Practical SAP CDS & AMDP Patterns

**At a glance**

- **117 files**, templates not counted: `Standard/` 70 reference notes plus the value-help index
  `Standard/ValueHelp.txt`, `Custom/` 14, `Extension/` 22, `AMDP/` 2 (nine table functions and
  their AMDP class), `Util/` 8.
- **Modules:** standard notes for BASIS, EWM, FI, HR, MD, MM, OG (IS-OIL), PM, PP, PS, QM and SD;
  extensions for MM, OG, PM, QM and SD; custom views for SD, BASIS, value helps and a query
  provider.
- **Five lifecycle labels**, shared with ABAPGuide and CDSGuide, say whether a recipe is the
  current way, classic but still relevant, legacy, ABAP Cloud context or version-dependent
  ([Labels and markings](#labels-and-markings)).
- **Tested:** 32 of 44 recipe headers record an activation in Standard ABAP
  ([Tested on](#tested-on)).
- **AI entry file:** [ai/AGENTS.md](ai/AGENTS.md) (4.0 KB) maps topics to recipes and names the
  labels an assistant must respect; `python tools/build_agents_map.py --check` keeps it current
  ([For AI Assistants](#for-ai-assistants)).
- **Conventions** for naming, headers, labels and the `Activation` line: [CLAUDE.md](CLAUDE.md).
- **Context7:** indexed as `/serhatmercan/cds-cookbook`, benchmark score 86 (as of 2026-12-23).
- **Latest release:** [v2026.12.10](https://github.com/serhatmercan/CDS-Cookbook/releases/tag/v2026.12.10).

A searchable SAP CDS and AMDP pattern library for experienced SAP developers — built for
**lookup**, not for step-by-step learning. You arrive knowing what you need (a filtered path
expression, a conditional aggregate, a table function that walks a hierarchy, a plant-dependent
value help), find the pattern, and adapt it.

```
Standard/  how SAP standard CDS artifacts are consumed, by module
Custom/    custom view entities, value helps, custom-entity + query-provider pairs
Extension/ CDS view extensions, virtual elements, SADL exits
AMDP/      CDS table functions + their SQLScript implementations
Util/       reusable building blocks: joins, aggregation, parameters, value helps
```

## Scope & Provenance

- **Everything here is user-authored** — examples the author wrote, and reference notes the author
  took while building them.
- **`Standard/` does not contain copied SAP source.** Those files are notes on *how a standard
  artifact was consumed*: the working element subset, the association and join shape, the filter
  shape. See [`Standard/README.md`](Standard/README.md).
- **SAP standard names are referenced as dependencies and interfaces.** Entity names, element
  names, data elements and annotation vocabulary belong to SAP.
- **The custom examples are genericised enterprise patterns** distilled from practical S/4HANA
  development. Customer-specific field vocabulary, organisational scope and Customizing values are
  deliberately removed; custom append fields appear under neutral `ZZ_*` names. What remains is
  the structure worth reusing.
- **Mainly S/4HANA on-premise oriented.** Classic CDS and classic extensions are intentionally
  represented, because that is what on-premise projects use.
- **Not official SAP documentation.** Verify against SAP Help and your own system.

## Highlights

- **AMDP / SQLScript table functions** — window functions (`RANK`, `ROW_NUMBER`), `STRING_AGG`,
  CTEs, **hierarchy traversal with a bounded loop** (the SQLScript check rejected
  `WITH RECURSIVE`), `APPLY_FILTER` with an explicit trust boundary, HANA date functions, and
  client-correct joins throughout.
- **Standard CDS usage references** across 12 modules (MM, SD, PM, QM, FI, PP, PS, EWM, MD, HR,
  BASIS, plus IS-OIL/TSW), including an anti-join via `IS NULL`.
- **Custom view entities** — text-table associations, item/header fallback, conditional
  aggregation, parameters.
- **Extensions** — classic `extend view` appends across five modules, analytics query extensions,
  **virtual elements with SADL exit classes**: the exits calculate the value and reject filters,
  because a virtual element is a constant in the database.
- **Value-help patterns** — `additionalBinding`, `localConstant`, `distinctValues`, fuzzy search,
  plus a DDIC-key → value-help **index**.
- **Order → delivery → invoice chain** — three views that model a real document-flow projection.
- **Custom entity + query provider** — when the result set cannot be expressed in SQL.

## Guide vs Cookbook

[**CDSGuide**](https://github.com/serhatmercan/CDSGuide) is the structured route: concepts in
order, syntax explained, a learning and engineering reference you read front to back.
**CDS Cookbook** is the lookup route: production-shaped patterns you search, copy and adapt when
you already know what you are doing. Same subject, opposite reading mode. CDSGuide covers table
functions with AMDP (`06-Built-In-Functions/Function.md`) and virtual elements with their exit
class (`10-Examples/Class.md`); only the custom entity with its query provider has no
counterpart there yet.

Recipes follow CDSGuide's
[CDS development rules](https://github.com/serhatmercan/CDSGuide/blob/master/docs/CDS-Development-Rules.md)
and, for ABAP and AMDP code, ABAPGuide's
[ABAP development rules](https://github.com/serhatmercan/ABAPGuide/blob/master/docs/ABAP-Development-Rules.md).

**Where recipes do not follow the CDS rules yet.** Until an alignment pass, many recipes deviate
from five CDSGuide rules. Do not take them as examples of these rules; follow CDSGuide when you
write new code:

- **Rule 5.2, typed literals:** view entities use untyped literals such as `'C'`, not
  `abap.char'C'`.
- **Rule 4.2, cardinality in words:** associations use the numeric form, such as `[0..1]`.
- **Rule 9.4, names that cannot clash:** most extensions add elements without the `ZZ` prefix.
- **Rule 2.4, parameter names:** parameters are written `p_snake_case`, not `P_` with CamelCase.
- **Rule 2.3, association names:** some associations have no leading underscore, such as
  `I0001`.

## For AI Assistants

The entry file is [ai/AGENTS.md](ai/AGENTS.md). It has no rules of its own: it says where the
rules are, maps topics to recipes and names the labels an assistant must respect.

1. **Import the entry file into your project.** Claude Code, GitHub Copilot and Cursor can read a
   file named AGENTS.md. Claude Code reads AGENTS.md only when the folder and the folders above it
   have no CLAUDE.md; with a CLAUDE.md, import the file there. With the cookbook and CDSGuide
   cloned next to your project, the import lines in your CLAUDE.md are:

   ```
   @../CDS-Cookbook/ai/AGENTS.md
   @../CDSGuide/ai/AGENTS.md
   ```

2. **Rules for CDS sources.** CDSGuide's
   [CDS development rules](https://github.com/serhatmercan/CDSGuide/blob/master/docs/CDS-Development-Rules.md),
   one line per rule in
   [ai/AGENTS.md of CDSGuide](https://github.com/serhatmercan/CDSGuide/blob/master/ai/AGENTS.md).
3. **Rules for ABAP and AMDP code.** ABAPGuide's
   [ABAP development rules](https://github.com/serhatmercan/ABAPGuide/blob/master/docs/ABAP-Development-Rules.md),
   one line per rule in
   [ai/AGENTS.md of ABAPGuide](https://github.com/serhatmercan/ABAPGuide/blob/master/ai/AGENTS.md).
   Each guide's README says how to put its file into your project.
4. **Cookbook conventions.** [CLAUDE.md](CLAUDE.md) in this repository holds them: object names
   per ABAPGuide Rule 2.6, the recipe header format, the `Type`, `Context` and lifecycle labels,
   and the meaning of the `Activation` line.
5. **Point the assistant to a recipe by path** ("adapt `Util/Sum.abap`, follow CDS Rule 7.1").
   Have it read the recipe's `Activation` line and any `VERSION-DEPENDENT` section first: a
   recipe is a pattern to adapt, not code to paste.
6. **With Context7:** the cookbook is indexed as `/serhatmercan/cds-cookbook`.

`ai/AGENTS.md` is generated by `tools/build_agents_map.py` from the tables
[Pattern Categories](#pattern-categories) and [Repository Map](#repository-map). After a change
to either table, regenerate it; `python tools/build_agents_map.py --check` must pass.

[context7.json](context7.json) describes the recipe folders and these conventions for Context7.

## Pattern Categories

Organised by **mechanism**, which is usually how you search:

| Mechanism | Where to look |
|---|---|
| Associations, filtered paths (`[1: … ]`), joins | `Standard/**`, `Custom/SD`, `Util/LeftOuterJoin.abap` |
| Aggregation & grouping | `Util/Max.abap`, `Util/Min.abap`, `Util/Sum.abap`, `Standard/PM`, `Standard/MM` |
| Parameters (`$parameters`) | `Util/Parameters.abap`, `Custom/ValueHelp/ZSM_I_UserStatusVH.abap`, `AMDP/Function.abap` |
| Session variables, client handling | `Standard/**` (`$session.system_language`), `AMDP/**` (client parameter) |
| Extensions & appends | `Extension/**` |
| Virtual elements & SADL exits | `Extension/PM/C_ObjPgMaintOrderAndOperation.abap`, `Extension/PM/C_RSHMaintSchedSmltdOp.abap`, `Util/Class.abap` |
| Value helps | `Custom/ValueHelp/**`, `Util/ValueHelp.abap`, `Standard/ValueHelp.txt` |
| Table functions & AMDP | `AMDP/Function.abap` (contracts), `AMDP/Class.abap` (SQLScript) |
| Custom entity + query provider | `Custom/Implementation/**` |

## Repository Map

| Path | Contents |
|---|---|
| `Standard/<MODULE>/` | **User-authored reference notes on SAP standard CDS artifacts; not SAP source.** See `Standard/README.md` |
| `Standard/ValueHelp.txt` | DDIC key field → CDS value-help entity index |
| `Custom/SD/` | Order → delivery → invoice chain (genericised) |
| `Custom/ValueHelp/` | Custom value helps + a consumption-annotation snippet |
| `Custom/Implementation/` | Custom entity and its query-provider class |
| `Custom/BASIS/` | User master reporting view (privacy boundary documented) |
| `Extension/<MODULE>/` | CDS view extensions; two files pair an extension with its exit class |
| `AMDP/` | `Function.abap` = table-function contracts, `Class.abap` = SQLScript implementations |
| `Util/` | Reusable building blocks |
| `Util/List.abap` | Loose ABAP SQL snippet |

Every activatable recipe (44 files) carries `Type`, `Context`, `Lifecycle` and `Activation`
lines in its header. `Standard/` notes take `Type`, `Context` and lifecycle from the folder
README and have no `Activation` line.
In 30 files (recipes and `Standard/` notes), a `CDSGuide` header line names the CDSGuide rule
and chapter the file applies, such as `CDS Rule 4.5; 03-Data-Modeling/Path-Expression.md`.

## Find a Pattern

- **By module** — `Standard/<MODULE>` or `Extension/<MODULE>`.
- **By CDS entity name** — repo search or `grep` for the name; files are named after the artifact.
- **By field or association** — search the SAP field (`SalesOrganization`) or association
  (`_SalesDocumentItem`); names recur across files.
- **By business term** — `Delivery`, `Invoice`, `Nomination`, `Inspection`, `Maintenance`.
- **By mechanism** — see the table above; or grep an annotation (`@Semantics.quantity`,
  `virtualElementCalculatedBy`, `additionalBinding`, `STRING_AGG`, `APPLY_FILTER`).
- **For a value help** — start at [`Standard/ValueHelp.txt`](Standard/ValueHelp.txt).

Files use the `.abap` extension whatever they contain (CDS DDL, AMDP, ABAP, notes) so syntax
highlighting stays consistent. CDS DDL files use `//` comments; genuine ABAP files use `"`.

## Compatibility / Lifecycle

- Examples span several on-premise S/4HANA / ABAP generations. Classic `define view` and classic
  `extend view` appends are kept on purpose alongside `define view entity`.
- The existence and release status of SAP standard objects **varies by release, Support Package
  and installed industry solution**. An `I_`, `C_`, `R_` or `P_` name alone is not a promise that
  the artifact is a released API in your system — `P_` and `R_` are private / restricted-use
  layers, and files referencing them say so.
- Release-sensitive features are flagged in the file that uses them (view entities, table
  functions, recursive CTEs, virtual elements, extension mechanisms, client-handling annotations).
- **No ABAP Cloud compatibility is claimed.** These patterns use direct table access, classic
  views, classic appends and function-module calls.
- Always validate against your target system before reuse.

### Tested on

Activation was tested in **Standard ABAP (SAP_BASIS 758 SP03)** on 2026-12-10; `Util/Sum.abap`
was activated again on 2026-12-23 after a change. Each recipe header carries its own `Activation`
line with the result and its date.

| Result | Recipes |
|---|---|
| Activated | 32, five of them with stand-ins for objects the recipe assumes but does not contain |
| Not activated | 12 |

Reasons for the 12:

- **Needs `ZZ_*` appends on SAP tables** — 7 (`Custom/SD` order, delivery and invoice,
  `Util/Class.abap`, and the extensions of `I_NominationLineItem`, `C_RSHMaintSchedSmltdOp` and
  `R_MaintenanceItemTP`).
- **Field or element missing in the test system** — 3 (`Util/Min.abap` and the extensions of
  `C_SupplierInvoiceList` and `I_LocationAnalysisCube`).
- **Table types not part of the recipe** — 1 (`Custom/Implementation/Class.abap`).
- **Element names already added by another extension in the test system** — 1 (the extension of
  `P_SOTFIELDCATALOG_SALES`).

Not counted: the `Standard/` notes, which are not activatable DDL, the templates, and the two
snippets `Custom/ValueHelp/ValueHelp-Consumption.abap` and `Util/List.abap`.

### Labels and markings

Every recipe header names one of five lifecycle labels, shared with ABAPGuide and CDSGuide:

- `CURRENT / RECOMMENDED` — the way to build it today.
- `CLASSIC BUT STILL RELEVANT` — classic syntax still found in on-premise systems; every classic
  `define view` and `extend view` recipe carries it.
- `LEGACY / HISTORICAL REFERENCE` — kept to read old code, not for new work.
- `ABAP CLOUD / MODERN CONTEXT` — belongs to the ABAP Cloud development model.
- `VERSION-DEPENDENT` — depends on the release; a `VERSION-DEPENDENT: <feature>` header section
  says what to check. `P_` and `R_` artifacts always carry one.

Values that belong to one installation are marked:

- Organisational and Customizing values stay in place as literals, marked `// configuration`
  (`-- configuration` in SQLScript); replace them with your own. A parameter is used only where
  the recipe already has one.
- SAP domain-value literals stay literals and are named as SAP standard values in a comment.
- Custom append fields on SAP tables appear under neutral `ZZ_*` names.

Object names follow
[ABAPGuide Rule 2.6](https://github.com/serhatmercan/ABAPGuide/blob/master/docs/ABAP-Development-Rules.md#26-name-development-objects-by-the-object-naming-table),
with `zsm` as the placeholder for your namespace: `ZSM_I_` views, `ZSM_CE_` custom entities,
`ZSM_XV_` view extensions, `ZSM_TF_` table functions and `ZSM_SQ_` SQL views of a classic
`define view` (at most 16 characters), upper case in CDS; ABAP-side names in lower case, such as
`zcl_zsm_` classes.

## Adaptation & Security Notes

- These are **patterns, not drop-in solutions**. Adapt names, scope and types to your model.
- **Organisational and Customizing values are intentionally genericised.** Where a filter is
  needed, the file shows where to add your own instead of shipping one installation's values.
- **Authorization is your design decision.** `@AccessControl.authorizationCheck: #NOT_REQUIRED`
  means no check is applied. `#CHECK` only takes effect when a DCL role exists — with no
  applicable role it protects nothing. This repository ships no DCL roles and does not invent any.
- **Dynamic SQL and dynamic filters need a trusted boundary.** The `APPLY_FILTER` recipe in
  `AMDP/Class.abap` documents this explicitly: the condition must be *generated* from structured,
  validated ABAP selection input — never a raw condition string from a consumer.
- **Do not project personal data just because the source has it.** The examples omit email,
  phone and identity fields. Tax numbers and partner addresses appear only in
  `Standard/SD/I_BillingDocument.abap` and `Standard/MD/A_BusinessPartner.abap`, and both notes
  say why they keep them.

## Contributing

Small, focused, reversible changes; [CLAUDE.md](CLAUDE.md) holds the full conventions.

1. One example (or one closely related group) per commit/PR. A rename follows its dependency
   chain in one commit and never changes element aliases.
2. Don't touch unrelated examples in the same change.
3. **Fix genuine technical defects in place; don't rewrite working code for style.** Note the trap
   in a comment, and preserve existing aliases, comments and field ordering otherwise.
4. Never leave knowingly broken syntax in place as "the example".
5. Start a new file from the folder's `Template.abap`: header with `Type`, `Context`,
   `Lifecycle`, the object key, `Module` and `Business Object`, wrapped at 79 columns. Add a row
   to [Pattern Categories](#pattern-categories) for a new pattern, and a
   `Standard/ValueHelp.txt` row for a new value help.
6. Use one of the five lifecycle labels and a `VERSION-DEPENDENT: <feature>` section for anything
   release-sensitive ([Labels and markings](#labels-and-markings)).
7. Record only what really happened in the `Activation` line: `Standard ABAP (SAP_BASIS <rel>),
   <date>`, the stand-ins used, or `not activated (<reason>)`. No system names.
8. No copied SAP source or documentation: `Standard/` holds notes on how an artifact was
   consumed, and organisational values stay as literals marked `// configuration`.
9. Reference snippets are welcome and don't need to be activatable — label them
   `reference snippet`.

## Related Guides

| Guide | Focus |
|---|---|
| [ABAPGuide](https://github.com/serhatmercan/ABAPGuide) | ABAP language and techniques, classic to modern |
| [CDSGuide](https://github.com/serhatmercan/CDSGuide) | ABAP CDS, structured route through both generations |
| **CDS-Cookbook** (this repository) | CDS and AMDP pattern library |
| [GWGuide](https://github.com/serhatmercan/GWGuide) | SAP Gateway: SEGW and OData V2 |
| [UIGuide](https://github.com/serhatmercan/UIGuide) | SAPUI5 and Fiori control and pattern reference |
| [JSGuide](https://github.com/serhatmercan/JSGuide) | JavaScript up to senior level: language, browser, Node.js, security, performance, testing |
| [PYGuide](https://github.com/serhatmercan/PYGuide) | Python reference with verified outputs |

## Author

**Serhat Mercan** — SAP BTP & AI Technical Lead | Generative AI for SAP | ABAP & SAP Fiori/UI5

- LinkedIn: [serhat-mercan](https://www.linkedin.com/in/serhat-mercan/)
- E-mail: serhatmercan94@gmail.com
- GitHub: [serhatmercan](https://github.com/serhatmercan)

## License

Released under the [MIT License](LICENSE).

**Scope:** the MIT licence covers this repository's own examples, notes and documentation. It
grants no rights over SAP-owned names, APIs, artifacts, data models or other intellectual property
referenced by the examples — those remain SAP's, and being visible in an SAP system does not make
them redistributable.

**Trademarks:** SAP, ABAP and other SAP products and services mentioned here are trademarks or
registered trademarks of SAP SE or its affiliates in Germany and other countries. This is an
independent project, not affiliated with or endorsed by SAP.

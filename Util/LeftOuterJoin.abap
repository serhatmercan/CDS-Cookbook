// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CURRENT / RECOMMENDED. A view entity, the default for new
//               CDS views.
// View        : ZSM_I_VehicleEnriched
//               (root view entity with multiple LEFT OUTER JOINs)
// Module      : SD
// Business Object : Vehicle
// Activation  : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// CDSGuide    : CDS Rules 4.1, 4.9; 03-Data-Modeling/Join.md
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for a root view combining a header table with text,
//   custom, and document tables via LEFT OUTER JOIN.
//
// Join or association
//   Both joins are to-one for a vehicle: the text join binds the language
//   to $session.system_language, and ZSM_I_MaxValidity has one row per
//   plate. So no vehicle row repeats. The joins are paid on every read,
//   though. Keep them when every consumer reads the text and the dates.
//   When only some consumers do, expose associations instead (CDS Rule
//   4.1) and read the text through a language-filtered path (CDS Rule
//   4.9); CDSGuide 03-Data-Modeling/Association.md shows the form.
//
// Common Use Cases
//   - Enriching a key entity (vehicle) with description text and custom
//     master data without excluding rows that lack a match
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// vehicle master data and validity dates.
// Add a role and switch to #CHECK before productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Vehicle Information'

define root view entity ZSM_I_VehicleEnriched
  as select from    oigv

    left outer join oigvt
      on  oigvt.vehicle  = oigv.vehicle
      and oigvt.language = $session.system_language

    left outer join ZSM_I_MaxValidity as i0001
      on i0001.plate = oigv.vehicle

    // A vbrk join on vbeln = vehicle was removed: it projected nothing.

{
  key oigv.vehicle,

      oigvt.veh_text,
      // ZSM_I_MaxValidity exposes BeginDate / EndDate, not the table's
      // begda / endda; the aliases keep this view's element names.
      i0001.BeginDate as begda,
      i0001.EndDate   as endda
}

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
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for a root view combining a header table with text,
//   custom, and document tables via LEFT OUTER JOIN.
//
// Common Use Cases
//   - Enriching a key entity (vehicle) with description text and custom
//     master data without excluding rows that lack a match
// ============================================================================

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

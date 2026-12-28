// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CURRENT / RECOMMENDED. A view entity, the default for new
//               CDS views.
// View        : ZSM_I_VehicleSearchVH  (root view entity used as value help / search)
// Module      : SD
// Business Object : Vehicle
// Activation  : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for a searchable value-help view using @Search annotations
//   (fuzziness, ranking, default search elements) with a text join.
//
// Common Use Cases
//   - F4 value help for a vehicle field with fuzzy text search on the vehicle description
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// vehicle master data (OIGV/OIGVT).
// Add a role and switch to #CHECK before productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Vehicle No - Value Help'

@Search.searchable: true

define root view entity ZSM_I_VehicleSearchVH
  as select from    oigv

    left outer join oigvt
      on  oigvt.vehicle  = oigv.vehicle
      and oigvt.language = $session.system_language

{
      @ObjectModel.text.element: [ 'veh_text' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key oigv.vehicle,

      @Search.defaultSearchElement: true
      oigvt.veh_text
}

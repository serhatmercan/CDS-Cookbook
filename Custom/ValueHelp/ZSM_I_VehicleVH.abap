// ============================================================================
// Type       : complete CDS (view entity, value help)
// Context    : reusable pattern
// Lifecycle  : CURRENT / RECOMMENDED. A view entity, the default for new
//              CDS views.
// CDS        : ZSM_I_VehicleVH  (root value help view)
// Module      : MM (IS-OIL)
// Business Object : Vehicle
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Value help listing IS-OIL vehicle master records (OIGV) with vehicle
//   type and language-dependent vehicle text (OIGVT), searchable by vehicle
//   and vehicle type with high-ranking fuzzy search.
//
// Associations Used   (none - plain join in the FROM clause)
//
// Common Use Cases
//   - F4 value help for vehicle number fields (e.g. ZZ_VEHICLE_1 / ZZ_VEHICLE_2
//     in ZSM_I_SalesOrderItem)
//
// Related CDS
//   ZSM_I_SalesOrderItem
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// vehicle master data (OIGV/OIGVT). Add a role and switch to #CHECK before
// productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Vehicle Value Help'

@Search.searchable: true

define root view entity ZSM_I_VehicleVH
  as select from oigv

    inner join   oigvt
      on  oigvt.vehicle  = oigv.vehicle
      and oigvt.language = $session.system_language

{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key oigv.vehicle   as Vehicle,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH

      oigv.veh_type  as VehicleType,

      oigvt.veh_text as VehicleText
}

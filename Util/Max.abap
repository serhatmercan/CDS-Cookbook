// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CURRENT / RECOMMENDED. A view entity, the default for new
//               CDS views.
// View        : ZSM_I_MaxValidity  (root view entity with MAX aggregation)
// Module      : N/A
// Business Object : N/A
// Activation  : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
//               with stand-ins for objects not in this repository:
//               ZSM_T_VALIDITY
// CDSGuide    : CDS Rule 7.1; 07-Query-and-Reporting/Query.md
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for grouping by a key field and returning the MAX of
//   begin/end date columns.
//
// Common Use Cases
//   - Collapsing multiple date-range records per key down to the latest begin/end date
// ============================================================================

// No DCL role ships with this recipe; without one, #CHECK restricts nothing.
@AccessControl.authorizationCheck: #CHECK

@EndUserText.label: 'Maximum Begin / End Date in ZSM_T_VALIDITY'

@Metadata.ignorePropagatedAnnotations: true

define root view entity ZSM_I_MaxValidity
  as select from ZSM_T_VALIDITY

{
  key plate,

      max(begda) as BeginDate,
      max(endda) as EndDate
}

group by plate

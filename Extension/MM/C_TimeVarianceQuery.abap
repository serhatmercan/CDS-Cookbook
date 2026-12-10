// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_TimeVarianceQuery
//               (extend view ... with ZSM_XV_TimeVarianceQuery)
// Module      : MM
// Business Object : Purchasing Time Variance (Analytics Query)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds Product External ID as a local analytics dimension (rows axis,
//   displayed by key) to the Time Variance analytical query.
//
// Fields Added
//   ZZProductExternalID - C_TimeVarianceCube._Material.ProductExternalID, local analytics element
//
// Associations Used
//   _Material (existing, from C_TimeVarianceCube) -> Product master
//
// Common Use Cases
//   - Analytical query / OData analytics: break down time variance by product
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_TVQ'

@EndUserText.label: 'C_TimeVarianceQuery Extend View'

extend view C_TimeVarianceQuery with ZSM_XV_TimeVarianceQuery

{
  @AnalyticsDetails.internalName: #LOCAL
  @AnalyticsDetails.query: { axis: #ROWS, display: #KEY }
  @EndUserText.label: 'Product External ID'
  C_TimeVarianceCube._Material.ProductExternalID as ZZProductExternalID
}

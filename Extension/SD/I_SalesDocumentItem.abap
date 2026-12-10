// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : I_SalesDocumentItem
//               (extend view ... with ZSM_XV_SalesDocumentItem)
// Module      : SD
// Business Object : Sales Document Item
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds Valuation Type to the Sales Document Item view, read directly from
//   the underlying VBAP table.
//
// Fields Added
//   ValuationType - vbap.bwtar
//
// Common Use Cases
//   - Sales order item list/reporting: batch/valuation-managed material context
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_SDI'

@EndUserText.label: 'I_SalesDocumentItem Extend View'

extend view I_SalesDocumentItem with ZSM_XV_SalesDocumentItem

{
  vbap.bwtar as ValuationType
}

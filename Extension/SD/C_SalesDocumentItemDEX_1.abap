// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_SalesDocumentItemDEX_1
//               (extend view ... with ZSM_XV_SalesDocumentItemDEX)
// Module      : SD
// Business Object : Sales Document Item (Data Extraction)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds price list type (header) and valuation type (item) to the Sales
//   Document Item extraction view.
//
// Fields Added
//   PriceListType - SalesDocument.PriceListType
//   ValuationType - SalesDocumentItem.ValuationType
//
// Common Use Cases
//   - Sales document data extraction / reporting (CDS extraction for BW/analytics)
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_SDIDEX'

@EndUserText.label: 'C_SalesDocumentItemDEX_1 Extend View'

extend view C_SalesDocumentItemDEX_1 with ZSM_XV_SalesDocumentItemDEX

{
  SalesDocument.PriceListType,
  SalesDocumentItem.ValuationType
}

// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_PurOrdItemEnh  (extend view ... with ZSM_XV_PurOrdItemEnh)
// Module      : MM
// Business Object : Purchase Order Item
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
//              with stand-ins for objects not in this repository:
//              ZSM_I_RFQItem
// ----------------------------------------------------------------------------
// Description
//   Adds the originating Request for Quotation (RFQ) number to the standard
//   Purchase Order Item view, sourced from a custom Z-table.
//
// Fields Added
//   zz_rfq_number   - RequestForQuotation (via _v24)
//
// Associations Used
//   _v24 -> ZSM_I_RFQItem   on ebeln = Purchaseorder, ebelp = PurchaseOrderItem
//
// Common Use Cases
//   - Purchase order item list / OVP: show which RFQ a PO item originated from
//
// Notes
//   - Exposed via UI.lineItem (semantic object ZSM_SO_RFQ) for Fiori list use
//
// Related CDS
//   I_PurchaseOrderItem, I_SupplierQuotation, C_TimeVarianceQuery
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_CPOITM'

@EndUserText.label: 'C_PurOrdItemEnh Extend View'

extend view C_PurOrdItemEnh with ZSM_XV_PurOrdItemEnh

  association [0..1] to ZSM_I_RFQItem as _v24
    on  _v24.ebeln = $projection.Purchaseorder
    and _v24.ebelp = $projection.PurchaseOrderItem

{
  @Consumption.semanticObject: 'ZSM_SO_RFQ'
  @UI.fieldGroup: [ { qualifier: 'ItemDetails', position: 14 } ]
  @UI.lineItem: [ { qualifier: 'PurchItem', position: 109, importance: #HIGH } ]

  _v24.RequestForQuotation as zz_rfq_number
}

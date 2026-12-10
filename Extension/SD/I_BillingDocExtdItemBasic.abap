// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : I_BillingDocExtdItemBasic
//               (extend view ... with ZSM_XV_BillingDocExtdItemBasic)
// Module      : SD
// Business Object : Billing Document Item (Extended Basic)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds requested delivery date and shipping type from the related Sales
//   Document, plus valuation type and statistics date read directly from the
//   underlying VBRP table.
//
// Fields Added
//   RequestedDeliveryDate - _SalesDocument.RequestedDeliveryDate
//   ShippingType          - _SalesDocument.ShippingType
//   ValuationType         - vbrp.bwtar
//   StatisticDate         - vbrp.stadat
//
// Associations Used
//   _SalesDocument (existing, standard)
//
// Common Use Cases
//   - Billing document item list/reporting: shipping/valuation context per item
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_BDEIB'

@EndUserText.label: 'I_BillingDocExtdItemBasic Extend View'

extend view I_BillingDocExtdItemBasic with ZSM_XV_BillingDocExtdItemBasic

{
  _SalesDocument.RequestedDeliveryDate,
  _SalesDocument.ShippingType,
  vbrp.bwtar                            as ValuationType,
  vbrp.stadat                           as StatisticDate
}

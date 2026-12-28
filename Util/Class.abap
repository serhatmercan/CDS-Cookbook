// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CLASSIC BUT STILL RELEVANT. Virtual elements in the older
//               SADL style, in a view entity that is not a projection view.
//               New work declares them with virtual in a projection view.
// View        : ZSM_I_SalesOrderItemTotals  (root view entity with ABAP-class-calculated virtual elements)
// Module      : SD
// Business Object : Sales Order
// Activation  : not activated (needs ZZ_* appends on SAP tables)
// CDSGuide    : CDS Rule 11.5; 10-Examples/Class.md
// ----------------------------------------------------------------------------
// Description
//   Joins sales order to delivery and exposes several virtual elements whose
//   values are calculated at runtime by an ABAP class (ObjectModel.virtualElementCalculatedBy).
//
// Common Use Cases
//   - Pattern for delegating field calculation to ABAP (zcl_zsm_total_order)
//     instead of SQL, via @ObjectModel.virtualElement
//
// Notes
//   - Virtual elements are declared with dummy CAST literals (0, '00000000'); actual values are supplied by the referenced ABAP class at read time
//   - @Semantics unit/currency annotations must reference an element of THIS
//     projection. The unit and currency elements are projected alongside the
//     virtual elements for exactly that reason.
//   - Virtual elements are calculated per result page in ABAP, so the class
//     must stay cheap and must not be filterable unless a filter exit is
//     provided as well (see Extension/PM for that pattern).
//
// Dependencies
//   ZSM_I_SalesOrderItem, ZSM_I_DeliveryItem (Custom/SD), zcl_zsm_total_order
//   (not in this repo)
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// sales order and delivery data.
// Add a role and switch to #CHECK before productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Order Detail'

@Metadata.ignorePropagatedAnnotations: true

define root view entity ZSM_I_SalesOrderItemTotals
  as select from ZSM_I_SalesOrderItem as Ord

  association [0..1] to ZSM_I_DeliveryItem as _Dlv
    on  _Dlv.vgbel_vl = $projection.vbeln_va
    and _Dlv.vgpos_vl = $projection.posnr_va

{
  key Ord.vbeln_va,
  key Ord.posnr_va,

      _Dlv.vbeln_vl,
      _Dlv.posnr_vl,
      _Dlv.vgbel_vl,
      _Dlv.vgpos_vl,

      // A @Semantics unit/currency annotation must name an element that this
      // view actually exposes. Both reference elements are therefore projected
      // here - annotating against an element of the underlying view that is not
      // in this projection does not activate.
      _Dlv.vrkme_vl,
      Ord.waerk_va,

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_TOTAL_ORDER'
      @Semantics.quantity.unitOfMeasure: 'VRKME_VL'
      cast(0 as abap.quan(13,3))    as total_delivered_qty,

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_TOTAL_ORDER'
      @Semantics.amount.currencyCode: 'WAERK_VA'
      cast(0 as abap.curr(15,2))    as total_invoiced_amount,

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_TOTAL_ORDER'
      cast('00000000' as abap.dats) as first_shipment_date,

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_TOTAL_ORDER'
      cast('00000000' as abap.dats) as last_shipment_date,

      // Placeholder literals must match the element type: cast a character
      // literal to a character type, not a numeric 0.
      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_TOTAL_ORDER'
      cast('' as abap.char(20))     as external_reference
}

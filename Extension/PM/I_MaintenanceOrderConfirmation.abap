// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : I_MaintenanceOrderConfirmation
//               (extend view ... with ZSM_XV_MaintOrderConfirmation)
// Module      : PM
// Business Object : Maintenance Order Confirmation
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds work center and order master data fields to the Maintenance Order
//   Confirmation view via existing associations.
//
// Fields Added
//   WorkCenter               - _ActualWorkCenter.WorkCenter
//   MaintenanceActivityType  - _MaintenanceOrder.MaintenanceActivityType
//   MaintPriority             - _MaintenanceOrder.MaintPriority
//   MainWorkCenter            - _MaintenanceOrder.MainWorkCenter
//   MaintenanceOrderType      - _MaintenanceOrderOperation._MaintenanceOrder.MaintenanceOrderType
//
// Associations Used
//   _ActualWorkCenter, _MaintenanceOrder, _MaintenanceOrderOperation (existing, standard)
//
// Common Use Cases
//   - Confirmation list/reporting: show order type, priority and work center
//     without extra navigation
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_MOC'

@EndUserText.label: 'I_MaintenanceOrderConfirmation Extend View'

extend view I_MaintenanceOrderConfirmation with ZSM_XV_MaintOrderConfirmation

{
  _ActualWorkCenter.WorkCenter,

  _MaintenanceOrder.MaintenanceActivityType,
  _MaintenanceOrder.MaintPriority,
  _MaintenanceOrder.MainWorkCenter,

  _MaintenanceOrderOperation._MaintenanceOrder.MaintenanceOrderType
}

// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_MaintOrdConfirmationDEX
//               (extend view ... with ZSM_XV_MaintOrdConfDEX)
// Module      : PM
// Business Object : Maintenance Order Confirmation (Data Extraction)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds order/operation master data fields to the Maintenance Order
//   Confirmation extraction view, sourced from I_MaintenanceOrderConfirmation.
//
// Fields Added
//   MaintenanceActivityType    - I_MaintenanceOrderConfirmation.MaintenanceActivityType
//   MaintenanceOrderType       - I_MaintenanceOrderConfirmation.MaintenanceOrderType
//   MaintPriority               - I_MaintenanceOrderConfirmation.MaintPriority
//   OperationConfirmedStartDate - I_MaintenanceOrderConfirmation.OperationConfirmedStartDate
//   Plant                       - I_MaintenanceOrderConfirmation.Plant
//   WorkCenter                  - I_MaintenanceOrderConfirmation.WorkCenter
//
// Related
//   Extension/PM/I_MaintenanceOrderConfirmation.abap - adds
//   MaintenanceActivityType, MaintenanceOrderType, MaintPriority and
//   WorkCenter to the base view; activate it first
//
// Common Use Cases
//   - Data extraction / reporting on maintenance order confirmations
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_MOCDEX'

@EndUserText.label: 'C_MaintOrdConfirmationDEX Extend View'

extend view C_MaintOrdConfirmationDEX with ZSM_XV_MaintOrdConfDEX

{
  I_MaintenanceOrderConfirmation.MaintenanceActivityType,
  I_MaintenanceOrderConfirmation.MaintenanceOrderType,
  I_MaintenanceOrderConfirmation.MaintPriority,
  I_MaintenanceOrderConfirmation.OperationConfirmedStartDate,
  I_MaintenanceOrderConfirmation.Plant,
  I_MaintenanceOrderConfirmation.WorkCenter
}

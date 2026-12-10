// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_MaintNotificationTP
//               (extend view ... with ZSM_XV_MaintNotificationTP)
// Module      : PM
// Business Object : Maintenance Notification (Transactional Projection)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// ----------------------------------------------------------------------------
// Description
//   Adds Maintenance Activity Type to the Maintenance Notification
//   transactional projection view.
//
// Fields Added
//   MaintenanceActivityType - _MaintNotificationTP.MaintenanceActivityType
//
// Common Use Cases
//   - Maintenance Notification app: display/filter by activity type
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_MN_TP'

@EndUserText.label: 'C_MaintNotificationTP Extend View'

extend view C_MaintNotificationTP with ZSM_XV_MaintNotificationTP

{
  _MaintNotificationTP.MaintenanceActivityType
}

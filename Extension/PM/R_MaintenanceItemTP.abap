// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : R_MaintenanceItemTP
//               (extend view ... with ZSM_XV_MaintenanceItemTP)
// Module      : PM
// Business Object : Maintenance Item (Transactional Projection)
// Activation : not activated (needs ZZ_* appends on SAP tables)
// ----------------------------------------------------------------------------
// Description
//   Adds a custom Z field to the Maintenance Item transactional projection
//   view, sourced from I_MaintenanceItem.
//
// Fields Added
//   ZZVALUE - I_MaintenanceItem.ZZVALUE
//
// Common Use Cases
//   - Maintenance Item app: expose custom attribute alongside standard fields
//
// VERSION-DEPENDENT: restricted-use VDM layer
//   R_* views are restricted-use views. Verify the release and extensibility
//   status of the target in your system before relying on it.
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_MI_TP'

@EndUserText.label: 'R_MaintenanceItemTP Extend View'

extend view R_MaintenanceItemTP with ZSM_XV_MaintenanceItemTP

{
  I_MaintenanceItem.ZZVALUE
}

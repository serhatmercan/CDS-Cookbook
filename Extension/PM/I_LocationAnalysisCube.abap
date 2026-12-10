// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : I_LocationAnalysisCube
//               (extend view ... with ZSM_XV_LocationAnalysisCube)
// Module      : PM
// Business Object : Location Analysis (Analytical Cube)
// Activation : not activated (I_MaintNotificationTechObj has no
//              MaintNotifDowntimeDuration element in the test system)
// ----------------------------------------------------------------------------
// Description
//   Adds a broad set of Maintenance Notification attributes to the Location
//   Analysis cube, sourced from I_MaintNotificationTechObj, for notification
//   related analytics at the technical object/location level.
//
// Fields Added
//   IsCompleted, LastChangeTime, MaintenanceActivityType, MaintenanceItem,
//   MaintenancePlan, MaintNotifDowntimeDuration, MaintNotificationCatalog,
//   MaintNotificationCode, MaintNotificationCodeGroup,
//   MaintObjectLocAcctAssgmtNmbr, MaintenanceOrder, MaintenanceWorkCenterPlant,
//   NotificationReferenceTime, TechnicalObject, WorkCenterInternalID
//   (all via I_MaintNotificationTechObj)
//
// VERSION-DEPENDENT: element name of the downtime duration
//   In SAP_BASIS 758 the base view names this element
//   MaintObjectDowntimeDuration; MaintNotifDowntimeDuration did not
//   activate there.
//
// Common Use Cases
//   - Location/technical-object analytics: notification volume, downtime,
//     completion status by location
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_LAC'

@EndUserText.label: 'I_LocationAnalysisCube Extend View'

extend view I_LocationAnalysisCube with ZSM_XV_LocationAnalysisCube

{
  I_MaintNotificationTechObj.IsCompleted,
  I_MaintNotificationTechObj.LastChangeTime,
  I_MaintNotificationTechObj.MaintenanceActivityType,
  I_MaintNotificationTechObj.MaintenanceItem,
  I_MaintNotificationTechObj.MaintenancePlan,
  I_MaintNotificationTechObj.MaintNotifDowntimeDuration,
  I_MaintNotificationTechObj.MaintNotificationCatalog,
  I_MaintNotificationTechObj.MaintNotificationCode,
  I_MaintNotificationTechObj.MaintNotificationCodeGroup,
  I_MaintNotificationTechObj.MaintObjectLocAcctAssgmtNmbr,
  I_MaintNotificationTechObj.MaintenanceOrder,
  I_MaintNotificationTechObj.MaintenanceWorkCenterPlant,
  I_MaintNotificationTechObj.NotificationReferenceTime,
  I_MaintNotificationTechObj.TechnicalObject,
  I_MaintNotificationTechObj.WorkCenterInternalID
}

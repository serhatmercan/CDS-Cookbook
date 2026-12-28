// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : genericised enterprise pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_TechObjFlatVH  (extend view ... with ZSM_XV_TechObjFlatVH)
// Module      : PM
// Business Object : Technical Object (Value Help)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
//              with stand-ins for objects not in this repository:
//              ZSM_I_UserTechObjAssgmt, ZSM_I_SuperiorTechObject
// CDSGuide   : CDS Rule 4.5; 03-Data-Modeling/Path-Expression.md
// ----------------------------------------------------------------------------
// Description
//   Enriches the flat Technical Object value help: it adds the plant that
//   ZSM_I_UserTechObjAssgmt assigns to the current user as a hidden field,
//   and exposes a superior technical object as a searchable char40 field
//   with its own value help.
//
// SECURITY BOUNDARY
//   This extension restricts nothing. The hidden plant field is only a
//   value that a consumer could filter on; no row is removed. An
//   assignment view such as ZSM_I_UserTechObjAssgmt is not authorization:
//   restrict access with a DCL role on an authorization object.
//
// Fields Added
//   werks (hidden)             - I0001.werks, plant assigned to the user
//   SuperiorTechnicalObject2   - cast(I0002.TechnicalObject as char40), searchable, own F4 help
//   I0002                      - included association (all fields of ZSM_I_SuperiorTechObject)
//
// Associations Used
//   I0001 -> ZSM_I_UserTechObjAssgmt   on bname = $session.user and (TopTplnr = SuperiorTechnicalObject
//                            or (TopTplnr = TechnicalObject and SuperiorTechnicalObject = ''))
//   I0002 -> ZSM_I_SuperiorTechObject   on TechnicalObject = SuperiorTechnicalObject
//
// Common Use Cases
//   - F4 value help for Technical Object fields that shows the plant a
//     custom assignment view gives the user, next to the superior object
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_TOF_VH'

@EndUserText.label: 'C_TechObjFlatVH Extend View'

extend view C_TechObjFlatVH with ZSM_XV_TechObjFlatVH

  // An extend view may not read a field through a to-many association: it
  // would change the row count of the base view. The user / top object pair
  // must therefore be unique in ZSM_I_UserTechObjAssgmt.
  association [0..1] to ZSM_I_UserTechObjAssgmt as I0001
    on  I0001.bname = $session.user
    and (   I0001.TopTplnr = $projection.SuperiorTechnicalObject
         or (I0001.TopTplnr = $projection.TechnicalObject and $projection.SuperiorTechnicalObject = ''))

  association [0..1] to ZSM_I_SuperiorTechObject as I0002
    on I0002.TechnicalObject = $projection.SuperiorTechnicalObject

{
  @UI.hidden: true
  I0001.werks,

  @Consumption.valueHelpDefinition: [ { entity: { name: 'C_TechObjFlatVH', element: 'TechnicalObject' },
                                        additionalBinding: [ { element: 'TechObjIsEquipOrFuncnlLoc',
                                                               localConstant: 'EAMS_FL',
                                                               usage: #FILTER } ] } ]
  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 0.8
  @Search.ranking: #MEDIUM
  cast(I0002.TechnicalObject as char40) as SuperiorTechnicalObject2,

  I0002
}

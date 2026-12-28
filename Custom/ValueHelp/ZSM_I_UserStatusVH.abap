// ============================================================================
// Type       : complete CDS (view entity, value help)
// Context    : reusable pattern
// Lifecycle  : CURRENT / RECOMMENDED. A view entity, the default for new
//              CDS views.
// CDS        : ZSM_I_UserStatusVH  (value help view)
// Module      : PM
// Business Object : User Status
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// CDSGuide   : CDS Rule 6.1; 05-Filtering-and-Parameters/Parameters.md
// ----------------------------------------------------------------------------
// Description
//   Value help built on standard I_UserStatusText, filtered to the current
//   session language and to the status profile passed as a parameter.
//
// Associations Used   (none used beyond passthrough of _Language/_StatusProfile/_UserStatus)
//
// Common Use Cases
//   - F4 value help for user status fields, scoped to one status profile
// ============================================================================

// Access control: none. The view reads only user status texts of a status
// profile, Customizing that every user may see.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'User Status Value Help'

@Search.searchable: true

define view entity ZSM_I_UserStatusVH
  with parameters
    // Status profile is configuration - pass it in instead of hard-coding one.
    p_status_profile : j_stsma

  as select from I_UserStatusText

{
      // @Search.searchable needs at least one default search element; the
      // syntax check reports an error without one.
      @Search.defaultSearchElement: true
  key UserStatus,
  key StatusProfile,
  key Language,

      @Search.defaultSearchElement: true
      UserStatusName,
      UserStatusShortName,

      /* Associations */
      _Language,
      _StatusProfile,
      _UserStatus
}

where Language      = $session.system_language
  and StatusProfile = $parameters.p_status_profile

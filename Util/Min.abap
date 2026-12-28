// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CURRENT / RECOMMENDED. A view entity, the default for new
//               CDS views.
// View        : ZSM_I_MinLicenseDate
//               (root view entity with MIN + CASE aggregation)
// Module      : SD
// Business Object : Billing Item
// Activation  : not activated (the test system lacks the IS-OIL billing fields
//               on VBRP)
// CDSGuide    : CDS Rules 5.3, 7.1; 07-Query-and-Reporting/Query.md
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for a conditional MIN aggregation (MIN of a value only
//   when a CASE condition matches) joined and grouped by document.
//
// Common Use Cases
//   - Picking the minimum value of a field only for rows matching a specific sub-type (the license type is a parameter)
//
// Notes
//   - Illustrates a conditional MIN() aggregation combined with a WHERE/GROUP BY
//     on the root alias (vbrp)
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// billing items and licence data.
// Add a role and switch to #CHECK before productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Minimum'

define root view entity ZSM_I_MinLicenseDate
  with parameters
    // License type is configuration - pass it in.
    p_license_type : oih_lictp

  as select from vbrp

    inner join   oihl
      on  oihl.licin = vbrp.oih_licin
      and oihl.lictp = vbrp.oih_lictp

{
  key vbrp.vbeln                                                as vbeln_vf,

      // else null: MIN skips null, so other licence types do not count.
      min(case when oihl.lictp = $parameters.p_license_type then vbrp.oidatto1 else null end) as earliest_valid_to_date
}

// The billing item table does not carry a release-independent "draft"
// indicator; an earlier revision filtered on one. Add your own exclusion
// (e.g. on the billing document status) if your release needs it.
group by vbrp.vbeln

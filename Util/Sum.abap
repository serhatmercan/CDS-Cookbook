// ============================================================================
// Type        : complete CDS (view entity)
// Context     : reusable pattern
// Lifecycle   : CURRENT / RECOMMENDED. A view entity, the default for new
//               CDS views.
// View        : ZSM_I_SumPricingElement
//               (root view entity, conditional SUM aggregation)
// Module      : SD
// Business Object : Billing Document
// Activation  : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-23
// CDSGuide    : CDS Rules 5.3, 7.1; 07-Query-and-Reporting/Query.md
// ----------------------------------------------------------------------------
// Description
//   Reusable pattern for conditional SUM aggregation over pricing elements
//   reached via association, filtering by condition type and inactive/statistics flags.
//
// Common Use Cases
//   - Summing net value and tax amount from billing item pricing conditions, with a sign flip for returns. MWST is the standard SAP tax condition type; the net-value condition types are parameters.
// ============================================================================

// Access control: none, and this recipe ships no DCL role. The view reads
// billing items and their pricing amounts.
// Add a role and switch to #CHECK before productive use.
@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Invoice List'

define root view entity ZSM_I_SumPricingElement
  with parameters
    // Condition types are configuration - pass them in rather than hard-coding
    // one installation's pricing procedure into a reusable pattern.
    p_net_cond_1 : kschl,
    p_net_cond_2 : kschl

  as select from I_BillingDocumentItem

{
  key BillingDocument                              as vbeln_vf,

      // The currency element must exist in this projection for the
      // @Semantics.amount.currencyCode annotations below to resolve. It is in
      // the GROUP BY, which is not the same thing.
      _BillingDocument.TransactionCurrency           as WAERK,

      min(BillingDocumentItem)                       as posnr_vf,

      @Semantics.amount.currencyCode: 'WAERK'
      // else null: SUM skips null, so a row outside the branches adds nothing.
      sum(
        case
          when (    _PricingElement.ConditionInactiveReason  is initial
                and _PricingElement.ConditionIsForStatistics is initial)
           // $parameters prefix was missing; ".p_net_cond_1" did not parse.
           // IN ( $parameters.a, $parameters.b ) does not parse here either
           // ("Unexpected word in"), so the two types are compared with OR.
           and (    _PricingElement.ConditionType = $parameters.p_net_cond_1
                 or _PricingElement.ConditionType = $parameters.p_net_cond_2 )
          then
            case
              when ReturnItemProcessingType = 'X' then _PricingElement.ConditionAmount * -1
              else _PricingElement.ConditionAmount
            end
          else null
          end)                 as net_value,

      @Semantics.amount.currencyCode: 'WAERK'
      // else null: SUM skips null, so a row outside the branches adds nothing.
      sum(
          case
            when _PricingElement.ConditionInactiveReason  is initial
             and _PricingElement.ConditionIsForStatistics is initial
             // configuration: MWST is the tax condition type of a standard
             // pricing procedure; use yours.
             and _PricingElement.ConditionType             = 'MWST'
            then
              case
                when ReturnItemProcessingType = 'X' then _PricingElement.ConditionAmount * -1
                else _PricingElement.ConditionAmount
              end
            else null
            end
          )                    as tax_amount
}

where _BillingDocument.BillingDocumentIsCancelled is initial
  and _BillingDocument.CancelledBillingDocument   is initial

group by BillingDocument,
         _BillingDocument.TransactionCurrency

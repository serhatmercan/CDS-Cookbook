CDS         :   P_ABOPStaticWhereConditionSls
Description :   ATP BOP Field Catalog for Sales Document Schedule Line

Module           :   SD (aATP - advanced Available-to-Promise / Backorder Processing)
Business Object  :   ATP Backorder Processing Static Where Condition

Using       :   inner join P_ABOPStaticWhereConditionSls as Static on Static.ATPRelevantDocument        = I_SalesDocumentScheduleLine.SalesDocument
                                                                  and Static.ATPRelevantDocumentItem    = I_SalesDocumentScheduleLine.SalesDocumentItem
                                                                  and Static.ATPRelevantDocScheduleLine = I_SalesDocumentScheduleLine.ScheduleLine

Fields      :

Associations Used:

Where       :

Group By    :

Common Use Cases :   - Join helper to restrict a sales schedule-line based query to items relevant for a Backorder Processing (BOP) run

Related CDS      :   I_SalesDocumentScheduleLine

Notes            :   - No additional fields are exposed by this view in this reference; it is used purely
                   as an inner join filter to restrict a schedule-line query to ATP/BOP-relevant rows
Type             :   reference snippet
Context          :   SAP standard reference
Lifecycle        :   VERSION-DEPENDENT. A P_ view: private VDM layer, not a
                     released reuse API.
VERSION-DEPENDENT: private VDM layer
                     P_* views belong to the private/internal VDM layer. They
                     are not released reuse APIs: SAP may change or remove
                     them. Treat this file as a record of what was used, and
                     prefer a released alternative if one exists.

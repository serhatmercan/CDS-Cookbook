CDS         :   I_NominationEvent
Description :   Nomination Events

Using       :   association [0..*] to I_NominationEvent as _NE on _NE.NominationDoc         = I_NominationLineItem.NominationDoc
                                                              and _NE.NominationDocItem     = I_NominationLineItem.NominationDocItem
                                                              and _NE.delind                = ''
                                                              and _NE.NominationEventType   in ( 'COD', 'ETA', 'NOR' )   // configuration

Fields      :   key _NE.NominationDoc,
                key _NE.NominationDocItem,
                key _NE.NominationEventType,

                    _NE.ActualStartDateFrom,
                    _NE.PlannedStartDateFrom,

                    max(_NE.NominationEventNumber) as LatestEventNumber

Where       :

Group By    :   _NE.NominationDoc,
                _NE.NominationDocItem,
                _NE.NominationEventType,
                _NE.ActualStartDateFrom,
                _NE.PlannedStartDateFrom

Module           :   OG (Oil & Gas - TSW / Nomination Management)
Business Object  :   Nomination Event
Common Use Cases :   - Retrieve nomination event dates for selected event types per nomination
                     line item
CDSGuide         :   CDS Rules 7.1, 7.3; 07-Query-and-Reporting/Query.md
Notes            :   - Filtered to three nomination event types. Event type codes such as
                     'COD' come from Customizing; their meaning depends on the system.
                     - A to-many association is filtered to the relevant event types. The
                     GROUP BY includes both start dates, so max() returns the highest event
                     number per event type and date combination, not per event type. Drop
                     the dates from the keys and the GROUP BY for one row per event type.
                     Do not filter the association on the aggregate it produces - that
                     would be circular.
Type             :   reference snippet (complete aggregation pattern)
Context          :   SAP standard reference

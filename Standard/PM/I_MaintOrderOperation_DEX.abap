CDS         :   I_MaintOrderOperation_DEX
Description :   Maintenance Order Operation Data

Using       :   as select from I_MaintOrderOperation_DEX as MOODEX // or MOODEX.MaintenanceOrder = I_MaintOrderTP.MaintenanceOrder

Fields      :   key MOODEX.MaintOrderRoutingNumber,
                key MOODEX.MaintenanceOrderRoutingNode,
                
                // else null: SUM skips null, so other units add nothing.
                sum( case when MOODEX.OperationPlannedWorkUnit = 'MIN' then MOODEX.OperationPlannedWork
                          when MOODEX.OperationPlannedWorkUnit = 'H'   then MOODEX.OperationPlannedWork * 60
                          else null end ) as OperationPlannedWork_MIN

Where       :   // Operation control key scope is configuration:
                //   MOODEX.OperationControlKey <> '...'

Group By    :   MOODEX.MaintOrderRoutingNumber,
                MOODEX.MaintenanceOrderRoutingNode

Module           :   PM
Business Object  :   Maintenance Order Operation
Common Use Cases :   - Maintenance order operation / planned work reporting, work unit normalization to minutes
Related CDS      :   I_MaintenanceOrderDEX, I_MaintTaskListOperation
CDSGuide         :   CDS Rules 5.3, 7.1; 07-Query-and-Reporting/Query.md

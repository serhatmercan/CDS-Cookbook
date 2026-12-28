CDS         :   I_MaintOrderActualCostDataCube
Description :   Maintenance Order Actual Cost Data - Cube

Using       :   left outer join I_MaintOrderActualCostDataCube as Cost on Cost.MaintenanceOrder = I_MaintOrderTP.MaintenanceOrder

Fields      :   key Cost.SourceLedger,
                key Cost.CompanyCode,
                key Cost.FiscalYear,
                key Cost.AccountingDocument,
                key Cost.LedgerGLLineItem,
                key Cost.Ledger,

                    @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
                    sum(Cost.AmountInCompanyCodeCurrency)                   as Expense,
                    Cost.CompanyCodeCurrency
Where       :

Group By    :   Cost.SourceLedger,
                Cost.CompanyCode,
                Cost.FiscalYear,
                Cost.AccountingDocument,
                Cost.LedgerGLLineItem,
                Cost.Ledger,
                Cost.CompanyCodeCurrency

Module           :   PM
Business Object  :   Maintenance Order Actual Costs
Common Use Cases :   - Maintenance order actual cost analysis, embedded analytics cost cube
Notes            :   - Analytical cube view. The GROUP BY includes the accounting document
                     and its line item, so each group is one line item: the sum does not
                     aggregate by ledger or company code. Drop document and item from the
                     keys and the GROUP BY to total per ledger and company code.
Related CDS      :   I_MaintenanceOrderDEX, I_MaintOrderPlannedCostDataCube

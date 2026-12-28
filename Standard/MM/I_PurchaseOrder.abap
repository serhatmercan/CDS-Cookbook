CDS         :   I_PurchaseOrder
Description :   Purchase Order

Using       :   as select from I_PurchaseOrder                  as PO       on PO.PurchaseOrder   = R_PurchasingDocumentItem.PurchasingDocument
                   association [0..*] to I_PurchaseOrderItem    as _POI     on _POI.PurchaseOrder = PO.PurchaseOrder

Fields      :   key _POI.PurchaseOrder,
                key _POI.PurchaseOrderItem,
                
                    PO.PurchasingGroup

Where       :

Group By    :

Module           :   MM
Business Object  :   Purchase Order Header
Associations Used:   _POI -> I_PurchaseOrderItem on PurchaseOrder; to-many (an order has many
                     items), so the _POI paths in Fields return one row per item
Common Use Cases :   - PO header attribute lookup (e.g. PurchasingGroup) for item-level reporting
Related CDS      :   I_PurchaseOrderItem, R_PurchasingDocumentItem
Lifecycle        :   VERSION-DEPENDENT. Uses R_PurchasingDocumentItem, a
                     restricted-use view.
VERSION-DEPENDENT: restricted-use VDM layer
                     R_* views are restricted-use views. Verify the release
                     and extensibility status of R_PurchasingDocumentItem in
                     your system before relying on it.

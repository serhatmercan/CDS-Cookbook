CDS         :   R_PurchasingDocumentItem
Description :   Purchasing Document Item

Using       :   as select from R_PurchasingDocumentItem as RDI // on RDI.PurchasingDocument = I_PurchaseOrder.PurchaseOrder

Fields      :   key RDI.PurchasingDocument,
                key RDI.PurchasingDocumentItem,

                    RDI.PurchaseOrderCategory,
                    RDI.PurchasingDocumentItemUniqueID
                    

Where       :

Group By    :

Module           :   MM
Business Object  :   Purchasing Document Item (generic)
Common Use Cases :   - Generic lookup of purchasing document category/unique ID across document types (PO, PReq, contract, ...)
Related CDS      :   I_PurchaseOrder, I_PurchaseOrderItem
Type             :   reference snippet
Context          :   SAP standard reference
Lifecycle        :   VERSION-DEPENDENT. An R_ view: restricted-use VDM layer.
VERSION-DEPENDENT: restricted-use VDM layer
                     R_* views are restricted-use views. Verify the release
                     and extensibility status of the target in your system
                     before relying on it.

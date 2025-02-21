@AbapCatalog.sqlViewAppendName: 'ZSM_V_EXT_CPOITM'
@EndUserText.label: 'C_PurOrdItemEnh Extend View'

extend view C_PurOrdItemEnh with ZSM_XV_PurOrdItemEnh
  association [0..1] to ZSM_I_RFQItem as _v24 on _v24.ebeln = $projection.Purchaseorder     
                                            and _v24.ebelp = $projection.PurchaseOrderItem

{   
    @Consumption.semanticObject: 'ZSM_SO_RFQ'
    @UI.fieldGroup:[{ 
        qualifier: 'ItemDetails', 
        position: 14
    }]
    @UI.lineItem: [{
        qualifier: 'PurchItem',
        position: 109,
        importance: #HIGH 
    }]
    
    _v24.RequestForQuotation as zz_rfq_number
}
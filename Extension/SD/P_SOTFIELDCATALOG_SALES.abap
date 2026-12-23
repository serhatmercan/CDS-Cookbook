// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : P_SOTFIELDCATALOG_SALES
//               (extend view ... with ZSM_XV_SOTFieldCatalogSales)
// Module      : SD
// Business Object : Sales Order Field Catalog (Sales Order Fiori app)
// Activation : not activated (another extension in the test system already
//              adds the same element names)
// CDSGuide   : CDS Rules 2.5, 9.4; 03-Data-Modeling/Extend.md
// ----------------------------------------------------------------------------
// Description
//   Adds a large set of Sales Document header and item fields (plus their
//   foreign-key/text associations) to the "Manage Sales Orders" field
//   catalog, so they become available as extra columns/filters in the app.
//
// Fields Added
//   CreatedByUser, OrderCreationDate, OrderCreationTime,
//   PurchaseOrderByCustomer, SDDocumentReason, SoldToParty,
//   DeliveryBlockReason, DistributionChannel, Division, SDDocumentType,
//   SalesGroup, SalesOffice, SalesOrganization, SDDocumentCategory,
//   ShippingType                                    - from _SalesDocument (+ FK associations)
//   CompletionRule, DeliveryDateQuantityIsFixed, DeliveryGroup,
//   FashionCancelDate, SalesDocumentRJCNReason,
//   Batch, CustomerGroup, DeliveryPriority, ItemCategory, Material,
//   MaterialGroup, MaterialSubstitutionReason, OriginallyRequestedMaterial,
//   Plant, ShippingPoint, StorageLocation           - from _SalesDocumentItem (+ FK associations)
//   ProductAvailabilityDate                          - PRODUCTAVAILABILITYDATE (product)
//
// Common Use Cases
//   - Manage Sales Orders (Fiori) field catalog: extra columns/filters for
//     list report and ALP variants
//
// VERSION-DEPENDENT: private VDM layer
//   P_* views belong to the private VDM layer. They are not released reuse
//   APIs: SAP may change or remove them. Verify the release and
//   extensibility status of the target in your system before relying on it.
// ============================================================================

// sqlViewAppendName has at most 16 characters; the previous name did not
// activate.
@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_SFC_SALES'

@EndUserText.label: 'P_SOTFIELDCATALOG_SALES Extend View'

extend view P_SOTFIELDCATALOG_SALES with ZSM_XV_SOTFieldCatalogSales

{
  // Sales Document Header
  _SalesDocument.CREATEDBYUSER                                              AS CreatedByUser,

  _SalesDocument.CREATIONDATE                                               AS OrderCreationDate,
  _SalesDocument.CREATIONTIME                                               AS OrderCreationTime,
  _SalesDocument.PURCHASEORDERBYCUSTOMER                                    AS PurchaseOrderByCustomer,
  _SalesDocument.SDDOCUMENTREASON                                           AS SDDocumentReason,
  _SalesDocument.SOLDTOPARTY                                                AS SoldToParty,

  // Sales Document Header - Foreign Key
  _SalesDocument._DELIVERYBLOCKREASON.DELIVERYBLOCKREASON                   AS DeliveryBlockReason,

  _SalesDocument._DISTRIBUTIONCHANNEL.DISTRIBUTIONCHANNEL                   AS DistributionChannel,
  _SalesDocument._ORGANIZATIONDIVISION.DIVISION                             AS Division,
  _SalesDocument._SALESDOCUMENTTYPE.SALESDOCUMENTTYPE                       AS SDDocumentType,
  _SalesDocument._SALESGROUP.SALESGROUP                                     AS SalesGroup,
  _SalesDocument._SALESOFFICE.SALESOFFICE                                   AS SalesOffice,
  _SalesDocument._SALESORGANIZATION.SALESORGANIZATION                       AS SalesOrganization,
  _SalesDocument._SDDOCUMENTCATEGORY.SDDOCUMENTCATEGORY                     AS SDDocumentCategory,
  _SalesDocument._SHIPPINGTYPE.SHIPPINGTYPE                                 AS ShippingType,

  // Sales Document Item
  _SalesDocumentItem.COMPLETIONRULE                                         AS CompletionRule,

  _SalesDocumentItem.DELIVERYDATEQUANTITYISFIXED                            AS DeliveryDateQuantityIsFixed,
  _SalesDocumentItem.DELIVERYGROUP                                          AS DeliveryGroup,
  _SalesDocumentItem.FASHIONCANCELDATE                                      AS FashionCancelDate,
  _SalesDocumentItem.SALESDOCUMENTRJCNREASON                                AS SalesDocumentRJCNReason,

  // Sales Document Item - Foreign Key
  _SalesDocumentItem._BATCH.BATCH                                           AS Batch,

  _SalesDocumentItem._CUSTOMERGROUP.CUSTOMERGROUP                           AS CustomerGroup,
  _SalesDocumentItem._DELIVERYPRIORITY.DELIVERYPRIORITY                     AS DeliveryPriority,
  _SalesDocumentItem._ITEMCATEGORY.SALESDOCUMENTITEMCATEGORY                AS ItemCategory,
  _SalesDocumentItem._MATERIAL.MATERIAL                                     AS Material,
  _SalesDocumentItem._MATERIALGROUP.MATERIALGROUP                           AS MaterialGroup,
  _SalesDocumentItem._MATERIALSUBSTITUTIONREASON.MATERIALSUBSTITUTIONREASON AS MaterialSubstitutionReason,
  _SalesDocumentItem._ORIGINALLYREQUESTEDMATERIAL.MATERIAL                  AS OriginallyRequestedMaterial,
  _SalesDocumentItem._PLANT.PLANT                                           AS Plant,
  _SalesDocumentItem._SHIPPINGPOINT.SHIPPINGPOINT                           AS ShippingPoint,
  _SalesDocumentItem._STORAGELOCATION.STORAGELOCATION                       AS StorageLocation,

  // Product
  PRODUCTAVAILABILITYDATE                                                   AS ProductAvailabilityDate
}

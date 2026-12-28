CDS         :   I_BillOfMaterialItemBasic
Description :   BOM Item Details

Using       :   as select distinct from I_BillOfMaterialItemBasic as BOMItem   

Fields      :   key BOMItem.BillOfMaterialCategory,
                key BOMItem.BillOfMaterial,
                key BOMItem.BillOfMaterialItemNodeNumber,
                key BOMItem.BOMItemInternalChangeCount,

                    BOMItem.BillOfMaterialComponent,

                    BOMItem._Product

Where       :   BOMItem.BillOfMaterialCategory = 'E'   // SAP domain value: equipment BOM

Group By    :   

Module           :   PP
Business Object  :   Bill of Material Item
Associations Used:   _Product
Common Use Cases :   - Component list of equipment BOMs
Notes            :   - Filtered to BillOfMaterialCategory 'E', the equipment BOM; the material
                     BOM is 'M'
Related CDS      :   I_BillOfMaterial, I_EquipmentBOMLink

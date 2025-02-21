@AbapCatalog.sqlViewAppendName: 'ZSM_V_EXT_NLI'
@EndUserText.label: 'I_NominationLineItem Extend View'

extend view I_NominationLineItem with ZSM_I_EXT_NLI
  association [0..1] to oijnomi as _Oijnomi on _Oijnomi.nomtk = $projection.nominationdoc 
                                           and _Oijnomi.nomit = $projection.nominationdocitem
{
  _Oijnomi.zz_allocation_qty,
  _Oijnomi.zz_discharge_qty
}

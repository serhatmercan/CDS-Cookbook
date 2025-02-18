@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_NOMLIEXT'
extend view I_NominationLineItem with ZSM_XV_NominationLineItem
  association [0..1] to oijnomi as _Oijnomi on _Oijnomi.nomtk = $projection.nominationdoc 
                                           and _Oijnomi.nomit = $projection.nominationdocitem
{
  _Oijnomi.zz_allocation_qty,
  _Oijnomi.zz_discharge_qty
}

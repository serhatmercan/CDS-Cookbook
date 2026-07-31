" ============================================================================
" Type        : ZSM_I_DeliveryItem  (root view entity)
" Module      : SD (with IS-OIL license fields)
" Business Object : Outbound Delivery
" ----------------------------------------------------------------------------
" Description
"   Delivery header + item (LIKP/LIPS) view, associated back to the
"   originating sales order (ZSM_I_SalesOrderItem) via VGBEL/VGPOS, with ship-to
"   customer name, storage location description, and IS-OIL license info.
"
" Associations Used
"   _Ord   -> ZSM_I_SalesOrderItem   on vbeln_va = vgbel_vl and posnr_va = vgpos_vl
"   _Kna1  -> kna1          on kunnr = kunwe (ship-to)
"   _T001l -> t001l         on werks/lgort (storage location text)
"   _Oihl  -> oihl          on licin = oih_licin_vl
"
" Common Use Cases
"   - Middle link in the Order -> Delivery -> Invoice reporting chain
"
" Related CDS
"   ZSM_I_SalesOrderItem, ZSM_I_BillingDocumentItem
" ============================================================================

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Delivery Information'

define root view entity ZSM_I_DeliveryItem
  as select from likp

    inner join   lips on lips.vbeln = likp.vbeln

  association [0..1] to ZSM_I_SalesOrderItem as _Ord
    on  _Ord.vbeln_va = $projection.vgbel_vl
    and _Ord.posnr_va = $projection.vgpos_vl

  association [0..1] to kna1        as _Kna1
    on _Kna1.kunnr = $projection.kunwe

  association [0..1] to t001l       as _T001l
    on  _T001l.werks = $projection.werks
    and _T001l.lgort = $projection.lgort

  association [0..1] to oihl        as _Oihl
    on _Oihl.licin = $projection.oih_licin_vl

{
  key likp.vbeln                       as vbeln_vl,

      lips.posnr                       as posnr_vl,
      lips.vgbel                       as vgbel_vl,
      lips.vgpos                       as vgpos_vl,
      lips.bwtar                       as bwtar_vl,
      lips.werks,
      lips.lgort,
      _T001l.lgobe                     as lgobe,
      likp.vstel                       as vstel_vl,
      likp.lfart,
      likp.inco1                       as inco1_vl,
      likp.inco2                       as inco2_vl,
      likp.podat,
      likp.potim,
      likp.kunnr                       as kunwe,
      concat(_Kna1.name1, _Kna1.name2) as kunwex,
      lips.pdsta,
      likp.wadat_ist,
      likp.erzet                       as erzet_vl,
      likp.erdat                       as erdat_vl,
      likp.ernam                       as ernam_vl,
      lips.lfimg                       as lfimg_vl,
      lips.vrkme                       as vrkme_vl,
      lips.ntgew                       as ntgew_vl,
      lips.gewei                       as gewei_vl,
      lips.volum                       as volum_vl,
      lips.voleh                       as voleh_vl,
      lips.meins                       as meins_vl,
      lips.mtart,
      lips.lgmng                       as lgmng_vl,
      _Oihl.lictp,
      lips.oih_licin                   as oih_licin_vl,
      _Oihl.lctxt                      as lctxt_vl,
      _Oihl.datab                      as datab_vl,
      _Oihl.datbi                      as datbi_vl,
      lips.wbsta,
      likp.wbstk,
      likp.wauhr,

      case
        when $projection.auart is null and _Ord.inco1_va = 'DAP' then concat(_Ord.inco1_va, lips.pdsta)
        else '    '
      end                              as incoterms_pod_status,

      _Ord.vbeln_va,
      _Ord.posnr_va,
      _Ord.trvog,
      _Ord.vbtyp,
      _Ord.Vbtypx,
      _Ord.lifsk,
      _Ord.bstnk,
      _Ord.abgru,
      _Ord.abgrux,
      _Ord.audat,
      _Ord.vdatu,
      _Ord.kunag,
      _Ord.kunagx,
      _Ord.vkorg,
      _Ord.vkorgx,
      _Ord.vtweg,
      _Ord.vtwegx,
      _Ord.vkbur,
      _Ord.vkburx,
      _Ord.vkgrp,
      _Ord.vkgrpx,
      _Ord.erdat_va,
      _Ord.erzet_va,
      _Ord.ernam_va,
      _Ord.knumv_va,
      _Ord.autlf,
      _Ord.gsber,
      _Ord.bname,
      _Ord.cmpsk,
      _Ord.zz_driver_code,
      _Ord.zz_pipeline_approval,
      _Ord.zz_pipeline_approval_text,
      _Ord.zz_loading_seq,
      _Ord.zz_vehicle_1,
      _Ord.vehicle_1_text,
      _Ord.zz_vehicle_2,
      _Ord.vehicle_2_text,
      _Ord.auart,
      _Ord.auartx,
      _Ord.shkzg_va,
      _Ord.vstel_va,
      _Ord.zz_alloc_period,
      _Ord.prodh,
      _Ord.matnr,
      _Ord.maktx,
      _Ord.mvgr1,
      _Ord.mvgr2,
      _Ord.mvgr3,
      _Ord.kzwi1_va,
      _Ord.kzwi2_va,
      _Ord.kzwi3_va,
      _Ord.kzwi4_va,
      _Ord.kzwi5_va,
      _Ord.kwmeng,
      _Ord.vrkme_va,
      _Ord.klmeng,
      _Ord.meins_va,
      _Ord.ntgew_va,
      _Ord.gewei,
      _Ord.volum_va,
      _Ord.voleh_va,
      _Ord.waerk_va,
      _Ord.netwr_va,
      _Ord.mwsbp_va,
      _Ord.Pltyp,
      _Ord.prsdt_va,
      _Ord.fkdat_va,
      _Ord.kdgrp,
      _Ord.bzirk,
      _Ord.empst,
      _Ord.bstkd,
      _Ord.bstdk,
      _Ord.bsark,
      _Ord.zterm_va,
      _Ord.lcnum,
      _Ord.abssc,
      _Ord.traty,
      _Ord.inco1_va,
      _Ord.inco2_va,
      _Ord.trmtyp,
      _Ord.telf1,
      _Ord.stcd1,
      _Ord.stcd2,
      _Ord.ktokd,
      _Ord.vsart,
      _Ord.vsartx,
      _Ord.zz_driver_field_1,
      _Ord.first_name,
      _Ord.last_name,
      _Ord.drivercode,
      _Ord.zz_driver_field_2,
      _Ord.zz_driver_field_3,
      _Ord.zz_axle_count,
      _Ord.ergei,
      _Ord.zz_tare_weight,
      _Ord.zz_tolerance,
      _Ord.tolerance_unit,
      _Ord.zz_filling_type,
      _Ord.filling_type_text,
      _Ord.order_qty_converted,
      _Ord.vdatu_va,
      _Ord.ref_document,
      _Ord.ref_document_date,
      _Ord.valtg_va,
      _Ord.zmeng,
      _Ord.zieme,
      _Ord.lgort_va,
      _Ord.mvgr1x,
      _Ord.mvgr2x,
      _Ord.mvgr3x,
      _Ord.zz_gross_weight,
      _Ord.nomtk
}

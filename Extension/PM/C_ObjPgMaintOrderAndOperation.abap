// ============================================================================
// Type       : extension + ABAP snippet (paired recipe, see the "---" separator)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_ObjPgMaintOrderAndOperation
//               (extend view ... with ZSM_XV_ObjPgMaintOrdOper)
// Module      : PM
// Business Object : Maintenance Order Operation (Object Page)
// Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
// CDSGuide   : CDS Rule 11.5; 10-Examples/Class.md
// ----------------------------------------------------------------------------
// Description
//   Adds a virtual, read-calculated ProcessStatus field showing the system
//   status text (via STATUS_TEXT_EDIT) of each order operation, computed by
//   the SADL exit class zcl_zsm_moo; the class rejects filters on it.
//
// Fields Added
//   ProcessStatus - virtual element, calculated by ABAP class zcl_zsm_moo
//                   (reads POPORDOP for the operation's internal object number,
//                    then calls STATUS_TEXT_EDIT to render the status line)
//
// Common Use Cases
//   - Maintenance Order Object Page: show live system status text per operation
//   - Filtering by status text is NOT supported: no persisted element holds
//     it, so the filter exit raises cx_sadl_exit_filter_not_supp
//
// Notes
//   - Implements if_sadl_exit_calc_element_read (CALCULATE) and
//     if_sadl_exit_filter_transform (MAP_ATOM); MAP_ATOM rejects every filter
//   - The CDS element name and the structure component the class fills must be
//     the same name (ProcessStatus / processstatus) - otherwise the virtual
//     element stays empty and the filter never matches.
//   - This file is an anthology: the extension above the "---" separator and
//     the exit class below it are two separate objects.
//
// PERFORMANCE BOUNDARY
//   STATUS_TEXT_EDIT is called once per result row inside the loop. A virtual
//   element runs for every page the consumer requests, so on a large list this
//   is the dominant cost. Acceptable for an object page; measure before using
//   the same shape on a list report, and consider reading JEST/TJ02T-TJ30T set
//   based instead.
//
// VERIFY BEFORE REUSE
//   The status object number passed to STATUS_TEXT_EDIT is taken from
//   MaintOrderOperationInternalID. Operation status objects are usually
//   addressed by a composed OBJNR (prefix + routing number + counter), so
//   confirm in your release that this element already carries the full OBJNR;
//   if it does not, compose it before the call.
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_OPMOO'
@EndUserText.label: 'C_ObjPgMaintOrderAndOperation Extend View'

extend view C_ObjPgMaintOrderAndOperation with ZSM_XV_ObjPgMaintOrdOper
{   
    @ObjectModel: {
        filter.transformedBy: 'ABAP:ZCL_ZSM_MOO',
        virtualElement: true,
        virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_MOO'
       
    }
    // UI.lineItem has no fieldGroup component; the nested record was
    // ignored. The field group is its own element annotation.
    @UI.lineItem: [ { importance: #HIGH, position: 200 } ]
    @UI.fieldGroup: [ { qualifier: 'HeaderInfo3', importance: #HIGH,
                        position: 200 } ]
    // No @Search.defaultSearchElement: a virtual element is a constant in the
    // database, so a free-text search can never match it.
    cast('' as SSTRING) as ProcessStatus
}

---

CLASS zcl_zsm_moo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

PUBLIC SECTION.

  INTERFACES if_sadl_exit.
  INTERFACES if_sadl_exit_calc_element_read.
  INTERFACES if_sadl_exit_filter_transform.

PROTECTED SECTION.
PRIVATE SECTION.
ENDCLASS.

CLASS zcl_zsm_moo IMPLEMENTATION.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method zcl_zsm_moo->IF_SADL_EXIT_CALC_ELEMENT_READ~CALCULATE
* +-------------------------------------------------------------------------------------------------+
* | [--->] IT_ORIGINAL_DATA               TYPE        STANDARD TABLE
* | [--->] IT_REQUESTED_CALC_ELEMENTS     TYPE        TT_ELEMENTS
* | [<-->] CT_CALCULATED_DATA             TYPE        STANDARD TABLE
* | [!CX!] CX_SADL_EXIT
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA: lt_opmoo TYPE TABLE OF c_objpgmaintorderandoperation,
          lv_line  TYPE bsvx-sttxt,
          lv_objnr TYPE jest-objnr.

    lt_opmoo = CORRESPONDING #( it_original_data ).

    IF lt_opmoo IS INITIAL.
      RETURN.
    ENDIF.

    SELECT maintenanceorder, maintenanceorderoperation, maintenanceordersuboperation, maintorderoperationinternalid
      FROM popordop
      FOR ALL ENTRIES IN @lt_opmoo
      WHERE maintenanceorder                EQ @lt_opmoo-maintenanceorder
        AND maintenanceorderoperation       EQ @lt_opmoo-maintenanceorderoperation
        AND maintenanceordersuboperation    EQ @lt_opmoo-maintenanceordersuboperation
      INTO TABLE @DATA(lt_table).

    SORT lt_table BY maintenanceorder maintenanceorderoperation maintenanceordersuboperation.

    LOOP AT lt_opmoo ASSIGNING FIELD-SYMBOL(<fs_opmoo>).
      READ TABLE lt_table INTO DATA(ls_table) WITH KEY maintenanceorder             = <fs_opmoo>-maintenanceorder
                                                       maintenanceorderoperation    = <fs_opmoo>-maintenanceorderoperation
                                                       maintenanceordersuboperation = <fs_opmoo>-maintenanceordersuboperation BINARY SEARCH.
      IF sy-subrc NE 0.
        CONTINUE.
      ENDIF.
        lv_objnr = ls_table-maintorderoperationinternalid.
        
        CLEAR: ls_table, lv_line.
        
        CALL FUNCTION 'STATUS_TEXT_EDIT'
            EXPORTING
            objnr            = lv_objnr
            only_active      = abap_true
            spras            = sy-langu
            bypass_buffer    = abap_true
            IMPORTING
            line             = lv_line
            EXCEPTIONS
            object_not_found = 1.

        <fs_opmoo>-processstatus = lv_line.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_opmoo ).
  ENDMETHOD.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method zcl_zsm_moo->IF_SADL_EXIT_FILTER_TRANSFORM~MAP_ATOM
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_ENTITY                      TYPE        STRING
* | [--->] IV_ELEMENT                     TYPE        SADL_ENTITY_ELEMENT
* | [--->] IV_OPERATOR                    TYPE        STRING
* | [--->] IV_VALUE                       TYPE        STRING
* | [<-()] RO_CONDITION                   TYPE REF TO IF_SADL_COND_PROVIDER_GENERIC
* | [!CX!] CX_SADL_EXIT_FILTER_NOT_SUPP
* | [!CX!] CX_SADL_EXIT
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD if_sadl_exit_filter_transform~map_atom.
    " SADL hands this method only EQ, LT, GT, NL or CP; it rewrites NE, NN,
    " NP, BT, NB, LE and GE into those. An earlier revision mapped every
    " operator onto PROCESSSTATUS = value. That maps the virtual element onto
    " itself: SADL does not transform the result again, and in the database
    " the element is the constant '', so the filter matched no row. No
    " persisted element holds the status text, so every filter is rejected.
    RAISE EXCEPTION TYPE cx_sadl_exit_filter_not_supp.
  ENDMETHOD.
ENDCLASS.

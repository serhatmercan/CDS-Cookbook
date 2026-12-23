// ============================================================================
// Type       : extension + ABAP snippet (paired recipe, see the "---"
//              separator)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension   : C_RSHMaintSchedSmltdOp
//               (extend view ... with ZSM_XV_RSHMaintSchedSmltdOp)
// Module      : PM
// Business Object : Maintenance Scheduling - Simulated Operation
// Activation : not activated (needs ZZ_* appends on SAP tables)
// CDSGuide   : CDS Rules 2.5, 11.5; 10-Examples/Class.md
// ----------------------------------------------------------------------------
// Description
//   Adds a virtual, read-only TextI field carrying a custom operation text
//   (AFVC-ZZ_TEXT_1), computed by the SADL exit class zcl_zsm_rsh_msso;
//   the class rejects filters on it.
//
// Fields Added
//   Text1 - virtual element, calculated by ABAP class zcl_zsm_rsh_msso
//           (joins AFVC on maintorderroutingnumber/operation to read ZZ_TEXT_1)
//
// Common Use Cases
//   - Resource Scheduling (RSH) Gantt/board: show custom operation text
//
// Notes
//   - Implements if_sadl_exit_calc_element_read (CALCULATE) and
//     if_sadl_exit_filter_transform (MAP_ATOM); MAP_ATOM rejects every
//     filter, because no persisted element of the view holds the text
//   - Field is @ObjectModel.readOnly: true
//   - The CDS element name and the structure component the exit class writes
//     must be the SAME name. An earlier revision declared the element as
//     "TextI" while the class filled "text1", so the virtual element stayed
//     empty and the filter never matched. Both are now Text1.
//   - This file is an anthology: the CDS extension above the "---" separator
//     and the exit class below it are two separate objects. Create them as two
//     sources; they are kept together because neither works without the other.
// ============================================================================

// sqlViewAppendName has at most 16 characters; the previous name did not
// activate.
@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_RSH_MSSO'
@EndUserText.label: 'C_RSHMaintSchedSmltdOp Extend View'

extend view C_RSHMaintSchedSmltdOp with ZSM_XV_RSHMaintSchedSmltdOp
{
    @ObjectModel: {
        filter.transformedBy: 'ABAP:ZCL_ZSM_RSH_MSSO',
        readOnly: true,
        virtualElement: true,
        virtualElementCalculatedBy: 'ABAP:ZCL_ZSM_RSH_MSSO'
    }
    cast('' as zsm_e_text1) as Text1
}

---

CLASS zcl_zsm_rsh_msso DEFINITION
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

CLASS zcl_zsm_rsh_msso IMPLEMENTATION.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method zcl_zsm_rsh_msso->IF_SADL_EXIT_CALC_ELEMENT_READ~CALCULATE
* +-------------------------------------------------------------------------------------------------+
* | [--->] IT_ORIGINAL_DATA               TYPE        STANDARD TABLE
* | [--->] IT_REQUESTED_CALC_ELEMENTS     TYPE        TT_ELEMENTS
* | [<-->] CT_CALCULATED_DATA             TYPE        STANDARD TABLE
* | [!CX!] CX_SADL_EXIT
* +--------------------------------------------------------------------------------------</SIGNATURE>
METHOD if_sadl_exit_calc_element_read~calculate.
    DATA lt_rsh_msso TYPE TABLE OF c_rshmaintschedsmltdop.
  
    lt_rsh_msso = CORRESPONDING #( it_original_data ).

    IF lt_rsh_msso IS INITIAL.
      RETURN.
    ENDIF.
  
    " Read only the rows of the current page. Selecting from AFVC joined to the
    " CDS view without a restriction would read every operation in the system on
    " every request - a virtual element runs per result page, so it must be
    " bounded by the data it was handed.
    SELECT aufpl, vornr, zz_text_1
      FROM afvc
      FOR ALL ENTRIES IN @lt_rsh_msso
      WHERE aufpl = @lt_rsh_msso-maintorderroutingnumber
      INTO TABLE @DATA(lt_afvc).

    LOOP AT lt_rsh_msso ASSIGNING FIELD-SYMBOL(<fs_rsh_msso>).
      <fs_rsh_msso>-text1 = VALUE #( lt_afvc[ aufpl = <fs_rsh_msso>-maintorderroutingnumber
                                              vornr = <fs_rsh_msso>-maintenanceorderoperation ]-zz_text_1 OPTIONAL ).
    ENDLOOP.
  
    ct_calculated_data = CORRESPONDING #( lt_rsh_msso ).
  ENDMETHOD.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method zcl_zsm_rsh_msso->IF_SADL_EXIT_FILTER_TRANSFORM~MAP_ATOM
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
    " An earlier revision compared iv_entity with C_RSHMAINTOPERATIONASSIGNMENT
    " and later with this view, and mapped TEXT1 = value. SADL passes the
    " entity the request reads, not the extension; on a mismatch the method
    " returned nothing, which aborts the request. Mapping Text1 onto itself
    " filters the database value of the virtual element, the constant '', so
    " no row matched. The persisted source (AFVC-ZZ_TEXT_1) is not an element
    " of the view, so every filter on Text1 is rejected.
    RAISE EXCEPTION TYPE cx_sadl_exit_filter_not_supp.
  ENDMETHOD.
ENDCLASS.

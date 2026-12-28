" ============================================================================
" Type        : ABAP snippet (freeform ABAP SQL)
" Context     : reusable pattern
" Lifecycle   : CURRENT / RECOMMENDED. ABAP SQL with escaped host variables.
" Module      : BC (cross-application, user master)
" Business Object : User
" ----------------------------------------------------------------------------
" Description
"   Get Fullname by User Name. Resolves BNAME to the display name (NAME_TEXT)
"   via V_USR_NAME, joined against an internal table (@et_entityset) on its
"   CRE_USER field. et_entityset is the result table of a GET_ENTITYSET
"   method in an OData service built with SEGW, not a RAP entity.
"
" VERSION-DEPENDENT: internal table as a data source
"   An internal table in FROM or in a join of ABAP SQL depends on the ABAP
"   release. Check the ABAP Keyword Documentation for your release before
"   you reuse the snippet.
"
" Common Use Cases
"   - Enriching the entity set of a SEGW service with the created-by user's
"     full name
" ============================================================================

SELECT DISTINCT t1~bname,
                t1~name_text
  FROM v_usr_name AS t1
         INNER JOIN
           @et_entityset AS t2 ON t2~cre_user = t1~bname
  INTO TABLE @DATA(lt_usernames).

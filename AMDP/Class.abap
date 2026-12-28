" ============================================================================
" Type       : AMDP (class implementing CDS table functions)
" Context    : reusable pattern
" Lifecycle  : CURRENT / RECOMMENDED. AMDP implementations for logic plain
"              CDS cannot express.
" Class      : zcl_zsm_amdp
" Module     : cross-application
" Activation : Standard ABAP (SAP_BASIS 758 SP03), 2026-12-10
"              with stand-ins for objects not in this repository:
"              ZSM_I_NomiMatch, ZSM_I_RiskDocs, zsm_t_user_to
" CDSGuide   : CDS Rule 1.4; 06-Built-In-Functions/Function.md
" ----------------------------------------------------------------------------
" Description
"   AMDP class (IF_AMDP_MARKER_HDB) holding the SQLScript implementations of
"   the CDS table functions declared in AMDP/Function.abap.
"
" Methods
"   - get_quantity_list    : STRING_AGG over ACDOCA, quantity + unit text per
"                            accounting document
"   - get_change_date      : RANK() window function - latest change document
"                            entries per table key (CDHDR/CDPOS); ties are
"                            all kept
"   - get_material         : APPLY_FILTER with an explicit trust boundary
"   - get_nomi_match       : set-based nomination / pegging join with
"                            ROW_NUMBER de-duplication (OIJNOMI/OIJPEG)
"   - get_nomi_rows_no     : ROW_NUMBER over a consuming CDS view
"   - get_risk_docs        : WORKDAYS_BETWEEN over price validity dates
"   - get_technical_object : bounded level-by-level loop walking the
"                            functional location hierarchy (IFLOT) below a
"                            user's assignments
"   - get_working_days     : bounded calendar read with working-day flags
"   - workdays_between     : thin wrapper over the WORKDAYS_BETWEEN built-in
"
" SQLScript patterns demonstrated
"   window functions (RANK, ROW_NUMBER) - STRING_AGG with ORDER BY -
"   common table expressions - bounded loop hierarchy traversal -
"   APPLY_FILTER with a generated condition - typed table variables -
"   HANA date functions (WORKDAYS_BETWEEN, ADD_MONTHS, LAST_DAY,
"   DATS_ADD_DAYS)
"
" Client safety (applies to EVERY method here)
"   Each client-dependent table is restricted with :p_client, and every join
"   between client-dependent tables carries the client column. See
"   AMDP/Function.abap for the matching client-handling annotations and the
"   release note. A missing client predicate in an AMDP method is a
"   cross-client read: the CDS layer cannot add it for you.
"
" VERSION-DEPENDENT: recursive common table expressions
"   An earlier revision of get_technical_object used a recursive common
"   table expression (WITH RECURSIVE). The SQLScript check of an AMDP
"   method rejected it ("incorrect syntax near lt_hier"), so the method
"   walks the hierarchy in a bounded loop. Whether your database accepts
"   recursive common table expressions depends on its release.
"
" Comment placement
"   The comments that describe each method sit above its CLASS-METHODS
"   declaration. Comment blocks between METHOD ... ENDMETHOD blocks of the
"   implementation are rejected on save ("unknown comments which can't be
"   stored").
"
" Comment-syntax note
"   This file is ABAP, so ABAP " comments are correct here. Files whose
"   content is CDS DDL use // comments instead.
"
" Related
"   AMDP/Function.abap
" ============================================================================

CLASS zcl_zsm_amdp DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    " STRING_AGG: collapse the quantity + unit text of every document line into
    " one comma-separated string per accounting document.
    " Ledger '0L' is an SAP standard value, the leading ledger; it is not
    " customer configuration.
    CLASS-METHODS get_quantity_list    FOR TABLE FUNCTION zsm_tf_quantitylist.

    " RANK() window function: newest change document entry per table key.
    " RANK keeps ties: entries with the same date and time all get rank 1,
    " so one key can return several rows. Use ROW_NUMBER( ) instead when
    " exactly one row per key is needed.
    " Object class, table and field name are parameters - the recipe is not
    " bound to one business object.
    CLASS-METHODS get_change_date      FOR TABLE FUNCTION zsm_tf_changedate.

    " APPLY_FILTER - SECURITY BOUNDARY
    "
    " APPLY_FILTER attaches a dynamic WHERE condition to a data source. SAP's
    " own security documentation names it as an SQL-injection vector when the
    " condition is combined with input from outside that is not validated
    " appropriately. Parsing the string is NOT validation.
    "
    " Therefore :p_filter_condition must be a condition GENERATED on the ABAP
    " side from structured input (select-options / RANGE tables), for example
    " with CL_SHDB_SELTAB=>COMBINE_SELTABS( ), which turns typed selection
    " tables into a WHERE fragment. Verify the availability and signature of
    " that class for your target release.
    "
    " Never accept a condition string supplied by a consumer, a UI, an OData
    " query option, or any other external caller and pass it here unchanged.
    " If you cannot guarantee the string was generated from validated
    " structured input, do not use this pattern.
    CLASS-METHODS get_material         FOR TABLE FUNCTION zsm_tf_material.

    " Set-based nomination / pegging join.
    "
    " Business-rule note: an earlier revision walked every nomination line in a
    " FOR loop to derive a demand/offer pairing by searching backwards for the
    " nearest preceding offer item. That rule was project-specific, and two
    " variants of this method contradicted each other, so the pairing rule is
    " deliberately NOT reproduced here rather than guessed. What remains is the
    " structurally safe part: the client-correct OIJNOMI/OIJPEG pegging join
    " with ROW_NUMBER de-duplication. Add your own pairing rule on top.
    CLASS-METHODS get_nomi_match       FOR TABLE FUNCTION zsm_tf_nomimatch.

    " ROW_NUMBER over a consuming CDS view.
    " A CDS entity may be used as an AMDP data source and listed in USING.
    " Dependency: ZSM_I_NomiMatch is the CDS view that consumes
    " ZSM_TF_NomiMatch and exposes its elements (Client first).
    CLASS-METHODS get_nomi_rows_no     FOR TABLE FUNCTION zsm_tf_nomirows.

    " WORKDAYS_BETWEEN over price validity dates.
    " The factory calendar is a parameter, not a literal.
    " "+ 1" counts the end date as one more working day. That is right only
    " when the end date is a working day of the calendar; for an end date on
    " a non-working day it counts one day too many. Verify how
    " WORKDAYS_BETWEEN counts the end date in your system.
    " Dependency: ZSM_I_RiskDocs exposes the price validity dates per
    " condition document item, with a Client element.
    CLASS-METHODS get_risk_docs        FOR TABLE FUNCTION zsm_tf_riskdocs.

    " Bounded hierarchy traversal, one level per loop pass.
    "
    " Starts from the functional locations assigned to the user in
    " ZSM_T_USER_TO and descends the IFLOT superior-location hierarchy
    " (IFLOT-TPLMA points to the superior functional location).
    "
    " An earlier revision did this with nested WHILE loops that appended to the
    " very table they were iterating, read an uninitialised table variable, and
    " indexed table variables without an emptiness guard. The loop below reads
    " only the previous level, stops when a level is empty, and terminates on
    " the depth guard. A recursive CTE (WITH RECURSIVE) was tried instead and
    " did not pass the SQLScript check.
    "
    " Depth is bounded (hlevel < 10) so a cyclic or unexpectedly deep
    " hierarchy cannot run away. Raise or lower it to fit your hierarchy.
    CLASS-METHODS get_technical_object FOR TABLE FUNCTION zsm_tf_technicalobject.

    " Bounded calendar read with working-day flags.
    " The date range is a parameter pair: reading the whole calendar view is
    " not a reasonable reusable default.
    " IsWorkingDay is a genuine flag here - the result is NOT pre-filtered to
    " working days, so the caller can use it in either direction.
    CLASS-METHODS get_working_days     FOR TABLE FUNCTION zsm_tf_workingdays.

    " Thin wrapper exposing the WORKDAYS_BETWEEN built-in as a table function,
    " so plain CDS views can consume it. SELECT ... FROM dummy returns exactly
    " one row. The "+ 1" has the same limit as in get_risk_docs: it is right
    " only when p_date_to is a working day.
    CLASS-METHODS workdays_between     FOR TABLE FUNCTION zsm_tf_workdaysbetween.
ENDCLASS.


CLASS zcl_zsm_amdp IMPLEMENTATION.

  METHOD get_quantity_list BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                           OPTIONS READ-ONLY
                           USING acdoca t006a.

    lt_line = SELECT DISTINCT t1.rclnt,
                              t1.rldnr,
                              t1.rbukrs,
                              t1.gjahr,
                              t1.belnr,
                              t1.docln,
                              t1.mwskz,
                              concat( t1.msl, t2.msehl ) AS qty_text
                         FROM acdoca AS t1
                   INNER JOIN t006a  AS t2
                           ON  t2.mandt = t1.rclnt
                          AND  t2.msehi = t1.runit
                          AND  t2.spras = :p_langu
                        WHERE t1.rclnt  = :p_client
                          AND t1.rldnr  = '0L'
                          AND t1.rbukrs = :p_bukrs
                          AND t1.gjahr  = :p_gjahr;

    RETURN SELECT rclnt                                        AS Client,
                  rldnr                                        AS Ledger,
                  rbukrs                                       AS CompanyCode,
                  gjahr                                        AS FiscalYear,
                  belnr                                        AS Document,
                  mwskz                                        AS TaxCode,
                  string_agg( qty_text, ',' ORDER BY docln )    AS QuantityList
             FROM :lt_line
         GROUP BY rclnt,
                  rldnr,
                  rbukrs,
                  gjahr,
                  belnr,
                  mwskz;
  ENDMETHOD.


  METHOD get_change_date BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                         OPTIONS READ-ONLY
                         USING cdhdr cdpos.

    RETURN WITH lt_ranked AS ( SELECT h.mandant  AS client,
                                      h.objectid AS objectid,
                                      p.tabkey   AS tabkey,
                                      h.udate    AS udate,
                                      h.utime    AS utime,
                                      RANK( ) OVER ( PARTITION BY h.mandant, p.tabkey
                                                     ORDER BY h.udate DESC, h.utime DESC ) AS latest_rank
                                 FROM cdhdr AS h
                           INNER JOIN cdpos AS p
                                   ON  p.mandant    = h.mandant
                                  AND  p.objectclas = h.objectclas
                                  AND  p.objectid   = h.objectid
                                  AND  p.changenr   = h.changenr
                                WHERE h.mandant    = :p_client
                                  AND h.objectclas = :p_object_class
                                  AND p.tabname    = :p_table_name
                                  AND p.fname      = :p_field_name )

           SELECT client   AS Client,
                  objectid AS ObjectID,
                  tabkey   AS TableKey,
                  udate    AS ChangeDate,
                  utime    AS ChangeTime
             FROM lt_ranked
            WHERE latest_rank = 1;
  ENDMETHOD.


  METHOD get_material BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                      OPTIONS READ-ONLY
                      USING mara makt.

    -- APPLY_FILTER is a statement of its own: it cannot be called inside a
    -- FROM clause ("APPLY_FILTER is unknown").
    lt_mara = APPLY_FILTER( mara, :p_filter_condition );

    RETURN SELECT m.mandt AS Client,
                  m.matnr AS Material,
                  t.maktx AS MaterialName
             FROM :lt_mara AS m
       INNER JOIN makt     AS t
               ON  t.mandt = m.mandt
              AND  t.matnr = m.matnr
              AND  t.spras = :p_langu
            WHERE m.mandt = :p_client;
  ENDMETHOD.


  METHOD get_nomi_match BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                        OPTIONS READ-ONLY
                        USING oijnomi oijpeg.

    -- An empty p_nomit means "all items of the document".
    lt_nomi = SELECT n.mandt  AS client,
                     n.nomtk  AS nomtk,
                     n.nomit  AS nomit,
                     n.sityp  AS sityp,
                     n.docind AS docind
                FROM oijnomi AS n
               WHERE n.mandt  = :p_client
                 AND n.delind = ''
                 AND n.nomtk  = :p_nomtk
                 AND ( :p_nomit = '' OR n.nomit = :p_nomit );

    -- One pegging record per nomination item; ROW_NUMBER keeps the result
    -- unique when an item carries several pegging entries.
    -- OIJPEG names its client column CLIENT, not MANDT.
    lt_peg = SELECT g.client AS client,
                    g.docno AS docno,
                    g.item  AS item,
                    g.pegid AS pegid,
                    ROW_NUMBER( ) OVER ( PARTITION BY g.client, g.docno, g.item
                                         ORDER BY g.pegid ) AS peg_row
               FROM oijpeg AS g
              WHERE g.client = :p_client
                AND g.docno = :p_nomtk;

    RETURN SELECT n.client                  AS Client,
                  n.nomtk                   AS NominationDoc,
                  n.nomit                   AS NominationDocItem,
                  coalesce( p.pegid, '' )   AS PeggingID,
                  n.sityp                   AS NominationScheduleType,
                  n.docind                  AS NominationReferenceDocType
             FROM :lt_nomi AS n
  LEFT OUTER JOIN :lt_peg  AS p
               ON  p.client  = n.client
              AND  p.docno   = n.nomtk
              AND  p.item    = n.nomit
              AND  p.peg_row = 1;
  ENDMETHOD.


  METHOD get_nomi_rows_no BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                          OPTIONS READ-ONLY
                          USING zsm_i_nomimatch.

    lt_match = SELECT m.client                     AS client,
                      m.nominationdoc              AS nominationdoc,
                      m.nominationdocitem          AS nominationdocitem,
                      m.peggingid                  AS peggingid,
                      m.nominationscheduletype     AS nominationscheduletype,
                      m.nominationreferencedoctype AS nominationreferencedoctype,
                      ROW_NUMBER( ) OVER ( PARTITION BY m.nominationdoc
                                           ORDER BY m.nominationdocitem ) AS row_no
                 FROM zsm_i_nomimatch AS m
                WHERE m.client = :p_client;

    RETURN SELECT client                     AS Client,
                  nominationdoc              AS NominationDoc,
                  nominationdocitem          AS NominationDocItem,
                  peggingid                  AS PeggingID,
                  nominationscheduletype     AS NominationScheduleType,
                  nominationreferencedoctype AS NominationReferenceDocType,
                  row_no                     AS RowNo
             FROM :lt_match;
  ENDMETHOD.


  METHOD get_risk_docs BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                       OPTIONS READ-ONLY
                       USING zsm_i_riskdocs.

    RETURN SELECT DISTINCT
                  d.client                                                          AS Client,
                  d.docno                                                           AS DocNo,
                  d.docitemno                                                       AS DocItemNo,
                  d.docitemguid                                                     AS DocItemGuid,
                  d.pricebegindate                                                  AS PriceBeginDate,
                  d.priceenddate                                                    AS PriceEndDate,
                  workdays_between( :p_calendar, d.pricebegindate, d.priceenddate ) + 1
                                                                                    AS WorkingDays
             FROM zsm_i_riskdocs AS d
            WHERE d.client = :p_client;
  ENDMETHOD.


  METHOD get_technical_object BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                              OPTIONS READ-ONLY
                              USING zsm_t_user_to iflot.

    DECLARE lv_level INTEGER := 0;

    -- Anchor: the functional locations directly assigned to the user
    lt_level = SELECT u.mandt AS client,
                      u.bname AS bname,
                      u.werks AS werks,
                      u.tplnr AS tplnr,
                      0       AS hlevel
                 FROM zsm_t_user_to AS u
           INNER JOIN iflot         AS f
                   ON  f.mandt = u.mandt
                  AND  f.tplnr = u.tplnr
                WHERE u.mandt = :p_client
                  AND u.bname = :p_bname;

    lt_hier = SELECT * FROM :lt_level;

    -- One level per pass: every functional location below the previous level
    WHILE :lv_level < 10 AND NOT IS_EMPTY( :lt_level ) DO
      lv_level = :lv_level + 1;

      lt_level = SELECT h.client   AS client,
                        h.bname    AS bname,
                        h.werks    AS werks,
                        f.tplnr    AS tplnr,
                        :lv_level  AS hlevel
                   FROM :lt_level AS h
             INNER JOIN iflot     AS f
                     ON  f.mandt = h.client
                    AND  f.tplma = h.tplnr;

      lt_hier = SELECT * FROM :lt_hier
                UNION ALL
                SELECT * FROM :lt_level;
    END WHILE;

    RETURN SELECT client AS Client,
                  bname  AS UserName,
                  werks  AS Plant,
                  tplnr  AS FunctionalLocation,
                  hlevel AS HierarchyLevel
             FROM :lt_hier;
  ENDMETHOD.


  METHOD get_working_days BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                          OPTIONS READ-ONLY
                          USING i_calendardate.

    lt_calendar = SELECT :p_client                                   AS client,
                         d.calendardate                             AS calendardate,
                         :p_calendar                                 AS fabkl,
                         d.firstdayofmonthdate                      AS month_first,
                         last_day( d.calendardate )                 AS month_last,
                         workdays_between( :p_calendar,
                                           d.firstdayofmonthdate,
                                           add_months( d.firstdayofmonthdate, 1 ) ) AS wd_in_month,
                         workdays_between( :p_calendar,
                                           d.calendardate,
                                           dats_add_days( d.calendardate, 1, 'INITIAL' ) ) AS is_working_day
                    FROM i_calendardate AS d
                   WHERE d.calendardate BETWEEN :p_date_from AND :p_date_to;

    RETURN SELECT client         AS Client,
                  calendardate   AS CalendarDate,
                  fabkl          AS FactoryCalendar,
                  month_first    AS MonthFirstDate,
                  month_last     AS MonthLastDate,
                  wd_in_month    AS WorkingDaysInMonth,
                  is_working_day AS IsWorkingDay
             FROM :lt_calendar;
  ENDMETHOD.


  METHOD workdays_between BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                          OPTIONS READ-ONLY.

    RETURN SELECT :p_client                                                  AS Client,
                  :p_date_from                                               AS DateFrom,
                  :p_date_to                                                 AS DateTo,
                  workdays_between( :p_calendar, :p_date_from, :p_date_to ) + 1
                                                                             AS WorkingDays
             FROM dummy;
  ENDMETHOD.

ENDCLASS.

CLASS zcl_gg_host_classic_alv DEFINITION PUBLIC FINAL CREATE PUBLIC.
* The list the function modules REUSE_ALV_GRID_DISPLAY and _LIST_DISPLAY show:
* the grid on the full screen, described by the SLIS types.
  PUBLIC SECTION.
    CLASS-METHODS fieldcatalog
      IMPORTING
        it_fieldcat   TYPE slis_t_fieldcat_alv
      RETURNING
        VALUE(result) TYPE lvc_t_fcat.

    CLASS-METHODS layout
      IMPORTING
        is_layout     TYPE slis_layout_alv
        iv_title      TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE lvc_s_layo.

    CLASS-METHODS sort_criteria
      IMPORTING
        it_sort       TYPE slis_t_sortinfo_alv
      RETURNING
        VALUE(result) TYPE lvc_t_sort.

    CLASS-METHODS display
      IMPORTING
        is_request   TYPE zif_gg_compatibility_v1=>ty_alv_request
        is_variant   TYPE disvariant OPTIONAL
        it_excluding TYPE slis_t_extab OPTIONAL
        it_events    TYPE slis_t_event OPTIONAL
        iv_f2code    TYPE csequence OPTIONAL
        io_callback  TYPE REF TO zif_gg_alv_callback_v1 OPTIONAL
        io_session   TYPE REF TO zif_gg_session_v1 OPTIONAL
      CHANGING
        cs_layout    TYPE lvc_s_layo
        ct_fieldcat  TYPE lvc_t_fcat
        ct_sort      TYPE lvc_t_sort
        ct_outtab    TYPE STANDARD TABLE.

  PRIVATE SECTION.
    CLASS-METHODS excluded_functions
      IMPORTING
        it_excluding  TYPE slis_t_extab
      RETURNING
        VALUE(result) TYPE ui_functions.
ENDCLASS.

CLASS zcl_gg_host_classic_alv IMPLEMENTATION.
  METHOD fieldcatalog.
    DATA ls_column TYPE lvc_s_fcat.

    LOOP AT it_fieldcat INTO DATA(ls_field).
      CLEAR ls_column.
      MOVE-CORRESPONDING ls_field TO ls_column.
      ls_column-scrtext_l = ls_field-seltext_l.
      ls_column-scrtext_m = ls_field-seltext_m.
      ls_column-scrtext_s = ls_field-seltext_s.
      ls_column-reptext = ls_field-reptext_ddic.
      ls_column-ref_field = ls_field-ref_fieldname.
      ls_column-ref_table = ls_field-ref_tabname.
      ls_column-txt_field = ls_field-text_fieldname.
      ls_column-roundfield = ls_field-roundfieldname.
      ls_column-decmlfield = ls_field-decimalsfieldname.
      ls_column-decimals_o = ls_field-decimals_out.
      ls_column-edit = xsdbool( ls_field-edit = abap_true OR ls_field-input = abap_true ).
* DDICTXT names the text that is the heading; without it the longest one is.
      ls_column-coltext = SWITCH #( ls_field-ddictxt
        WHEN 'L' THEN ls_field-seltext_l
        WHEN 'M' THEN ls_field-seltext_m
        WHEN 'S' THEN ls_field-seltext_s
        ELSE COND #( WHEN ls_field-seltext_l IS NOT INITIAL THEN ls_field-seltext_l
                     WHEN ls_field-seltext_m IS NOT INITIAL THEN ls_field-seltext_m
                     WHEN ls_field-seltext_s IS NOT INITIAL THEN ls_field-seltext_s
                     ELSE ls_field-reptext_ddic ) ).
      IF ls_column-col_pos IS INITIAL.
        ls_column-col_pos = sy-tabix.
      ENDIF.
      APPEND ls_column TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD layout.
    result = VALUE #(
      zebra      = is_layout-zebra
      no_headers = is_layout-no_colhead
      no_vgridln = is_layout-no_vline
      no_hgridln = is_layout-no_hline
      no_merging = is_layout-cell_merge
      edit       = is_layout-edit
      cwidth_opt = is_layout-colwidth_optimize
      totals_bef = is_layout-totals_before_items
      no_totline = is_layout-no_totalline
      numc_total = is_layout-numc_sum
      box_fname  = is_layout-box_fieldname
      info_fname = is_layout-info_fieldname
      ctab_fname = is_layout-coltab_fieldname
      excp_fname = is_layout-lights_fieldname
      countfname = is_layout-countfname
      detailtitl = is_layout-detail_titlebar
      keyhot     = is_layout-key_hotspot
      no_rowmark = xsdbool( is_layout-box_fieldname IS INITIAL )
      grid_title = iv_title ).
  ENDMETHOD.

  METHOD sort_criteria.
    DATA ls_criterion TYPE lvc_s_sort.

    LOOP AT it_sort INTO DATA(ls_sort).
      CLEAR ls_criterion.
      MOVE-CORRESPONDING ls_sort TO ls_criterion.
      IF ls_criterion-spos IS INITIAL.
        ls_criterion-spos = sy-tabix.
      ENDIF.
      APPEND ls_criterion TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD excluded_functions.
* The function codes of the ALV status next to those of the grid.
    LOOP AT it_excluding INTO DATA(ls_excluding).
      APPEND SWITCH ui_func( ls_excluding-fcode
        WHEN '&ETA' THEN cl_gui_alv_grid=>mc_fc_detail
        WHEN '&OUP' THEN cl_gui_alv_grid=>mc_fc_sort_asc
        WHEN '&ODN' THEN cl_gui_alv_grid=>mc_fc_sort_dsc
        WHEN '&ILT' THEN cl_gui_alv_grid=>mc_fc_filter
        WHEN '&ILD' THEN cl_gui_alv_grid=>mc_fc_delete_filter
        WHEN '&UMC' THEN cl_gui_alv_grid=>mc_fc_sum
        WHEN '&SUM' THEN cl_gui_alv_grid=>mc_fc_subtot
        WHEN '&RNT' THEN cl_gui_alv_grid=>mc_fc_print
        WHEN '&RNT_PREV' THEN cl_gui_alv_grid=>mc_fc_print_prev
        WHEN '%PC' THEN cl_gui_alv_grid=>mc_fc_pc_file
        WHEN '%SL' THEN cl_gui_alv_grid=>mc_fc_send
        WHEN '&INFO' THEN cl_gui_alv_grid=>mc_fc_info
        WHEN '&OL0' THEN cl_gui_alv_grid=>mc_fc_current_variant
        WHEN '&OAD' THEN cl_gui_alv_grid=>mc_fc_load_variant
        WHEN '&AVE' THEN cl_gui_alv_grid=>mc_fc_save_variant
        WHEN '&ERW' THEN cl_gui_alv_grid=>mc_fc_maintain_variant
        ELSE ls_excluding-fcode ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD display.
    DATA lt_filter TYPE lvc_t_filt.

    DATA lv_save TYPE c LENGTH 1.
    DATA lo_full_screen TYPE REF TO cl_gui_container.

    lv_save = is_request-save.
* The layouts of a list belong to the program that shows it.
    DATA(ls_variant) = is_variant.
    IF ls_variant-report IS INITIAL.
      ls_variant-report = is_request-callback_program.
    ENDIF.
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_full_screen ).
    lo_grid->enable_fullscreen_events( ).
    IF io_callback IS BOUND AND io_session IS BOUND.
      NEW zcl_gg_host_alv_callback( is_request   = is_request
                                    it_events    = it_events
                                    it_excluding = it_excluding
                                    iv_f2code    = iv_f2code
                                    io_callback  = io_callback
                                    io_session   = io_session
                                    io_grid      = lo_grid
                                    ir_outtab    = REF #( ct_outtab ) )->prepare( ).
    ENDIF.
    lo_grid->set_table_for_first_display(
      EXPORTING
        is_variant           = ls_variant
        i_save               = lv_save
        is_layout            = cs_layout
        it_toolbar_excluding = excluded_functions( it_excluding )
      CHANGING
        it_outtab            = ct_outtab
        it_fieldcatalog      = ct_fieldcat
        it_sort              = ct_sort
        it_filter            = lt_filter ).
  ENDMETHOD.
ENDCLASS.

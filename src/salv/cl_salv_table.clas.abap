CLASS cl_salv_table DEFINITION PUBLIC INHERITING FROM cl_salv_model_base GLOBAL FRIENDS cl_salv_controller_metadata.
  PUBLIC SECTION.
    INTERFACES if_salv_gui_om_table_info.

    ALIASES extended_grid_api FOR if_salv_gui_om_table_info~extended_grid_api.

    TYPES ty_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    CLASS-METHODS is_offline
      RETURNING
        VALUE(value) TYPE abap_bool.

    CLASS-METHODS factory
      IMPORTING
        list_display   TYPE any OPTIONAL
        r_container    TYPE any OPTIONAL
        container_name TYPE clike OPTIONAL
      EXPORTING
        r_salv_table   TYPE REF TO cl_salv_table
      CHANGING
        t_table        TYPE any.

    METHODS get_screen_status
      EXPORTING
        report   TYPE syrepid
        pfstatus TYPE any.

    METHODS get_selections RETURNING VALUE(value) TYPE REF TO cl_salv_selections.
    METHODS close_screen.
    METHODS refresh
      IMPORTING
        s_stable     TYPE any OPTIONAL
        refresh_mode TYPE any OPTIONAL
      PREFERRED PARAMETER s_stable.
    METHODS display.

    METHODS get_metadata.
    METHODS get_layout
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_layout.
    METHODS set_screen_popup
      IMPORTING
        start_column TYPE i
        end_column   TYPE i
        start_line   TYPE i
        end_line     TYPE i.

    METHODS get_event
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_events_table.

    METHODS get_display_settings
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_display_settings.

    METHODS set_striped_pattern IMPORTING value TYPE any.
    METHODS set_list_header IMPORTING value TYPE any.
    METHODS set_top_of_list IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_top_of_list RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_end_of_list IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_end_of_list RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_top_of_list_print IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_top_of_list_print RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_end_of_list_print IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_end_of_list_print RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS get_columns RETURNING VALUE(value) TYPE REF TO cl_salv_columns_table.
    METHODS get_functions RETURNING VALUE(value) TYPE REF TO cl_salv_functions_list.

    METHODS get_aggregations
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_aggregations.
    METHODS get_filters
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_filters.

    METHODS to_xml
      IMPORTING
        xml_type    TYPE any
        xml_flavour TYPE any OPTIONAL
      RETURNING
        VALUE(xml)  TYPE xstring.

    METHODS get_sorts
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_sorts.

    METHODS get_functional_settings
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_functional_settings.

    METHODS get_html
      RETURNING
        VALUE(value) TYPE string.

    METHODS set_data
      CHANGING
        t_table TYPE STANDARD TABLE
      RAISING
        cx_salv_no_new_data_allowed.

    METHODS set_modus
      IMPORTING
        value TYPE any.

    METHODS get_print
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_print.

  PROTECTED SECTION.
    METHODS enable_functions REDEFINITION.

  PRIVATE SECTION.
    DATA mv_header TYPE string.
    DATA mr_table TYPE REF TO data.
    DATA mo_selections TYPE REF TO cl_salv_selections.
    DATA mo_layout TYPE REF TO cl_salv_layout.
    DATA mo_columns TYPE REF TO cl_salv_columns_table.
    DATA mo_functions TYPE REF TO cl_salv_functions_list.
    DATA mo_events TYPE REF TO cl_salv_events_table.
    DATA mo_display_settings TYPE REF TO cl_salv_display_settings.
    DATA mo_aggregations TYPE REF TO cl_salv_aggregations.
    DATA mo_filters TYPE REF TO cl_salv_filters.
    DATA mo_sorts TYPE REF TO cl_salv_sorts.
    DATA mo_functional_settings TYPE REF TO cl_salv_functional_settings.
    DATA mo_container TYPE REF TO cl_gui_container.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mo_frame TYPE REF TO cl_salv_list_frame.
    DATA mo_print TYPE REF TO cl_salv_print.
    DATA mo_extended_grid_api TYPE REF TO if_salv_gui_om_extend_grid_api.
    DATA mv_modus TYPE i.
* With a position the list opens in a popup, which DISPLAY creates.
    CONSTANTS c_continue TYPE sy-ucomm VALUE '&ONT'.
    DATA: BEGIN OF ms_popup,
            start_column TYPE i,
            end_column   TYPE i,
            start_line   TYPE i,
            end_line     TYPE i,
          END OF ms_popup.
    DATA mo_popup TYPE REF TO cl_gui_dialogbox_container.
    METHODS on_popup_close FOR EVENT close OF cl_gui_dialogbox_container.
    METHODS create_grid
      IMPORTING
        io_parent TYPE REF TO cl_gui_container.
* In a container the SALV table is a grid control; its events are the SALV
* table's events.
    METHODS on_grid_double_click FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row e_column.
    METHODS on_grid_hotspot_click FOR EVENT hotspot_click OF cl_gui_alv_grid
      IMPORTING e_row_id e_column_id.
    METHODS on_grid_button_click
      FOR EVENT button_click OF cl_gui_alv_grid
      IMPORTING
        es_col_id
        es_row_no.
    METHODS on_grid_user_command FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS on_grid_after_command FOR EVENT after_user_command OF cl_gui_alv_grid.
    DATA mr_display_table TYPE REF TO data.
* The grid has shown the table with its first layout.
    DATA mv_started TYPE abap_bool.

    METHODS build_metadata.
* The headings and the rows as the user sees them, for a spreadsheet.
    METHODS workbook_lines
      RETURNING
        VALUE(result) TYPE cl_salv_workbook=>ty_lines.
    METHODS rebuild_html
      RETURNING
        VALUE(value) TYPE string.
* Shows the table: in its container when the factory got one, otherwise as
* fullscreen output.
    METHODS publish.
* Hands the SALV model to an ALV grid, which does all of the rendering.
    METHODS fill_grid
      IMPORTING
        io_grid TYPE REF TO cl_gui_alv_grid.
    METHODS field_catalog
      RETURNING
        VALUE(result) TYPE lvc_t_fcat.
    METHODS pass_functions
      IMPORTING
        io_grid TYPE REF TO cl_gui_alv_grid.
    METHODS display_layout
      CHANGING
        cs_layout TYPE lvc_s_layo.
    METHODS pass_selections
      IMPORTING
        io_grid TYPE REF TO cl_gui_alv_grid.
    METHODS sort_criteria
      RETURNING
        VALUE(result) TYPE lvc_t_sort.
    METHODS filter_criteria
      RETURNING
        VALUE(result) TYPE lvc_t_filt.
    METHODS adopt_user_changes.
    METHODS adopt_display
      IMPORTING
        is_layout TYPE lvc_s_layo.

    METHODS adopt_sorts.
    METHODS adopt_filters.
    METHODS pass_links
      IMPORTING
        io_grid     TYPE REF TO cl_gui_alv_grid
      EXPORTING
        et_tooltips TYPE lvc_t_qinf.
    METHODS own_cells
      RETURNING
        VALUE(result) TYPE cl_gui_alv_grid=>ty_salv_cells.
    METHODS is_table_column
      IMPORTING
        iv_columnname TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS referenced_field
      IMPORTING
        is_reference  TYPE salv_s_ddic_reference
      RETURNING
        VALUE(result) TYPE dfies.

    METHODS ddic_field
      IMPORTING
        io_type       TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE dfies.
    METHODS toolbar_excluding
      RETURNING
        VALUE(result) TYPE ui_functions.
    METHODS application_toolbar
      IMPORTING
        iv_left       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ttb_button.
ENDCLASS.

CLASS cl_salv_table IMPLEMENTATION.
  METHOD get_screen_status.
    report = mv_status_program.
    pfstatus = mv_status_name.
  ENDMETHOD.

  METHOD enable_functions.
    CASE iv_functions.
      WHEN c_functions_all.
        get_functions( )->set_all( ).
      WHEN c_functions_default.
        get_functions( )->set_default( ).
      WHEN OTHERS.
        get_functions( )->set_all( abap_false ).
    ENDCASE.
  ENDMETHOD.

  METHOD if_salv_gui_om_table_info~extended_grid_api.
    IF mo_extended_grid_api IS NOT BOUND.
      mo_extended_grid_api = NEW cl_salv_gui_om_extend_grid_api( get_columns( ) ).
    ENDIF.
    value = mo_extended_grid_api.
  ENDMETHOD.

  METHOD get_sorts.
    IF mo_sorts IS NOT BOUND.
      mo_sorts = NEW cl_salv_sorts( get_columns( ) ).
    ENDIF.
    value = mo_sorts.
  ENDMETHOD.

  METHOD get_functional_settings.
    IF mo_functional_settings IS NOT BOUND.
      mo_functional_settings = NEW cl_salv_functional_settings( ).
    ENDIF.
    value = mo_functional_settings.
  ENDMETHOD.

  METHOD get_layout.
    IF mo_layout IS NOT BOUND.
      mo_layout = NEW cl_salv_layout( ).
    ENDIF.
    value = mo_layout.
  ENDMETHOD.

  METHOD to_xml.
    DATA(lv_type) = CONV salv_bs_constant( |{ xml_type ALPHA = IN }| ).
    DATA(lv_html) = get_html( ).
    CASE lv_type.
      WHEN if_salv_bs_xml=>c_type_xlsx OR if_salv_bs_xml=>c_type_xlsx_deprecated.
        xml = cl_salv_workbook=>xlsx( workbook_lines( ) ).
      WHEN if_salv_bs_xml=>c_type_excel_xml.
        xml = cl_salv_workbook=>excel_xml( workbook_lines( ) ).
      WHEN OTHERS.
        xml = cl_salv_workbook=>utf8( lv_html ).
    ENDCASE.
  ENDMETHOD.

  METHOD workbook_lines.
    DATA lt_cells TYPE cl_salv_workbook=>ty_cells.

    LOOP AT mo_grid->shown_fields( ) INTO DATA(ls_field) WHERE no_out IS INITIAL AND tech IS INITIAL.
      APPEND VALUE #( text = mo_grid->heading( ls_field ) ) TO lt_cells.
    ENDLOOP.
    APPEND lt_cells TO result.
    LOOP AT mo_grid->mt_html_rows INTO DATA(ls_row).
      CLEAR lt_cells.
      LOOP AT ls_row-cells INTO DATA(ls_cell).
        READ TABLE mo_grid->mt_fieldcatalog INTO ls_field WITH KEY fieldname = ls_cell-fieldname.
        DATA(lv_number) = xsdbool( sy-subrc = 0 AND ls_field-inttype <> 'N'
          AND cl_gui_alv_grid=>is_numeric_type( ls_field-inttype ) = abap_true ).
        APPEND VALUE #( text   = COND #( WHEN lv_number = abap_true THEN ls_cell-value ELSE ls_cell-text )
                        number = lv_number ) TO lt_cells.
      ENDLOOP.
      APPEND lt_cells TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_data.
    GET REFERENCE OF t_table INTO mr_table.
    build_metadata( ).
  ENDMETHOD.

  METHOD set_modus.
    mv_modus = value.
  ENDMETHOD.

  METHOD get_print.
    IF mo_print IS NOT BOUND.
      mo_print = NEW cl_salv_print( ).
    ENDIF.
    value = mo_print.
  ENDMETHOD.

  METHOD get_filters.
    IF mo_filters IS NOT BOUND.
      mo_filters = NEW cl_salv_filters( get_columns( ) ).
    ENDIF.
    value = mo_filters.
  ENDMETHOD.

  METHOD get_aggregations.
    IF mo_aggregations IS NOT BOUND.
      mo_aggregations = NEW cl_salv_aggregations( get_columns( ) ).
    ENDIF.
    value = mo_aggregations.
  ENDMETHOD.

  METHOD get_functions.
    IF mo_functions IS NOT BOUND.
      mo_functions = NEW cl_salv_functions_list( ).
    ENDIF.
    value = mo_functions.
  ENDMETHOD.

  METHOD get_metadata.
    build_metadata( ).
  ENDMETHOD.

  METHOD set_striped_pattern.
    get_display_settings( )->set_striped_pattern( CONV abap_bool( value ) ).
    publish( ).
  ENDMETHOD.

  METHOD set_list_header.
    mv_header = value.
  ENDMETHOD.

  METHOD factory.
    r_salv_table = NEW cl_salv_table( ).
    GET REFERENCE OF t_table INTO r_salv_table->mr_table.
    r_salv_table->mo_selections = NEW cl_salv_selections( ).
    r_salv_table->mo_layout = NEW cl_salv_layout( ).
    r_salv_table->mo_frame = NEW #( ).
    r_salv_table->mo_columns = NEW cl_salv_columns_table( ).
    r_salv_table->mo_functions = NEW cl_salv_functions_list( ).
    r_salv_table->mo_events = NEW cl_salv_events_table( ).
    r_salv_table->mo_display_settings = NEW cl_salv_display_settings( ).
    r_salv_table->mo_aggregations = NEW cl_salv_aggregations( r_salv_table->mo_columns ).
    r_salv_table->mo_filters = NEW cl_salv_filters( r_salv_table->mo_columns ).
    r_salv_table->mo_sorts = NEW cl_salv_sorts( r_salv_table->mo_columns ).
    r_salv_table->mo_functional_settings = NEW cl_salv_functional_settings( ).
    IF r_container IS SUPPLIED.
      TRY.
          r_salv_table->mo_container ?= r_container.
        CATCH cx_sy_move_cast_error.
          CLEAR r_salv_table->mo_container.
      ENDTRY.
    ENDIF.
    r_salv_table->build_metadata( ).
  ENDMETHOD.

  METHOD is_offline.
    value = abap_false.
  ENDMETHOD.

  METHOD get_selections.
    IF mo_selections IS NOT BOUND.
      mo_selections = NEW cl_salv_selections( ).
    ENDIF.
    value = mo_selections.
  ENDMETHOD.

  METHOD close_screen.
* A popup closes; a list on the whole screen makes room for the screen below.
    IF mo_popup IS BOUND.
      mo_popup->free( ).
      CLEAR: mo_popup, mo_grid.
    ELSEIF mo_container IS NOT BOUND.
      zcl_gg_gui_runtime=>clear_external_html( ).
      IF mo_grid IS BOUND.
        mo_grid->free( ).
        CLEAR mo_grid.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD refresh.
    publish( ).
  ENDMETHOD.

  METHOD display.
    IF ms_popup-end_column > 0 AND mo_popup IS NOT BOUND AND mo_container IS NOT BOUND.
      mo_popup = cl_gui_dialogbox_container=>open_modal(
        start_column = ms_popup-start_column
        end_column   = ms_popup-end_column
        start_line   = ms_popup-start_line
        end_line     = ms_popup-end_line
        caption      = `` ).
      SET HANDLER on_popup_close FOR mo_popup.
    ENDIF.
    publish( ).
  ENDMETHOD.

  METHOD set_screen_popup.
    ms_popup = VALUE #( start_column = start_column
                        end_column   = end_column
                        start_line   = start_line
                        end_line     = end_line ).
  ENDMETHOD.

  METHOD get_event.
    IF mo_events IS NOT BOUND.
      mo_events = NEW cl_salv_events_table( ).
    ENDIF.
    value = mo_events.
  ENDMETHOD.

  METHOD set_top_of_list.
    mo_frame->mo_top = value.
    publish( ).
  ENDMETHOD.

  METHOD get_top_of_list.
    value = mo_frame->mo_top.
  ENDMETHOD.

  METHOD set_end_of_list.
    mo_frame->mo_end = value.
    publish( ).
  ENDMETHOD.

  METHOD get_end_of_list.
    value = mo_frame->mo_end.
  ENDMETHOD.

  METHOD set_top_of_list_print.
    mo_frame->mo_top_print = value.
    publish( ).
  ENDMETHOD.

  METHOD get_top_of_list_print.
    value = mo_frame->mo_top_print.
  ENDMETHOD.

  METHOD set_end_of_list_print.
    mo_frame->mo_end_print = value.
    publish( ).
  ENDMETHOD.

  METHOD get_end_of_list_print.
    value = mo_frame->mo_end_print.
  ENDMETHOD.

  METHOD get_display_settings.
    IF mo_display_settings IS NOT BOUND.
      mo_display_settings = NEW cl_salv_display_settings( ).
    ENDIF.
    value = mo_display_settings.
  ENDMETHOD.

  METHOD get_columns.
    IF mo_columns IS NOT BOUND.
      mo_columns = NEW cl_salv_columns_table( ).
    ENDIF.
    value = mo_columns.
  ENDMETHOD.

  METHOD get_html.
    value = rebuild_html( ).
  ENDMETHOD.

  METHOD build_metadata.
    DATA lo_table_descr TYPE REF TO cl_abap_tabledescr.
    DATA lo_line_descr TYPE REF TO cl_abap_datadescr.
    DATA lo_struct_descr TYPE REF TO cl_abap_structdescr.
    FIELD-SYMBOLS <lt_table> TYPE ANY TABLE.

    IF mr_table IS NOT BOUND OR mo_columns IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mr_table->* TO <lt_table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lo_table_descr ?= cl_abap_tabledescr=>describe_by_data( <lt_table> ).
    lo_line_descr = lo_table_descr->get_table_line_type( ).
    IF lo_line_descr->kind = cl_abap_typedescr=>kind_struct.
      lo_struct_descr ?= lo_line_descr.
* Tables in a row carry colors, cell types or links. They are no columns.
      LOOP AT lo_struct_descr->get_components( ) INTO DATA(ls_component).
        IF ls_component-type->kind = cl_abap_typedescr=>kind_table.
          CONTINUE.
        ENDIF.
        mo_columns->add_column( CONV lvc_fname( ls_component-name ) ).
      ENDLOOP.
    ELSE.
      mo_columns->add_column( 'VALUE' ).
    ENDIF.
    mo_columns->mo_table = me.
* The columns know their dictionary attributes from the start.
    field_catalog( ).
  ENDMETHOD.

  METHOD rebuild_html.
    IF mo_grid IS NOT BOUND.
      create_grid( mo_container ).
    ENDIF.
    fill_grid( mo_grid ).
    value = mo_grid->render_model( ).
  ENDMETHOD.

  METHOD create_grid.
    mo_grid = NEW cl_gui_alv_grid( i_parent = io_parent ).
    IF mo_container IS NOT BOUND.
      mo_grid->enable_fullscreen_events( ).
    ENDIF.
    SET HANDLER on_grid_double_click FOR mo_grid.
    SET HANDLER on_grid_hotspot_click FOR mo_grid.
    SET HANDLER on_grid_button_click FOR mo_grid.
    SET HANDLER on_grid_user_command FOR mo_grid.
    SET HANDLER on_grid_after_command FOR mo_grid.
  ENDMETHOD.

  METHOD publish.
    IF mo_container IS NOT BOUND AND mo_popup IS NOT BOUND.
* A popup shows nothing before DISPLAY and after it is closed.
      IF ms_popup-end_column = 0.
        zcl_gg_gui_runtime=>set_external_html( get_html( ) ).
      ENDIF.
      RETURN.
    ENDIF.
    IF mo_grid IS NOT BOUND.
      IF mo_popup IS BOUND.
        create_grid( mo_popup ).
      ELSE.
        create_grid( mo_container ).
      ENDIF.
    ENDIF.
    fill_grid( mo_grid ).
  ENDMETHOD.

  METHOD on_popup_close.
    close_screen( ).
  ENDMETHOD.

  METHOD on_grid_double_click.
    get_event( ).
    mo_events->raise_double_click( row    = CONV #( e_row-index )
                                   column = e_column-fieldname ).
  ENDMETHOD.

  METHOD on_grid_hotspot_click.
    get_event( ).
    mo_events->raise_link_click( row    = CONV #( e_row_id-index )
                                 column = e_column_id-fieldname ).
  ENDMETHOD.

  METHOD on_grid_button_click.
* A push button in a cell is a link of the object model.
    get_event( ).
    mo_events->raise_link_click( row    = es_row_no-row_id
                                 column = es_col_id-fieldname ).
  ENDMETHOD.

  METHOD on_grid_user_command.
    IF e_ucomm = c_continue AND mo_popup IS BOUND.
      close_screen( ).
      RETURN.
    ENDIF.
    get_event( ).
    mo_events->raise_added_function( e_ucomm ).
  ENDMETHOD.

  METHOD fill_grid.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <display> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <row> TYPE any.
    DATA lo_table_descr TYPE REF TO cl_abap_tabledescr.
    DATA lr_line TYPE REF TO data.
    DATA lt_fieldcatalog TYPE lvc_t_fcat.
    DATA ls_layout TYPE lvc_s_layo.
    DATA lt_excluding TYPE ui_functions.
    DATA ls_variant TYPE disvariant.
    DATA lv_save TYPE char1.
    DATA lt_tooltips TYPE lvc_t_qinf.

    IF mo_columns IS NOT BOUND.
      mo_columns = NEW cl_salv_columns_table( ).
      build_metadata( ).
    ENDIF.
    IF mr_table IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mr_table->* TO <table>.

* The grid reads a standard table; any other table is copied for it.
    lo_table_descr ?= cl_abap_typedescr=>describe_by_data( <table> ).
    IF lo_table_descr->table_kind = cl_abap_tabledescr=>tablekind_std.
      ASSIGN mr_table->* TO <display>.
    ELSE.
      CREATE DATA lr_line LIKE LINE OF <table>.
      ASSIGN lr_line->* TO <line>.
      CREATE DATA mr_display_table LIKE STANDARD TABLE OF <line>.
      ASSIGN mr_display_table->* TO <display>.
      LOOP AT <table> ASSIGNING <row>.
        APPEND <row> TO <display>.
      ENDLOOP.
    ENDIF.

    lt_fieldcatalog = field_catalog( ).
    display_layout( CHANGING cs_layout = ls_layout ).
    io_grid->mv_fit_columns = get_display_settings( )->get_fit_column_to_table_size( ).
* A color column must hold a color table (LVC_T_SCOL); anything else is
* rejected.
    IF is_table_column( mo_columns->get_color_column( ) ) = abap_true.
      ls_layout-ctab_fname = mo_columns->get_color_column( ).
    ENDIF.
    ls_layout-excp_fname = mo_columns->get_exception_column( ).
    ls_layout-excp_led = mo_columns->is_exception_condensed( ).
    ls_layout-countfname = mo_columns->get_count_column( ).
    ls_layout-no_headers = xsdbool( mo_columns->is_headers_visible( ) = abap_false ).
    ls_layout-cwidth_opt = mo_columns->is_optimized( ).
    ls_layout-no_keyfix = xsdbool( mo_columns->has_key_fixation( ) = abap_false ).
    io_grid->mt_salv_cells = own_cells( ).

    pass_selections( io_grid ).
    IF mv_header IS NOT INITIAL.
      io_grid->mv_gridtitle = mv_header.
    ELSEIF mo_display_settings IS BOUND.
      io_grid->mv_gridtitle = mo_display_settings->get_list_header( ).
    ENDIF.
    lt_excluding = toolbar_excluding( ).
    DATA(lt_sort) = sort_criteria( ).
    DATA(lt_filter) = filter_criteria( ).
    pass_functions( io_grid ).
    CLEAR io_grid->mt_leading_spaces.
    LOOP AT mo_columns->get( ) INTO DATA(ls_spaced).
      IF ls_spaced-r_column->has_leading_spaces( ) = abap_true.
        APPEND ls_spaced-columnname TO io_grid->mt_leading_spaces.
      ENDIF.
    ENDLOOP.
* Only a list on a page of its own has a frame.
    IF mo_container IS NOT BOUND.
      io_grid->mv_top_html = mo_frame->top_html( ).
      io_grid->mv_end_html = mo_frame->end_html( ).
    ENDIF.
    pass_links( EXPORTING io_grid     = io_grid
                IMPORTING et_tooltips = lt_tooltips ).
* The layout of the start is applied once; from then on the user's changes are
* in the object model.
    get_layout( )->variant( IMPORTING es_variant = ls_variant
                                      ev_save    = lv_save ).
    IF mv_started = abap_false.
      ls_variant-variant = get_layout( )->get_initial_layout( ).
    ENDIF.
    io_grid->set_table_for_first_display(
      EXPORTING
        is_variant           = ls_variant
        i_save               = lv_save
        i_default            = xsdbool( get_layout( )->has_default( ) = abap_true AND mv_started = abap_false )
        it_special_groups    = get_functional_settings( )->get_specific_groups( )->get_groups( )
        it_except_qinfo      = lt_tooltips
        is_layout            = ls_layout
        it_toolbar_excluding = lt_excluding
      CHANGING
        it_outtab            = <display>
        it_fieldcatalog      = lt_fieldcatalog
        it_sort              = lt_sort
        it_filter            = lt_filter ).
    io_grid->mv_variant_default = mo_layout->has_default( ).
    IF mv_started = abap_true.
      io_grid->ms_variant-variant = mo_layout->ms_current_layout-layout.
      io_grid->ms_variant-text = mo_layout->ms_current_layout-text.
    ELSEIF io_grid = mo_grid.
      mv_started = abap_true.
      adopt_user_changes( ).
    ENDIF.
  ENDMETHOD.

  METHOD display_layout.
    DATA(lo_settings) = get_display_settings( ).
    cs_layout-zebra = lo_settings->is_striped_pattern( ).
    cs_layout-no_merging = xsdbool( lo_settings->is_merged( ) = abap_false ).
    cs_layout-no_hgridln = xsdbool( lo_settings->is_horizontal_lines( ) = abap_false ).
    cs_layout-no_vgridln = xsdbool( lo_settings->is_vertical_lines( ) = abap_false ).
    cs_layout-smalltitle = xsdbool( lo_settings->get_list_header_size( ) = cl_salv_display_settings=>c_header_size_small ).
    cs_layout-sel_mode = SWITCH #( get_selections( )->get_selection_mode( )
      WHEN if_salv_c_selection_mode=>single THEN 'B'
      WHEN if_salv_c_selection_mode=>multiple THEN 'C'
      WHEN if_salv_c_selection_mode=>cell THEN 'D'
      WHEN if_salv_c_selection_mode=>row_column THEN 'A' ).
    cs_layout-no_rowmark = xsdbool( cs_layout-sel_mode IS INITIAL ).
    cs_layout-totals_bef = get_aggregations( )->is_aggregation_before_items( ).
    cs_layout-numc_total = get_aggregations( )->is_numerical_aggregation_on( ).
  ENDMETHOD.

  METHOD pass_selections.
* The user's selection is in the grid; the program's goes there.
    DATA(lo_selections) = get_selections( ).
    DATA(lt_rows) = lo_selections->get_selected_rows( ).
    DATA(lt_columns) = lo_selections->get_selected_columns( ).
    DATA(lt_cells) = lo_selections->get_selected_cells( ).
    DATA(ls_current) = lo_selections->get_current_cell( ).
    io_grid->mv_no_selection = xsdbool( lo_selections->get_selection_mode( ) = if_salv_c_selection_mode=>none ).
    IF io_grid->mv_no_selection = abap_true.
      CLEAR: lt_rows, lt_columns, lt_cells.
    ENDIF.
    io_grid->mt_selected_rows = VALUE #( FOR lv_row IN lt_rows ( index = lv_row ) ).
    io_grid->mt_selected_columns = VALUE #( FOR lv_column IN lt_columns ( fieldname = lv_column ) ).
    io_grid->mt_selected_cells = VALUE #( FOR ls_cell IN lt_cells
      ( row_id-index     = ls_cell-row
        col_id-fieldname = ls_cell-columnname
        value            = ls_cell-value ) ).
    IF ls_current-row > 0.
      io_grid->ms_current_row = VALUE #( index = ls_current-row ).
      io_grid->ms_current_col = VALUE #( fieldname = ls_current-columnname ).
    ENDIF.
* From here on the grid knows the selection best.
    lo_selections->mo_grid = io_grid.
  ENDMETHOD.

  METHOD sort_criteria.
* The sorts become the grid's sort criteria, with their subtotals.
    LOOP AT get_sorts( )->get( ) INTO DATA(ls_sort).
      APPEND VALUE #( spos       = sy-tabix
                      fieldname  = ls_sort-columnname
                      up         = xsdbool( ls_sort-r_sort->get_sequence( ) <> if_salv_c_sort=>sort_down )
                      down       = xsdbool( ls_sort-r_sort->get_sequence( ) = if_salv_c_sort=>sort_down )
                      subtot     = ls_sort-r_sort->is_subtotalled( )
                      comp       = ls_sort-r_sort->is_subtotal_compressed( )
                      obligatory = ls_sort-r_sort->is_obligatory( )
                      group      = SWITCH #( ls_sort-r_sort->get_group( )
                        WHEN if_salv_c_sort=>group_with_newpage THEN '*'
                        WHEN if_salv_c_sort=>group_with_underline THEN 'UL' ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD filter_criteria.
    LOOP AT get_filters( )->get( ) INTO DATA(ls_filter).
      LOOP AT ls_filter-r_filter->get( ) INTO DATA(lo_selopt).
        APPEND VALUE #( fieldname = ls_filter-columnname
                        sign      = lo_selopt->get_sign( )
                        option    = lo_selopt->get_option( )
                        low       = lo_selopt->get_low( )
                        high      = lo_selopt->get_high( ) ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD on_grid_after_command.
    adopt_user_changes( ).
  ENDMETHOD.

  METHOD adopt_user_changes.
* What the user sorts, filters, totals or hides in the grid is in the object
* model afterwards, where the program can read it.
    DATA(lt_fieldcat) = mo_grid->mt_fieldcatalog.
    SORT lt_fieldcat STABLE BY col_pos.
    LOOP AT lt_fieldcat INTO DATA(ls_fieldcat).
      TRY.
          mo_columns->set_column_position( columnname = ls_fieldcat-fieldname
                                           position   = lines( lt_fieldcat ) ).
          DATA(lo_column) = mo_columns->get_column( ls_fieldcat-fieldname ).
          IF lo_column->is_visible( ) = ls_fieldcat-no_out.
            lo_column->set_visible( xsdbool( ls_fieldcat-no_out = abap_false ) ).
          ENDIF.
        CATCH cx_salv_not_found.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
    get_aggregations( )->adopt( lt_fieldcat ).
    IF sort_criteria( ) <> mo_grid->mt_sort.
      adopt_sorts( ).
    ENDIF.
    IF filter_criteria( ) <> mo_grid->mt_filter.
      adopt_filters( ).
    ENDIF.
    adopt_display( mo_grid->ms_layout ).
    DATA(lo_layout) = get_layout( ).
    lo_layout->ms_current_layout = VALUE #( layout = mo_grid->ms_variant-variant
                                            text   = mo_grid->ms_variant-text ).
  ENDMETHOD.

  METHOD adopt_display.
    DATA(lo_settings) = get_display_settings( ).
    lo_settings->set_striped_pattern( is_layout-zebra ).
    lo_settings->set_no_merging( is_layout-no_merging ).
    lo_settings->set_horizontal_lines( xsdbool( is_layout-no_hgridln = abap_false ) ).
    lo_settings->set_vertical_lines( xsdbool( is_layout-no_vgridln = abap_false ) ).
    get_aggregations( )->set_aggregation_before_items( is_layout-totals_bef ).
    get_columns( )->set_headers_visible( xsdbool( is_layout-no_headers = abap_false ) ).
    get_columns( )->set_optimize( xsdbool( is_layout-cwidth_opt IS NOT INITIAL ) ).
  ENDMETHOD.

  METHOD adopt_sorts.
* The settings the grid does not offer stay with the column.
    DATA(lt_old) = get_sorts( )->get( ).
    mo_sorts->clear( ).
    LOOP AT mo_grid->mt_sort INTO DATA(ls_sort).
      TRY.
          DATA(lo_sort) = mo_sorts->add_sort(
            columnname = ls_sort-fieldname
            sequence   = COND #( WHEN ls_sort-down = abap_true THEN if_salv_c_sort=>sort_down ELSE if_salv_c_sort=>sort_up )
            subtotal   = ls_sort-subtot ).
          IF ls_sort-comp = abap_true.
            mo_sorts->set_compressed_subtotal( ls_sort-fieldname ).
          ENDIF.
          READ TABLE lt_old INTO DATA(ls_old) WITH KEY columnname = ls_sort-fieldname.
          IF sy-subrc = 0.
            lo_sort->set_group( ls_old-r_sort->get_group( ) ).
            lo_sort->set_obligatory( ls_old-r_sort->is_obligatory( ) ).
          ENDIF.
        CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD adopt_filters.
    get_filters( )->clear( ).
    LOOP AT mo_grid->mt_filter INTO DATA(ls_filter).
      TRY.
* A column can have several conditions.
          IF line_exists( mo_filters->mt_filters[ columnname = ls_filter-fieldname ] ).
            mo_filters->get_filter( ls_filter-fieldname )->add_selopt(
              sign   = ls_filter-sign
              option = ls_filter-option
              low    = CONV #( ls_filter-low )
              high   = CONV #( ls_filter-high ) ).
            CONTINUE.
          ENDIF.
          mo_filters->add_filter( columnname = ls_filter-fieldname
                                  sign       = ls_filter-sign
                                  option     = ls_filter-option
                                  low        = CONV #( ls_filter-low )
                                  high       = CONV #( ls_filter-high ) ).
        CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD field_catalog.
    DATA lo_table_descr TYPE REF TO cl_abap_tabledescr.
    DATA lo_line_descr TYPE REF TO cl_abap_datadescr.
    DATA lo_struct_descr TYPE REF TO cl_abap_structdescr.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA ls_fieldcat TYPE lvc_s_fcat.
    DATA ls_ddic TYPE dfies.
    FIELD-SYMBOLS <lt_table> TYPE ANY TABLE.

    IF mr_table IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mr_table->* TO <lt_table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lo_table_descr ?= cl_abap_typedescr=>describe_by_data( <lt_table> ).
    lo_line_descr = lo_table_descr->get_table_line_type( ).
    IF lo_line_descr->kind = cl_abap_typedescr=>kind_struct.
      lo_struct_descr ?= lo_line_descr.
    ENDIF.

    LOOP AT mo_columns->get( ) INTO DATA(ls_column).
      CLEAR: ls_fieldcat, ls_ddic, lo_type.
      ls_fieldcat-col_pos = sy-tabix.
      ls_fieldcat-fieldname = ls_column-columnname.
      IF lo_struct_descr IS BOUND.
        lo_struct_descr->get_component_type(
          EXPORTING
            p_name              = ls_column-columnname
          RECEIVING
            p_descr_ref         = lo_type
          EXCEPTIONS
            component_not_found = 1
            OTHERS              = 2 ).
        IF sy-subrc <> 0.
          CLEAR lo_type.
        ENDIF.
      ELSE.
        lo_type = lo_line_descr.
      ENDIF.
* Only elementary fields have a cell value. Tables such as a color column
* are read through the layout, never printed.
      IF lo_type IS NOT BOUND OR lo_type->kind <> cl_abap_typedescr=>kind_elem.
        ls_fieldcat-tech = abap_true.
      ELSE.
        ls_fieldcat-inttype = SWITCH #( lo_type->type_kind
          WHEN cl_abap_typedescr=>typekind_int1
            OR cl_abap_typedescr=>typekind_int2
            OR cl_abap_typedescr=>typekind_int8 THEN 'I'
          WHEN cl_abap_typedescr=>typekind_decfloat16
            OR cl_abap_typedescr=>typekind_decfloat34 THEN 'P'
          ELSE lo_type->type_kind ).
        ls_ddic = ddic_field( lo_type ).
      ENDIF.

* A reference to a dictionary field wins over the type of the column.
      IF ls_column-r_column->get_ddic_reference( ) IS NOT INITIAL.
        DATA(ls_referenced) = referenced_field( ls_column-r_column->get_ddic_reference( ) ).
        IF ls_referenced IS NOT INITIAL.
          ls_ddic = ls_referenced.
        ENDIF.
      ENDIF.
      ls_column-r_column->fill_by_dfies( ls_ddic ).
      ls_fieldcat-scrtext_l = ls_column-r_column->get_long_text( ).
      ls_fieldcat-scrtext_m = ls_column-r_column->get_medium_text( ).
      ls_fieldcat-scrtext_s = ls_column-r_column->get_short_text( ).
      ls_fieldcat-coltext = ls_column-r_column->header_text( ).
      ls_column-r_column->format_fieldcat( CHANGING cs_fieldcat = ls_fieldcat ).
      IF ls_column-r_column->is_technical( ) = abap_true.
        ls_fieldcat-tech = abap_true.
      ENDIF.
      IF ls_column-r_column->is_visible( ) = abap_false.
        ls_fieldcat-no_out = abap_true.
      ENDIF.
      IF mo_aggregations IS BOUND.
        ls_fieldcat-do_sum = mo_aggregations->do_sum( ls_column-columnname ).
        ls_fieldcat-no_sum = xsdbool( mo_aggregations->is_aggregation_allowed( ls_column-columnname ) = abap_false ).
      ENDIF.
      APPEND ls_fieldcat TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD pass_functions.
    io_grid->mv_status_program = mv_status_program.
    io_grid->mv_status_name = mv_status_name.
    io_grid->mt_toolbar_left = application_toolbar( iv_left = abap_true ).
    IF mo_popup IS BOUND.
      INSERT VALUE #( function  = c_continue
                      icon      = 'ICON_SYSTEM_OKAY'
                      quickinfo = 'Continue' ) INTO io_grid->mt_toolbar_left INDEX 1.
    ENDIF.
    io_grid->mt_toolbar = application_toolbar( iv_left = abap_false ).
    CLEAR io_grid->mt_disabled_functions.
    IF mo_functions IS BOUND.
      LOOP AT mo_functions->mt_functions INTO DATA(ls_function) WHERE function IS BOUND.
        IF ls_function-function->get_enable( ) = abap_false.
          APPEND ls_function-name TO io_grid->mt_disabled_functions.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD pass_links.
    CLEAR io_grid->mt_hyperlinks.
    CLEAR et_tooltips.
    IF mo_functional_settings IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT mo_functional_settings->get_hyperlinks( )->get( ) INTO DATA(ls_hyperlink).
      APPEND VALUE #( handle = ls_hyperlink-handle
                      href   = ls_hyperlink-r_hyperlink->get_hyperlink( ) ) TO io_grid->mt_hyperlinks.
    ENDLOOP.
    LOOP AT mo_functional_settings->get_tooltips( )->get( ) INTO DATA(ls_tooltip).
      APPEND VALUE #( type  = ls_tooltip-type
                      value = ls_tooltip-value
                      text  = ls_tooltip-r_tooltip->get_tooltip( ) ) TO et_tooltips.
    ENDLOOP.
  ENDMETHOD.

  METHOD own_cells.
* Rows can carry the type and the link of their cells in tables of their own.
    DATA lt_values TYPE salv_t_int4_column.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <values> TYPE salv_t_int4_column.

    ASSIGN mr_table->* TO <table>.
    DATA(lv_index) = 0.
    LOOP AT <table> ASSIGNING <row>.
      lv_index = lv_index + 1.
      LOOP AT VALUE string_table( ( |{ mo_columns->get_cell_type_column( ) }| )
                                  ( |{ mo_columns->get_hyperlink_entry_column( ) }| ) ) INTO DATA(lv_column).
        DATA(lv_links) = xsdbool( sy-tabix = 2 ).
        CLEAR lt_values.
        IF is_table_column( CONV #( lv_column ) ) = abap_true.
          ASSIGN COMPONENT lv_column OF STRUCTURE <row> TO <values>.
          IF sy-subrc = 0.
            lt_values = <values>.
          ENDIF.
        ENDIF.
        LOOP AT lt_values INTO DATA(ls_value).
          APPEND VALUE #( row       = lv_index
                          fieldname = ls_value-columnname
                          cell_type = COND #( WHEN lv_links = abap_false THEN ls_value-value )
                          handle    = COND #( WHEN lv_links = abap_true THEN ls_value-value ) ) TO result.
        ENDLOOP.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_table_column.
    DATA lo_table_descr TYPE REF TO cl_abap_tabledescr.
    DATA lo_struct_descr TYPE REF TO cl_abap_structdescr.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    FIELD-SYMBOLS <lt_table> TYPE ANY TABLE.

    IF mr_table IS NOT BOUND OR iv_columnname IS INITIAL.
      RETURN.
    ENDIF.
    ASSIGN mr_table->* TO <lt_table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lo_table_descr ?= cl_abap_typedescr=>describe_by_data( <lt_table> ).
    IF lo_table_descr->get_table_line_type( )->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.
    lo_struct_descr ?= lo_table_descr->get_table_line_type( ).
    lo_struct_descr->get_component_type(
      EXPORTING
        p_name              = iv_columnname
      RECEIVING
        p_descr_ref         = lo_type
      EXCEPTIONS
        component_not_found = 1
        OTHERS              = 2 ).
    result = xsdbool( sy-subrc = 0 AND lo_type->kind = cl_abap_typedescr=>kind_table ).
  ENDMETHOD.

  METHOD referenced_field.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_component TYPE REF TO cl_abap_datadescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.

    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = is_reference-table
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.
    lo_struct ?= lo_type.
    lo_struct->get_component_type(
      EXPORTING
        p_name              = is_reference-field
      RECEIVING
        p_descr_ref         = lo_component
      EXCEPTIONS
        component_not_found = 1
        OTHERS              = 2 ).
    IF sy-subrc = 0.
      result = ddic_field( lo_component ).
    ENDIF.
  ENDMETHOD.

  METHOD ddic_field.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.

    IF io_type->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.
    lo_element ?= io_type.
* A type of the program itself has technical attributes only.
    IF io_type->is_ddic_type( ) = abap_false.
      result-inttype = io_type->type_kind.
      result-intlen = io_type->length.
      result-decimals = io_type->decimals.
      result-outputlen = lo_element->output_length.
      result-datatype = SWITCH #( io_type->type_kind
        WHEN cl_abap_typedescr=>typekind_char THEN 'CHAR'
        WHEN cl_abap_typedescr=>typekind_num THEN 'NUMC'
        WHEN cl_abap_typedescr=>typekind_date THEN 'DATS'
        WHEN cl_abap_typedescr=>typekind_time THEN 'TIMS'
        WHEN cl_abap_typedescr=>typekind_packed THEN 'DEC'
        WHEN cl_abap_typedescr=>typekind_int THEN 'INT4'
        WHEN cl_abap_typedescr=>typekind_float THEN 'FLTP'
        WHEN cl_abap_typedescr=>typekind_hex THEN 'RAW'
        WHEN cl_abap_typedescr=>typekind_string THEN 'STRG'
        WHEN cl_abap_typedescr=>typekind_xstring THEN 'RSTR' ).
      RETURN.
    ENDIF.
    lo_element->get_ddic_field(
      RECEIVING
        p_flddescr   = result
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3 ).
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.
  ENDMETHOD.

  METHOD toolbar_excluding.
* SALV is read-only, so only its display functions can appear, and only the
* ones the program enabled. With none enabled the table has no toolbar.
    DATA(lv_offered) = abap_false.
    LOOP AT VALUE ui_functions(
        ( cl_gui_alv_grid=>mc_fc_detail )
        ( cl_gui_alv_grid=>mc_fc_sort_asc )
        ( cl_gui_alv_grid=>mc_fc_sort_dsc )
        ( cl_gui_alv_grid=>mc_fc_find )
        ( cl_gui_alv_grid=>mc_fc_find_more )
        ( cl_gui_alv_grid=>mc_fc_filter )
        ( cl_gui_alv_grid=>mc_fc_delete_filter )
        ( cl_gui_alv_grid=>mc_fc_sum )
        ( cl_gui_alv_grid=>mc_fc_average )
        ( cl_gui_alv_grid=>mc_fc_minimum )
        ( cl_gui_alv_grid=>mc_fc_maximum )
        ( cl_gui_alv_grid=>mc_fc_subtot )
        ( cl_gui_alv_grid=>mc_fc_auf )
        ( cl_gui_alv_grid=>mc_fc_print_back )
        ( cl_gui_alv_grid=>mc_fc_print_prev )
        ( cl_gui_alv_grid=>mc_fc_view_grid )
        ( cl_gui_alv_grid=>mc_fc_call_xxl )
        ( cl_gui_alv_grid=>mc_fc_pc_file )
        ( cl_gui_alv_grid=>mc_fc_html )
        ( cl_gui_alv_grid=>mc_fc_current_variant )
        ( cl_gui_alv_grid=>mc_fc_load_variant )
        ( cl_gui_alv_grid=>mc_fc_save_variant )
        ( cl_gui_alv_grid=>mc_fc_maintain_variant ) ) INTO DATA(lv_code).
      IF mo_functions IS BOUND AND mo_functions->is_visible( lv_code ) = abap_true.
        lv_offered = abap_true.
      ELSE.
        APPEND lv_code TO result.
      ENDIF.
    ENDLOOP.
* A popup has room for one button of each kind.
    IF mo_popup IS BOUND.
      result = VALUE #( BASE result
        ( cl_gui_alv_grid=>mc_fc_find_more )
        ( cl_gui_alv_grid=>mc_fc_delete_filter )
        ( cl_gui_alv_grid=>mc_fc_average )
        ( cl_gui_alv_grid=>mc_fc_minimum )
        ( cl_gui_alv_grid=>mc_fc_maximum )
        ( cl_gui_alv_grid=>mc_fc_subtot )
        ( cl_gui_alv_grid=>mc_fc_auf )
        ( cl_gui_alv_grid=>mc_fc_print_prev )
        ( cl_gui_alv_grid=>mc_mb_view )
        ( cl_gui_alv_grid=>mc_mb_export )
        ( cl_gui_alv_grid=>mc_fc_load_variant )
        ( cl_gui_alv_grid=>mc_fc_save_variant )
        ( cl_gui_alv_grid=>mc_fc_maintain_variant ) ).
    ENDIF.
    IF lv_offered = abap_false.
      result = VALUE #( ( cl_gui_alv_grid=>mc_fc_excl_all ) ).
    ENDIF.
  ENDMETHOD.

  METHOD application_toolbar.
    IF mo_functions IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT mo_functions->mt_functions INTO DATA(ls_function).
      DATA(lv_left) = xsdbool( ls_function-function->get_position( ) = if_salv_c_function_position=>left_of_salv_functions ).
      IF ls_function-function->get_salv_function( ) = abap_true
          OR ls_function-function->get_visible( ) = abap_false
          OR lv_left <> iv_left.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( function  = ls_function-name
                      icon      = ls_function-function->get_icon( )
                      text      = ls_function-function->get_text( )
                      quickinfo = ls_function-function->get_tooltip( )
                      disabled  = xsdbool( ls_function-function->get_enable( ) = abap_false ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS test1 FOR TESTING.
    METHODS fullscreen_salv_transport FOR TESTING RAISING cx_salv_not_found cx_salv_data_error cx_salv_existing.
    METHODS on_salv_function FOR EVENT added_function OF cl_salv_events_table IMPORTING e_salv_function.
    DATA mv_salv_function TYPE string.
    METHODS cfw_lifecycle FOR TESTING.
    METHODS textedit_roundtrip FOR TESTING.
    METHODS textedit_text_as_stream FOR TESTING.
    METHODS textedit_line_text FOR TESTING.
    METHODS container_and_column_state FOR TESTING.
    METHODS alv_editable_metadata FOR TESTING.
    METHODS alv_sort_filter_total FOR TESTING.
    METHODS alv_total_decimal_places FOR TESTING.
    METHODS alv_subtotals FOR TESTING.
    METHODS calendar_week_navigator FOR TESTING.
    METHODS dialogbox_nested_surface FOR TESTING.
    METHODS picture_safe_state FOR TESTING.
    METHODS html_control_snapshot FOR TESTING.
    METHODS html_control_registry FOR TESTING.
    METHODS alv_tree_outtab_roundtrip FOR TESTING.
    METHODS alv_tree_find_filter FOR TESTING.
    METHODS alv_tree_context_menu FOR TESTING.
    METHODS on_tree_node_context FOR EVENT node_context_menu_request OF cl_gui_alv_tree
      IMPORTING node_key menu.
    METHODS on_tree_item_context FOR EVENT item_context_menu_request OF cl_gui_alv_tree
      IMPORTING node_key fieldname menu.
    DATA mv_tree_context TYPE string.
    METHODS simple_tree_renders_nodes FOR TESTING.
    METHODS column_tree_renders_hierarchy FOR TESTING.
    METHODS html_alv_structured_rows FOR TESTING.
    METHODS html_alv_formatting FOR TESTING.
    METHODS control_capability_boundary FOR TESTING.
    METHODS html_viewer_sapevent FOR TESTING.
    METHODS html_viewer_without_sapevent FOR TESTING.
    METHODS html_viewer_sapevent_form FOR TESTING.
    METHODS html_viewer_sapevent_postdata FOR TESTING.
    METHODS on_sapevent FOR EVENT sapevent OF cl_gui_html_viewer
      IMPORTING action getdata postdata query_table.
    DATA mv_sapevent_action TYPE string.
    DATA mv_sapevent_getdata TYPE string.
    DATA mt_sapevent_postdata TYPE cnht_post_data_tab.
    DATA mt_sapevent_query TYPE cnht_query_table.

    METHODS viewer_html
      IMPORTING
        iv_document    TYPE string
        iv_register    TYPE abap_bool
        iv_transport   TYPE abap_bool
      RETURNING
        VALUE(rv_html) TYPE string.

ENDCLASS.

CLASS cl_gui_cfw DEFINITION LOCAL FRIENDS ltcl_test.

CLASS lcl_test_grid DEFINITION INHERITING FROM cl_gui_alv_grid.
  PUBLIC SECTION.
    METHODS show_boundary
      IMPORTING
        heading     TYPE string
        explanation TYPE string.
ENDCLASS.

CLASS lcl_test_grid IMPLEMENTATION.
  METHOD show_boundary.
    show_capability_boundary(
      heading     = heading
      explanation = explanation ).
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD on_salv_function.
    mv_salv_function = e_salv_function.
  ENDMETHOD.

  METHOD fullscreen_salv_transport.
    TYPES: BEGIN OF ty_row, name TYPE string, END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lo_salv TYPE REF TO cl_salv_table.
    zcl_gg_gui_runtime=>clear( ).
    lt_rows = VALUE #( ( name = 'Hide' ) ( name = 'Keep' ) ( name = 'Keep' ) ).
    cl_salv_table=>factory( IMPORTING r_salv_table = lo_salv CHANGING t_table = lt_rows ).
    lo_salv->get_functions( )->add_function( name     = 'ZGO'
                                             text     = 'Go'
                                             tooltip  = 'Go'
                                             position = 1 ).
    lo_salv->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>multiple ).
    lo_salv->get_filters( )->add_filter( columnname = 'NAME'
                                         sign       = 'I'
                                         option     = 'EQ'
                                         low        = 'Keep' ).
    SET HANDLER on_salv_function FOR lo_salv->get_event( ).
    DATA(lv_html) = lo_salv->get_html( ).
    FIND REGEX 'name="gg-ctl:([^:"]+):present"' IN lv_html SUBMATCHES DATA(lv_id).
    cl_abap_unit_assert=>assert_not_initial( lv_id ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_html CS 'name="gg_control_event"' ) ).
    cl_gui_cfw=>receive_frontend( event  = ''
                                  values = VALUE #(
      ( name = |gg-ctl:{ lv_id }:present| value = 'X' )
      ( name = |gg-ctl:{ lv_id }:row:1| value = 'X' ) ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_abap_unit_assert=>assert_equals( act = lo_salv->get_selections( )->get_selected_rows( )
      exp                                   = VALUE salv_t_row( ( 2 ) ) ).
    cl_gui_cfw=>receive_frontend( event = lv_id && '|FUNCTION|ZGO'
      values                            = VALUE #( ( name = |gg-ctl:{ lv_id }:present| value = 'X' ) ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>dispatch_pending( ).
    cl_abap_unit_assert=>assert_equals( act = mv_salv_function
                                        exp = 'ZGO' ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.


  METHOD test1.

    DATA lv_xpixel TYPE i.

    lv_xpixel = cl_gui_cfw=>compute_pixel_from_metric( x_or_y = 'X'
                                                       in     = 1 ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_xpixel
      exp = 1 ).

  ENDMETHOD.

  METHOD cfw_lifecycle.
    DATA lv_rc TYPE i.
    DATA lv_return_code TYPE i.

    cl_gui_cfw=>reset( ).
    cl_gui_cfw=>set_new_ok_code(
      EXPORTING
        new_code = 'BACK'
      IMPORTING
        rc       = lv_rc ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_rc
      exp = 0 ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_gui_cfw=>get_new_ok_code( )
      exp = 'BACK' ).
    cl_gui_cfw=>dispatch( IMPORTING return_code = lv_return_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_return_code
      exp = 0 ).
    cl_gui_cfw=>dispatch( IMPORTING return_code = lv_return_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_return_code
      exp = cl_gui_cfw=>rc_noevent ).
    cl_gui_cfw=>flush( ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_gui_cfw=>get_flush_count( )
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_gui_cfw=>get_update_count( )
      exp = 1 ).
  ENDMETHOD.

  METHOD textedit_roundtrip.
    DATA lt_input TYPE string_table.
    DATA lt_output TYPE string_table.
    DATA lv_modified TYPE i.
    DATA lv_from_line TYPE i.
    DATA lv_from_pos TYPE i.
    DATA lv_to_line TYPE i.
    DATA lv_to_pos TYPE i.
    DATA lv_text TYPE string.
    DATA lv_file_result TYPE abap_bool.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'TEXTEDIT-ROUNDTRIP' ).
    DATA(lo_editor) = NEW cl_gui_textedit( parent = lo_root ).
    lo_editor->set_toolbar_mode( cl_gui_textedit=>true ).
    lo_editor->set_statusbar_mode( cl_gui_textedit=>true ).
    lo_editor->set_font_fixed( cl_gui_textedit=>true ).
    lo_editor->set_wordwrap_behavior(
      wordwrap_mode              = cl_gui_textedit=>wordwrap_at_fixed_position
      wordwrap_position          = 72
      wordwrap_to_linebreak_mode = 1 ).
    lo_editor->protect_lines( from_line = 1
                              to_line   = 1 ).
    lt_input = VALUE #( ( `first` ) ( `second` ) ( `third` ) ).
    lo_editor->set_text_as_r3table( lt_input ).
    lo_editor->get_text_as_r3table(
      IMPORTING
        table       = lt_output
        is_modified = lv_modified ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_output )
      exp = 3 ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_output[ 2 ]
      exp = 'second' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_modified
      exp = 1 ).
    lo_editor->go_to_line( 99 ).
    lo_editor->get_selection_pos(
      IMPORTING
        from_line = lv_from_line
        to_line   = lv_to_line ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_from_line
      exp = 3 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_to_line
      exp = 3 ).
    lo_editor->set_selection_pos( from_line = 2
                                  from_pos  = 1
                                  to_line   = 3
                                  to_pos    = 2 ).
    lo_editor->get_selection_pos(
      IMPORTING
        from_line = lv_from_line
        from_pos  = lv_from_pos
        to_line   = lv_to_line
        to_pos    = lv_to_pos ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_from_line
      exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_from_pos
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_to_line
      exp = 3 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_to_pos
      exp = 2 ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-textedit-toolbar' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-textedit-tool-button' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'COMMAND:TEXTEDIT_CUT' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-textedit-statusbar' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Li 3, Co 3' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Ln 1 - Ln 3 of 3 lines' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-wordwrap-position="72"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-protected-from="1"' ) ).

    DATA(lv_host_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'TEXTEDIT-ROUNDTRIP' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_host_html CS 'gg-textedit-shell' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_host_html CS 'height:100%' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_host_html CS 'height:42px' ) ).

    lo_editor->delete_text( ).
    lo_editor->get_textstream(
      IMPORTING
        text        = lv_text
        is_modified = lv_modified ).
    cl_abap_unit_assert=>assert_initial( lv_text ).
    lv_file_result = lo_editor->open_local_file( filename = 'C:\\desktop\\text.txt' ).
    cl_abap_unit_assert=>assert_false( act = lv_file_result ).
    lv_file_result = lo_editor->save_as_local_file( filename = 'C:\\desktop\\text.txt' ).
    cl_abap_unit_assert=>assert_false( act = lv_file_result ).
  ENDMETHOD.

  METHOD textedit_text_as_stream.
    DATA lt_output TYPE string_table.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'TEXTEDIT-STREAM' ).
    DATA(lo_editor) = NEW cl_gui_textedit( parent = lo_root ).
    lo_editor->set_text_as_stream( VALUE string_table( ( `first` ) ( `second` ) ) ).
    lo_editor->get_text_as_stream(
      EXPORTING
        only_when_modified     = cl_gui_textedit=>false
      IMPORTING
        text                   = lt_output
      EXCEPTIONS
        error_dp               = 1
        error_cntl_call_method = 2 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( act = lt_output
                                        exp = VALUE string_table( ( `first` ) ( `second` ) ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD textedit_line_text.
    DATA lv_line TYPE c LENGTH 72.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'TEXTEDIT-LINE' ).
    DATA(lo_editor) = NEW cl_gui_textedit( parent = lo_root ).
    lo_editor->set_text_as_r3table( VALUE string_table( ( `first` ) ( `second` ) ) ).
    lo_editor->get_line_text(
      EXPORTING
        line_number            = 2
      IMPORTING
        text                   = lv_line
      EXCEPTIONS
        error_cntl_call_method = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( act = lv_line
                                        exp = 'second' ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD container_and_column_state.
    DATA(lv_heading) = VALUE treev_hhdr(
      heading = 'Hierarchy'
      tooltip = 'Tree heading'
      width   = 180 ).

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'NAMED-ROOT' ).
    DATA(lo_tree) = NEW cl_gui_column_tree(
      parent                = lo_root
      node_selection_mode   = cl_tree_control_base=>node_sel_mode_single
      item_selection        = abap_true
      hierarchy_column_name = 'TREE'
      hierarchy_header      = lv_heading ).
    lo_tree->add_column(
      name        = 'DETAIL'
      width       = 120
      header_text = 'Detail' ).
    lo_tree->hierarchy_header_set_text( 'Updated hierarchy' ).
    lo_tree->column_set_hidden( column_name = 'DETAIL'
                                hidden      = abap_false ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'name=NAMED-ROOT' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Updated hierarchy' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-column-name="DETAIL"' ) ).
  ENDMETHOD.

  METHOD alv_editable_metadata.
    TYPES: BEGIN OF ty_row,
             flag TYPE c LENGTH 1,
             note TYPE string,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.
    DATA lt_columns TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lt_selected_columns TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'ALV-ROOT' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_root ).
    APPEND VALUE #( flag = 'X' note = 'edit me' ) TO lt_rows.
    APPEND VALUE #( fieldname = 'FLAG' coltext = 'Flag' checkbox = 'X' ) TO lt_fcat.
    APPEND VALUE #( fieldname = 'NOTE' coltext = 'Note' edit = 'X' hotspot = 'X' ) TO lt_fcat.
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).
    APPEND 2 TO lt_columns.
    lo_grid->set_selected_columns( it_col_table = lt_columns ).
    lo_grid->get_selected_columns( IMPORTING et_index_columns = lt_selected_columns ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_equals(
      act = lt_selected_columns[ 1 ]
      exp = 2 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'type="checkbox"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'value="edit me"' ) ).
  ENDMETHOD.

  METHOD alv_sort_filter_total.
    TYPES: BEGIN OF ty_row,
             carrier TYPE c LENGTH 3,
             seats   TYPE i,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.
    DATA lt_filtered TYPE lvc_t_fidx.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'ALV-CRITERIA' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_root ).
    lt_rows = VALUE #( ( carrier = 'LH' seats = 180 )
                       ( carrier = 'UA' seats = 210 )
                       ( carrier = 'LH' seats = 160 ) ).
    lt_fcat = VALUE #( ( fieldname = 'CARRIER' coltext = 'Carrier' )
                       ( fieldname = 'SEATS' coltext = 'Seats' do_sum = 'X' ) ).
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).
    lo_grid->set_filter_criteria( VALUE #( ( fieldname = 'CARRIER'
                                             sign      = 'I'
                                             option    = 'CP'
                                             low       = 'L*' ) ) ).
    lo_grid->set_sort_criteria( VALUE #( ( fieldname = 'SEATS'
                                           down      = 'X'
                                           spos      = 1 ) ) ).
    lo_grid->get_filtered_entries( IMPORTING et_filtered_entries = lt_filtered ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_filtered )
      exp = 1 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>180</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>160</td>' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '>210</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-grid-total' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>340</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv-tool-button' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Refresh"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Sort ascending"' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD picture_safe_state.
    DATA lv_result TYPE i.
    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'PICTURE-ROOT' ).
    DATA(lo_picture) = NEW cl_gui_picture( parent = lo_root ).
    lo_picture->load_picture_from_url(
      EXPORTING
        url    = 'javascript:alert(1)'
      IMPORTING
        result = lv_result ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_result
      exp = 0 ).
    DATA(lv_rejected_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_rejected_html CS 'data-picture-state="rejected"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_rejected_html CS 'src="javascript:' ) ).
    lo_picture->load_picture_from_url_async( '/assets/icons/refresh.svg' ).
    lo_picture->set_display_mode( cl_gui_picture=>display_mode_fit_center ).
    lo_picture->set_3d_border( 1 ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'src="/assets/icons/refresh.svg"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-picture-state="loaded"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-display-mode="4"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'object-fit:contain' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'javascript:' ) ).
  ENDMETHOD.

  METHOD html_control_snapshot.
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ROOT' ).
    DATA(lo_textedit) = NEW cl_gui_textedit(
      parent                     = lo_container
      wordwrap_to_linebreak_mode = 0 ).
    lo_textedit->set_textstream( '<unsafe>' ).
    lo_textedit->set_position( left   = 4
                               top    = 5
                               width  = 120
                               height = 30 ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<textarea' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '&lt;unsafe&gt;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'left:4px;top:5px' ) ).
  ENDMETHOD.

  METHOD html_control_registry.
    DATA lv_node TYPE lvc_nkey.
    DATA lt_rows TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.
    DATA lt_html TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lt_salv_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lo_salv TYPE REF TO cl_salv_table.
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'REGISTRY' ).
    DATA(lo_calendar) = NEW cl_gui_calendar( parent     = lo_container
                                             focus_date = '20260828' ).
    lo_calendar->set_selection( date_begin = '20260828'
                                date_end   = '20260829' ).
    DATA(lo_tree) = NEW cl_gui_alv_tree( parent = lo_container ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = ''
        i_relationship   = cl_tree_control_base=>relat_first_child
        i_node_text      = '<root>'
      IMPORTING
        e_new_node_key   = lv_node ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_container ).
    DATA(lo_viewer) = NEW cl_gui_html_viewer( parent = lo_container ).
    DATA(lo_picture) = NEW cl_gui_picture( parent = lo_container ).
    APPEND '<row>' TO lt_rows.
    APPEND VALUE #( fieldname = 'VALUE' coltext = 'Value' ) TO lt_fcat.
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).
    APPEND '<script>alert(1)</script>' TO lt_html.
    lo_viewer->load_data( CHANGING data_table = lt_html ).
    lo_picture->load_picture_from_url( url = 'javascript:alert(1)' ).
    APPEND 1 TO lt_salv_rows.
    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_salv
      CHANGING
        t_table      = lt_salv_rows ).
    lo_salv->set_list_header( 'SALV & table' ).
    lo_salv->display( ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-calendar-week-grid' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'type="date"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'role="tree"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-tree-node gg-state' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-grid-row gg-state' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-state-readonly' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="ALV toolbar" data-toolbar-scope="control"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'sandbox=""' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'javascript:' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lo_salv->get_html( ) CS 'SALV &amp; table' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="gg-alv"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '<root>' ) ).
    zcl_gg_gui_runtime=>clear_external_html( ).
  ENDMETHOD.

  METHOD calendar_week_navigator.
    DATA lv_april_offset TYPE i.
    DATA lv_january_offset TYPE i.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'CALENDAR-WEEK-NAVIGATOR' ).
    DATA(lo_calendar) = NEW cl_gui_calendar(
      parent         = lo_root
      view_style     = 4
      focus_date     = '20260824'
      display_months = 3
      week_begin_day = 1 ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'CALENDAR-WEEK-NAVIGATOR' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-month-count="10"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'rowspan="2">WN</th>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>2026/4</th>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>2027/1</th>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>MO</th>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>SU</th>' ) ).
* The focus date decides what is shown; it is no selection.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-date="20260824" aria-selected="false"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'type="date"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'data-date-range="/"' ) ).
    FIND FIRST OCCURRENCE OF '>2026/4</th>' IN lv_html MATCH OFFSET lv_april_offset.
    FIND FIRST OCCURRENCE OF '>2027/1</th>' IN lv_html MATCH OFFSET lv_january_offset.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_april_offset < lv_january_offset ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD dialogbox_nested_surface.
    DATA lv_html TYPE string.
    DATA lv_textedit_count TYPE i.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'DIALOG-HOST' ).
    DATA(lo_dialog) = NEW cl_gui_dialogbox_container(
      parent  = lo_root
      left    = 80
      top     = 60
      width   = 600
      height  = 320
      caption = 'SAP GUI modeless control dialog' ).
    DATA(lo_editor) = NEW cl_gui_textedit( parent = lo_dialog ).
    lo_editor->set_textstream( 'The owning dynpro remains active.' ).
    lv_html = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'DIALOG-HOST' ).
    FIND ALL OCCURRENCES OF 'data-control-kind="TEXTEDIT"' IN lv_html MATCH COUNT lv_textedit_count.

    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = lv_textedit_count ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="gg-dialog-title"><span>SAP GUI modeless control dialog</span>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |value="{ zcl_gg_gui_runtime=>get_control_id( control = lo_dialog ) }\|CLOSE"| ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="gg-dialog-body"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-dialog-width="600"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-dialog-height="320"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'The owning dynpro remains active.' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD alv_tree_outtab_roundtrip.
    DATA lt_rows TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA lo_toolbar TYPE REF TO cl_gui_toolbar.
    DATA lv_root TYPE lvc_nkey.
    DATA lv_leaf TYPE lvc_nkey.
    DATA lv_row TYPE string.
    DATA lv_outtab_line TYPE string.
    DATA ls_header TYPE treev_hhdr.
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV_TREE_OUTTAB' ).
    DATA(lo_tree) = NEW cl_gui_alv_tree( parent = lo_container ).

    APPEND 'row' TO lt_rows.
    ls_header = VALUE #( heading = 'Product hierarchy' width = 34 ).
    lo_tree->set_table_for_first_display(
      EXPORTING
        is_hierarchy_header = ls_header
      CHANGING
        it_outtab           = lt_rows
        it_fieldcatalog     = lt_fieldcat ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = space
        i_relationship   = cl_tree_control_base=>relat_last_child
        i_node_text      = 'Root'
      IMPORTING
        e_new_node_key   = lv_root ).
    lv_row = 'Row data'.
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = lv_root
        i_relationship   = cl_tree_control_base=>relat_last_child
        is_outtab_line   = lv_row
        i_node_text      = 'Leaf'
      IMPORTING
        e_new_node_key   = lv_leaf ).
    lo_tree->get_toolbar_object( IMPORTING er_toolbar = lo_toolbar ).
    lo_toolbar->add_button( fcode     = 'TEST'
                            icon      = '@00@'
                            butn_type = 0
                            text      = 'Tree action' ).
    lo_tree->frontend_update( ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'ALV_TREE_OUTTAB' ).

    lo_tree->get_outtab_line(
      EXPORTING
        i_node_key    = lv_leaf
      IMPORTING
        e_outtab_line = lv_outtab_line ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_outtab_line
      exp = lv_row ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Tree action' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-toolbar-button-type="0"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="wb-icon"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv-tree-toolbar-spacer' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'height:32px' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<table role="tree"' AND lv_html CS 'aria-label="ALV tree"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '<ul role="tree"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-node-key="TREE-1"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>Product hierarchy</th>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'style="width:221px;min-width:221px;max-width:221px"' ) ).
  ENDMETHOD.

  METHOD alv_tree_find_filter.
    TYPES: BEGIN OF ty_row,
             category TYPE string,
             detail   TYPE string,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA lv_root TYPE lvc_nkey.
    DATA lv_north TYPE lvc_nkey.
    DATA lv_south TYPE lvc_nkey.
    DATA lo_toolbar TYPE REF TO cl_gui_toolbar.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV-TREE-SEARCH' ).
    DATA(lo_tree) = NEW cl_gui_alv_tree( parent = lo_container ).
    lt_fieldcat = VALUE #(
      ( fieldname = 'CATEGORY' coltext = 'Category' )
      ( fieldname = 'DETAIL' coltext = 'Detail' ) ).
    lo_tree->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fieldcat ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = space
        i_relationship   = cl_tree_control_base=>relat_last_child
        i_node_text      = 'Parent'
      IMPORTING
        e_new_node_key   = lv_root ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = lv_root
        i_relationship   = cl_tree_control_base=>relat_last_child
        i_node_text      = 'North branch'
        is_outtab_line   = VALUE ty_row( category = 'North' detail = 'First' )
      IMPORTING
        e_new_node_key   = lv_north ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = lv_root
        i_relationship   = cl_tree_control_base=>relat_last_child
        i_node_text      = 'South branch'
        is_outtab_line   = VALUE ty_row( category = 'South' detail = 'Needle' )
      IMPORTING
        e_new_node_key   = lv_south ).
    lo_tree->get_toolbar_object( IMPORTING er_toolbar = lo_toolbar ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Filter"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Find"' ) ).

    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_toolbar ) && '|FUNCTION|&FILTER'
      values = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_gui_cfw=>process_frontend( )
      exp = 'S' ).
    lv_html = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'role="dialog" aria-label="FILTER"' ) ).
    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) && '|SEARCH|APPLY'
      values = VALUE #(
        ( name = |gg-ctl:{ zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) }:field| value = 'CATEGORY' )
        ( name = |gg-ctl:{ zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) }:option| value = 'CP' )
        ( name = |gg-ctl:{ zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) }:term| value = 'N*' ) ) ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_gui_cfw=>process_frontend( )
      exp = 'S' ).
    lv_html = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-node-key="{ lv_root }"| ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-node-key="{ lv_north }"| ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS |data-node-key="{ lv_south }"| ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="true"' ) ).

    cl_gui_cfw=>queue_browser_event(
      event    = 'TREE_TOGGLE'
      node_key = CONV string( lv_root )
      value    = 'false' ).
    cl_gui_cfw=>dispatch( ).
    lv_html = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="false"' ) ).

    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_toolbar ) && '|FUNCTION|&FILTER'
      values = VALUE #( ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) && '|SEARCH|CLEAR'
      values = VALUE #( ) ).
    cl_gui_cfw=>process_frontend( ).
    lv_html = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-node-key="{ lv_south }"| ) ).

    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_toolbar ) && '|FUNCTION|&FIND'
      values = VALUE #( ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>receive_frontend(
      event  = zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) && '|SEARCH|APPLY'
      values = VALUE #( ( name = |gg-ctl:{ zcl_gg_gui_runtime=>get_control_id( control = lo_tree ) }:term| value = 'needle' ) ) ).
    cl_gui_cfw=>process_frontend( ).
    lv_html = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-state-found' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-node-key="{ lv_south }"| ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="true"' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD on_tree_node_context.
    mv_tree_context = |NODE { node_key } { xsdbool( menu IS BOUND ) }|.
  ENDMETHOD.

  METHOD on_tree_item_context.
    mv_tree_context = |ITEM { node_key } { fieldname } { xsdbool( menu IS BOUND ) }|.
  ENDMETHOD.

  METHOD alv_tree_context_menu.
    DATA lt_rows TYPE STANDARD TABLE OF lvc_s_fcat WITH DEFAULT KEY.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA lv_node TYPE lvc_nkey.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV-TREE-CONTEXT' ).
    DATA(lo_tree) = NEW cl_gui_alv_tree( parent = lo_container ).
    lt_fieldcat = VALUE #( ( fieldname = 'COLTEXT' coltext = 'Text' ) ).
    lo_tree->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fieldcat ).
    lo_tree->add_node(
      EXPORTING
        i_relat_node_key = space
        i_relationship   = cl_tree_control_base=>relat_last_child
        i_node_text      = 'Root'
      IMPORTING
        e_new_node_key   = lv_node ).
    SET HANDLER on_tree_node_context FOR lo_tree.
    SET HANDLER on_tree_item_context FOR lo_tree.

    cl_gui_cfw=>queue_browser_event(
      event    = 'TREE_CONTEXT'
      node_key = CONV string( lv_node ) ).
    cl_gui_cfw=>dispatch( ).
    cl_abap_unit_assert=>assert_equals(
      act = mv_tree_context
      exp = |NODE { lv_node } X| ).

    cl_gui_cfw=>queue_browser_event(
      event     = 'TREE_CONTEXT'
      node_key  = CONV string( lv_node )
      fieldname = 'COLTEXT' ).
    cl_gui_cfw=>dispatch( ).
    cl_abap_unit_assert=>assert_equals(
      act = mv_tree_context
      exp = |ITEM { lv_node } COLTEXT X| ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD simple_tree_renders_nodes.
    DATA lt_nodes TYPE string_table.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'SIMPLE-TREE-TEST' ).
    DATA(lo_tree) = NEW cl_gui_simple_tree( parent = lo_root ).
    lt_nodes = VALUE #( ( `Root` ) ( `Editor` ) ).
    lo_tree->add_nodes( table_structure_name = 'TREEV_NODE'
                        node_table           = lt_nodes ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( iv_document = abap_false ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>Root</span>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>Editor</span>' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'Tree nodes:' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD alv_subtotals.
    TYPES: BEGIN OF ty_row,
             category TYPE c LENGTH 10,
             quantity TYPE i,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.
    DATA lt_sort TYPE lvc_t_sort.
    DATA lv_audio_offset TYPE i.
    DATA lv_display_offset TYPE i.
    DATA lv_input_offset TYPE i.
    DATA lv_total_offset TYPE i.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV-SUBTOTALS' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_container ).
    lt_rows = VALUE #(
      ( category = 'Display' quantity = 7 )
      ( category = 'Input' quantity = 11 )
      ( category = 'Audio' quantity = 2 )
      ( category = 'Audio' quantity = 3 ) ).
    lt_fcat = VALUE #(
      ( fieldname = 'CATEGORY' coltext = 'Category' )
      ( fieldname = 'QUANTITY' coltext = 'Quantity' do_sum = 'X' ) ).
    lt_sort = VALUE #(
      ( spos = 1 fieldname = 'CATEGORY' up = 'X' subtot = 'X' ) ).
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat
        it_sort         = lt_sort ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'ALV-SUBTOTALS' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-subtotal-value="Audio"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-subtotal-value="Display"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-subtotal-value="Input"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="QUANTITY">5</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="QUANTITY">7</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="QUANTITY">11</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-grid-total gg-state-total' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="QUANTITY">23</td>' ) ).
    FIND FIRST OCCURRENCE OF 'data-subtotal-value="Audio"' IN lv_html MATCH OFFSET lv_audio_offset.
    FIND FIRST OCCURRENCE OF 'data-subtotal-value="Display"' IN lv_html MATCH OFFSET lv_display_offset.
    FIND FIRST OCCURRENCE OF 'data-subtotal-value="Input"' IN lv_html MATCH OFFSET lv_input_offset.
    FIND FIRST OCCURRENCE OF '<tfoot>' IN lv_html MATCH OFFSET lv_total_offset.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_audio_offset < lv_display_offset ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_display_offset < lv_input_offset ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_input_offset < lv_total_offset ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD alv_total_decimal_places.
    TYPES: BEGIN OF ty_row,
             explicit_price TYPE p LENGTH 8 DECIMALS 2,
             inferred_price TYPE p LENGTH 8 DECIMALS 2,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV-TOTAL-DECIMALS' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_container ).
    lt_rows = VALUE #(
      ( explicit_price = '10.10' inferred_price = '1.20' )
      ( explicit_price = '2.30' inferred_price = '0.40' ) ).
    lt_fcat = VALUE #(
      ( fieldname = 'EXPLICIT_PRICE' do_sum = 'X' decimals_o = 2 )
      ( fieldname = 'INFERRED_PRICE' do_sum = 'X' ) ).
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'ALV-TOTAL-DECIMALS' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="EXPLICIT_PRICE">12.40</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="INFERRED_PRICE">1.60</td>' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD column_tree_renders_hierarchy.
    TYPES: BEGIN OF ty_item,
             node_key  TYPE tv_nodekey,
             item_name TYPE tv_itmname,
             class     TYPE i,
             text      TYPE string,
           END OF ty_item.
    DATA lt_nodes TYPE treev_ntab.
    DATA lt_items TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.
    DATA ls_header TYPE treev_hhdr.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_host) = NEW cl_gui_custom_container( container_name = 'COLUMN-TREE-HIERARCHY' ).
    ls_header-heading = 'Hierarchy'.
    ls_header-width = 220.
    DATA(lo_tree) = NEW cl_gui_column_tree(
      parent                = lo_host
      node_selection_mode   = cl_gui_column_tree=>node_sel_mode_single
      item_selection        = abap_false
      hierarchy_column_name = 'NODE'
      hierarchy_header      = ls_header ).
    lt_nodes = VALUE #(
      ( node_key = 'ROOT' isfolder = abap_true n_image = '@FN@' exp_image = '@FO@' )
      ( node_key = 'CORE' relatkey = 'ROOT' isfolder = abap_true n_image = '@FN@' exp_image = '@FO@' )
      ( node_key = 'LEAF' relatkey = 'CORE' n_image = '@3Y@' )
      ( node_key = 'LAZY' relatkey = 'ROOT' isfolder = abap_true expander = abap_true n_image = '@FN@' exp_image = '@FO@' ) ).
    lt_items = VALUE #(
      ( node_key = 'ROOT' item_name = 'NODE' class = cl_gui_column_tree=>item_class_text text = 'Tree controls' )
      ( node_key = 'CORE' item_name = 'NODE' class = cl_gui_column_tree=>item_class_text text = 'Core API' )
      ( node_key = 'LEAF' item_name = 'NODE' class = cl_gui_column_tree=>item_class_text text = 'Containers' )
      ( node_key = 'LAZY' item_name = 'NODE' class = cl_gui_column_tree=>item_class_text text = 'Lazy children' ) ).
    lo_tree->add_nodes_and_items(
      node_table                = lt_nodes
      item_table                = lt_items
      item_table_structure_name = 'TREEMCITAC' ).
    lo_tree->expand_root_nodes( level_count = 2 ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'COLUMN-TREE-HIERARCHY' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-tree-level="2"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-tree-level="3"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'padding-left:18px' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'padding-left:36px' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-node-key="LAZY"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="false"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-folder-open"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-map-pin"' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD html_alv_structured_rows.
    TYPES: BEGIN OF ty_row,
             carrier    TYPE c LENGTH 3,
             connection TYPE i,
             note       TYPE string,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'STRUCTURED_ALV' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_container ).

    APPEND VALUE #( carrier = 'AA' connection = 17 note = '<unsafe>' ) TO lt_rows.
    APPEND VALUE #( fieldname = 'CARRIER' coltext = 'Carrier' ) TO lt_fcat.
    APPEND VALUE #( fieldname = 'CONNECTION' coltext = 'Connection' ) TO lt_fcat.
    APPEND VALUE #( fieldname = 'NOTE' coltext = 'Note' ) TO lt_fcat.
    lo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="CARRIER">AA</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="CONNECTION">17</td>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-fieldname="NOTE">&lt;unsafe&gt;</td>' ) ).
  ENDMETHOD.

  METHOD html_alv_formatting.
    TYPES: BEGIN OF ty_row,
             name        TYPE c LENGTH 10,
             category    TYPE c LENGTH 10,
             quantity    TYPE i,
             action      TYPE c LENGTH 12,
             icon        TYPE c LENGTH 4,
             symbol      TYPE c LENGTH 1,
             exception   TYPE i,
             row_color   TYPE c LENGTH 4,
             cell_colors TYPE lvc_t_scol,
             styles      TYPE lvc_t_styl,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_fcat TYPE lvc_t_fcat.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'ALV-FORMATTING' ).
    DATA(lo_grid) = NEW cl_gui_alv_grid( i_parent = lo_container ).
    lt_rows = VALUE #(
      ( name = 'Primary' category = 'Audio' quantity = 7 action = 'Inspect'
        icon = '@01@' symbol = '+' exception = 3 row_color = 'C210'
        cell_colors = VALUE #( ( fname = 'CATEGORY' color = VALUE #( col = 5 ) ) )
        styles = VALUE #( ( fieldname = 'ACTION' style = cl_gui_alv_grid=>mc_style_button )
                          ( fieldname = 'QUANTITY' style = cl_gui_alv_grid=>mc_style_disabled ) ) )
      ( name = 'Backup' category = 'Storage' quantity = 0 action = 'Inspect'
        icon = '@02@' symbol = '-' exception = 1
        cell_colors = VALUE #( ( fname = 'CATEGORY' color = VALUE #( col = 6 inv = 1 ) ) ) ) ).
    lt_fcat = VALUE #(
      ( fieldname = 'NAME' coltext = 'Name' emphasize = 'C510' )
      ( fieldname = 'CATEGORY' coltext = 'Category' )
      ( fieldname = 'QUANTITY' coltext = 'Quantity' )
      ( fieldname = 'ACTION' coltext = 'Action' )
      ( fieldname = 'ICON' coltext = 'Icon' icon = abap_true )
      ( fieldname = 'SYMBOL' coltext = 'Symbol' symbol = abap_true )
      ( fieldname = 'EXCEPTION' coltext = 'Light' ) ).
    lo_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE lvc_s_layo(
          ctab_fname = 'CELL_COLORS'
          info_fname = 'ROW_COLOR'
          stylefname = 'STYLES'
          excp_fname = 'EXCEPTION'
          excp_led   = abap_true )
      CHANGING
        it_outtab       = lt_rows
        it_fieldcatalog = lt_fcat ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'ALV-FORMATTING' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-circle-check"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-circle-x"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Green traffic light"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-label="Red traffic light"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv-symbol-positive' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '&#x25C6;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv-symbol-negative' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-lvc-color="C210"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-lvc-color="500"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-lvc-color="C510"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-lvc-style="button"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-alv-style-button' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-lvc-style="disabled"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '@01@' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '@02@' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD control_capability_boundary.
    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_root) = NEW cl_gui_custom_container( container_name = 'ALV-BOUNDARY' ).
    DATA(lo_grid) = NEW lcl_test_grid( i_parent = lo_root ).
    lo_grid->show_boundary(
      heading     = 'Dynamic table <unavailable>'
      explanation = 'No rows & styles were changed.' ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = 'ALV-BOUNDARY' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'gg-capability-boundary' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Dynamic table &lt;unavailable&gt;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'No rows &amp; styles were changed.' ) ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD viewer_html.
    DATA lt_events TYPE cntl_simple_events.
    DATA lt_document TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA ls_sapevent TYPE zcl_gg_gui_runtime=>ty_sapevent.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'SAPEVENT' ).
    DATA(lo_viewer) = NEW cl_gui_html_viewer( parent = lo_container ).
    IF iv_register = abap_true.
      APPEND VALUE #( eventid    = cl_gui_html_viewer=>m_id_sapevent
                      appl_event = abap_true ) TO lt_events.
      lo_viewer->set_registered_events( lt_events ).
    ENDIF.
    APPEND iv_document TO lt_document.
    lo_viewer->load_data( CHANGING data_table = lt_document ).
    IF iv_transport = abap_true.
      ls_sapevent = VALUE #(
        url          = '/dispatch'
        action_field = 'gg_control_event'
        fields       = VALUE #( ( name = 'session_id' value = 'HOST-1' ) ) ).
    ENDIF.
    rv_html = zcl_gg_gui_runtime=>render_html(
      iv_document = abap_false
      is_sapevent = ls_sapevent ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD html_viewer_sapevent.
    DATA(lv_html) = viewer_html(
      iv_register  = abap_true
      iv_transport = abap_true
      iv_document  = '<p><a class="keep" href="SAPEVENT:STAGE" title="t">Stage &amp; go</a>' &&
                     '<a href="/manual">plain</a></p>' ).

* The document reaches the browser through srcdoc, so the whole rewritten
* document is escaped once more on the way out.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'sandbox="allow-forms allow-same-origin allow-top-navigation-by-user-activation"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      '&lt;form class=&quot;gg-sapevent&quot; method=&quot;post&quot; action=&quot;/dispatch&quot; target=&quot;_top&quot;&gt;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'name=&quot;session_id&quot; value=&quot;HOST-1&quot;' ) ).
* The anchor posts the SAPEVENT event of its viewer, whatever case the scheme
* is written in.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      '&lt;button type=&quot;submit&quot; name=&quot;gg_control_event&quot; value=&quot;GUI-2|SAPEVENT|STAGE&quot;' ) ).
* Everything else the program put on the anchor survives on the button, and
* the markup the anchor wrapped becomes its label.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class=&quot;keep&quot;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'title=&quot;t&quot;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Stage &amp;amp; go&lt;/button&gt;&lt;/form&gt;' ) ).
* A link that is not a sapevent stays a link, and no sapevent href is left.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      '&lt;a href=&quot;/manual&quot;&gt;plain&lt;/a&gt;' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( to_upper( lv_html ) CS 'SAPEVENT:STAGE' ) ).
  ENDMETHOD.

  METHOD html_viewer_without_sapevent.
* No registration and no transport, so the viewer keeps the fully closed
* sandbox it has always had and the document is left exactly as it was.
    DATA(lv_unregistered) = viewer_html( iv_register  = abap_false
                                         iv_transport = abap_true
                                         iv_document  = '<a href="sapevent:STAGE">Stage</a>' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_unregistered CS 'sandbox=""' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_unregistered CS 'sapevent:STAGE' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_unregistered CS 'gg-sapevent' ) ).

    DATA(lv_no_transport) = viewer_html( iv_register  = abap_true
                                         iv_transport = abap_false
                                         iv_document  = '<a href="sapevent:STAGE">Stage</a>' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_no_transport CS 'sandbox=""' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_no_transport CS 'sapevent:STAGE' ) ).
  ENDMETHOD.

  METHOD html_viewer_sapevent_form.
    DATA(lv_html) = viewer_html(
      iv_register  = abap_true
      iv_transport = abap_true
      iv_document  = '<form id="f" method="get" target="_self" action="sapevent:stage?key=1&amp;b=2">' &&
                     '<input type="text" name="comment" value="x">' &&
                     '<input type="submit" value="Stage">' &&
                     '<input type="submit" value="Commit" formaction="sapevent:commit"></form>' &&
                     '<form action="/elsewhere"><input name="q"></form>' ).

* The form posts its event in the query string of the transport's url, with
* the entities of the attribute undone, and names it in the marker the host
* checks a posted event against.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'action=&quot;/dispatch?gg_control_event=GUI-2%7CSAPEVENT%7Cstage%3Fkey%3D1%26b%3D2&quot;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'data-gg-sapevent=&quot;GUI-2|SAPEVENT|stage?key=1&amp;amp;b=2&quot;' ) ).
* Its own method and target give way to post and the top page.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'method=&quot;post&quot; target=&quot;_top&quot;&gt;&lt;input type=&quot;hidden&quot; name=&quot;session_id&quot;' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'method=&quot;get&quot;' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '_self' ) ).
* The fields of the document become frontend values of the viewer.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'name=&quot;gg-ctl:GUI-2:comment&quot;' ) ).
* A button with a sapevent formaction posts its own event.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      'formaction=&quot;/dispatch?gg_control_event=GUI-2%7CSAPEVENT%7Ccommit&quot;' &&
      ' data-gg-sapevent=&quot;GUI-2|SAPEVENT|commit&quot; formmethod=&quot;post&quot; formtarget=&quot;_top&quot;' ) ).
* A form without a sapevent is left as it was.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS
      '&lt;form action=&quot;/elsewhere&quot;&gt;&lt;input name=&quot;q&quot;&gt;' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( to_upper( lv_html ) CS 'SAPEVENT:' ) ).
  ENDMETHOD.

  METHOD html_viewer_sapevent_postdata.
    DATA lt_query TYPE cnht_query_table.
    DATA lt_events TYPE cntl_simple_events.
    DATA lv_long TYPE string.

    zcl_gg_gui_runtime=>clear( ).
    DATA(lo_container) = NEW cl_gui_custom_container( container_name = 'SAPEVENT' ).
    DATA(lo_viewer) = NEW cl_gui_html_viewer( parent = lo_container ).
    APPEND VALUE #( eventid    = cl_gui_html_viewer=>m_id_sapevent
                    appl_event = abap_true ) TO lt_events.
    lo_viewer->set_registered_events( lt_events ).
    SET HANDLER on_sapevent FOR lo_viewer.
    DATA(lv_id) = zcl_gg_gui_runtime=>get_control_id( control = lo_viewer ).

    cl_gui_cfw=>receive_frontend(
      event  = |{ lv_id }\|SAPEVENT\|stage?key=a+b%21&flag|
      values = VALUE #(
        ( name = |gg-ctl:{ lv_id }:comment| value = 'a b & c=d 100%' )
        ( name = |gg-ctl:{ lv_id }:mode| value = 'x' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = cl_gui_cfw=>process_frontend( )
                                        exp = 'A' ).
    cl_gui_cfw=>dispatch_pending( ).

* getdata is the text after the "?" as it was written; postdata the fields as
* typed, with only the separators of the pairs escaped.
    cl_abap_unit_assert=>assert_equals( act = mv_sapevent_action
                                        exp = 'stage' ).
    cl_abap_unit_assert=>assert_equals( act = mv_sapevent_getdata
                                        exp = 'key=a+b%21&flag' ).
    cl_abap_unit_assert=>assert_equals(
      act = mt_sapevent_postdata
      exp = VALUE cnht_post_data_tab( ( 'comment=a b %26 c%3Dd 100%25&mode=x' ) ) ).
* query_table is the pairs of getdata, decoded, and then the fields.
    lt_query = VALUE #( ( name = 'key' value = 'a b!' )
                        ( name = 'flag' value = '' )
                        ( name = 'comment' value = 'a b & c=d 100%' )
                        ( name = 'mode' value = 'x' ) ).
    cl_abap_unit_assert=>assert_equals(
      act = mt_sapevent_query
      exp = lt_query ).

* A long form is cut into lines of 256 characters.
    lv_long = repeat( val = 'y'
                      occ = 300 ).
    cl_gui_cfw=>receive_frontend(
      event  = |{ lv_id }\|SAPEVENT\|save|
      values = VALUE #( ( name = |gg-ctl:{ lv_id }:text| value = lv_long ) ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>dispatch_pending( ).
    cl_abap_unit_assert=>assert_equals( act = lines( mt_sapevent_postdata )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = strlen( mt_sapevent_postdata[ 1 ] )
                                        exp = 256 ).
    cl_abap_unit_assert=>assert_equals( act = mt_sapevent_postdata[ 2 ]
                                        exp = repeat( val = 'y'
                                                      occ = 49 ) ).

* An anchor brings no fields, and the fields of an earlier form are gone.
    cl_gui_cfw=>receive_frontend( event  = |{ lv_id }\|SAPEVENT\|back|
                                  values = VALUE #( ) ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>dispatch_pending( ).
    cl_abap_unit_assert=>assert_equals( act = mv_sapevent_action
                                        exp = 'back' ).
    cl_abap_unit_assert=>assert_initial( mt_sapevent_postdata ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD on_sapevent.
    mv_sapevent_action = action.
    mv_sapevent_getdata = getdata.
    mt_sapevent_postdata = postdata.
    mt_sapevent_query = query_table.
  ENDMETHOD.

ENDCLASS.

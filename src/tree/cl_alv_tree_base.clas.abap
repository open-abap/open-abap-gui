CLASS cl_alv_tree_base DEFINITION PUBLIC INHERITING FROM cl_gui_control
  GLOBAL FRIENDS cl_gui_cfw cl_gui_alv_tree cl_salv_tree zcl_gg_host_runtime.
  PUBLIC SECTION.
    TYPES ty_instances TYPE STANDARD TABLE OF REF TO cl_alv_tree_base WITH DEFAULT KEY.

    CONSTANTS c_hierarchy_column_name TYPE lvc_fname VALUE '&Hierarchy'.
    CONSTANTS c_virtual_root_node TYPE lvc_nkey VALUE '&VIRTUALROOT'.
    CONSTANTS c_hierarchy_header_name TYPE lvc_fname VALUE 'HierarchyHeader'.

    CONSTANTS mc_fc_collapse TYPE ui_func VALUE '&COLLAPSE'.
    CONSTANTS mc_fc_col_invisible TYPE ui_func VALUE '&COL_INV'.
    CONSTANTS mc_fc_col_optimize TYPE ui_func VALUE '&OPTIMIZE'.
    CONSTANTS mc_fc_detail TYPE ui_func VALUE '&DETAIL'.
    CONSTANTS mc_fc_expand TYPE ui_func VALUE '&EXPAND'.
    CONSTANTS mc_fc_find TYPE ui_func VALUE '&FIND'.
    CONSTANTS mc_fc_find_more TYPE ui_func VALUE '&FIND_MORE'.
    CONSTANTS mc_fc_print_prev TYPE ui_func VALUE '&PRINT_PREV'.
    CONSTANTS mc_fc_print_prev_all TYPE ui_func VALUE '&PRINT_PREV_ALL'.
    CONSTANTS mc_fc_settop TYPE ui_func VALUE '&SETTOP'.
    CONSTANTS mc_fc_current_variant TYPE ui_func VALUE '&COL0'.
    CONSTANTS mc_fc_load_variant TYPE ui_func VALUE '&LOAD'.
    CONSTANTS mc_fc_maintain_variant TYPE ui_func VALUE '&MAINTAIN'.
    CONSTANTS mc_fc_print_back TYPE ui_func VALUE '&PRINT_BACK'.
    CONSTANTS mc_fc_print_back_all TYPE ui_func VALUE '&PRINT_BACK_ALL'.
    CONSTANTS mc_fc_save_variant TYPE ui_func VALUE '&SAVE'.
    CONSTANTS mc_fc_help TYPE ui_func VALUE '&HELP'.
    CONSTANTS mc_fc_graphics TYPE ui_func VALUE '&GRAPHCIS'.

    CONSTANTS mc_fc_calculate TYPE ui_func VALUE '&CALC'.
    CONSTANTS mc_fc_calculate_avg TYPE ui_func VALUE '&CALC_AVG'.
    CONSTANTS mc_fc_calculate_max TYPE ui_func VALUE '&CALC_MAX'.
    CONSTANTS mc_fc_calculate_min TYPE ui_func VALUE '&CALC_MIN'.
    CONSTANTS mc_fc_calculate_sum TYPE ui_func VALUE '&CALC_SUM'.

    METHODS set_hierarchy_help_fields
      IMPORTING
        i_ref_table TYPE any OPTIONAL
        i_ref_field TYPE lvc_fname OPTIONAL
        i_doktitle  TYPE scrtext_s OPTIONAL
        i_rollname  TYPE any OPTIONAL.

    METHODS get_frontend_fieldcatalog
      EXPORTING
        VALUE(et_fieldcatalog) TYPE lvc_t_fcat.

    METHODS update_calculations
      IMPORTING
        no_frontend_update TYPE c OPTIONAL.

    METHODS column_optimize
      IMPORTING
        i_start_column    TYPE lvc_fname OPTIONAL
        i_end_column      TYPE lvc_fname OPTIONAL
        i_include_heading TYPE abap_bool DEFAULT abap_true.

    METHODS get_toolbar_object
      EXPORTING
        er_toolbar TYPE REF TO cl_gui_toolbar.

    METHODS get_selected_columns
      EXPORTING
        et_sel_columns TYPE any.

    METHODS set_default_drop
      IMPORTING
        i_drag_drop TYPE REF TO cl_dragdrop
      EXCEPTIONS
        cntl_system_error
        failed
        invalid_drag_drop_obj.

    METHODS frontend_update.

    METHODS free REDEFINITION.

  PROTECTED SECTION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    METHODS prepare_render REDEFINITION.
    METHODS leave_page REDEFINITION.

    DATA m_batch_mode TYPE sy-batch.
    DATA m_fcode TYPE sy-ucomm.
    DATA m_item_selection TYPE abap_bool.
    DATA m_no_html_header TYPE abap_bool.
    DATA m_no_toolbar TYPE abap_bool.
    DATA m_node_selection_mode TYPE i.

    DATA mr_column_tree TYPE REF TO cl_gui_column_tree.
    DATA mr_toolbar TYPE REF TO cl_gui_toolbar.
    DATA mr_default_drop TYPE REF TO cl_dragdrop.

    DATA ms_exception_field TYPE lvc_s_l004.
    DATA ms_hierarchy_header TYPE treev_hhdr.
    DATA mt_calculated_items TYPE HASHED TABLE OF lvc_s_item WITH UNIQUE KEY node_key item_name.
    DATA mt_checked_items TYPE lvc_t_chit.
    DATA mt_fieldcatalog TYPE lvc_t_fcat.
    DATA mt_filter TYPE lvc_t_filt.
    DATA mt_filter_index TYPE lvc_t_fidx.
    DATA mt_index_outtab TYPE lvc_t_iton.
    DATA mt_item_layout TYPE lvc_t_lyin.
    DATA mt_list_commentary TYPE slis_t_listheader.
    DATA mt_outtab TYPE REF TO data.
    DATA mt_simple_hierarchy_data TYPE HASHED TABLE OF lvc_s_item WITH UNIQUE KEY node_key item_name.
    DATA mt_sort TYPE lvc_t_sort.
    DATA mt_special_groups TYPE lvc_t_sgrp.
    DATA mt_toolbar TYPE ttb_button.
    DATA mt_toolbar_excluding TYPE ui_functions.

    TYPES: BEGIN OF ty_html_node,
             node_key     TYPE string,
             parent_key   TYPE string,
             text         TYPE string,
             expanded     TYPE abap_bool,
             selected     TYPE abap_bool,
             has_children TYPE abap_bool,
             is_folder    TYPE abap_bool,
             node_image   TYPE string,
             open_image   TYPE string,
             item_layout  TYPE lvc_t_layi,
             data_row     TYPE REF TO data,
             outtab_index TYPE i,
             hidden       TYPE abap_bool,
             style        TYPE i,
           END OF ty_html_node.
    TYPES ty_html_nodes TYPE STANDARD TABLE OF ty_html_node WITH DEFAULT KEY.
    TYPES ty_node_keys TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
* The nodes in the order they are shown: each node is followed by its subtree.
    DATA mt_html_nodes TYPE ty_html_nodes.
    DATA mv_last_node_number TYPE i.
    DATA mv_html_outdated TYPE abap_bool.
    DATA mv_selected_field TYPE lvc_fname.
* A SALV tree is the model of its tree control: it fills the nodes before each
* page and takes the events.
    DATA mo_salv TYPE REF TO cl_salv_tree.
    DATA mv_html_title TYPE string.
* The context menu the program filled for a node or an item of it. It is shown
* on the next page only.
    TYPES: BEGIN OF ty_menu,
             node_key  TYPE string,
             fieldname TYPE lvc_fname,
             items     TYPE zcl_gg_context_menu_state=>ty_items,
           END OF ty_menu.
    DATA ms_menu TYPE ty_menu.
    DATA ms_open_menu TYPE ty_menu.
* The calculated values of the nodes with children, see update_calculations.
    TYPES: BEGIN OF ty_total,
             node_key  TYPE string,
             fieldname TYPE lvc_fname,
             value     TYPE string,
           END OF ty_total.
    DATA mt_totals TYPE HASHED TABLE OF ty_total WITH UNIQUE KEY node_key fieldname.
    DATA mv_html_top_node TYPE string.
    DATA mv_find_text TYPE string.
    DATA mv_search_dialog TYPE string.
* What a SALV tree shows above and below the tree.
    DATA mv_top_html TYPE string.
    DATA mv_end_html TYPE string.
    DATA ms_variant TYPE disvariant.
    DATA mv_variant_save TYPE c LENGTH 1.
    DATA mv_variant_default TYPE abap_bool.
    DATA mv_layout_function TYPE string.
    DATA mo_layout_dialog TYPE REF TO cl_alv_layout_dialog.
* The columns whose heading the user marked.
    DATA mt_selected_columns TYPE lvc_t_col.
    TYPES: BEGIN OF ty_search_field,
             name  TYPE string,
             value TYPE string,
           END OF ty_search_field.
    TYPES ty_search_fields TYPE STANDARD TABLE OF ty_search_field WITH DEFAULT KEY.
    DATA mt_search_input TYPE ty_search_fields.
    TYPES: BEGIN OF ty_html_column_width,
             fieldname TYPE string,
             width     TYPE i,
           END OF ty_html_column_width.
    TYPES ty_html_column_widths TYPE STANDARD TABLE OF ty_html_column_width WITH DEFAULT KEY.

    EVENTS after_user_command
      EXPORTING
      VALUE(ucomm) TYPE sy-ucomm.

    METHODS create_report_header
      IMPORTING
        it_list_commentary    TYPE slis_t_listheader
        i_logo                TYPE sdydo_value OPTIONAL
        i_background_id       TYPE sdydo_key OPTIONAL
        i_set_splitter_height TYPE abap_bool OPTIONAL
        i_model_mode          TYPE abap_bool OPTIONAL.

    METHODS set_toolbar_buttons.

    METHODS set_type_from_outtab.

    METHODS add_column
      IMPORTING
        i_column TYPE lvc_fname
      EXCEPTIONS
        column_not_found
        too_many_columns.

    METHODS authority_check.

    METHODS set_first_fieldcatalog
      IMPORTING
      i_structure_name   TYPE any OPTIONAL
      is_variant         TYPE disvariant OPTIONAL
      i_save             TYPE abap_bool OPTIONAL
      i_default          TYPE abap_bool OPTIONAL
      it_sort            TYPE lvc_t_sort OPTIONAL
      it_filter          TYPE lvc_t_filt OPTIONAL
      is_layout          TYPE lvc_s_layo OPTIONAL
      it_specific_groups TYPE lvc_t_sgrp OPTIONAL
      CHANGING
      it_fieldcatalog    TYPE lvc_t_fcat OPTIONAL
      EXCEPTIONS
      exception_field_not_found
      invalid_parameter_combination
      program_error.

    METHODS set_fieldcatalog
      IMPORTING
        it_fieldcatalog TYPE lvc_t_fcat.

    METHODS add_model_node
      IMPORTING
        i_relat_node_key TYPE lvc_nkey
        i_relationship   TYPE int4
        is_node_layout   TYPE any OPTIONAL
        it_item_layout   TYPE any OPTIONAL
        i_node_text      TYPE lvc_value OPTIONAL
        i_index_outtab   TYPE sy-tabix
      EXPORTING
        e_new_node_key   TYPE lvc_nkey
      EXCEPTIONS
        node_not_found
        relat_node_not_found.

    METHODS vroot_children_to_queue.

    METHODS calculate_subtree
      IMPORTING
        i_node_key         TYPE lvc_nkey
      EXPORTING
        es_calculated_line TYPE any
        i_leafcount        TYPE i
      EXCEPTIONS
        program_error.

    METHODS apply_filter
      EXCEPTIONS
        program_error.

    METHODS tree_init
      EXCEPTIONS
        error.

    METHODS set_filter
      IMPORTING
      it_filter TYPE lvc_t_filt
      EXCEPTIONS
      no_fieldcatalog_available.

    METHODS add_children_to_control
      IMPORTING
        i_node   TYPE lvc_nkey
      EXPORTING
        e_change TYPE c.

    METHODS set_item_context_menu
      IMPORTING
        i_node_key  TYPE lvc_nkey
        i_fieldname TYPE lvc_fname
      CHANGING
        c_menu      TYPE REF TO cl_ctmenu.

    METHODS update_checked_items
      IMPORTING
        i_node_key  TYPE lvc_nkey
        i_fieldname TYPE lvc_fname
        i_checked   TYPE abap_bool
      EXCEPTIONS
        program_error.

    METHODS set_children_at_front
      IMPORTING
        i_node_key TYPE lvc_nkey
      EXCEPTIONS
        node_not_found.

    METHODS add_subtree_to_control
      IMPORTING
        i_node_key    TYPE lvc_nkey
        i_level_count TYPE i OPTIONAL.

    METHODS ensure_node_in_control_int
      IMPORTING
        i_node_key TYPE lvc_nkey
      EXCEPTIONS
        node_not_found.

    METHODS get_node_key_from_index
      IMPORTING
        i_index    TYPE lvc_index
      EXPORTING
        e_node_key TYPE lvc_nkey
      EXCEPTIONS
        index_not_found.

    METHODS tree_get_first_leafe
      IMPORTING
        i_node_key TYPE lvc_nkey
      EXPORTING
        e_node_key TYPE lvc_nkey
      EXCEPTIONS
        node_not_found.

    METHODS tree_get_parent
      IMPORTING
        i_node_key        TYPE lvc_nkey
      EXPORTING
        e_parent_node_key TYPE lvc_nkey.

    METHODS tree_node_has_children
      IMPORTING
        i_node_key     TYPE lvc_nkey
      EXPORTING
        e_has_children TYPE c
      EXCEPTIONS
        node_key_not_found.

    METHODS get_index_from_node_key
      IMPORTING
        i_node_key TYPE lvc_nkey
      EXPORTING
        e_index    TYPE lvc_index
      EXCEPTIONS
        node_not_found.

    METHODS change_line
      IMPORTING
        i_node_key     TYPE lvc_nkey
        i_outtab_line  TYPE any OPTIONAL
        is_node_layout TYPE any OPTIONAL
        it_item_layout TYPE any OPTIONAL
        i_node_text    TYPE any OPTIONAL
        i_u_node_text  TYPE any OPTIONAL
      EXCEPTIONS
        node_not_found.

    METHODS determine_icon_for_exception
      IMPORTING
        i_exception_value   TYPE any
      EXPORTING
        VALUE(e_icon_value) TYPE tv_image.

    METHODS tree_get_children
      IMPORTING
        i_node_key  TYPE lvc_nkey
      EXPORTING
        et_children TYPE lvc_t_nkey
      EXCEPTIONS
        historic_error
        node_key_not_found.

    METHODS handle_generic_functions
      IMPORTING
        i_fcode         TYPE sy-ucomm OPTIONAL
        it_node_key     TYPE lvc_t_nkey OPTIONAL
        i_fieldname     TYPE lvc_fname OPTIONAL
      EXPORTING
        e_event_handled TYPE c.

    METHODS set_node_context_menu
      IMPORTING
        i_node_key TYPE lvc_nkey
      CHANGING
        c_menu     TYPE REF TO cl_ctmenu.

    METHODS add_html_node
      IMPORTING
        node_key       TYPE string
        parent_key     TYPE string OPTIONAL
        text           TYPE string OPTIONAL
        data_row       TYPE any OPTIONAL
        has_children   TYPE abap_bool OPTIONAL
        is_folder      TYPE abap_bool OPTIONAL
        node_image     TYPE string OPTIONAL
        open_image     TYPE string OPTIONAL
        it_item_layout TYPE lvc_t_layi OPTIONAL
        relationship   TYPE i DEFAULT cl_tree_control_base=>relat_last_child
        hidden         TYPE abap_bool OPTIONAL
        style          TYPE i OPTIONAL.

    METHODS new_node_key
      RETURNING
        VALUE(result) TYPE string.

* The index after the last node of the subtree that starts at INDEX.
    METHODS subtree_end
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS node_has_children
      IMPORTING
        node_key      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS refresh_tree_html.

    METHODS receive_frontend_values REDEFINITION.

    METHODS on_toolbar_function
      FOR EVENT function_selected OF cl_gui_toolbar
      IMPORTING fcode.

    METHODS node_matches_filter
      IMPORTING is_node       TYPE ty_html_node
      RETURNING VALUE(result) TYPE abap_bool.

    METHODS reveal_filter_matches.

    METHODS expand_ancestors
      IMPORTING parent_key TYPE string.

    METHODS set_html_node_state
      IMPORTING
        node_key TYPE string
        expanded TYPE abap_bool OPTIONAL
        selected TYPE abap_bool OPTIONAL.

    METHODS clear_html_nodes.

    METHODS handle_browser_event
      IMPORTING
        event         TYPE string
        node_key      TYPE string OPTIONAL
        fieldname     TYPE string OPTIONAL
        value         TYPE string OPTIONAL
        checked       TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
* The methods of this section are not part of the SAP class.

* The menu of a standard button, without the functions the program excluded.
    METHODS set_toolbar_menu
      IMPORTING
        fcode TYPE ui_func
        items TYPE ttb_button.

* Totals the marked columns; a second time takes the total away again.
    METHODS calculate_columns
      IMPORTING
        fcode TYPE ui_func.

    METHODS is_numeric_field
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS item_html
      IMPORTING
        is_node       TYPE ty_html_node
        fieldname     TYPE lvc_fname
        text          TYPE string
        checkbox      TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS style_class
      IMPORTING
        style         TYPE i
      RETURNING
        VALUE(result) TYPE string.

* The open context menu when it belongs to this node and field.
    METHODS render_menu
      IMPORTING
        node_key      TYPE string
        fieldname     TYPE lvc_fname OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_salv_toolbar
      RETURNING
        VALUE(result) TYPE string.

* Expands or collapses the subtrees of the selected nodes, or the whole tree
* when none is selected.
    METHODS expand_selection
      IMPORTING
        expanded TYPE abap_bool.

    METHODS search_input
      IMPORTING key           TYPE string
      RETURNING VALUE(result) TYPE string.

    METHODS start_layout_dialog.

    METHODS render_search_dialog
      RETURNING VALUE(result) TYPE string.

    METHODS node_field_text
      IMPORTING
        is_node               TYPE ty_html_node
        fieldname             TYPE lvc_fname
      RETURNING VALUE(result) TYPE string.

* The value as the program holds it, not formatted for output.
    METHODS node_field_value
      IMPORTING
        is_node               TYPE ty_html_node
        fieldname             TYPE lvc_fname
      RETURNING VALUE(result) TYPE string.

    METHODS node_contains_text
      IMPORTING is_node       TYPE ty_html_node
      RETURNING VALUE(result) TYPE abap_bool.

    METHODS reveal_find_matches.

    METHODS filter_visible_keys
      RETURNING VALUE(result) TYPE ty_node_keys.

    "! Walks the ancestor chain of NODE_KEY once and answers both questions the
    "! rendered tree asks about a node: LEVEL is 1 for a root node and one more
    "! per ancestor still present in the node table, VISIBLE is false when any
    "! of those ancestors is collapsed.
    METHODS node_position
      IMPORTING
        node_key TYPE string
      EXPORTING
        level    TYPE i
        visible  TYPE abap_bool.

    METHODS tree_html
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_headings
      RETURNING
        VALUE(result) TYPE string.

    METHODS html_column_widths
      RETURNING
        VALUE(result) TYPE ty_html_column_widths.

* Applies an action of the layout dialog.
    METHODS change_layout
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string.

    CLASS-METHODS register_instance
      IMPORTING
        control TYPE REF TO cl_alv_tree_base.

    CLASS-METHODS unregister_instance
      IMPORTING
        control TYPE REF TO cl_alv_tree_base.

    CLASS-METHODS clear_instances.

    CLASS-METHODS save_instances
      RETURNING
        VALUE(result) TYPE ty_instances.

    CLASS-METHODS restore_instances
      IMPORTING
        instances TYPE ty_instances.

    CLASS-METHODS dispatch_browser_event
      IMPORTING
        event         TYPE string
        node_key      TYPE string OPTIONAL
        fieldname     TYPE string OPTIONAL
        value         TYPE string OPTIONAL
        checked       TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-DATA mt_instances TYPE ty_instances.

ENDCLASS.

CLASS cl_alv_tree_base IMPLEMENTATION.
  METHOD is_application_event.
* Selecting and expanding happen in the frontend, and so does the search
* dialog. The other events run PAI only when the program registered them as
* application events.
    DATA(lv_eventid) = SWITCH i( event
      WHEN 'TREE_CHECKBOX' THEN cl_item_tree_control=>eventid_checkbox_change
      WHEN 'TREE_LINK' THEN cl_item_tree_control=>eventid_link_click
      WHEN 'TREE_ITEM_BUTTON' THEN cl_item_tree_control=>eventid_button_click
      WHEN 'TREE_ITEM_DOUBLE' THEN cl_item_tree_control=>eventid_item_double_click
      WHEN 'TREE_NODE_DOUBLE' THEN cl_tree_control_base=>eventid_node_double_click
      WHEN 'TREE_CONTEXT' OR 'TREE_MENU' THEN COND #(
        WHEN line_exists( mt_frontend_events[ eventid = cl_item_tree_control=>eventid_item_context_menu_req ] )
          THEN cl_item_tree_control=>eventid_item_context_menu_req
        ELSE cl_tree_control_base=>eventid_node_context_menu_req )
      WHEN 'TREE_TOGGLE' THEN cl_tree_control_base=>eventid_expand_no_children ).
    IF lv_eventid <> 0.
      READ TABLE mt_frontend_events INTO DATA(ls_event) WITH KEY eventid = lv_eventid.
      result = xsdbool( sy-subrc = 0 AND ls_event-appl_event = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    handle_browser_event( event    = event
                          node_key = VALUE #( params[ 1 ] OPTIONAL )
      fieldname                    = VALUE #( params[ 2 ] OPTIONAL )
                          value    = VALUE #( params[ 3 ] OPTIONAL )
      checked                      = xsdbool( VALUE string( params[ 4 ] OPTIONAL ) = 'X' ) ).
  ENDMETHOD.

  METHOD register_instance.
    IF control IS BOUND.
      APPEND control TO mt_instances.
    ENDIF.
  ENDMETHOD.

  METHOD unregister_instance.
    DELETE mt_instances WHERE table_line = control.
  ENDMETHOD.

  METHOD clear_instances.
    CLEAR mt_instances.
  ENDMETHOD.

  METHOD save_instances.
    result = mt_instances.
  ENDMETHOD.

  METHOD restore_instances.
    mt_instances = instances.
  ENDMETHOD.

  METHOD dispatch_browser_event.
    DATA lv_handled TYPE abap_bool.
    CLEAR result.
    DATA(lv_instance_index) = lines( mt_instances ).
    WHILE lv_instance_index > 0.
      READ TABLE mt_instances INTO DATA(lo_instance) INDEX lv_instance_index.
      IF lo_instance IS BOUND.
        lv_handled = lo_instance->handle_browser_event(
          event     = event
          node_key  = node_key
          fieldname = fieldname
          value     = value
          checked   = checked ).
        IF lv_handled = abap_true.
          result = abap_true.
        ENDIF.
      ENDIF.
      lv_instance_index = lv_instance_index - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD free.
    unregister_instance( me ).
    super->free( ).
  ENDMETHOD.

  METHOD handle_browser_event.
    DATA lt_selected_keys TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    CLEAR result.
    CASE event.
      WHEN 'LAYOUT'.
        IF mo_layout_dialog IS BOUND.
          change_layout( iv_action = node_key
                         iv_name   = fieldname ).
        ENDIF.
        refresh_tree_html( ).
        result = abap_true.
      WHEN 'TREE_SELECT'.
        mv_selected_field = COND #( WHEN m_item_selection = abap_true
                                    THEN COND lvc_fname( WHEN fieldname IS INITIAL
                                                         THEN c_hierarchy_column_name
                                                         ELSE fieldname ) ).
        LOOP AT mt_html_nodes INTO DATA(ls_selected_node).
          ls_selected_node-selected = abap_false.
          MODIFY mt_html_nodes FROM ls_selected_node INDEX sy-tabix.
        ENDLOOP.
        IF value IS INITIAL.
          APPEND node_key TO lt_selected_keys.
        ELSE.
          SPLIT value AT ',' INTO TABLE lt_selected_keys.
        ENDIF.
        LOOP AT lt_selected_keys INTO DATA(lv_selected_key).
          IF lv_selected_key IS INITIAL.
            CONTINUE.
          ENDIF.
          READ TABLE mt_html_nodes INTO ls_selected_node
            WITH KEY node_key = lv_selected_key.
          IF sy-subrc = 0.
            ls_selected_node-selected = abap_true.
            MODIFY mt_html_nodes FROM ls_selected_node INDEX sy-tabix.
          ENDIF.
        ENDLOOP.
        refresh_tree_html( ).
        result = abap_true.
      WHEN 'TREE_TOGGLE'.
        set_html_node_state(
          node_key = node_key
          expanded = xsdbool( value = 'true' OR value = 'X' OR value = '1' ) ).
        result = abap_true.
      WHEN 'COMMAND'.
        CASE value.
          WHEN '&REFRESH'.
            refresh_tree_html( ).
            result = abap_true.
          WHEN OTHERS.
            RETURN.
        ENDCASE.
      WHEN 'SEARCH'.
        CASE node_key.
          WHEN 'APPLY'.
            mv_find_text = search_input( 'term' ).
            reveal_find_matches( ).
          WHEN 'CLEAR'.
            CLEAR mv_find_text.
        ENDCASE.
        CLEAR: mv_search_dialog, mt_search_input.
        refresh_tree_html( ).
        result = abap_true.
    ENDCASE.
  ENDMETHOD.

  METHOD receive_frontend_values.
    mt_search_input = values.
    IF NOT line_exists( values[ name = 'present' ] ).
      RETURN.
    ENDIF.
    DATA(lt_columns) = mt_selected_columns.
    CLEAR mt_selected_columns.
    LOOP AT values INTO DATA(ls_value) WHERE value IS NOT INITIAL.
      IF ls_value-name CP 'column:*'.
        APPEND VALUE #( fieldname = ls_value-value ) TO mt_selected_columns.
      ENDIF.
    ENDLOOP.
    IF mt_selected_columns <> lt_columns.
      refresh_tree_html( ).
    ENDIF.
  ENDMETHOD.

  METHOD on_toolbar_function.
    CASE fcode.
      WHEN '&EXPAND'.
        expand_selection( abap_true ).
        RETURN.
      WHEN '&COLLAPSE'.
        expand_selection( abap_false ).
        RETURN.
      WHEN mc_fc_find.
        mv_search_dialog = 'FIND'.
      WHEN mc_fc_calculate OR mc_fc_calculate_sum OR mc_fc_calculate_avg OR mc_fc_calculate_min OR mc_fc_calculate_max.
        calculate_columns( fcode ).
        RETURN.
      WHEN mc_fc_current_variant OR mc_fc_load_variant OR mc_fc_save_variant OR mc_fc_maintain_variant.
        mv_layout_function = fcode.
        start_layout_dialog( ).
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    CLEAR mt_search_input.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD start_layout_dialog.
* The layout of a tree is about its columns; it has no sort order or filter.
    DATA(ls_options) = VALUE cl_alv_layout_dialog=>ty_options( save         = mv_variant_save
                                                               default      = mv_variant_default
                                                               groups       = mt_special_groups
                                                               columns_only = abap_true ).
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
      IF is_numeric_field( ls_fieldcat ) = abap_true.
        APPEND ls_fieldcat-fieldname TO ls_options-numeric.
      ENDIF.
    ENDLOOP.
    mo_layout_dialog = NEW #( io_control = me ).
    mo_layout_dialog->start( iv_function = mv_layout_function
                             is_settings = VALUE #( fieldcat = mt_fieldcatalog
                                                    sort     = mt_sort
                                                    variant  = ms_variant )
                             is_options  = ls_options ).
  ENDMETHOD.

  METHOD change_layout.
    DATA(ls_settings) = VALUE cl_alv_layout_dialog=>ty_settings( fieldcat = mt_fieldcatalog
                                                                 sort     = mt_sort
                                                                 variant  = ms_variant ).
    mo_layout_dialog->execute(
      EXPORTING
        iv_action   = iv_action
        iv_name     = iv_name
        it_input    = CONV #( mt_search_input )
      IMPORTING
        ev_closed   = DATA(lv_closed)
      CHANGING
        cs_settings = ls_settings ).
    IF lv_closed = abap_false.
      RETURN.
    ENDIF.
    CLEAR mv_layout_function.
    mt_fieldcatalog = ls_settings-fieldcat.
    mt_sort = ls_settings-sort.
    ms_variant = ls_settings-variant.
    update_calculations( ).
  ENDMETHOD.

  METHOD search_input.
    READ TABLE mt_search_input INTO DATA(ls_input) WITH KEY name = key.
    IF sy-subrc = 0.
      result = ls_input-value.
    ENDIF.
  ENDMETHOD.

  METHOD render_search_dialog.
    IF mv_search_dialog IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_body) = |<label>Search Term:<input autofocus name="{ frontend_field_name( 'term' ) }" type="text" value="{ escape_html( mv_find_text ) }"></label>|.
    DATA(lv_apply) = frontend_event_value( event  = 'SEARCH'
                                           params = VALUE #( ( `APPLY` ) ) ).
    DATA(lv_clear) = frontend_event_value( event  = 'SEARCH'
                                           params = VALUE #( ( `CLEAR` ) ) ).
    DATA(lv_cancel) = frontend_event_value( event  = 'SEARCH'
                                            params = VALUE #( ( `CANCEL` ) ) ).
    result = dialog_html(
      title  = `Find`
      body   = |<div class="gg-dialog-fields">{ lv_body }</div>|
      footer = dialog_button( event = lv_apply
                              icon  = `ICON_SYSTEM_OKAY`
                              label = `Continue` )
        && COND string( WHEN mv_find_text IS NOT INITIAL
                        THEN dialog_button( event = lv_clear
                                            icon  = `ICON_DELETE`
                                            label = `Clear` ) )
        && dialog_button( event = lv_cancel
                          icon  = `ICON_CANCEL`
                          label = `Cancel` )
      cancel = lv_cancel ).
  ENDMETHOD.

  METHOD node_field_text.
    result = node_field_value( is_node   = is_node
                               fieldname = fieldname ).
    READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = fieldname.
    IF sy-subrc = 0 AND fieldname <> c_hierarchy_column_name.
      result = cl_gui_control=>format_field_value( iv_value    = result
                                                   is_fieldcat = ls_fieldcat ).
    ENDIF.
  ENDMETHOD.

  METHOD node_field_value.
    IF fieldname = c_hierarchy_column_name.
      result = is_node-text.
      RETURN.
    ENDIF.
    IF NOT line_exists( mt_fieldcatalog[ fieldname = fieldname ] ).
      RETURN.
    ENDIF.
    READ TABLE mt_totals INTO DATA(ls_total)
      WITH TABLE KEY node_key = is_node-node_key fieldname = fieldname.
    IF sy-subrc = 0.
      result = ls_total-value.
      RETURN.
    ENDIF.
    IF is_node-data_row IS BOUND.
      ASSIGN is_node-data_row->* TO FIELD-SYMBOL(<row>).
      IF sy-subrc = 0.
        ASSIGN COMPONENT fieldname OF STRUCTURE <row> TO FIELD-SYMBOL(<component>).
        IF sy-subrc = 0.
          result = |{ <component> }|.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD node_matches_filter.
    result = abap_true.
    LOOP AT mt_filter INTO DATA(ls_filter).
      IF ls_filter-fieldname <> c_hierarchy_column_name
          AND NOT line_exists( mt_fieldcatalog[ fieldname = ls_filter-fieldname tech = space no_out = space ] ).
        result = abap_false.
        RETURN.
      ENDIF.
      DATA(lv_low) = CONV string( ls_filter-low ).
      DATA(lv_high) = CONV string( ls_filter-high ).
      SHIFT lv_low RIGHT DELETING TRAILING space.
      SHIFT lv_low LEFT DELETING LEADING space.
      SHIFT lv_high RIGHT DELETING TRAILING space.
      SHIFT lv_high LEFT DELETING LEADING space.
      IF cl_gui_control=>compare_option(
          iv_value         = node_field_value( is_node = is_node fieldname = ls_filter-fieldname )
          iv_option        = CONV string( ls_filter-option )
          iv_low           = lv_low
          iv_high          = lv_high
          iv_sign          = CONV string( ls_filter-sign )
          iv_unknown_as_eq = abap_true ) = abap_false.
        result = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD node_contains_text.
    IF mv_find_text IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_term) = to_upper( mv_find_text ).
    IF to_upper( is_node-text ) CS lv_term.
      result = abap_true.
      RETURN.
    ENDIF.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat)
        WHERE tech IS INITIAL AND no_out IS INITIAL.
      DATA(lv_value) = node_field_text(
        is_node   = is_node
        fieldname = ls_fieldcat-fieldname ).
      IF to_upper( lv_value ) CS lv_term.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD reveal_find_matches.
    IF mv_find_text IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_html_nodes INTO DATA(ls_match).
      IF node_contains_text( ls_match ) = abap_false.
        CONTINUE.
      ENDIF.
      expand_ancestors( ls_match-parent_key ).
    ENDLOOP.
  ENDMETHOD.

  METHOD reveal_filter_matches.
    IF mt_filter IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_html_nodes INTO DATA(ls_match).
      IF node_matches_filter( ls_match ) = abap_true.
        expand_ancestors( ls_match-parent_key ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD expand_ancestors.
    DATA(lv_parent_key) = parent_key.
    DO 32 TIMES.
      READ TABLE mt_html_nodes INTO DATA(ls_parent)
        WITH KEY node_key = lv_parent_key.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      ls_parent-expanded = abap_true.
      MODIFY mt_html_nodes FROM ls_parent INDEX sy-tabix.
      lv_parent_key = ls_parent-parent_key.
    ENDDO.
  ENDMETHOD.

  METHOD filter_visible_keys.
    IF mt_filter IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_html_nodes INTO DATA(ls_match).
      IF node_matches_filter( ls_match ) = abap_false.
        CONTINUE.
      ENDIF.
      DATA(lv_path_key) = ls_match-node_key.
      DO 32 TIMES.
        INSERT lv_path_key INTO TABLE result.
        READ TABLE mt_html_nodes INTO DATA(ls_ancestor)
          WITH KEY node_key = lv_path_key.
        IF sy-subrc <> 0 OR ls_ancestor-parent_key IS INITIAL.
          EXIT.
        ENDIF.
        lv_path_key = ls_ancestor-parent_key.
      ENDDO.
    ENDLOOP.
  ENDMETHOD.

  METHOD authority_check.
    RETURN. " todo, implement method
  ENDMETHOD.

  METHOD add_column.
    READ TABLE mt_fieldcatalog TRANSPORTING NO FIELDS
      WITH KEY fieldname = i_column.
    IF sy-subrc <> 0.
      APPEND VALUE #( fieldname = i_column ) TO mt_fieldcatalog.
    ENDIF.
  ENDMETHOD.

  METHOD set_toolbar_buttons.
    IF mr_toolbar IS BOUND.
      IF mt_toolbar IS INITIAL.
        mt_toolbar = VALUE #(
          ( function = '&EXPAND' icon = 'chevron-down' butn_type = 0 quickinfo = 'Expand subtree' )
          ( function = '&COLLAPSE' icon = 'chevron-up' butn_type = 0 quickinfo = 'Collapse subtree' )
          ( function = '&&SEP' icon = `` butn_type = cntb_btype_sep )
          ( function = mc_fc_find icon = 'binoculars' butn_type = 0 quickinfo = 'Find' )
          ( function = mc_fc_calculate icon = 'sum' butn_type = cntb_btype_dropdown quickinfo = 'Total' )
          ( function = '&&SEP' icon = `` butn_type = cntb_btype_sep )
          ( function = mc_fc_print_back icon = 'printer' butn_type = cntb_btype_dropdown quickinfo = 'Print' )
          ( function = mc_fc_current_variant icon = 'table' butn_type = cntb_btype_dropdown quickinfo = 'Layout' ) ).
        LOOP AT mt_toolbar INTO DATA(ls_toolbar_button).
          IF line_exists( mt_toolbar_excluding[ table_line = ls_toolbar_button-function ] ).
            DELETE mt_toolbar INDEX sy-tabix.
          ENDIF.
        ENDLOOP.
      ENDIF.
      mr_toolbar->add_button_group( data_table = mt_toolbar ).
      set_toolbar_menu( fcode = mc_fc_calculate
                        items = VALUE #(
                          ( function = mc_fc_calculate_sum text = 'Total' )
                          ( function = mc_fc_calculate_avg text = 'Average' )
                          ( function = mc_fc_calculate_min text = 'Minimum' )
                          ( function = mc_fc_calculate_max text = 'Maximum' ) ) ).
      set_toolbar_menu( fcode = mc_fc_print_back
                        items = VALUE #(
                          ( function = mc_fc_print_back text = 'Print view' )
                          ( function = mc_fc_print_back_all text = 'Print entire hierarchy' )
                          ( function = mc_fc_print_prev text = 'Print preview of view' )
                          ( function = mc_fc_print_prev_all text = 'Print preview of entire hierarchy' ) ) ).
      set_toolbar_menu( fcode = mc_fc_current_variant
                        items = COND #(
                          WHEN mv_variant_save IS INITIAL
                          THEN VALUE #( ( function = mc_fc_current_variant text = 'Change layout...' )
                                        ( function = mc_fc_load_variant text = 'Select layout...' ) )
                          ELSE VALUE #( ( function = mc_fc_current_variant text = 'Change layout...' )
                                        ( function = mc_fc_load_variant text = 'Select layout...' )
                                        ( function = mc_fc_save_variant text = 'Save layout...' )
                                        ( function = mc_fc_maintain_variant text = 'Manage layouts...' ) ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD set_toolbar_menu.
    DATA(lo_menu) = NEW cl_ctmenu( ).
    LOOP AT items INTO DATA(ls_item).
      IF NOT line_exists( mt_toolbar_excluding[ table_line = ls_item-function ] ).
        lo_menu->add_function( fcode = ls_item-function
                               text  = ls_item-text ).
      ENDIF.
    ENDLOOP.
    mr_toolbar->set_static_ctxmenu( fcode   = fcode
                                    ctxmenu = lo_menu ).
  ENDMETHOD.

  METHOD set_type_from_outtab.
* A catalog entry without an internal type takes the type of the output
* table's field.
    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    CREATE DATA lr_row LIKE LINE OF <outtab>.
    ASSIGN lr_row->* TO <row>.
    LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<fieldcat>) WHERE inttype IS INITIAL.
      ASSIGN COMPONENT <fieldcat>-fieldname OF STRUCTURE <row> TO <component>.
      IF sy-subrc = 0.
        DESCRIBE FIELD <component> TYPE <fieldcat>-inttype.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_columns.
    DATA(lv_aggregation) = SWITCH lvc_s_fcat-do_sum( fcode
      WHEN mc_fc_calculate_min THEN 'A'
      WHEN mc_fc_calculate_max THEN 'B'
      WHEN mc_fc_calculate_avg THEN 'C'
      ELSE 'X' ).
    IF mt_selected_columns IS INITIAL.
      send_message( `Select at least one column` ).
      RETURN.
    ENDIF.
    LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<fieldcat>).
      IF line_exists( mt_selected_columns[ fieldname = <fieldcat>-fieldname ] )
          AND is_numeric_field( <fieldcat> ) = abap_true.
        <fieldcat>-do_sum = COND #( WHEN <fieldcat>-do_sum = lv_aggregation THEN space ELSE lv_aggregation ).
      ENDIF.
    ENDLOOP.
    update_calculations( ).
  ENDMETHOD.

  METHOD set_filter.
    mt_filter = it_filter.
  ENDMETHOD.

  METHOD set_fieldcatalog.
    mt_fieldcatalog = it_fieldcatalog.
  ENDMETHOD.

  METHOD set_first_fieldcatalog.
    IF it_fieldcatalog IS SUPPLIED.
      mt_fieldcatalog = it_fieldcatalog.
    ENDIF.
    IF it_sort IS SUPPLIED.
      mt_sort = it_sort.
    ENDIF.
    IF it_filter IS SUPPLIED.
      mt_filter = it_filter.
    ENDIF.
  ENDMETHOD.

  METHOD create_report_header.
    mt_list_commentary = it_list_commentary.
    cl_gui_control=>set_payload( control = me
                                 payload = |Report header lines={ lines( mt_list_commentary ) }| ).
  ENDMETHOD.

  METHOD add_model_node.
    DATA lv_parent_key TYPE string.
    DATA lv_new_key TYPE string.

    IF i_relat_node_key IS NOT INITIAL.
      READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
        WITH KEY node_key = i_relat_node_key.
      IF sy-subrc <> 0 AND i_relat_node_key <> c_virtual_root_node.
        RAISE relat_node_not_found.
      ENDIF.
      lv_parent_key = i_relat_node_key.
    ENDIF.

    lv_new_key = new_node_key( ).
    add_html_node(
      node_key     = lv_new_key
      parent_key   = lv_parent_key
      relationship = i_relationship
      text         = COND #( WHEN i_node_text IS SUPPLIED AND i_node_text IS NOT INITIAL
                            THEN i_node_text
                            ELSE lv_new_key ) ).
    APPEND VALUE #( ) TO mt_index_outtab.
    e_new_node_key = lv_new_key.
  ENDMETHOD.

  METHOD vroot_children_to_queue.
    CLEAR mv_html_top_node.
    READ TABLE mt_html_nodes INTO DATA(ls_node) INDEX 1.
    IF sy-subrc = 0.
      mv_html_top_node = ls_node-node_key.
    ENDIF.
  ENDMETHOD.

  METHOD calculate_subtree.
    DATA lt_pending TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_pending TYPE string.
    DATA lv_has_child TYPE abap_bool.
    CLEAR i_leafcount.
    APPEND i_node_key TO lt_pending.
    WHILE lt_pending IS NOT INITIAL.
      READ TABLE lt_pending INTO lv_pending INDEX 1.
      DELETE lt_pending INDEX 1.
      lv_has_child = abap_false.
      LOOP AT mt_html_nodes INTO DATA(ls_child)
          WHERE parent_key = lv_pending.
        lv_has_child = abap_true.
        APPEND ls_child-node_key TO lt_pending.
      ENDLOOP.
      IF lv_has_child = abap_false.
        i_leafcount = i_leafcount + 1.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.

  METHOD apply_filter.
    cl_gui_control=>set_payload( control = me
                                 payload = |Tree filter rows={ lines( mt_filter ) }| ).
    reveal_filter_matches( ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD tree_init.
    vroot_children_to_queue( ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_node_context_menu.
* node_context_menu_request is cl_gui_alv_tree's event, which it raises
* itself on a frontend context menu request (TREE_CONTEXT). The base class
* leaves the menu as passed.
    RETURN.
  ENDMETHOD.

  METHOD set_hierarchy_help_fields.
    IF i_doktitle IS SUPPLIED AND ms_hierarchy_header-heading IS INITIAL.
      ms_hierarchy_header-heading = i_doktitle.
    ENDIF.
    IF i_ref_field IS SUPPLIED.
      ms_hierarchy_header-tooltip = i_ref_field.
    ENDIF.
    cl_gui_control=>set_payload(
      control = me
      payload = |Hierarchy help field={ i_ref_field } title={ i_doktitle }| ).
  ENDMETHOD.

  METHOD handle_generic_functions.
    CLEAR e_event_handled.
    IF i_fcode IS INITIAL.
      RETURN.
    ENDIF.
    m_fcode = i_fcode.
    e_event_handled = xsdbool(
      i_fcode = mc_fc_calculate OR
      i_fcode = mc_fc_calculate_avg OR
      i_fcode = mc_fc_calculate_max OR
      i_fcode = mc_fc_calculate_min OR
      i_fcode = mc_fc_calculate_sum ).
    RAISE EVENT after_user_command EXPORTING ucomm = i_fcode.
  ENDMETHOD.

  METHOD set_item_context_menu.
* item_context_menu_request is cl_gui_alv_tree's event, which it raises
* itself on a frontend context menu request (TREE_CONTEXT). The base class
* leaves the menu as passed.
    RETURN.
  ENDMETHOD.

  METHOD add_children_to_control.
    CLEAR e_change.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
      WITH KEY node_key = i_node.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    e_change = xsdbool( line_exists( mt_html_nodes[ parent_key = i_node ] ) ).
    IF e_change = 'X'.
      add_subtree_to_control( i_node_key = i_node ).
    ENDIF.
  ENDMETHOD.

  METHOD set_children_at_front.
    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
    DELETE mt_html_nodes INDEX sy-tabix.
    INSERT ls_node INTO mt_html_nodes INDEX 1.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD update_checked_items.
    DELETE mt_checked_items WHERE nodekey = i_node_key
                              AND fieldname = i_fieldname.
    IF i_checked = abap_true.
      APPEND VALUE #( nodekey   = i_node_key
                      fieldname = i_fieldname ) TO mt_checked_items.
    ENDIF.
  ENDMETHOD.

  METHOD add_subtree_to_control.
    ensure_node_in_control_int( i_node_key ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD ensure_node_in_control_int.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD tree_node_has_children.
    CLEAR e_has_children.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_key_not_found.
    ENDIF.
    e_has_children = xsdbool(
      line_exists( mt_html_nodes[ parent_key = i_node_key ] ) ).
  ENDMETHOD.

  METHOD tree_get_first_leafe.
    DATA lt_pending TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_pending TYPE string.
    DATA lv_has_child TYPE abap_bool.
    APPEND i_node_key TO lt_pending.
    WHILE lt_pending IS NOT INITIAL.
      READ TABLE lt_pending INTO lv_pending INDEX 1.
      DELETE lt_pending INDEX 1.
      READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
        WITH KEY node_key = lv_pending.
      IF sy-subrc <> 0.
        RAISE node_not_found.
      ENDIF.
      lv_has_child = abap_false.
      LOOP AT mt_html_nodes INTO DATA(ls_child)
          WHERE parent_key = lv_pending.
        lv_has_child = abap_true.
        APPEND ls_child-node_key TO lt_pending.
      ENDLOOP.
      IF lv_has_child = abap_false.
        e_node_key = lv_pending.
        RETURN.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.

  METHOD tree_get_parent.
    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc = 0.
      e_parent_node_key = COND #(
        WHEN ls_node-parent_key IS INITIAL THEN c_virtual_root_node
        ELSE ls_node-parent_key ).
    ENDIF.
  ENDMETHOD.

  METHOD tree_get_children.
    DATA(lv_parent_key) = CONV string( i_node_key ).
    CLEAR et_children.
    IF lv_parent_key = c_virtual_root_node.
      CLEAR lv_parent_key.
    ELSEIF NOT line_exists( mt_html_nodes[ node_key = lv_parent_key ] ).
      RAISE node_key_not_found.
    ENDIF.
    LOOP AT mt_html_nodes INTO DATA(ls_node)
        WHERE parent_key = lv_parent_key.
      APPEND ls_node-node_key TO et_children.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_index_from_node_key.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
      WITH KEY node_key = i_node_key.
    IF sy-subrc = 0.
      e_index = sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD frontend_update.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD determine_icon_for_exception.
    e_icon_value = '@5B@'.
  ENDMETHOD.

  METHOD change_line.
    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF i_node_text IS SUPPLIED.
      ls_node-text = i_node_text.
    ENDIF.
    MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD get_node_key_from_index.
    READ TABLE mt_html_nodes INTO DATA(ls_node) INDEX i_index.
    IF sy-subrc = 0.
      e_node_key = ls_node-node_key.
    ENDIF.
  ENDMETHOD.

  METHOD set_default_drop.
    DATA lv_handle TYPE i.
    IF i_drag_drop IS NOT BOUND.
      RAISE invalid_drag_drop_obj.
    ENDIF.
    mr_default_drop = i_drag_drop.
    i_drag_drop->get_handle( IMPORTING handle = lv_handle ).
    cl_gui_control=>set_payload( control = me
                                 payload = |Default drag/drop handle={ lv_handle }| ).
  ENDMETHOD.

  METHOD get_selected_columns.
    FIELD-SYMBOLS <columns> TYPE STANDARD TABLE.
    ASSIGN et_sel_columns TO <columns>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CLEAR <columns>.
    LOOP AT mt_selected_columns INTO DATA(ls_column).
      APPEND ls_column-fieldname TO <columns>.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_toolbar_object.
    DATA lt_events TYPE cntl_simple_events.
    IF mr_toolbar IS NOT BOUND AND parent IS BOUND AND m_no_toolbar = abap_false.
      mr_toolbar = NEW cl_gui_toolbar( parent = parent ).
      mr_toolbar->set_position( height = 32 ).
      APPEND VALUE #(
        eventid    = cl_gui_toolbar=>m_id_function_selected
        appl_event = abap_false ) TO lt_events.
      mr_toolbar->set_registered_events( lt_events ).
      SET HANDLER me->on_toolbar_function FOR mr_toolbar.
      set_toolbar_buttons( ).
    ENDIF.
    er_toolbar = mr_toolbar.
  ENDMETHOD.

  METHOD column_optimize.
    cl_gui_control=>set_payload( control = me
                                 payload = |Tree columns optimized; fields={ lines( mt_fieldcatalog ) }| ).
  ENDMETHOD.

  METHOD update_calculations.
* A node with children shows, in every column the field catalog aggregates,
* the total (X), minimum (A), maximum (B) or mean value (C) of the leaves of
* its subtree.
    DATA lv_value TYPE decfloat34.
    DATA lv_result TYPE decfloat34.
    DATA lv_count TYPE i.
    DATA lv_sample TYPE string.
    DATA lt_parents TYPE ty_node_keys.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

    CLEAR mt_totals.
    LOOP AT mt_html_nodes INTO DATA(ls_node).
      INSERT ls_node-parent_key INTO TABLE lt_parents.
    ENDLOOP.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE do_sum IS NOT INITIAL.
      LOOP AT mt_html_nodes INTO ls_node.
        DATA(lv_index) = sy-tabix.
        IF NOT line_exists( lt_parents[ table_line = ls_node-node_key ] ).
          CONTINUE.
        ENDIF.
        CLEAR: lv_result, lv_count, lv_sample.
        DATA(lv_to) = subtree_end( lv_index ) - 1.
        LOOP AT mt_html_nodes INTO DATA(ls_leaf) FROM lv_index + 1 TO lv_to.
          IF ls_leaf-data_row IS NOT BOUND
              OR line_exists( lt_parents[ table_line = ls_leaf-node_key ] ).
            CONTINUE.
          ENDIF.
          ASSIGN ls_leaf-data_row->* TO <row>.
          ASSIGN COMPONENT ls_fieldcat-fieldname OF STRUCTURE <row> TO <component>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          TRY.
              lv_value = <component>.
            CATCH cx_sy_conversion_error.
              CONTINUE.
          ENDTRY.
          lv_sample = |{ <component> }|.
          lv_count = lv_count + 1.
          CASE ls_fieldcat-do_sum.
            WHEN 'A'.
              IF lv_count = 1 OR lv_value < lv_result.
                lv_result = lv_value.
              ENDIF.
            WHEN 'B'.
              IF lv_count = 1 OR lv_value > lv_result.
                lv_result = lv_value.
              ENDIF.
            WHEN OTHERS.
              lv_result = lv_result + lv_value.
          ENDCASE.
        ENDLOOP.
        IF lv_count = 0.
          CONTINUE.
        ENDIF.
        IF ls_fieldcat-do_sum = 'C'.
          lv_result = lv_result / lv_count.
        ENDIF.
        INSERT VALUE #( node_key  = ls_node-node_key
                        fieldname = ls_fieldcat-fieldname
                        value     = format_total_value( iv_value  = lv_result
                                                        iv_sample = lv_sample ) ) INTO TABLE mt_totals.
      ENDLOOP.
    ENDLOOP.
    IF no_frontend_update IS INITIAL.
      refresh_tree_html( ).
    ENDIF.
  ENDMETHOD.

  METHOD get_frontend_fieldcatalog.
    et_fieldcatalog = mt_fieldcatalog.
  ENDMETHOD.

  METHOD add_html_node.
    DATA lr_data_row TYPE REF TO data.
    DATA ls_new_node TYPE ty_html_node.
    DATA ls_relative TYPE ty_html_node.
    DATA lv_relationship TYPE i.
    DATA lv_relative_index TYPE i.
    FIELD-SYMBOLS <data_row_copy> TYPE any.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS
      WITH KEY node_key = node_key.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.
* The node keeps a copy of the line in the tree's output table;
* the caller's variable usually changes with the next node.
    IF data_row IS SUPPLIED.
      CREATE DATA lr_data_row LIKE data_row.
      ASSIGN lr_data_row->* TO <data_row_copy>.
      <data_row_copy> = data_row.
    ENDIF.
* A new node is collapsed until the program or the user expands it.
    ls_new_node = VALUE #( node_key     = node_key
                           text         = text
                           has_children = has_children
                           is_folder    = is_folder
                           node_image   = node_image
                           open_image   = open_image
                           item_layout  = it_item_layout
                           data_row     = lr_data_row
                           hidden       = hidden
                           style        = style ).
    LOOP AT it_item_layout INTO DATA(ls_item_layout) WHERE chosen = abap_true.
      APPEND VALUE #( nodekey   = node_key
                      fieldname = ls_item_layout-fieldname ) TO mt_checked_items.
    ENDLOOP.

    lv_relationship = relationship.
    IF parent_key IS NOT INITIAL AND parent_key <> c_virtual_root_node.
      READ TABLE mt_html_nodes INTO ls_relative WITH KEY node_key = parent_key.
      IF sy-subrc = 0.
        lv_relative_index = sy-tabix.
      ENDIF.
    ENDIF.
* A sibling goes below the parent of the node it is related to; the first and
* the last sibling are that parent's first and last child.
    IF lv_relative_index > 0.
      CASE lv_relationship.
        WHEN cl_tree_control_base=>relat_prev_sibling.
          ls_new_node-parent_key = ls_relative-parent_key.
          INSERT ls_new_node INTO mt_html_nodes INDEX lv_relative_index.
        WHEN cl_tree_control_base=>relat_next_sibling.
          ls_new_node-parent_key = ls_relative-parent_key.
          DATA(lv_next_index) = subtree_end( lv_relative_index ).
          INSERT ls_new_node INTO mt_html_nodes INDEX lv_next_index.
        WHEN cl_tree_control_base=>relat_first_sibling OR cl_tree_control_base=>relat_last_sibling.
          lv_relationship = COND #(
            WHEN lv_relationship = cl_tree_control_base=>relat_first_sibling
              THEN cl_tree_control_base=>relat_first_child
            ELSE cl_tree_control_base=>relat_last_child ).
          READ TABLE mt_html_nodes INTO DATA(ls_parent)
            WITH KEY node_key = ls_relative-parent_key.
          IF sy-subrc = 0.
            ls_relative = ls_parent.
            lv_relative_index = sy-tabix.
          ELSE.
            CLEAR lv_relative_index.
          ENDIF.
      ENDCASE.
    ENDIF.
    IF NOT line_exists( mt_html_nodes[ node_key = node_key ] ).
      IF lv_relative_index > 0.
        ls_new_node-parent_key = ls_relative-node_key.
        DATA(lv_child_index) = COND i(
          WHEN lv_relationship = cl_tree_control_base=>relat_first_child THEN lv_relative_index + 1
          ELSE subtree_end( lv_relative_index ) ).
        INSERT ls_new_node INTO mt_html_nodes INDEX lv_child_index.
      ELSEIF lv_relationship = cl_tree_control_base=>relat_first_child
          OR lv_relationship = cl_tree_control_base=>relat_first_sibling.
        INSERT ls_new_node INTO mt_html_nodes INDEX 1.
      ELSE.
        APPEND ls_new_node TO mt_html_nodes.
      ENDIF.
    ENDIF.
    IF mt_filter IS NOT INITIAL AND node_matches_filter( ls_new_node ) = abap_true.
      expand_ancestors( ls_new_node-parent_key ).
    ENDIF.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD refresh_tree_html.
    mv_html_outdated = abap_true.
  ENDMETHOD.

  METHOD node_position.
    DATA lv_parent TYPE string.

    level = 1.
    visible = abap_true.
    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_parent = ls_node-parent_key.
* A node cannot be its own ancestor, but nothing stops a caller from building a
* cyclic parent chain, so the walk is bounded by the nesting the control shows.
    DO 32 TIMES.
      IF lv_parent IS INITIAL.
        RETURN.
      ENDIF.
      READ TABLE mt_html_nodes INTO DATA(ls_parent)
        WITH KEY node_key = lv_parent.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      level = level + 1.
      IF ls_parent-expanded = abap_false.
        visible = abap_false.
      ENDIF.
      lv_parent = ls_parent-parent_key.
    ENDDO.
  ENDMETHOD.

  METHOD html_column_widths.
    FIELD-SYMBOLS <column_row> TYPE any.
    FIELD-SYMBOLS <column_value> TYPE any.

    LOOP AT mt_fieldcatalog INTO DATA(ls_width_fieldcat).
      IF ls_width_fieldcat-no_out IS NOT INITIAL OR ls_width_fieldcat-tech IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      DATA(lv_width_heading) = COND string(
        WHEN ls_width_fieldcat-coltext IS INITIAL
          THEN ls_width_fieldcat-fieldname
        ELSE ls_width_fieldcat-coltext ).
      DATA(lv_max_chars) = strlen( lv_width_heading ).
      LOOP AT mt_html_nodes INTO DATA(ls_width_node).
        IF ls_width_node-data_row IS NOT BOUND.
          CONTINUE.
        ENDIF.
        ASSIGN ls_width_node-data_row->* TO <column_row>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        ASSIGN COMPONENT ls_width_fieldcat-fieldname OF STRUCTURE <column_row>
          TO <column_value>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        DATA(lv_width_value) = |{ <column_value> }|.
        IF strlen( lv_width_value ) > lv_max_chars.
          lv_max_chars = strlen( lv_width_value ).
        ENDIF.
      ENDLOOP.
      DATA(lv_column_width) = lv_max_chars * 7 + 20.
      IF lv_column_width < 48.
        lv_column_width = 48.
      ENDIF.
      APPEND VALUE #( fieldname = ls_width_fieldcat-fieldname
                      width     = lv_column_width ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD tree_html.
    DATA lv_depth TYPE i.
    DATA lv_visible TYPE abap_bool.
    DATA ls_node TYPE ty_html_node.
    TYPES: BEGIN OF ty_position,
             node_key TYPE string,
             level    TYPE i,
             open     TYPE abap_bool,
           END OF ty_position.
    DATA lt_positions TYPE HASHED TABLE OF ty_position WITH UNIQUE KEY node_key.
    DATA ls_position TYPE ty_position.
    DATA lt_parents TYPE ty_node_keys.
    DATA lt_hidden TYPE ty_node_keys.
    LOOP AT mt_html_nodes INTO ls_node.
      INSERT ls_node-parent_key INTO TABLE lt_parents.
    ENDLOOP.
    DATA(lt_filter_visible) = filter_visible_keys( ).
    DATA(lt_html_column_width) = html_column_widths( ).
    DATA(lv_hierarchy_width) = COND i(
      WHEN ms_hierarchy_header-width_pix = abap_true
        THEN ms_hierarchy_header-width
      WHEN ms_hierarchy_header-width > 0
        THEN ( ms_hierarchy_header-width * 13 ) / 2
      ELSE 0 ).
    DATA(lv_hierarchy_style) = COND string(
      WHEN lv_hierarchy_width > 0 THEN | style="width:{ lv_hierarchy_width }px;min-width:{ lv_hierarchy_width }px;max-width:{ lv_hierarchy_width }px"|
      ELSE `` ).
    DATA(lv_table_width) = COND i(
      WHEN lv_hierarchy_width > 0 THEN lv_hierarchy_width ELSE 180 ).
    LOOP AT lt_html_column_width INTO DATA(ls_table_column_width).
      lv_table_width = lv_table_width + ls_table_column_width-width.
    ENDLOOP.
    IF mr_toolbar IS BOUND AND m_no_toolbar = abap_false.
      cl_gui_control=>set_payload(
        control = mr_toolbar
        payload = |toolbar-kind=ALV; buttons={ lines( mr_toolbar->m_table_button ) }| ).
    ENDIF.
    DATA(lv_toolbar_spacer) = COND string(
      WHEN mr_toolbar IS BOUND AND m_no_toolbar = abap_false
        THEN '<div class="gg-alv-tree-toolbar-spacer" aria-hidden="true" style="height:32px"></div>'
      ELSE `` ).
    DATA(lv_heading) = ms_hierarchy_header-heading.
    IF lv_heading IS INITIAL.
      lv_heading = 'Hierarchy'.
    ENDIF.
    IF mv_html_title IS NOT INITIAL.
      DATA(lv_title) = |<h2 class="gg-alv-tree-title">{ escape_html( mv_html_title ) }</h2>|.
    ENDIF.
    result = |<section class="gg-alv-tree" aria-label="ALV tree"><input type="hidden" name="{ frontend_field_name( 'present' ) }" value="X">|
             && |{ lv_toolbar_spacer }{ lv_title }{ render_salv_toolbar( ) }{ render_search_dialog( ) }|
             && COND string( WHEN mv_layout_function IS NOT INITIAL
                             THEN mo_layout_dialog->render( ) )
             && |{ mv_top_html }<div class="gg-alv-tree-columns"><table role="tree" data-gg-control-id="{ escape_html( control_id ) }" |
             && |data-item-selection="{ COND string( WHEN m_item_selection = abap_true THEN 'true' ELSE 'false' ) }" |
             && |aria-label="ALV tree" data-field-count="{ lines( mt_fieldcatalog ) }" style="width:100%;min-width:{ lv_table_width }px;table-layout:fixed"><colgroup><col{ lv_hierarchy_style }/>|.
    LOOP AT mt_fieldcatalog INTO DATA(ls_col_fieldcat).
      IF ls_col_fieldcat-no_out IS INITIAL AND ls_col_fieldcat-tech IS INITIAL.
        READ TABLE lt_html_column_width INTO DATA(ls_col_width)
          WITH KEY fieldname = ls_col_fieldcat-fieldname.
        IF sy-subrc = 0.
          result = result && |<col style="width:{ ls_col_width-width }px;min-width:{ ls_col_width-width }px"/>|.
        ELSE.
          result = result && '<col />'.
        ENDIF.
      ENDIF.
    ENDLOOP.
    result = result && |<col style="width:auto"/></colgroup><thead><tr><th scope="col"{ lv_hierarchy_style }>{ escape_html( CONV string( lv_heading ) ) }</th>|.
    result = result && render_headings( ).
    result = result && '</tr></thead><tbody>'.
    LOOP AT mt_html_nodes INTO ls_node.
      IF mt_filter IS NOT INITIAL
          AND NOT line_exists( lt_filter_visible[ table_line = ls_node-node_key ] ).
        CONTINUE.
      ENDIF.
* A node follows its parent, so the parent's position is known here.
      CLEAR ls_position.
      ls_position-open = abap_true.
      READ TABLE lt_positions INTO ls_position WITH TABLE KEY node_key = ls_node-parent_key.
      lv_depth = ls_position-level + 1.
      lv_visible = xsdbool( ls_position-open = abap_true AND ls_node-hidden = abap_false ).
      INSERT VALUE #( node_key = ls_node-node_key
                      level    = lv_depth
                      open     = xsdbool( lv_visible = abap_true AND ls_node-expanded = abap_true ) ) INTO TABLE lt_positions.
* A hidden node hides its subtree, whatever the user expands.
      IF ls_node-hidden = abap_true
          OR line_exists( lt_hidden[ table_line = ls_node-parent_key ] ).
        INSERT ls_node-node_key INTO TABLE lt_hidden.
        CONTINUE.
      ENDIF.
      DATA(lv_is_parent) = xsdbool( line_exists( lt_parents[ table_line = ls_node-node_key ] ) ).
      DATA(lv_has_children) = xsdbool(
        ls_node-has_children = abap_true OR lv_is_parent = abap_true ).
      DATA(lv_label) = item_html(
        is_node   = ls_node
        fieldname = c_hierarchy_column_name
        text      = ls_node-text ).
      DATA(lv_filtered_child) = abap_false.
      IF mt_filter IS NOT INITIAL.
        LOOP AT mt_html_nodes INTO DATA(ls_filter_child)
            WHERE parent_key = ls_node-node_key.
          IF line_exists( lt_filter_visible[ table_line = ls_filter_child-node_key ] ).
            lv_filtered_child = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_filtered_child = abap_false AND lv_is_parent = abap_true.
          lv_has_children = abap_false.
        ENDIF.
      ENDIF.
      DATA(lv_is_expanded) = xsdbool(
        lv_has_children = abap_true
        AND ls_node-expanded = abap_true
        AND lv_is_parent = abap_true ).
      DATA(lv_tree_marker) = COND string(
        WHEN lv_has_children = abap_false THEN ``
        WHEN lv_is_expanded = abap_true THEN '&#9662;'
        ELSE '&#9656;' ).
      DATA(lv_icon_name) = COND string(
        WHEN ls_node-is_folder = abap_true OR lv_has_children = abap_true
          THEN COND string( WHEN lv_is_expanded = abap_true THEN 'folder-open' ELSE 'folder' )
        ELSE 'file-code' ).
      DATA(lv_node_image) = COND string(
        WHEN lv_is_expanded = abap_true AND ls_node-open_image IS NOT INITIAL
          THEN ls_node-open_image
        ELSE ls_node-node_image ).
      DATA(lv_node_icon) = zcl_gg_host_icons=>icon( iv_name     = lv_node_image
                                                    iv_fallback = lv_icon_name ).
      DATA(lv_selected) = COND string(
        WHEN ls_node-selected = abap_true THEN ' aria-current="true" aria-selected="true"'
        ELSE ' aria-selected="false"' ).
      DATA(lv_hidden) = COND string(
        WHEN lv_visible = abap_false THEN ' hidden' ELSE `` ).
      DATA(lv_indent) = ( lv_depth - 1 ) * 18.
      DATA(lv_tree_toggle) = COND string(
        WHEN lv_has_children = abap_true
          THEN |<button type="button" class="gg-tree-disclosure" data-tree-action="toggle" aria-label="{ COND string( WHEN lv_is_expanded = abap_true THEN 'Collapse' ELSE 'Expand' ) } { escape_html( ls_node-text ) }">|
               && |{ lv_tree_marker }</button>|
        ELSE '<span class="gg-tree-disclosure" aria-hidden="true"></span>' ).
      result = result
               && |<tr class="gg-tree-node { cl_gui_control=>state_class( iv_selected = ls_node-selected ) }|
               && |{ style_class( ls_node-style ) }{ COND string( WHEN node_contains_text( ls_node ) = abap_true THEN ` gg-state-found` ELSE `` ) }" |
               && |role="treeitem" tabindex="0" aria-level="{ lv_depth }" |
               && |aria-expanded="{ COND string( WHEN lv_has_children = abap_true THEN COND string( WHEN lv_is_expanded = abap_true THEN 'true' ELSE 'false' ) ELSE `` ) }" |
               && |data-node-key="{ escape_html( ls_node-node_key ) }" data-parent-key="{ escape_html( ls_node-parent_key ) }" |
               && |data-has-children="{ COND string( WHEN lv_has_children = abap_true THEN 'true' ELSE 'false' ) }" |
               && |data-tree-selection="{ COND string( WHEN m_node_selection_mode = cl_gui_column_tree=>node_sel_mode_multiple THEN 'multiple' ELSE 'single' ) }"{ lv_selected }{ lv_hidden }><th scope="row"><span |
               && |class="gg-tree-indent" style="padding-left:{ lv_indent }px">{ lv_tree_toggle }<span class="gg-tree-node-icon" |
               && |aria-hidden="true"{ COND string( WHEN lv_node_image IS INITIAL THEN `` ELSE | data-gg-image="{ escape_html( lv_node_image ) }"| ) }>{ lv_node_icon }</span><span class="gg-tree-node-label">|
               && |{ lv_label }</span></span>{ render_menu( ls_node-node_key ) }</th>|.
      LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
        IF ls_fieldcat-no_out IS NOT INITIAL OR ls_fieldcat-tech IS NOT INITIAL.
          CONTINUE.
        ENDIF.
        DATA(lv_tree_value) = node_field_text(
          is_node   = ls_node
          fieldname = ls_fieldcat-fieldname ).
        DATA(lv_item_markup) = item_html(
          is_node   = ls_node
          fieldname = ls_fieldcat-fieldname
          text      = lv_tree_value
          checkbox  = xsdbool( ls_fieldcat-checkbox = abap_true ) ).
        DATA(lv_cell_class) = COND string(
          WHEN is_numeric_field( ls_fieldcat ) = abap_true
            THEN 'gg-alv-tree-cell gg-alv-tree-cell--number'
          ELSE 'gg-alv-tree-cell' ).
        IF line_exists( mt_totals[ node_key  = ls_node-node_key
                                   fieldname = ls_fieldcat-fieldname ] ).
          lv_cell_class = lv_cell_class && ' gg-alv-tree-cell--total'.
        ENDIF.
        IF line_exists( mt_selected_columns[ fieldname = ls_fieldcat-fieldname ] ).
          lv_cell_class = lv_cell_class && ' gg-state-selected'.
        ENDIF.
        result = result
                 && |<td class="{ lv_cell_class }" data-fieldname="{ escape_html( CONV string( ls_fieldcat-fieldname ) ) }" data-total="{ COND string( WHEN ls_fieldcat-do_sum = 'X' THEN 'true' ELSE 'false' ) }">|
                 && |{ lv_item_markup }{ render_menu( node_key  = ls_node-node_key
                                                      fieldname = ls_fieldcat-fieldname ) }</td>|.
      ENDLOOP.
      result = result && '<td class="gg-alv-tree-filler" aria-hidden="true"></td></tr>'.
    ENDLOOP.
    result = result && |</tbody></table></div>{ mv_end_html }</section>|.
  ENDMETHOD.

  METHOD render_headings.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
      IF ls_fieldcat-no_out IS INITIAL AND ls_fieldcat-tech IS INITIAL.
        DATA(lv_marked) = xsdbool( line_exists( mt_selected_columns[ fieldname = ls_fieldcat-fieldname ] ) ).
        result = result
                 && |<th scope="col"{ COND string( WHEN is_numeric_field( ls_fieldcat ) = abap_true THEN ` class="gg-alv-tree-cell--number"` ELSE `` ) }|
                 && | data-gg-column-select aria-selected="{ COND string( WHEN lv_marked = abap_true THEN `true` ELSE `false` ) }"|
                 && |{ COND string( WHEN ls_fieldcat-tooltip IS NOT INITIAL THEN | title="{ escape_html( CONV string( ls_fieldcat-tooltip ) ) }"| ELSE `` ) }|
                 && | data-fieldname="{ escape_html( CONV string( ls_fieldcat-fieldname ) ) }" data-inttype="{ escape_html( CONV string( ls_fieldcat-inttype ) ) }">|
                 && |<input type="hidden" name="{ frontend_field_name( |column:{ ls_fieldcat-fieldname }| ) }" value="{ ls_fieldcat-fieldname }"{ COND string( WHEN lv_marked = abap_false THEN ` disabled` ) }>|
                 && |{ escape_html( COND string( WHEN ls_fieldcat-coltext IS INITIAL THEN ls_fieldcat-fieldname ELSE ls_fieldcat-coltext ) ) }</th>|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_html_node_state.
    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF expanded IS SUPPLIED.
      ls_node-expanded = expanded.
    ENDIF.
    IF selected IS SUPPLIED.
      ls_node-selected = selected.
    ENDIF.
    MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD clear_html_nodes.
    CLEAR: mt_html_nodes, mt_totals, mt_checked_items, mv_html_top_node.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD leave_page.
    ms_open_menu = ms_menu.
    IF ms_menu IS NOT INITIAL.
      CLEAR ms_menu.
      mv_html_outdated = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD prepare_render.
    IF mo_salv IS BOUND.
      mo_salv->fill_tree( ).
      mv_html_outdated = abap_true.
    ENDIF.
    IF mv_html_outdated = abap_true.
      CLEAR mv_html_outdated.
      cl_gui_control=>set_html( control = me
                                html    = tree_html( ) ).
    ENDIF.
  ENDMETHOD.

  METHOD new_node_key.
* A number is not used again after its node is deleted: the program may still
* hold the old key.
    mv_last_node_number = mv_last_node_number + 1.
    result = |TREE-{ mv_last_node_number }|.
  ENDMETHOD.

  METHOD subtree_end.
    DATA lt_keys TYPE ty_node_keys.

    result = index.
    LOOP AT mt_html_nodes INTO DATA(ls_node) FROM index.
      IF sy-tabix > index AND NOT line_exists( lt_keys[ table_line = ls_node-parent_key ] ).
        RETURN.
      ENDIF.
      INSERT ls_node-node_key INTO TABLE lt_keys.
      result = result + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD node_has_children.
    result = xsdbool( node_key IS NOT INITIAL AND line_exists( mt_html_nodes[ parent_key = node_key ] ) ).
  ENDMETHOD.

  METHOD is_numeric_field.
    DATA lv_type TYPE c LENGTH 1.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

    lv_type = is_fieldcat-inttype.
    IF lv_type IS INITIAL.
      LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE data_row IS BOUND.
        ASSIGN ls_node-data_row->* TO <row>.
        ASSIGN COMPONENT is_fieldcat-fieldname OF STRUCTURE <row> TO <component>.
        IF sy-subrc = 0.
          DESCRIBE FIELD <component> TYPE lv_type.
        ENDIF.
        EXIT.
      ENDLOOP.
    ENDIF.
    result = xsdbool( lv_type IS NOT INITIAL AND lv_type CA 'IPFbs8ae' ).
  ENDMETHOD.

  METHOD item_html.
    READ TABLE is_node-item_layout INTO DATA(ls_layout) WITH KEY fieldname = fieldname.
    IF ls_layout-hidden = abap_true.
      RETURN.
    ENDIF.
    DATA(lv_field) = escape_html( CONV string( fieldname ) ).
    DATA(lv_text) = escape_html( text ).
    DATA(lv_disabled) = COND string( WHEN ls_layout-disabled = abap_true THEN ' disabled' ELSE `` ).
    IF ls_layout-t_image IS NOT INITIAL.
      DATA(lv_icon) = zcl_gg_host_icons=>icon( iv_name     = CONV string( ls_layout-t_image )
                                               iv_fallback = `` ).
      DATA(lv_image) = |<span class="gg-tree-node-icon" aria-hidden="true" data-gg-image="{ escape_html( CONV string( ls_layout-t_image ) ) }">{ lv_icon }</span>|.
    ENDIF.
    IF ls_layout-class = cl_item_tree_control=>item_class_checkbox OR checkbox = abap_true.
* The box of a checkbox item is its CHOSEN state; the text stands next to it.
* A checkbox column of the field catalog shows the value of the field.
      DATA(lv_checked) = xsdbool(
        line_exists( mt_checked_items[ nodekey   = is_node-node_key
                                       fieldname = fieldname ] )
        OR ( ls_layout-class <> cl_item_tree_control=>item_class_checkbox AND ( text = 'X' OR text = '1' ) ) ).
      IF ls_layout-class <> cl_item_tree_control=>item_class_checkbox.
        IF is_node-data_row IS NOT BOUND.
          RETURN.
        ENDIF.
        CLEAR lv_text.
      ENDIF.
      IF ls_layout-editable = abap_false AND checkbox = abap_true.
        lv_disabled = ' disabled'.
      ENDIF.
      result = |{ lv_image }<input type="checkbox" aria-label="{ lv_field }"{ COND string( WHEN lv_checked = abap_true THEN ' checked' ELSE `` ) }{ lv_disabled }> { lv_text }|.
    ELSEIF ls_layout-class = cl_item_tree_control=>item_class_link.
      result = |{ lv_image }<a href="#" class="gg-tree-item-link" data-tree-action="link" data-node-key="{ escape_html( is_node-node_key ) }" data-item-name="{ lv_field }">{ lv_text }</a>|.
    ELSEIF ls_layout-class = cl_item_tree_control=>item_class_button.
      result = |{ lv_image }<button type="button" class="gg-tree-item-button" data-tree-action="button" data-node-key="{ escape_html( is_node-node_key ) }" data-item-name="{ lv_field }"|
               && |{ lv_disabled }>{ lv_text }</button>|.
    ELSE.
      result = lv_image && lv_text.
    ENDIF.
    IF ls_layout-style > cl_tree_control_base=>style_default.
      result = |<span class="gg-tree-styled{ style_class( ls_layout-style ) }">{ result }</span>|.
    ENDIF.
  ENDMETHOD.

  METHOD style_class.
    IF style > cl_tree_control_base=>style_default AND style <= cl_tree_control_base=>style_emphasized_c.
      result = | gg-tree-style-{ style }|.
    ENDIF.
  ENDMETHOD.

  METHOD render_menu.
    IF ms_menu-items IS NOT INITIAL AND ms_menu-node_key = node_key AND ms_menu-fieldname = fieldname.
      result = menu_html(
        items  = ms_menu-items
        event  = 'TREE_MENU'
        params = VALUE #( ( node_key ) ( CONV string( fieldname ) ) ) ).
      result = |<div class="gg-context-popup">{ result }</div>|.
    ENDIF.
  ENDMETHOD.

  METHOD render_salv_toolbar.
    IF mo_salv IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT mo_salv->toolbar( ) INTO DATA(ls_button).
      IF ls_button-butn_type = cntb_btype_sep.
        result = result && |<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>|.
        CONTINUE.
      ENDIF.
      DATA(lv_value) = frontend_event_value( event  = 'FUNCTION'
                                             params = VALUE #( ( CONV string( ls_button-function ) ) ) ).
      DATA(lv_quickinfo) = escape_html( CONV string( ls_button-quickinfo ) ).
      DATA(lv_icon) = COND string(
        WHEN ls_button-icon IS NOT INITIAL
          THEN zcl_gg_host_icons=>icon( iv_name     = CONV string( ls_button-icon )
                                        iv_fallback = `` ) ).
      result = result
               && |<button class="gg-alv-tool-button" type="submit" name="gg_control_event" value="{ lv_value }" formnovalidate title="{ lv_quickinfo }" aria-label="{ lv_quickinfo }"|
               && |{ COND string( WHEN ls_button-disabled = abap_true THEN ` disabled` ELSE `` ) }>{ lv_icon }{ escape_html( CONV string( ls_button-text ) ) }</button>|.
      IF ls_button-butn_type = cntb_btype_dropdown.
        DATA(lv_menu) = menu_html( items = mo_salv->toolbar_menu( ls_button-function )
                                   event = 'FUNCTION'
                                   label = CONV string( ls_button-quickinfo ) ).
        IF lv_menu IS NOT INITIAL AND ls_button-disabled = abap_false.
          result = result
                   && |<details class="gg-toolbar-dropdown"><summary title="{ lv_quickinfo }" aria-label="{ lv_quickinfo } menu" aria-haspopup="menu">|
                   && |<span class="gg-toolbar-arrow" aria-hidden="true">&#9662;</span></summary>{ lv_menu }</details>|.
        ENDIF.
      ENDIF.
    ENDLOOP.
    IF result IS NOT INITIAL.
      result = |<div class="gg-alv-toolbar" role="toolbar" aria-label="ALV toolbar" data-toolbar-scope="control">{ result }</div>|.
    ENDIF.
  ENDMETHOD.

  METHOD expand_selection.
    DATA lt_keys TYPE ty_node_keys.

    DATA(lv_all) = xsdbool( NOT line_exists( mt_html_nodes[ selected = abap_true ] ) ).
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>).
      IF lv_all = abap_true OR <node>-selected = abap_true
          OR line_exists( lt_keys[ table_line = <node>-parent_key ] ).
        INSERT <node>-node_key INTO TABLE lt_keys.
        <node>-expanded = expanded.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

ENDCLASS.

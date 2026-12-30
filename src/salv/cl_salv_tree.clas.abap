* The object model of an ALV tree. A cl_gui_alv_tree shows it: before each page
* the control takes the nodes from here, so a change to a node, an item or a
* column needs no further call.
CLASS cl_salv_tree DEFINITION PUBLIC INHERITING FROM cl_salv_model_base
  GLOBAL FRIENDS cl_alv_tree_base cl_gui_alv_tree.
  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        hide_header TYPE abap_bool OPTIONAL
        r_container TYPE REF TO cl_gui_container OPTIONAL.

    CLASS-METHODS factory
      IMPORTING
        hide_header TYPE abap_bool OPTIONAL
        r_container TYPE REF TO cl_gui_container OPTIONAL
      EXPORTING
        r_salv_tree TYPE REF TO cl_salv_tree
      CHANGING
        t_table     TYPE STANDARD TABLE
      RAISING
        cx_salv_error.

    METHODS get_nodes
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_nodes.

    METHODS get_columns
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_columns_tree.

    METHODS get_functions
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_functions_tree.

    METHODS get_selections
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_selections_tree.

    METHODS get_event
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_events_tree.

    METHODS get_tree_settings
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_tree_settings.

    METHODS get_aggregations
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_aggregations.

    METHODS get_layout
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_layout.

    METHODS set_data
      CHANGING
        t_table TYPE STANDARD TABLE.

    METHODS set_top_of_list IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_top_of_list RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_end_of_list IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_end_of_list RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_top_of_list_print IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_top_of_list_print RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS set_end_of_list_print IMPORTING value TYPE REF TO cl_salv_form_element.
    METHODS get_end_of_list_print RETURNING VALUE(value) TYPE REF TO cl_salv_form_element.
    METHODS display.

    METHODS trigger_link_click
      IMPORTING
        node_key   TYPE salv_de_node_key
        columnname TYPE lvc_fname.

    METHODS trigger_double_click
      IMPORTING
        node_key   TYPE salv_de_node_key
        columnname TYPE lvc_fname.

  PRIVATE SECTION.
    DATA mr_table TYPE REF TO data.
    DATA mo_nodes TYPE REF TO cl_salv_nodes.
    DATA mo_columns TYPE REF TO cl_salv_columns_tree.
    DATA mo_functions TYPE REF TO cl_salv_functions_tree.
    DATA mo_selections TYPE REF TO cl_salv_selections_tree.
    DATA mo_events TYPE REF TO cl_salv_events_tree.
    DATA mo_tree_settings TYPE REF TO cl_salv_tree_settings.
    DATA mo_aggregations TYPE REF TO cl_salv_aggregations.
    DATA mo_layout TYPE REF TO cl_salv_layout.

    DATA mo_container TYPE REF TO cl_gui_container.
    DATA mo_frame TYPE REF TO cl_salv_list_frame.
    DATA mo_tree TYPE REF TO cl_gui_alv_tree.
    DATA mv_hide_header TYPE abap_bool.
    DATA mv_started TYPE abap_bool.

    METHODS build_metadata.

    METHODS create_tree.

* Hands the model to the control.
    METHODS fill_tree.

    METHODS add_to_tree
      IMPORTING
        node       TYPE REF TO cl_salv_node
        parent_key TYPE salv_de_node_key OPTIONAL.

    METHODS item_layout
      IMPORTING
        columnname    TYPE lvc_fname
        item          TYPE REF TO cl_salv_item
      RETURNING
        VALUE(result) TYPE lvc_s_layi.

    METHODS field_catalog
      RETURNING
        VALUE(result) TYPE lvc_t_fcat.

    METHODS toolbar
      RETURNING
        VALUE(result) TYPE ttb_button.

* The entries below a button of the toolbar: the ones the program offers.
    METHODS toolbar_menu
      IMPORTING
        function      TYPE ui_func
      RETURNING
        VALUE(result) TYPE zcl_gg_context_menu_state=>ty_items.

    METHODS application_buttons
      IMPORTING
        iv_left       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ttb_button.

    METHODS on_function
      IMPORTING
        fcode TYPE salv_de_function.

* Takes over what the user changed in the control.
    METHODS read_tree_state.
    METHODS adopt_user_changes.

* The layout of the start is applied once; from then on the user's changes
* are in the object model.
    METHODS start_layout.

    METHODS on_link_click FOR EVENT link_click OF cl_gui_alv_tree
      IMPORTING fieldname node_key.
    METHODS on_button_click FOR EVENT button_click OF cl_gui_alv_tree
      IMPORTING fieldname node_key.
    METHODS on_item_double_click FOR EVENT item_double_click OF cl_gui_alv_tree
      IMPORTING fieldname node_key.
    METHODS on_node_double_click FOR EVENT node_double_click OF cl_gui_alv_tree
      IMPORTING node_key.
    METHODS on_checkbox_change FOR EVENT checkbox_change OF cl_gui_alv_tree
      IMPORTING checked fieldname node_key.
    METHODS on_expand_nc FOR EVENT expand_nc OF cl_gui_alv_tree
      IMPORTING node_key.

ENDCLASS.

CLASS cl_salv_tree IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    mo_nodes = NEW cl_salv_nodes( ).
    mo_frame = NEW #( ).
    mo_columns = NEW cl_salv_columns_tree( ).
    mo_functions = NEW cl_salv_functions_tree( ).
    mo_selections = NEW cl_salv_selections_tree( ).
    mo_events = NEW cl_salv_events_tree( ).
    mo_tree_settings = NEW cl_salv_tree_settings( ).
    mo_aggregations = NEW cl_salv_aggregations( mo_columns ).
    mo_layout = NEW cl_salv_layout( ).
    mo_tree_settings->set_hierarchy_header( 'Hierarchy' ).
    mv_hide_header = hide_header.
    mo_container = r_container.
  ENDMETHOD.

  METHOD factory.
    r_salv_tree = NEW cl_salv_tree(
      hide_header = hide_header
      r_container = r_container ).
    r_salv_tree->set_data( CHANGING t_table = t_table ).
  ENDMETHOD.

  METHOD get_aggregations.
    value = mo_aggregations.
  ENDMETHOD.

  METHOD get_layout.
    value = mo_layout.
  ENDMETHOD.

  METHOD set_data.
    GET REFERENCE OF t_table INTO mr_table.
    build_metadata( ).
  ENDMETHOD.

  METHOD get_nodes.
    value = mo_nodes.
  ENDMETHOD.

  METHOD get_columns.
    value = mo_columns.
  ENDMETHOD.

  METHOD get_functions.
    value = mo_functions.
  ENDMETHOD.

  METHOD get_selections.
    value = mo_selections.
  ENDMETHOD.

  METHOD get_event.
    value = mo_events.
  ENDMETHOD.

  METHOD get_tree_settings.
    value = mo_tree_settings.
  ENDMETHOD.

  METHOD set_top_of_list.
    mo_frame->mo_top = value.
  ENDMETHOD.

  METHOD get_top_of_list.
    value = mo_frame->mo_top.
  ENDMETHOD.

  METHOD set_end_of_list.
    mo_frame->mo_end = value.
  ENDMETHOD.

  METHOD get_end_of_list.
    value = mo_frame->mo_end.
  ENDMETHOD.

  METHOD set_top_of_list_print.
    mo_frame->mo_top_print = value.
  ENDMETHOD.

  METHOD get_top_of_list_print.
    value = mo_frame->mo_top_print.
  ENDMETHOD.

  METHOD set_end_of_list_print.
    mo_frame->mo_end_print = value.
  ENDMETHOD.

  METHOD get_end_of_list_print.
    value = mo_frame->mo_end_print.
  ENDMETHOD.

  METHOD display.
    create_tree( ).
    mo_tree->prepare_render( ).
  ENDMETHOD.

  METHOD trigger_link_click.
    mo_events->raise_link_click( columnname = columnname
                                 node_key   = node_key ).
  ENDMETHOD.

  METHOD trigger_double_click.
    mo_events->raise_double_click( columnname = columnname
                                   node_key   = node_key ).
  ENDMETHOD.

  METHOD build_metadata.
    DATA lo_table_descr TYPE REF TO cl_abap_tabledescr.
    DATA lo_line_descr TYPE REF TO cl_abap_datadescr.
    FIELD-SYMBOLS <lt_table> TYPE ANY TABLE.

    IF mr_table IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mr_table->* TO <lt_table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lo_table_descr ?= cl_abap_tabledescr=>describe_by_data( <lt_table> ).
    lo_line_descr = lo_table_descr->get_table_line_type( ).
    IF lo_line_descr->kind = cl_abap_typedescr=>kind_struct.
      DATA(lo_struct_descr) = CAST cl_abap_structdescr( lo_line_descr ).
      LOOP AT lo_struct_descr->get_components( ) INTO DATA(ls_component).
        mo_columns->add_column( CONV lvc_fname( ls_component-name ) ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD create_tree.
    IF mo_tree IS BOUND.
      RETURN.
    ENDIF.
    mo_tree = NEW cl_gui_alv_tree( parent              = mo_container
                                   node_selection_mode = cl_gui_column_tree=>node_sel_mode_multiple
                                   no_toolbar          = abap_true ).
* Without a container the tree is the program's fullscreen output.
    IF mo_container IS NOT BOUND.
      zcl_gg_gui_runtime=>initialize( control = mo_tree
                                      kind    = 'SALV_FULLSCREEN' ).
    ENDIF.
    mo_tree->mo_salv = me.
    SET HANDLER on_link_click FOR mo_tree.
    SET HANDLER on_button_click FOR mo_tree.
    SET HANDLER on_item_double_click FOR mo_tree.
    SET HANDLER on_node_double_click FOR mo_tree.
    SET HANDLER on_checkbox_change FOR mo_tree.
    SET HANDLER on_expand_nc FOR mo_tree.
  ENDMETHOD.

  METHOD fill_tree.
* Only a tree on a page of its own has a frame.
    IF mo_container IS NOT BOUND.
      mo_tree->mv_top_html = mo_frame->top_html( ).
      mo_tree->mv_end_html = mo_frame->end_html( ).
    ENDIF.
    IF mv_hide_header = abap_false.
      mo_tree->mv_html_title = mo_tree_settings->get_header( ).
    ENDIF.
    mo_tree->ms_hierarchy_header-heading = mo_tree_settings->get_hierarchy_header( ).
    mo_tree->ms_hierarchy_header-tooltip = mo_tree_settings->get_hierarchy_tooltip( ).
    mo_tree->ms_hierarchy_header-width = mo_tree_settings->get_hierarchy_size( ).
    mo_tree->ms_hierarchy_header-width_pix = mo_tree_settings->is_hierarchy_size_in_pixel( ).
    mo_tree->mt_fieldcatalog = field_catalog( ).
    start_layout( ).
    CLEAR: mo_tree->mt_html_nodes, mo_tree->mt_checked_items.
    LOOP AT mo_nodes->mt_roots INTO DATA(ls_root).
      add_to_tree( ls_root-node ).
    ENDLOOP.
    mo_tree->update_calculations( ).
  ENDMETHOD.

  METHOD start_layout.
    DATA ls_layout TYPE cl_alv_variant=>ty_layout.

    mo_layout->variant( IMPORTING es_variant = mo_tree->ms_variant
                                  ev_save    = mo_tree->mv_variant_save ).
    IF mv_started = abap_true.
      mo_tree->ms_variant-variant = mo_layout->ms_current_layout-layout.
      mo_tree->ms_variant-text = mo_layout->ms_current_layout-text.
      RETURN.
    ENDIF.
    mv_started = abap_true.
    mo_tree->mv_variant_default = mo_layout->has_default( ).
    IF mo_tree->ms_variant-report IS INITIAL.
      RETURN.
    ENDIF.
    mo_tree->ms_variant-variant = mo_layout->get_initial_layout( ).
    IF mo_tree->ms_variant-variant IS NOT INITIAL.
      ls_layout = cl_alv_variant=>read_layout( mo_tree->ms_variant ).
    ELSEIF mo_layout->has_default( ) = abap_true.
      ls_layout = cl_alv_variant=>read_default_layout( mo_tree->ms_variant ).
    ENDIF.
    mo_tree->ms_variant-variant = ls_layout-variant.
    IF ls_layout-variant IS NOT INITIAL.
      cl_alv_variant=>apply_layout(
        EXPORTING
          is_layout   = ls_layout
        CHANGING
          ct_fieldcat = mo_tree->mt_fieldcatalog
          ct_sort     = mo_tree->mt_sort ).
      adopt_user_changes( ).
    ENDIF.
  ENDMETHOD.

  METHOD add_to_tree.
    DATA lr_row TYPE REF TO data.
    DATA lt_layout TYPE lvc_t_layi.
    FIELD-SYMBOLS <source> TYPE any.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

    IF node->mr_data_row IS BOUND.
      ASSIGN node->mr_data_row->* TO <source>.
      CREATE DATA lr_row LIKE <source>.
      ASSIGN lr_row->* TO <row>.
      <row> = <source>.
    ENDIF.
    LOOP AT node->mt_items INTO DATA(ls_item).
      APPEND item_layout( columnname = ls_item-columnname
                          item       = ls_item-item ) TO lt_layout.
      IF ls_item-item->is_checked( ) = abap_true.
        APPEND VALUE #( nodekey   = node->mv_key
                        fieldname = ls_item-columnname ) TO mo_tree->mt_checked_items.
      ENDIF.
* The value of an item replaces the value of the row in that column.
      IF ls_item-item->get_value( ) IS NOT INITIAL AND <row> IS ASSIGNED.
        ASSIGN COMPONENT ls_item-columnname OF STRUCTURE <row> TO <component>.
        IF sy-subrc = 0.
          TRY.
              <component> = ls_item-item->get_value( ).
            CATCH cx_sy_conversion_error.
              CONTINUE.
          ENDTRY.
        ENDIF.
      ENDIF.
    ENDLOOP.
    DATA(lt_selected) = mo_selections->get_selected_nodes( ).
    APPEND VALUE #(
      node_key     = node->mv_key
      parent_key   = parent_key
      text         = node->get_text( )
      expanded     = node->mv_expanded
      selected     = xsdbool( line_exists( lt_selected[ node_key = node->mv_key ] ) )
      has_children = node->mv_expander
      is_folder    = node->mv_folder
      node_image   = node->mv_collapsed_icon
      open_image   = node->mv_expanded_icon
      item_layout  = lt_layout
      data_row     = lr_row
      hidden       = xsdbool( node->mv_visible = abap_false )
      style        = node->mv_row_style ) TO mo_tree->mt_html_nodes.
    LOOP AT node->mt_children INTO DATA(ls_child).
      add_to_tree( node       = ls_child-node
                   parent_key = node->mv_key ).
    ENDLOOP.
  ENDMETHOD.

  METHOD item_layout.
    result-fieldname = columnname.
    result-class = COND #( WHEN item->get_type( ) = if_salv_c_item_type=>default
                           THEN if_salv_c_item_type=>text
                           ELSE item->get_type( ) ).
    result-chosen = item->is_checked( ).
    result-editable = item->is_editable( ).
    result-disabled = xsdbool( result-class = cl_gui_column_tree=>item_class_checkbox
                               AND item->is_editable( ) = abap_false ).
    result-t_image = item->get_icon( ).
    result-style = item->get_style( ).
  ENDMETHOD.

  METHOD field_catalog.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_field TYPE lvc_s_fcat.
    DATA ls_ddic TYPE dfies.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.

    ASSIGN mr_table->* TO <table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lo_table ?= cl_abap_typedescr=>describe_by_data( <table> ).
    IF lo_table->get_table_line_type( )->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.
    lo_struct ?= lo_table->get_table_line_type( ).
    LOOP AT mo_columns->get( ) INTO DATA(ls_column).
      CLEAR: ls_field, ls_ddic.
      ls_field-col_pos = sy-tabix.
      ls_field-fieldname = ls_column-columnname.
      lo_struct->get_component_type(
        EXPORTING
          p_name              = ls_column-columnname
        RECEIVING
          p_descr_ref         = lo_type
        EXCEPTIONS
          component_not_found = 1
          OTHERS              = 2 ).
      IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_elem.
        CONTINUE.
      ENDIF.
      ls_field-inttype = lo_type->type_kind.
      IF lo_type->is_ddic_type( ) = abap_true.
        lo_element ?= lo_type.
        lo_element->get_ddic_field(
          RECEIVING
            p_flddescr   = ls_ddic
          EXCEPTIONS
            not_found    = 1
            no_ddic_type = 2
            OTHERS       = 3 ).
        IF sy-subrc <> 0.
          CLEAR ls_ddic.
        ENDIF.
      ENDIF.
* Texts the program set win over the field labels of the dictionary.
      ls_field-coltext = ls_column-r_column->get_long_text( ).
      IF ls_field-coltext IS INITIAL.
        ls_field-coltext = ls_column-r_column->get_medium_text( ).
      ENDIF.
      IF ls_field-coltext IS INITIAL.
        ls_field-coltext = ls_column-r_column->get_short_text( ).
      ENDIF.
      IF ls_field-coltext IS INITIAL.
        ls_field-coltext = ls_ddic-scrtext_l.
      ENDIF.
      ls_column-r_column->format_fieldcat( CHANGING cs_fieldcat = ls_field ).
      ls_field-tech = ls_column-r_column->is_technical( ).
      ls_field-no_out = xsdbool( ls_column-r_column->is_visible( ) = abap_false ).
      ls_field-do_sum = mo_aggregations->do_sum( ls_column-columnname ).
      APPEND ls_field TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD toolbar.
* The generic functions the tree control can do, as far as the program shows
* them; the program's own ones go in front or behind.
    DATA(lt_generic) = VALUE ttb_button(
      ( function = if_salv_c_function_tree=>expand icon = 'chevron-down' quickinfo = 'Expand subtree' )
      ( function = if_salv_c_function_tree=>collapse icon = 'chevron-up' quickinfo = 'Collapse subtree' )
      ( butn_type = cntb_btype_sep )
      ( function = if_salv_c_function_tree=>find icon = 'binoculars' quickinfo = 'Find' )
      ( function = if_salv_c_function_tree=>agg icon = 'sum' quickinfo = 'Total' butn_type = cntb_btype_dropdown )
      ( butn_type = cntb_btype_sep )
      ( function = if_salv_c_function_tree=>print_view icon = 'printer' quickinfo = 'Print' butn_type = cntb_btype_dropdown )
      ( function = if_salv_c_function_tree=>layout_change icon = 'table' quickinfo = 'Layout' butn_type = cntb_btype_dropdown ) ).
    result = application_buttons( abap_true ).
    LOOP AT lt_generic INTO DATA(ls_generic).
      IF ls_generic-butn_type = cntb_btype_sep.
        DATA(lv_separator) = xsdbool( result IS NOT INITIAL ).
        CONTINUE.
      ENDIF.
      IF mo_functions->is_visible( ls_generic-function ) = abap_false
          AND toolbar_menu( ls_generic-function ) IS INITIAL.
        CONTINUE.
      ENDIF.
      IF lv_separator = abap_true.
        APPEND VALUE #( butn_type = cntb_btype_sep ) TO result.
        lv_separator = abap_false.
      ENDIF.
      ls_generic-disabled = xsdbool( mo_functions->is_item( ls_generic-function ) = abap_true
                                     AND mo_functions->is_enabled( ls_generic-function ) = abap_false ).
      APPEND ls_generic TO result.
    ENDLOOP.
    APPEND LINES OF application_buttons( abap_false ) TO result.
  ENDMETHOD.

  METHOD toolbar_menu.
    CASE function.
      WHEN if_salv_c_function_tree=>agg.
        result = VALUE #(
          ( fcode = if_salv_c_function_tree=>agg_totals text = 'Total' )
          ( fcode = if_salv_c_function_tree=>agg_average text = 'Average' )
          ( fcode = if_salv_c_function_tree=>agg_min text = 'Minimum' )
          ( fcode = if_salv_c_function_tree=>agg_max text = 'Maximum' ) ).
      WHEN if_salv_c_function_tree=>print_view.
        result = VALUE #(
          ( fcode = if_salv_c_function_tree=>print_view text = 'Print view' )
          ( fcode = if_salv_c_function_tree=>print_all text = 'Print entire hierarchy' )
          ( fcode = if_salv_c_function_tree=>print_view_preview text = 'Print preview of view' )
          ( fcode = if_salv_c_function_tree=>print_all_preview text = 'Print preview of entire hierarchy' ) ).
      WHEN if_salv_c_function_tree=>layout_change.
        result = VALUE #(
          ( fcode = if_salv_c_function_tree=>layout_load text = 'Select layout...' )
          ( fcode = if_salv_c_function_tree=>layout_change text = 'Change layout...' )
          ( fcode = if_salv_c_function_tree=>layout_save text = 'Save layout...' )
          ( fcode = if_salv_c_function_tree=>layout_maintain text = 'Manage layout...' ) ).
* Only the change of the current layout works without a key to save it under.
        IF mo_layout->get_save_restriction( ) IS INITIAL.
          DELETE result WHERE fcode = if_salv_c_function_tree=>layout_save
            OR fcode = if_salv_c_function_tree=>layout_maintain.
        ENDIF.
    ENDCASE.
    LOOP AT result ASSIGNING FIELD-SYMBOL(<item>).
      DATA(lv_index) = sy-tabix.
      IF mo_functions->is_visible( CONV #( <item>-fcode ) ) = abap_false.
        DELETE result INDEX lv_index.
        CONTINUE.
      ENDIF.
      <item>-disabled = xsdbool( mo_functions->is_enabled( CONV #( <item>-fcode ) ) = abap_false ).
    ENDLOOP.
  ENDMETHOD.

  METHOD application_buttons.
    LOOP AT mo_functions->mt_functions INTO DATA(ls_function).
      DATA(lv_left) = xsdbool( ls_function-function->get_position( ) = if_salv_c_function_position=>left_of_salv_functions ).
      IF ls_function-function->get_salv_function( ) = abap_true
          OR ls_function-function->get_visible( ) = abap_false
          OR lv_left <> iv_left.
        CONTINUE.
      ENDIF.
      APPEND VALUE #(
        function  = ls_function-name
        icon      = ls_function-function->get_icon( )
        text      = ls_function-function->get_text( )
        quickinfo = ls_function-function->get_tooltip( )
        disabled  = xsdbool( ls_function-function->get_enable( ) = abap_false ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD on_function.
    IF mo_functions->is_item( fcode ) = abap_true AND mo_functions->is_salv_function( fcode ) = abap_false.
      mo_events->raise_added_function( fcode ).
      RETURN.
    ENDIF.
    mo_events->raise_before_salv_function( fcode ).
    mo_tree->on_toolbar_function( fcode ).
    read_tree_state( ).
    adopt_user_changes( ).
    mo_events->raise_after_salv_function( fcode ).
  ENDMETHOD.

  METHOD read_tree_state.
    DATA lt_selected TYPE salv_t_nodes.

    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_html_node).
      READ TABLE mo_nodes->mt_nodes INTO DATA(ls_node) WITH KEY node_key = ls_html_node-node_key.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ls_node-node->mv_expanded = ls_html_node-expanded.
      IF ls_html_node-selected = abap_true.
        APPEND ls_node TO lt_selected.
      ENDIF.
    ENDLOOP.
    mo_selections->set_selected_nodes( lt_selected ).
  ENDMETHOD.

  METHOD adopt_user_changes.
* What the user totals, moves or hides in the control is in the object model
* afterwards: the next page is filled from there.
    DATA(lt_fieldcat) = mo_tree->mt_fieldcatalog.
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
    mo_aggregations->adopt( lt_fieldcat ).
    mo_layout->ms_current_layout = VALUE #( layout = mo_tree->ms_variant-variant
                                            text   = mo_tree->ms_variant-text ).
  ENDMETHOD.

  METHOD on_link_click.
    mo_events->raise_link_click( columnname = CONV #( fieldname )
                                 node_key   = CONV #( node_key ) ).
  ENDMETHOD.

  METHOD on_button_click.
* SALV has no event of its own for a button: it is a link click.
    mo_events->raise_link_click( columnname = fieldname
                                 node_key   = node_key ).
  ENDMETHOD.

  METHOD on_item_double_click.
    mo_events->raise_double_click( columnname = CONV #( fieldname )
                                   node_key   = node_key ).
  ENDMETHOD.

  METHOD on_node_double_click.
    mo_events->raise_double_click( columnname = '&Hierarchy'
                                   node_key   = node_key ).
  ENDMETHOD.

  METHOD on_checkbox_change.
    READ TABLE mo_nodes->mt_nodes INTO DATA(ls_node) WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    TRY.
        ls_node-node->get_item( fieldname )->set_checked( xsdbool( checked = 'X' ) ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    mo_events->raise_checkbox_change( columnname = fieldname
                                      node_key   = node_key
                                      checked    = xsdbool( checked = 'X' ) ).
  ENDMETHOD.

  METHOD on_expand_nc.
    mo_events->raise_expand_empty_folder( node_key ).
  ENDMETHOD.

ENDCLASS.

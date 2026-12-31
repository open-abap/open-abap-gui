CLASS ltcl_tree_model DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS simple_round_trip FOR TESTING.
    METHODS simple_add_node_errors FOR TESTING.
    METHODS long_node_keys FOR TESTING.
    METHODS walks_the_tree FOR TESTING.
    METHODS needs_a_control FOR TESTING.
    METHODS searches_texts FOR TESTING.
    METHODS search_stops_at_expander FOR TESTING.
    METHODS updates_marked_fields FOR TESTING.
    METHODS list_model_items FOR TESTING.
    METHODS list_model_item_errors FOR TESTING.
    METHODS column_model FOR TESTING.
    METHODS column_model_get_tree FOR TESTING.
    METHODS expands_and_collapses FOR TESTING.
    METHODS registers_events FOR TESTING.

    METHODS three_children
      RETURNING
        VALUE(result) TYPE REF TO cl_simple_tree_model.

    METHODS new_column_model
      RETURNING
        VALUE(result) TYPE REF TO cl_column_tree_model.

    METHODS html
      IMPORTING
        container     TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS add_error
      IMPORTING
        model         TYPE REF TO cl_simple_tree_model
        node_key      TYPE tm_nodekey
        relative      TYPE tm_nodekey OPTIONAL
        relationship  TYPE i OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    METHODS selected_error
      IMPORTING
        model         TYPE REF TO cl_simple_tree_model
      RETURNING
        VALUE(result) TYPE i.
ENDCLASS.

CLASS ltcl_tree_model IMPLEMENTATION.

  METHOD simple_round_trip.
    DATA lt_nodes TYPE treemsnota.
    DATA lt_result TYPE treemsnota.
    DATA ls_node TYPE treemsnodt.
    DATA ls_properties TYPE treemsnodt.
    DATA lo_object TYPE REF TO object.
    DATA(lo_model) = NEW cl_simple_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single ).

    ls_node-node_key = 'ROOT'.
    ls_node-isfolder = abap_true.
    ls_node-text = 'Root'.
    ls_node-n_image = 'normal image'.
    ls_node-exp_image = 'expanded image'.
    ls_node-expander = abap_true.
    ls_node-userobject = lo_model.
    APPEND ls_node TO lt_nodes.
    lo_model->add_nodes( lt_nodes ).
    lo_model->node_get_properties(
      EXPORTING
        node_key   = 'ROOT'
      IMPORTING
        properties = ls_properties ).
    cl_abap_unit_assert=>assert_equals( act = ls_properties
                                        exp = ls_node ).
    lo_model->node_get_user_object(
      EXPORTING
        node_key    = 'ROOT'
      IMPORTING
        user_object = lo_object ).
    cl_abap_unit_assert=>assert_equals( act = lo_object
                                        exp = lo_model ).

* The table of the whole tree can be added to another model.
    lo_model->add_node( node_key          = 'B'
                        isfolder          = abap_false
                        relative_node_key = 'ROOT'
                        text              = 'Second' ).
    lo_model->add_node( node_key          = 'A'
                        isfolder          = abap_false
                        relative_node_key = 'B'
                        relationship      = cl_tree_model=>relat_prev_sibling
                        text              = 'First' ).
    lo_model->get_tree( IMPORTING node_table = lt_nodes ).
    DATA(lo_copy) = NEW cl_simple_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single ).
    lo_copy->add_nodes( lt_nodes ).
    lo_copy->get_tree( IMPORTING node_table = lt_result ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_result )
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = lt_result
                                        exp = lt_nodes ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 2 ]-text
                                        exp = 'First' ).
  ENDMETHOD.

  METHOD simple_add_node_errors.
    DATA(lo_model) = NEW cl_simple_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single ).

    lo_model->add_node( node_key = 'ROOT'
                        isfolder = abap_false
                        text     = 'Root' ).
    cl_abap_unit_assert=>assert_equals( act = add_error( model    = lo_model
                                                         node_key = 'ROOT' )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = add_error( model    = lo_model
                                                         node_key = '' )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = add_error( model        = lo_model
                                                         node_key     = 'X'
                                                         relationship = 9 )
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = add_error( model    = lo_model
                                                         node_key = 'X'
                                                         relative = 'NONE' )
                                        exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = lo_model->get_nr_of_nodes( )
                                        exp = 1 ).
  ENDMETHOD.

  METHOD long_node_keys.
    DATA lv_key TYPE tm_nodekey.
    DATA lt_keys TYPE treemnotab.
    DATA(lo_model) = NEW cl_simple_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single ).

    lo_model->add_node( node_key = 'plant/1000/warehouse/A'
                        isfolder = abap_false
                        text     = 'A' ).
    lo_model->add_node( node_key          = 'plant/1000/warehouse/A/bin/7'
                        isfolder          = abap_false
                        relative_node_key = 'plant/1000/warehouse/A'
                        relationship      = cl_tree_model=>relat_last_child
                        text              = 'Bin' ).
    lo_model->node_get_parent(
      EXPORTING
        node_key        = 'plant/1000/warehouse/A/bin/7'
      IMPORTING
        parent_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'plant/1000/warehouse/A' ).
    lo_model->get_all_node_keys( IMPORTING node_key_table = lt_keys ).
    cl_abap_unit_assert=>assert_equals( act = lt_keys[ 2 ]
                                        exp = 'plant/1000/warehouse/A/bin/7' ).
    cl_abap_unit_assert=>assert_equals( act = add_error( model    = lo_model
                                                         node_key = 'X'
                                                         relative = 'plant/1000/warehouse/B' )
                                        exp = 4 ).
    lo_model->delete_node( 'plant/1000/warehouse/A' ).
    cl_abap_unit_assert=>assert_false( lo_model->node_key_in_tree( 'plant/1000/warehouse/A/bin/7' ) ).
  ENDMETHOD.

  METHOD walks_the_tree.
    DATA lv_key TYPE tm_nodekey.
    DATA lt_keys TYPE treemnotab.
    DATA lt_missing TYPE treemnotab.
    DATA lv_count TYPE i.
    DATA(lo_model) = three_children( ).

    lo_model->node_get_first_child(
      EXPORTING
        node_key       = 'ROOT'
      IMPORTING
        child_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'A' ).
    lo_model->node_get_last_child(
      EXPORTING
        node_key       = 'ROOT'
      IMPORTING
        child_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'C' ).
    lo_model->node_get_next_sibling(
      EXPORTING
        node_key         = 'A'
      IMPORTING
        sibling_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'B' ).
    lo_model->node_get_prev_sibling(
      EXPORTING
        node_key         = 'A'
      IMPORTING
        sibling_node_key = lv_key ).
    cl_abap_unit_assert=>assert_initial( lv_key ).
    lo_model->node_get_nr_of_children(
      EXPORTING
        node_key       = 'ROOT'
      IMPORTING
        nr_of_children = lv_count ).
    cl_abap_unit_assert=>assert_equals( act = lv_count
                                        exp = 3 ).
    lo_model->node_keys_in_tree(
      EXPORTING
        node_key_table        = VALUE #( ( `A` ) ( `Z` ) )
      IMPORTING
        node_keys_in_tree     = lt_keys
        node_keys_not_in_tree = lt_missing ).
    cl_abap_unit_assert=>assert_equals( act = lt_keys
                                        exp = VALUE treemnotab( ( `A` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_missing
                                        exp = VALUE treemnotab( ( `Z` ) ) ).
    lo_model->add_node( node_key = 'ROOT2'
                        isfolder = abap_false
                        text     = 'Second root' ).
    cl_abap_unit_assert=>assert_equals( act = lo_model->get_first_root_node( )
                                        exp = 'ROOT' ).
    cl_abap_unit_assert=>assert_equals( act = lo_model->get_last_root_node( )
                                        exp = 'ROOT2' ).
    cl_abap_unit_assert=>assert_equals( act = lo_model->get_nr_of_root_nodes( )
                                        exp = 2 ).
  ENDMETHOD.

  METHOD needs_a_control.
    DATA lv_key TYPE tm_nodekey.
    DATA lo_control TYPE REF TO cl_gui_control.
    DATA(lo_host) = NEW cl_gui_custom_container( container_name = 'TREE_MODEL_LIFE' ).
    DATA(lo_model) = three_children( ).

    cl_abap_unit_assert=>assert_equals( act = selected_error( lo_model )
                                        exp = 1 ).
    lo_model->set_selected_node( 'B' ).
    lo_model->create_tree_control(
      EXPORTING
        parent  = lo_host
      IMPORTING
        control = lo_control ).
    cl_abap_unit_assert=>assert_bound( lo_control ).
    lo_model->get_selected_node( IMPORTING node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'B' ).
    lo_model->create_tree_control(
      EXPORTING
        parent                       = lo_host
      EXCEPTIONS
        tree_control_already_created = 1
        OTHERS                       = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).

* The model outlives the control and can be shown again.
    lo_host->free( ).
    cl_abap_unit_assert=>assert_equals( act = selected_error( lo_model )
                                        exp = 2 ).
    lo_model->expand_node( 'ROOT' ).
    lo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'TREE_MODEL_AGAIN' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( html( 'TREE_MODEL_AGAIN' ) CS 'Bolt' ) ).
  ENDMETHOD.

  METHOD searches_texts.
    DATA lv_type TYPE i.
    DATA lv_key TYPE tm_nodekey.
    DATA lt_keys TYPE treemnotab.
    DATA(lo_model) = three_children( ).

    lo_model->find_first(
      EXPORTING
        search_string   = 'bo'
      IMPORTING
        result_type     = lv_type
        result_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'B' ).
    cl_abap_unit_assert=>assert_equals( act = lv_type
                                        exp = cl_tree_model=>find_match ).
    lo_model->find_next(
      IMPORTING
        result_type     = lv_type
        result_node_key = lv_key ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'C' ).
    lo_model->find_next( IMPORTING result_type = lv_type ).
    cl_abap_unit_assert=>assert_equals( act = lv_type
                                        exp = cl_tree_model=>find_no_match ).
    lo_model->find_all(
      EXPORTING
        search_string         = '*o*t'
        pattern_search        = abap_true
      IMPORTING
        result_node_key_table = lt_keys ).
    cl_abap_unit_assert=>assert_equals( act = lt_keys
                                        exp = VALUE treemnotab( ( `B` ) ) ).
    lo_model->find_first(
      EXPORTING
        search_string        = 'x'
        start_node           = 'NONE'
      EXCEPTIONS
        start_node_not_found = 1 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD search_stops_at_expander.
    DATA lv_type TYPE i.
    DATA lv_key TYPE tm_nodekey.
    DATA lt_keys TYPE treemnotab.
    DATA(lo_model) = three_children( ).

    lo_model->node_set_expander( node_key = 'A'
                                 expander = abap_true ).
    lo_model->find_all(
      EXPORTING
        search_string            = 'bo'
        stop_at_expander_node    = abap_true
      IMPORTING
        result_type              = lv_type
        result_expander_node_key = lv_key
        result_node_key_table    = lt_keys ).
    cl_abap_unit_assert=>assert_equals( act = lv_type
                                        exp = cl_tree_model=>find_expander_node_hit ).
    cl_abap_unit_assert=>assert_equals( act = lv_key
                                        exp = 'A' ).
    cl_abap_unit_assert=>assert_initial( lt_keys ).
    lo_model->add_node( node_key          = 'A1'
                        isfolder          = abap_false
                        relative_node_key = 'A'
                        relationship      = cl_tree_model=>relat_last_child
                        text              = 'Bottom plate' ).
    lo_model->find_all_continue( IMPORTING result_node_key_table = lt_keys ).
    cl_abap_unit_assert=>assert_equals( act = lt_keys
                                        exp = VALUE treemnotab( ( `A1` ) ( `B` ) ( `C` ) ) ).
  ENDMETHOD.

  METHOD updates_marked_fields.
    DATA lt_updates TYPE treemsunot.
    DATA ls_properties TYPE treemsnodt.
    DATA(lo_model) = three_children( ).

    lt_updates = VALUE #( ( node_key   = 'A'
                            text       = 'Changed'
                            u_text     = abap_true
                            exp_image  = 'BNONE'
                            u_exp_imag = abap_true
                            hidden     = abap_true ) ).
    lo_model->update_nodes( lt_updates ).
    lo_model->node_get_properties(
      EXPORTING
        node_key   = 'A'
      IMPORTING
        properties = ls_properties ).
    cl_abap_unit_assert=>assert_equals( act = ls_properties-text
                                        exp = 'Changed' ).
    cl_abap_unit_assert=>assert_equals( act = ls_properties-exp_image
                                        exp = 'BNONE' ).
    cl_abap_unit_assert=>assert_initial( ls_properties-hidden ).
    lt_updates[ 1 ]-node_key = 'NONE'.
    lo_model->update_nodes(
      EXPORTING
        node_table          = lt_updates
      EXCEPTIONS
        error_in_node_table = 1 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD list_model_items.
    DATA ls_item TYPE treemlitem.
    DATA lt_items TYPE treemlitab.
    DATA lv_type TYPE i.
    DATA lt_hits TYPE treemiks.
    DATA(lo_model) = NEW cl_list_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single
                                             item_selection      = abap_true
                                             with_headers        = abap_true ).

    lo_model->add_node( node_key   = 'ROOT'
                        isfolder   = abap_true
                        item_table = VALUE #( ( item_name = '1'
                                                class     = cl_item_tree_model=>item_class_text
                                                text      = 'List Tree Root' ) ) ).
    lo_model->add_node( node_key          = 'P100'
                        isfolder          = abap_false
                        relative_node_key = 'ROOT'
                        relationship      = cl_tree_model=>relat_last_child
                        item_table        = VALUE #( ( item_name = '1'
                                                       class     = cl_item_tree_model=>item_class_text
                                                       text      = 'P100' )
                                                     ( item_name = '2'
                                                       class     = cl_item_tree_model=>item_class_checkbox
                                                       editable  = abap_true
                                                       text      = 'Mechanical Keyboard' ) ) ).
    lo_model->item_set_text( node_key  = 'P100'
                             item_name = '2'
                             text      = 'Updated Keyboard' ).
    lo_model->item_set_chosen( node_key  = 'P100'
                               item_name = '2'
                               chosen    = abap_true ).
    lo_model->node_get_item(
      EXPORTING
        node_key  = 'P100'
        item_name = '2'
      IMPORTING
        item      = ls_item ).
    cl_abap_unit_assert=>assert_equals( act = ls_item-text
                                        exp = 'Updated Keyboard' ).
    cl_abap_unit_assert=>assert_equals( act = ls_item-chosen
                                        exp = abap_true ).
    lo_model->item_set_chosen(
      EXPORTING
        node_key             = 'P100'
        item_name            = '1'
        chosen               = abap_true
      EXCEPTIONS
        node_not_found       = 1
        item_not_found       = 2
        chosen_not_supported = 3 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 3 ).
    lo_model->node_get_items(
      EXPORTING
        node_key   = 'P100'
      IMPORTING
        item_table = lt_items ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_items )
                                        exp = 2 ).
    lo_model->find_first(
      EXPORTING
        search_string         = 'keyboard'
      IMPORTING
        result_type           = lv_type
        result_item_key_table = lt_hits ).
    cl_abap_unit_assert=>assert_equals( act = lt_hits
                                        exp = VALUE treemiks( ( node_key  = 'P100'
                                                                item_name = '2' ) ) ).
    lo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'TREE_MODEL_LIST' ) ).
    lo_model->expand_node( 'ROOT' ).
    DATA(lv_html) = html( 'TREE_MODEL_LIST' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'List Tree Root' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Updated Keyboard' ) ).
  ENDMETHOD.

  METHOD list_model_item_errors.
    DATA(lo_model) = NEW cl_list_tree_model( node_selection_mode = cl_tree_model=>node_sel_mode_single
                                             with_headers        = abap_false ).

    lo_model->add_node(
      EXPORTING
        node_key            = 'ROOT'
        isfolder            = abap_false
        item_table          = VALUE #( ( item_name = '1'
                                         text      = 'No class' ) )
      EXCEPTIONS
        error_in_item_table = 1
        OTHERS              = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_false( lo_model->node_key_in_tree( 'ROOT' ) ).
    lo_model->add_items(
      EXPORTING
        item_table          = VALUE #( ( node_key  = 'ROOT'
                                         item_name = '1'
                                         class     = cl_item_tree_model=>item_class_text ) )
      EXCEPTIONS
        node_not_found      = 1
        error_in_item_table = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
    lo_model->list_header_set_text(
      EXPORTING
        text                = 'Header'
      EXCEPTIONS
        tree_has_no_headers = 1 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD column_model.
    DATA ls_properties TYPE treemccol.
    DATA lt_order TYPE treev_cona.
    DATA lt_widths TYPE treev_cowt.
    DATA lv_column TYPE tv_itmname.
    DATA(lo_model) = new_column_model( ).

    cl_abap_unit_assert=>assert_equals( act = lo_model->get_nr_of_columns( )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lo_model->get_first_column( )
                                        exp = 'PRODUCT' ).
    lo_model->column_get_next_sibling(
      EXPORTING
        column_name         = 'PRODUCT'
      IMPORTING
        sibling_column_name = lv_column ).
    cl_abap_unit_assert=>assert_equals( act = lv_column
                                        exp = 'STATE' ).
    lo_model->update_column( name             = 'STATE'
                             width            = 20
                             header_text      = 'Not taken'
                             update_width     = abap_true
                             alignment        = cl_item_tree_model=>align_center
                             update_alignment = abap_true ).
    lo_model->column_get_properties(
      EXPORTING
        column_name = 'STATE'
      IMPORTING
        properties  = ls_properties ).
    cl_abap_unit_assert=>assert_equals( act = ls_properties
                                        exp = VALUE treemccol( name       = 'STATE'
                                                               alignment  = 1
                                                               headertext = 'State'
                                                               width      = 20 ) ).
    lo_model->column_set_width(
      EXPORTING
        column_name      = 'NODE'
        width            = 5
      EXCEPTIONS
        column_not_found = 1
        hierarchy_column = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 2 ).
    lo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'TREE_MODEL_COLUMN' ) ).
    lo_model->set_column_order( VALUE #( ( 'STATE' ) ( 'PRODUCT' ) ) ).
    lo_model->get_column_order( IMPORTING columns = lt_order ).
    cl_abap_unit_assert=>assert_equals( act = lt_order
                                        exp = VALUE treev_cona( ( 'STATE' ) ( 'PRODUCT' ) ) ).
    lo_model->get_widths_of_columns( IMPORTING widths_of_columns = lt_widths ).
    cl_abap_unit_assert=>assert_equals( act = lt_widths[ 1 ]
                                        exp = VALUE treev_cowi( name       = 'STATE'
                                                                width_pix  = 160
                                                                width_char = 20 ) ).
    lo_model->expand_node( 'ROOT' ).
    DATA(lv_html) = html( 'TREE_MODEL_COLUMN' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Column Tree Root' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '27 Inch Display' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Ready' ) ).
  ENDMETHOD.

  METHOD column_model_get_tree.
    DATA lt_nodes TYPE treemcnota.
    DATA lt_items TYPE treemcitac.
    DATA(lo_model) = new_column_model( ).

    lo_model->get_tree(
      EXPORTING
        root_node_key = 'P200'
      IMPORTING
        node_table    = lt_nodes
        item_table    = lt_items ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_initial( lt_nodes[ 1 ]-relatkey ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_items )
                                        exp = 3 ).
    lo_model->delete_items( VALUE #( ( node_key  = 'P200'
                                       item_name = 'STATE' ) ) ).
    lo_model->update_items( VALUE #( ( node_key  = 'P200'
                                       item_name = 'PRODUCT'
                                       text      = 'Lamp'
                                       u_text    = abap_true ) ) ).
    lo_model->get_tree( EXPORTING root_node_key = ''
                        IMPORTING item_table    = lt_items ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_items )
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = lt_items[ item_name = 'PRODUCT' ]-text
                                        exp = 'Lamp' ).
    lo_model->get_tree(
      EXPORTING
        root_node_key       = 'NONE'
      EXCEPTIONS
        root_node_not_found = 1 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD expands_and_collapses.
    DATA lt_expanded TYPE treemnotab.
    DATA(lo_model) = three_children( ).

    lo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'TREE_MODEL_EXPAND' ) ).
    lo_model->add_node( node_key          = 'C1'
                        isfolder          = abap_false
                        relative_node_key = 'C'
                        text              = 'C1' ).
    lo_model->add_node( node_key          = 'C2'
                        isfolder          = abap_false
                        relative_node_key = 'C1'
                        text              = 'C2' ).
    lo_model->expand_node( node_key            = 'C1'
                           expand_predecessors = abap_true ).
    lo_model->get_expanded_nodes( IMPORTING node_key_table = lt_expanded ).
    cl_abap_unit_assert=>assert_equals( act = lt_expanded
                                        exp = VALUE treemnotab( ( `ROOT` ) ( `C` ) ( `C1` ) ) ).
    lo_model->collapse_node( 'ROOT' ).
    lo_model->get_expanded_nodes(
      EXPORTING
        no_hidden_nodes = abap_true
      IMPORTING
        node_key_table  = lt_expanded ).
    cl_abap_unit_assert=>assert_initial( lt_expanded ).
    lo_model->collapse_node( node_key         = 'ROOT'
                             collapse_subtree = abap_true ).
    lo_model->get_expanded_nodes( IMPORTING node_key_table = lt_expanded ).
    cl_abap_unit_assert=>assert_initial( lt_expanded ).
    lo_model->expand_node(
      EXPORTING
        node_key       = 'NONE'
      EXCEPTIONS
        node_not_found = 1 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD registers_events.
    DATA lt_events TYPE cntl_simple_events.
    DATA(lo_model) = three_children( ).

    lo_model->set_registered_events( VALUE #( ( eventid    = cl_tree_model=>eventid_node_double_click
                                                appl_event = abap_true ) ) ).
    lo_model->get_registered_events( IMPORTING events = lt_events ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 1 ]-eventid
                                        exp = cl_tree_model=>eventid_node_double_click ).
    lo_model->set_registered_events(
      EXPORTING
        events                    = VALUE #( ( eventid = cl_item_tree_model=>eventid_link_click ) )
      EXCEPTIONS
        illegal_event_combination = 1
        unknown_event             = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 2 ).
  ENDMETHOD.

  METHOD three_children.
    result = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single ).
    result->add_nodes( VALUE #( ( node_key = 'ROOT'
                                  isfolder = abap_true
                                  text     = 'Parts' )
                                ( node_key  = 'A'
                                  relatkey  = 'ROOT'
                                  relatship = cl_tree_model=>relat_last_child
                                  text      = 'Nut' )
                                ( node_key  = 'B'
                                  relatkey  = 'ROOT'
                                  relatship = cl_tree_model=>relat_last_child
                                  text      = 'Bolt' )
                                ( node_key  = 'C'
                                  relatkey  = 'ROOT'
                                  relatship = cl_tree_model=>relat_last_child
                                  text      = 'Box' ) ) ).
  ENDMETHOD.

  METHOD new_column_model.
    DATA ls_header TYPE treemhhdr.

    ls_header-heading = 'Node'.
    ls_header-width = 30.
    result = NEW #( node_selection_mode   = cl_tree_model=>node_sel_mode_single
                    hierarchy_column_name = 'NODE'
                    hierarchy_header      = ls_header ).
    result->add_column( name        = 'PRODUCT'
                        width       = 25
                        header_text = 'Product' ).
    result->add_column( name        = 'STATE'
                        width       = 10
                        header_text = 'State' ).
    result->add_nodes( VALUE #( ( node_key = 'ROOT'
                                  isfolder = abap_true )
                                ( node_key = 'P200'
                                  relatkey = 'ROOT' ) ) ).
    result->add_items( VALUE #( class = cl_item_tree_model=>item_class_text
                                ( node_key  = 'ROOT'
                                  item_name = 'NODE'
                                  text      = 'Column Tree Root' )
                                ( node_key  = 'P200'
                                  item_name = 'NODE'
                                  text      = 'P200' )
                                ( node_key  = 'P200'
                                  item_name = 'PRODUCT'
                                  text      = '27 Inch Display' )
                                ( node_key  = 'P200'
                                  item_name = 'STATE'
                                  text      = 'Ready' ) ) ).
  ENDMETHOD.

  METHOD html.
    result = zcl_gg_gui_runtime=>render_html(
      iv_document       = abap_false
      iv_container_name = container ).
  ENDMETHOD.

  METHOD add_error.
    model->add_node(
      EXPORTING
        node_key                = node_key
        isfolder                = abap_false
        relative_node_key       = relative
        relationship            = relationship
        text                    = 'Node'
      EXCEPTIONS
        node_key_exists         = 1
        node_key_empty          = 2
        illegal_relationship    = 3
        relative_node_not_found = 4 ).
    result = sy-subrc.
  ENDMETHOD.

  METHOD selected_error.
    model->get_selected_node(
      EXCEPTIONS
        control_not_existing = 1
        control_dead         = 2
        OTHERS               = 3 ).
    result = sy-subrc.
  ENDMETHOD.

ENDCLASS.

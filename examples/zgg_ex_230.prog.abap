REPORT zgg_ex_230.

* A simple tree model: node keys of any length, nodes that are loaded when their
* folder is opened, a search, and a model that outlives its control.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS find_first.
    METHODS find_next.
    METHODS find_all.
    METHODS properties.
    METHODS rename.
    METHODS rebuild.

  PRIVATE SECTION.
    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_model TYPE REF TO cl_simple_tree_model.

    METHODS show.
    METHODS show_hit
      IMPORTING
        type     TYPE i
        node_key TYPE tm_nodekey.
    METHODS on_open
      FOR EVENT expand_no_children OF cl_simple_tree_model
      IMPORTING node_key.
    METHODS on_double_click
      FOR EVENT node_double_click OF cl_simple_tree_model
      IMPORTING node_key.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.
DATA gv_find TYPE c LENGTH 20.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'FIND'.
      go_model->find_first( ).
    WHEN 'NEXT'.
      go_model->find_next( ).
    WHEN 'ALL'.
      go_model->find_all( ).
    WHEN 'PROP'.
      go_model->properties( ).
    WHEN 'RENAME'.
      go_model->rename( ).
    WHEN 'REBUILD'.
      go_model->rebuild( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_model = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single ).
    mo_model->set_registered_events( VALUE #( ( eventid = cl_tree_model=>eventid_node_double_click ) ) ).
    SET HANDLER on_open FOR mo_model.
    SET HANDLER on_double_click FOR mo_model.
    mo_model->add_node( node_key = 'plant/1000'
                        isfolder = 'X'
                        text     = 'Plant Hamburg' ).
    mo_model->add_node( node_key          = 'plant/1000/raw-materials'
                        relative_node_key = 'plant/1000'
                        relationship      = cl_tree_model=>relat_last_child
                        isfolder          = 'X'
                        expander          = 'X'
                        text              = 'Raw materials' ).
    mo_model->add_node( node_key          = 'plant/1000/finished-goods'
                        relative_node_key = 'plant/1000'
                        relationship      = cl_tree_model=>relat_last_child
                        isfolder          = 'X'
                        text              = 'Finished goods' ).
    mo_model->add_node( node_key          = 'plant/1000/finished-goods/pump-x7'
                        relative_node_key = 'plant/1000/finished-goods'
                        relationship      = cl_tree_model=>relat_last_child
                        isfolder          = abap_false
                        text              = 'Steel pump' ).
    mo_model->expand_root_nodes( ).
    show( ).
  ENDMETHOD.

  METHOD show.
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_model->create_tree_control(
      EXPORTING
        parent                       = mo_container
      EXCEPTIONS
        lifetime_error               = 1
        cntl_system_error            = 2
        create_error                 = 3
        failed                       = 4
        tree_control_already_created = 5 ).
    IF sy-subrc <> 0.
      gv_state = |No control: { sy-subrc }|.
    ENDIF.
  ENDMETHOD.

  METHOD on_open.
    DATA lt_nodes TYPE treemsnota.

    lt_nodes = VALUE #( relatkey  = node_key
                        relatship = cl_tree_model=>relat_last_child
                        ( node_key = |{ node_key }/sheet-steel| text = 'Sheet steel' )
                        ( node_key = |{ node_key }/copper-wire| text = 'Copper wire' ) ).
    mo_model->add_nodes( lt_nodes ).
    mo_model->expand_node( node_key ).
    gv_state = |Loaded { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_double_click.
    gv_state = |Double click: { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD find_first.
    mo_model->find_first(
      EXPORTING
        search_string         = condense( gv_find )
        stop_at_expander_node = 'X'
      IMPORTING
        result_type           = DATA(lv_type)
        result_node_key       = DATA(lv_node_key) ).
    show_hit( type     = lv_type
              node_key = lv_node_key ).
  ENDMETHOD.

  METHOD find_next.
    mo_model->find_next(
      IMPORTING
        result_type     = DATA(lv_type)
        result_node_key = DATA(lv_node_key) ).
    show_hit( type     = lv_type
              node_key = lv_node_key ).
  ENDMETHOD.

  METHOD show_hit.
    CASE type.
      WHEN cl_tree_model=>find_match.
        mo_model->set_selected_node( node_key ).
        mo_model->ensure_visible( node_key ).
        gv_state = |Found { node_key }|.
      WHEN cl_tree_model=>find_expander_node_hit.
        gv_state = |Not loaded: { node_key }|.
      WHEN OTHERS.
        gv_state = 'Nothing found'.
    ENDCASE.
  ENDMETHOD.

  METHOD find_all.
    mo_model->find_all(
      EXPORTING
        search_string         = condense( gv_find )
        pattern_search        = 'X'
      IMPORTING
        result_node_key_table = DATA(lt_node_keys) ).
    gv_state = |{ lines( lt_node_keys ) } of { mo_model->get_nr_of_nodes( ) } nodes fit|.
  ENDMETHOD.

  METHOD properties.
    mo_model->get_selected_node( IMPORTING node_key = DATA(lv_node_key) ).
    mo_model->node_get_parent(
      EXPORTING
        node_key        = lv_node_key
      IMPORTING
        parent_node_key = DATA(lv_parent)
      EXCEPTIONS
        node_not_found  = 1 ).
    IF sy-subrc <> 0.
      gv_state = 'Select a node'.
      RETURN.
    ENDIF.
    mo_model->node_get_properties(
      EXPORTING
        node_key   = lv_node_key
      IMPORTING
        properties = DATA(ls_node) ).
    gv_state = |{ ls_node-text } is below { lv_parent }|.
  ENDMETHOD.

  METHOD rename.
    mo_model->update_nodes( VALUE #( ( node_key  = 'plant/1000/finished-goods/pump-x7'
                                       text      = 'Steel pump X7'
                                       u_text    = 'X'
                                       style     = cl_tree_model=>style_emphasized_a
                                       u_style   = 'X'
                                       n_image   = 'BNONE'
                                       u_n_image = 'X' ) ) ).
    mo_model->add_node(
      EXPORTING
        node_key                = 'plant/1000'
        isfolder                = abap_true
        text                    = 'Plant Hamburg'
      EXCEPTIONS
        node_key_exists         = 1
        node_key_empty          = 2
        illegal_relationship    = 3
        relative_node_not_found = 4 ).
    gv_state = |Renamed; adding the plant again: { sy-subrc }|.
  ENDMETHOD.

  METHOD rebuild.
    mo_container->free( ).
    mo_model->get_selected_node(
      EXCEPTIONS
        control_not_existing = 1
        control_dead         = 2
        OTHERS               = 3 ).
    gv_state = |Control gone: { sy-subrc }, shown again|.
    show( ).
  ENDMETHOD.
ENDCLASS.

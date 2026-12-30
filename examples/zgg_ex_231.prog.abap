REPORT zgg_ex_231.

* A list tree model with headings: items of every kind, changed one by one and
* by table, and copied to another model.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS change.
    METHODS headings.
    METHODS find.
    METHODS remove.
    METHODS copy.

  PRIVATE SECTION.
    DATA mo_model TYPE REF TO cl_list_tree_model.
    DATA mo_container TYPE REF TO cl_gui_custom_container.

    METHODS new_model
      RETURNING
        VALUE(result) TYPE REF TO cl_list_tree_model.
    METHODS note
      IMPORTING
        text TYPE string.
    METHODS on_check
      FOR EVENT checkbox_change OF cl_list_tree_model
      IMPORTING node_key item_name checked.
    METHODS on_link
      FOR EVENT link_click OF cl_list_tree_model
      IMPORTING node_key item_name.
    METHODS on_button
      FOR EVENT button_click OF cl_list_tree_model
      IMPORTING node_key item_name.
    METHODS on_double_click
      FOR EVENT item_double_click OF cl_list_tree_model
      IMPORTING node_key item_name.
    METHODS on_header
      FOR EVENT header_click OF cl_list_tree_model
      IMPORTING header_name.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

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
    WHEN 'CHANGE'.
      go_model->change( ).
    WHEN 'HEAD'.
      go_model->headings( ).
    WHEN 'FIND'.
      go_model->find( ).
    WHEN 'REMOVE'.
      go_model->remove( ).
    WHEN 'COPY'.
      go_model->copy( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_model = new_model( ).
    mo_model->add_node( node_key   = 'TASKS'
                        isfolder   = 'X'
                        last_hitem = '1'
                        item_table = VALUE #( ( item_name = '1'
                                                class     = cl_item_tree_model=>item_class_text
                                                text      = 'Open tasks' ) ) ).
    mo_model->add_nodes( VALUE #( relatkey   = 'TASKS'
                                  relatship  = cl_tree_model=>relat_last_child
                                  last_hitem = '1'
                                  ( node_key = 'T1' )
                                  ( node_key = 'T2' ) ) ).
    mo_model->add_items( VALUE #( class = cl_item_tree_model=>item_class_text
                                  ( node_key  = 'T1'
                                    item_name = '1'
                                    text      = 'Check delivery' )
                                  ( node_key  = 'T2'
                                    item_name = '1'
                                    text      = 'Approve order' )
                                  class = cl_item_tree_model=>item_class_checkbox
                                  ( node_key  = 'T1'
                                    item_name = 'DONE'
                                    editable  = 'X'
                                    text      = 'Done' )
                                  class = cl_item_tree_model=>item_class_link
                                  ( node_key  = 'T1'
                                    item_name = 'DOC'
                                    text      = 'Delivery 4711' )
                                  class = cl_item_tree_model=>item_class_button
                                  ( node_key  = 'T2'
                                    item_name = 'GO'
                                    text      = 'Approve' )
                                  class = cl_item_tree_model=>item_class_text
                                  ( node_key  = 'T2'
                                    item_name = 'AMOUNT'
                                    alignment = cl_item_tree_model=>align_right
                                    length    = 12
                                    text      = '1,250.00' ) ) ).
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_model->create_tree_control( parent = mo_container ).
    mo_model->expand_root_nodes( ).
  ENDMETHOD.

  METHOD new_model.
    DATA ls_hierarchy TYPE treemhhdr.
    DATA ls_list TYPE treemlhdr.

    ls_hierarchy-heading = 'Task'.
    ls_hierarchy-width = 30.
    ls_list-heading = 'Details'.
    result = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single
                    item_selection      = 'X'
                    with_headers        = 'X'
                    hierarchy_header    = ls_hierarchy
                    list_header         = ls_list ).
    result->set_registered_events( VALUE #( ( eventid = cl_item_tree_model=>eventid_checkbox_change )
                                            ( eventid = cl_item_tree_model=>eventid_link_click )
                                            ( eventid = cl_item_tree_model=>eventid_button_click )
                                            ( eventid = cl_item_tree_model=>eventid_item_double_click )
                                            ( eventid = cl_item_tree_model=>eventid_header_click ) ) ).
    SET HANDLER on_check FOR result.
    SET HANDLER on_link FOR result.
    SET HANDLER on_button FOR result.
    SET HANDLER on_double_click FOR result.
    SET HANDLER on_header FOR result.
  ENDMETHOD.

  METHOD note.
    gv_state = text.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_check.
    note( |{ node_key } { item_name } { COND string( WHEN checked IS INITIAL THEN 'not set' ELSE 'set' ) }| ).
  ENDMETHOD.

  METHOD on_link.
    note( |Link { item_name } of { node_key }| ).
  ENDMETHOD.

  METHOD on_button.
    note( |Button { item_name } of { node_key }| ).
  ENDMETHOD.

  METHOD on_double_click.
    note( |Double click on { node_key } { item_name }| ).
  ENDMETHOD.

  METHOD on_header.
    note( |Heading { header_name }| ).
  ENDMETHOD.

  METHOD change.
    mo_model->item_set_chosen( node_key  = 'T1'
                               item_name = 'DONE'
                               chosen    = 'X' ).
    mo_model->item_set_editable( node_key  = 'T1'
                                 item_name = 'DONE'
                                 editable  = ' ' ).
    mo_model->item_set_disabled( node_key  = 'T2'
                                 item_name = 'GO'
                                 disabled  = 'X' ).
    mo_model->update_items( VALUE #( ( node_key  = 'T2'
                                       item_name = 'AMOUNT'
                                       text      = '900.00'
                                       u_text    = 'X'
                                       font      = cl_item_tree_model=>item_font_fixed
                                       u_font    = 'X' ) ) ).
    mo_model->item_set_chosen(
      EXPORTING
        node_key             = 'T2'
        item_name            = 'GO'
        chosen               = 'X'
      EXCEPTIONS
        node_not_found       = 1
        item_not_found       = 2
        chosen_not_supported = 3 ).
    gv_state = |Changed; a button cannot be chosen: { sy-subrc }|.
  ENDMETHOD.

  METHOD headings.
    mo_model->hierarchy_header_set_text( 'To do' ).
    mo_model->hierarchy_header_set_width( 40 ).
    mo_model->list_header_set_text( 'More' ).
    mo_model->list_header_set_tooltip( 'What belongs to the task' ).
    mo_model->hierarchy_header_get_width( IMPORTING width = DATA(lv_width) ).
    mo_model->list_header_get_properties( IMPORTING properties = DATA(ls_list) ).
    gv_state = |{ ls_list-heading }, { lv_width } characters|.
  ENDMETHOD.

  METHOD find.
    mo_model->find_all(
      EXPORTING
        search_string         = 'de'
      IMPORTING
        result_item_key_table = DATA(lt_all) ).
    mo_model->find_first(
      EXPORTING
        search_string         = 'delivery'
        item_name_table       = VALUE #( ( 'DOC' ) )
      IMPORTING
        result_item_key_table = DATA(lt_hits) ).
    DATA(ls_hit) = lt_hits[ 1 ].
    mo_model->select_item( node_key  = ls_hit-node_key
                           item_name = ls_hit-item_name ).
    mo_model->get_selected_item(
      IMPORTING
        node_key  = DATA(lv_node_key)
        item_name = DATA(lv_item_name) ).
    gv_state = |{ lines( lt_all ) } items; selected { lv_node_key } { lv_item_name }|.
  ENDMETHOD.

  METHOD remove.
    mo_model->delete_items( VALUE #( ( node_key  = 'T1'
                                       item_name = 'DOC' ) ) ).
    mo_model->node_get_items(
      EXPORTING
        node_key   = 'T1'
      IMPORTING
        item_table = DATA(lt_items) ).
    mo_model->item_get_text(
      EXPORTING
        node_key       = 'T1'
        item_name      = 'DOC'
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    gv_state = |{ lines( lt_items ) } items left, the link is gone: { sy-subrc }|.
  ENDMETHOD.

  METHOD copy.
    mo_model->get_tree(
      EXPORTING
        root_node_key = 'T2'
      IMPORTING
        node_table    = DATA(lt_nodes)
        item_table    = DATA(lt_items) ).
    mo_model = new_model( ).
    mo_model->add_nodes( lt_nodes ).
    mo_model->add_items( lt_items ).
    mo_container->free( ).
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_model->create_tree_control( parent = mo_container ).
    gv_state = |Copied { lines( lt_nodes ) } node with { lines( lt_items ) } items|.
  ENDMETHOD.
ENDCLASS.

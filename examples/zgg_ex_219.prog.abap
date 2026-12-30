REPORT zgg_ex_219.

* A CL_SALV_TREE in a custom container: a checkbox, a link and a button in
* its items, and the events they raise. The events do not run PAI by
* themselves: a new function code makes the screen show what they changed.
TYPES: BEGIN OF ty_task,
         owner TYPE c LENGTH 12,
         hours TYPE i,
         info  TYPE c LENGTH 10,
       END OF ty_task.

CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS create.
    CLASS-METHODS fill.
    CLASS-METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
    CLASS-METHODS on_link_click FOR EVENT link_click OF cl_salv_events_tree
      IMPORTING columnname node_key.
    CLASS-METHODS on_double_click FOR EVENT double_click OF cl_salv_events_tree
      IMPORTING columnname node_key.
    CLASS-METHODS on_checkbox_change FOR EVENT checkbox_change OF cl_salv_events_tree
      IMPORTING columnname node_key checked.
    CLASS-METHODS on_expand_empty_folder FOR EVENT expand_empty_folder OF cl_salv_events_tree
      IMPORTING node_key.
ENDCLASS.

DATA gt_tasks TYPE STANDARD TABLE OF ty_task WITH DEFAULT KEY.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_tree TYPE REF TO cl_salv_tree.
DATA gv_design TYPE salv_de_node_key.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_container IS INITIAL.
    lcl_tree=>create( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  lcl_tree=>execute( gv_fcode ).
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD create.
    go_container = NEW #( container_name = 'CC_MAIN' ).
    TRY.
        cl_salv_tree=>factory(
          EXPORTING
            r_container = go_container
          IMPORTING
            r_salv_tree = go_tree
          CHANGING
            t_table     = gt_tasks ).

        DATA(lo_settings) = go_tree->get_tree_settings( ).
        lo_settings->set_hierarchy_header( 'Phase / task' ).
        lo_settings->set_hierarchy_tooltip( 'Tasks below their phase' ).
        lo_settings->set_hierarchy_size( 30 ).
        lo_settings->set_header( 'Project plan' ).

        go_tree->get_columns( )->get_column( 'OWNER' )->set_medium_text( 'Owner' ).
        go_tree->get_columns( )->get_column( 'HOURS' )->set_medium_text( 'Hours' ).
        go_tree->get_columns( )->get_column( 'INFO' )->set_medium_text( 'Info' ).
        go_tree->get_aggregations( )->add_aggregation( 'HOURS' ).

        DATA(lo_events) = go_tree->get_event( ).
        SET HANDLER on_link_click FOR lo_events.
        SET HANDLER on_double_click FOR lo_events.
        SET HANDLER on_checkbox_change FOR lo_events.
        SET HANDLER on_expand_empty_folder FOR lo_events.

        fill( ).
        go_tree->display( ).
      CATCH cx_salv_error INTO DATA(lx_error).
        gv_state = lx_error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD fill.
    DATA ls_task TYPE ty_task.
    DATA lv_later TYPE salv_de_node_key.

    TRY.
        DATA(lo_nodes) = go_tree->get_nodes( ).
        DATA(lo_design) = lo_nodes->add_node( related_node = ''
                                              relationship = cl_gui_column_tree=>relat_last_child
                                              text         = 'Design'
                                              folder       = abap_true ).
        gv_design = lo_design->get_key( ).

        ls_task = VALUE #( owner = 'Smith' hours = 12 info = 'Details' ).
        DATA(lo_task) = lo_nodes->add_node( related_node = gv_design
                                            relationship = cl_gui_column_tree=>relat_last_child
                                            data_row     = ls_task
                                            text         = 'Sketch' ).
        lo_task->get_hierarchy_item( )->set_type( if_salv_c_item_type=>checkbox ).
        lo_task->get_hierarchy_item( )->set_editable( abap_true ).
        lo_task->get_item( 'OWNER' )->set_type( if_salv_c_item_type=>link ).
        lo_task->get_item( 'INFO' )->set_type( if_salv_c_item_type=>button ).

        ls_task = VALUE #( owner = 'Jones' hours = 30 ).
        lo_nodes->add_node( related_node = gv_design
                            relationship = cl_gui_column_tree=>relat_last_child
                            data_row     = ls_task
                            text         = 'Prototype' ).

* A folder with an expander but without nodes: they are added on request.
        DATA(lo_later) = lo_nodes->add_node( related_node = ''
                                             relationship = cl_gui_column_tree=>relat_last_child
                                             text         = 'Build'
                                             folder       = abap_true
                                             expander     = abap_true ).
        lv_later = lo_later->get_key( ).
        gv_state = |{ lines( lo_nodes->get_all_nodes( ) ) } nodes, the last is { lo_nodes->get_node( lv_later )->get_text( ) }|.
        lo_design->expand( ).
      CATCH cx_salv_error INTO DATA(lx_error).
        gv_state = lx_error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD execute.
    DATA lt_selected TYPE salv_t_nodes.
    DATA lv_checked TYPE i.

    TRY.
        CASE fcode.
          WHEN 'SELECTED'.
            lt_selected = go_tree->get_selections( )->get_selected_nodes( ).
            gv_state = |{ lines( lt_selected ) } selected|.
            LOOP AT lt_selected INTO DATA(ls_selected).
              gv_state = |{ gv_state }: { ls_selected-node->get_text( ) }|.
            ENDLOOP.
          WHEN 'CHECKED'.
            LOOP AT go_tree->get_nodes( )->get_all_nodes( ) INTO DATA(ls_node).
              IF ls_node-node->get_hierarchy_item( )->is_checked( ) = abap_true.
                lv_checked = lv_checked + 1.
              ENDIF.
            ENDLOOP.
            gv_state = |{ lv_checked } checked|.
          WHEN 'RENAME'.
            DATA(lo_design) = go_tree->get_nodes( )->get_node( gv_design ).
            lo_design->set_text( 'Design phase' ).
            lo_design->set_row_style( if_salv_c_tree_style=>emphasized ).
            gv_state = |{ lines( lo_design->get_children( ) ) } tasks in { lo_design->get_text( ) }|.
          WHEN 'EXPAND'.
            go_tree->get_nodes( )->expand_all( ).
            gv_state = 'All expanded'.
          WHEN 'COLLAPSE'.
            go_tree->get_nodes( )->collapse_all( ).
            gv_state = 'All collapsed'.
          WHEN 'REFILL'.
            go_tree->get_nodes( )->delete_all( ).
            fill( ).
        ENDCASE.
      CATCH cx_salv_error INTO DATA(lx_error).
        gv_state = lx_error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD on_link_click.
    TRY.
        gv_state = |Link { columnname } of { go_tree->get_nodes( )->get_node( node_key )->get_text( ) }|.
      CATCH cx_salv_msg.
        gv_state = 'Unknown node'.
    ENDTRY.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_double_click.
    TRY.
        gv_state = |Double click { columnname } of { go_tree->get_nodes( )->get_node( node_key )->get_text( ) }|.
      CATCH cx_salv_msg.
        gv_state = 'Unknown node'.
    ENDTRY.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_checkbox_change.
    TRY.
        gv_state = |{ go_tree->get_nodes( )->get_node( node_key )->get_text( ) } checked: { checked }|.
      CATCH cx_salv_msg.
        gv_state = 'Unknown node'.
    ENDTRY.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_expand_empty_folder.
    DATA ls_task TYPE ty_task.
    TRY.
        ls_task = VALUE #( owner = 'Miller' hours = 40 ).
        go_tree->get_nodes( )->add_node( related_node = node_key
                                         relationship = cl_gui_column_tree=>relat_last_child
                                         data_row     = ls_task
                                         text         = 'Assembly' ).
        go_tree->get_nodes( )->get_node( node_key )->expand( ).
        gv_state = 'Assembly added on request'.
      CATCH cx_salv_msg.
        gv_state = 'Unknown node'.
    ENDTRY.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

CLASS cl_gui_simple_tree DEFINITION PUBLIC INHERITING FROM cl_tree_control_base.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        parent              TYPE REF TO cl_gui_container
        node_selection_mode TYPE i OPTIONAL
        hide_selection      TYPE abap_bool OPTIONAL
        shellstyle          TYPE any OPTIONAL
        lifetime            TYPE any OPTIONAL
        name                TYPE any OPTIONAL
      EXCEPTIONS
        lifetime_error
        cntl_system_error
        create_error
        failed
        illegal_node_selection_mode.

    METHODS add_nodes
      IMPORTING
        table_structure_name TYPE clike
        node_table           TYPE STANDARD TABLE
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_table
        dp_error
        table_structure_name_not_found.

    METHODS node_set_text
      IMPORTING
        node_key TYPE clike
        text     TYPE clike
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    METHODS update_nodes
      IMPORTING
        node_table_structure_name TYPE clike
        node_table                TYPE STANDARD TABLE
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_table
        dp_error
        table_structure_name_not_found.

    EVENTS on_drag
      EXPORTING
        VALUE(node_key)         TYPE tv_nodekey
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS on_drop_complete
      EXPORTING
        VALUE(node_key)         TYPE tv_nodekey
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS on_drag_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treev_nks
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS on_drop_complete_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treev_nks
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

  PROTECTED SECTION.
    METHODS drag REDEFINITION.
    METHODS drop_complete REDEFINITION.
ENDCLASS.

CLASS cl_gui_simple_tree IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    IF setup( parent              = parent
              kind                = 'SIMPLE_TREE'
              node_selection_mode = node_selection_mode ) = abap_false.
      RAISE illegal_node_selection_mode.
    ENDIF.
  ENDMETHOD.

  METHOD add_nodes.
    IF insert_nodes( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD update_nodes.
    IF update_node_rows( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD drag.
    RAISE EVENT on_drag
      EXPORTING
        node_key         = CONV tv_nodekey( key )
        drag_drop_object = object.
  ENDMETHOD.

  METHOD drop_complete.
    RAISE EVENT on_drop_complete
      EXPORTING
        node_key         = CONV tv_nodekey( key )
        drag_drop_object = object.
  ENDMETHOD.

  METHOD node_set_text.
    IF change_node( node_key = node_key
                    field    = 'TEXT'
                    value    = text ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS cl_simple_tree_model DEFINITION PUBLIC INHERITING FROM cl_tree_model.
  PUBLIC SECTION.
    EVENTS drag
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drag_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treemnotab
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drop_complete
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drop_complete_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treemnotab
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    METHODS constructor
      IMPORTING
        node_selection_mode TYPE i
        hide_selection      TYPE abap_bool OPTIONAL
      EXCEPTIONS
        illegal_node_selection_mode.

    METHODS add_node
      IMPORTING
        node_key          TYPE tm_nodekey
        relative_node_key TYPE tm_nodekey OPTIONAL
        relationship      TYPE i OPTIONAL
        isfolder          TYPE abap_bool OPTIONAL
        hidden            TYPE abap_bool OPTIONAL
        disabled          TYPE abap_bool OPTIONAL
        style             TYPE i OPTIONAL
        no_branch         TYPE abap_bool OPTIONAL
        expander          TYPE abap_bool OPTIONAL
        image             TYPE tv_image OPTIONAL
        expanded_image    TYPE tv_image OPTIONAL
        drag_drop_id      TYPE i OPTIONAL
        user_object       TYPE REF TO object OPTIONAL
        text              TYPE clike OPTIONAL
      EXCEPTIONS
        node_key_exists
        node_key_empty
        illegal_relationship
        relative_node_not_found.

    METHODS add_nodes
      IMPORTING
        node_table TYPE treemsnota
      EXCEPTIONS
        error_in_node_table.

    METHODS update_nodes
      IMPORTING
        node_table TYPE treemsunot
      EXCEPTIONS
        error_in_node_table.

    METHODS node_get_properties
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        properties TYPE treemsnodt
      EXCEPTIONS
        node_not_found.

    METHODS get_tree
      EXPORTING
        node_table TYPE treemsnota.

    METHODS node_get_text
      IMPORTING
        node_key TYPE tm_nodekey
      EXPORTING
        text     TYPE string
      EXCEPTIONS
        node_not_found.

    METHODS node_set_text
      IMPORTING
        node_key TYPE tm_nodekey
        text     TYPE string
      EXCEPTIONS
        node_not_found.

* RESULT_NODE_KEY is the node with the text, or the expander node that stopped
* the search.
    METHODS find_first
      IMPORTING
        search_string         TYPE string
        pattern_search        TYPE abap_bool OPTIONAL
        start_node            TYPE tm_nodekey OPTIONAL
        stop_at_expander_node TYPE abap_bool OPTIONAL
      EXPORTING
        result_type           TYPE i
        result_node_key       TYPE tm_nodekey
      EXCEPTIONS
        start_node_not_found.

    METHODS find_next
      EXPORTING
        result_type     TYPE i
        result_node_key TYPE tm_nodekey.

    METHODS find_all
      IMPORTING
        search_string            TYPE string
        pattern_search           TYPE abap_bool OPTIONAL
        start_node               TYPE tm_nodekey OPTIONAL
        stop_at_expander_node    TYPE abap_bool OPTIONAL
      EXPORTING
        result_type              TYPE i
        result_expander_node_key TYPE tm_nodekey
        result_node_key_table    TYPE treemnotab
      EXCEPTIONS
        start_node_not_found.

    METHODS find_all_continue
      EXPORTING
        result_type              TYPE i
        result_expander_node_key TYPE tm_nodekey
        result_node_key_table    TYPE treemnotab.

    METHODS set_registered_events
      IMPORTING
        events TYPE cntl_simple_events
      EXCEPTIONS
        illegal_event_combination
        unknown_event.

    METHODS get_registered_events
      EXPORTING
        events TYPE cntl_simple_events.

  PRIVATE SECTION.
    METHODS on_drag FOR EVENT on_drag OF cl_gui_simple_tree
      IMPORTING
        node_key
        drag_drop_object.

    METHODS on_drag_multiple FOR EVENT on_drag_multiple OF cl_gui_simple_tree
      IMPORTING
        node_key_table
        drag_drop_object.

    METHODS on_drop_complete FOR EVENT on_drop_complete OF cl_gui_simple_tree
      IMPORTING
        node_key
        drag_drop_object.

    METHODS on_drop_complete_multiple FOR EVENT on_drop_complete_multiple OF cl_gui_simple_tree
      IMPORTING
        node_key_table
        drag_drop_object.
ENDCLASS.

CLASS cl_simple_tree_model IMPLEMENTATION.

  METHOD constructor.
    DATA lo_no_parent TYPE REF TO cl_gui_container.

    super->constructor(
      EXPORTING
        node_selection_mode         = node_selection_mode
        hide_selection              = hide_selection
      EXCEPTIONS
        illegal_node_selection_mode = 1 ).
    IF sy-subrc <> 0.
      RAISE illegal_node_selection_mode.
    ENDIF.
    DATA(lo_tree) = NEW cl_gui_simple_tree( parent              = lo_no_parent
                                            node_selection_mode = node_selection_mode
                                            hide_selection      = hide_selection ).
    set_tree( lo_tree ).
    SET HANDLER on_drag FOR lo_tree.
    SET HANDLER on_drag_multiple FOR lo_tree.
    SET HANDLER on_drop_complete FOR lo_tree.
    SET HANDLER on_drop_complete_multiple FOR lo_tree.
  ENDMETHOD.

  METHOD add_node.
    CASE insert_row( VALUE #( node_key   = node_key
                              relatkey   = relative_node_key
                              relatship  = relationship
                              hidden     = hidden
                              disabled   = disabled
                              isfolder   = isfolder
                              n_image    = image
                              exp_image  = expanded_image
                              style      = style
                              no_branch  = no_branch
                              expander   = expander
                              dragdropid = drag_drop_id
                              userobject = user_object
                              text       = text ) ).
      WHEN 'NODE_KEY_EXISTS'.
        RAISE node_key_exists.
      WHEN 'NODE_KEY_EMPTY'.
        RAISE node_key_empty.
      WHEN 'ILLEGAL_RELATIONSHIP'.
        RAISE illegal_relationship.
      WHEN 'RELATIVE_NODE_NOT_FOUND'.
        RAISE relative_node_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD add_nodes.
    IF insert_rows( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD update_nodes.
    IF update_rows( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD node_get_properties.
    CLEAR properties.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(ls_row) = node_row( lv_index ).
    MOVE-CORRESPONDING ls_row TO properties.
  ENDMETHOD.

  METHOD get_tree.
    CLEAR node_table.
    LOOP AT tree_rows( ) INTO DATA(ls_row).
      APPEND INITIAL LINE TO node_table ASSIGNING FIELD-SYMBOL(<node>).
      MOVE-CORRESPONDING ls_row TO <node>.
    ENDLOOP.
  ENDMETHOD.

  METHOD node_get_text.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    text = node_row( lv_index )-text.
  ENDMETHOD.

  METHOD node_set_text.
    IF change( node_key = node_key
               field    = 'TEXT'
               value    = text ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD find_first.
    CLEAR: result_type, result_node_key.
    IF start_search( search_string         = search_string
                     pattern_search        = pattern_search
                     start_node            = start_node
                     stop_at_expander_node = stop_at_expander_node ) = abap_false.
      RAISE start_node_not_found.
    ENDIF.
    find_next(
      IMPORTING
        result_type     = result_type
        result_node_key = result_node_key ).
  ENDMETHOD.

  METHOD find_next.
    search_next(
      IMPORTING
        result_type = result_type
        node_key    = result_node_key ).
  ENDMETHOD.

  METHOD find_all.
    CLEAR: result_type, result_expander_node_key, result_node_key_table.
    IF start_search( search_string         = search_string
                     pattern_search        = pattern_search
                     start_node            = start_node
                     stop_at_expander_node = stop_at_expander_node ) = abap_false.
      RAISE start_node_not_found.
    ENDIF.
    find_all_continue(
      IMPORTING
        result_type              = result_type
        result_expander_node_key = result_expander_node_key
        result_node_key_table    = result_node_key_table ).
  ENDMETHOD.

  METHOD find_all_continue.
    DATA lv_node_key TYPE tm_nodekey.
    DATA lv_type TYPE i.

    CLEAR: result_type, result_expander_node_key, result_node_key_table.
    DO.
      search_next(
        IMPORTING
          result_type = lv_type
          node_key    = lv_node_key ).
      IF lv_type <> find_match.
        EXIT.
      ENDIF.
      result_type = find_match.
      APPEND lv_node_key TO result_node_key_table.
    ENDDO.
    IF lv_type = find_expander_node_hit.
      result_type = lv_type.
      result_expander_node_key = lv_node_key.
    ENDIF.
  ENDMETHOD.

  METHOD set_registered_events.
    IF register_events( events ) = abap_false.
      RAISE unknown_event.
    ENDIF.
  ENDMETHOD.

  METHOD get_registered_events.
    events = mt_events.
  ENDMETHOD.

  METHOD on_drag.
    RAISE EVENT drag
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drag_multiple.
    RAISE EVENT drag_multiple
      EXPORTING
        node_key_table   = model_keys( node_key_table )
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drop_complete.
    RAISE EVENT drop_complete
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drop_complete_multiple.
    RAISE EVENT drop_complete_multiple
      EXPORTING
        node_key_table   = model_keys( node_key_table )
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

ENDCLASS.

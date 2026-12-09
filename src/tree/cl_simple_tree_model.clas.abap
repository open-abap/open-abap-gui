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
        node_selection_mode TYPE i OPTIONAL
        hide_selection      TYPE abap_bool OPTIONAL.

    METHODS add_nodes
      IMPORTING
        node_table TYPE treemsnota
      EXCEPTIONS
        error_in_node_table
        failed
        cntl_system_error.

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
        user_object       TYPE REF TO object OPTIONAL
        drag_drop_id      TYPE i OPTIONAL
        text              TYPE clike OPTIONAL
      EXCEPTIONS
        node_key_exists
        node_key_empty
        illegal_relationship
        relative_node_not_found.

    METHODS node_get_properties
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        properties TYPE treemsnodt
      EXCEPTIONS
        node_not_found.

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
    DATA mt_registered_events TYPE cntl_simple_events.
    DATA mt_properties TYPE STANDARD TABLE OF treemsnodt WITH DEFAULT KEY.

ENDCLASS.

CLASS cl_simple_tree_model IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    mv_model_kind = 'SIMPLE'.
  ENDMETHOD.

  METHOD add_nodes.
    LOOP AT node_table INTO DATA(ls_input).
      DELETE mt_properties WHERE node_key = ls_input-node_key.
      APPEND VALUE #( node_key   = ls_input-node_key
                      relatkey   = ls_input-relatkey
                      relatship  = ls_input-relatship
                      hidden     = ls_input-hidden
                      disabled   = ls_input-disabled
                      isfolder   = ls_input-isfolder
                      n_image    = ls_input-n_image
                      exp_image  = ls_input-exp_image
                      style      = ls_input-style
                      no_branch  = ls_input-no_branch
                      expander   = ls_input-expander
                      dragdropid = ls_input-dragdropid
                      text       = ls_input-text ) TO mt_properties.
      store_node( VALUE #( node_key   = ls_input-node_key
                           parent_key = ls_input-relatkey
                           text       = COND string( WHEN ls_input-text IS INITIAL
                                                    THEN ls_input-node_key
                                                    ELSE ls_input-text )
                           expanded   = xsdbool( ls_input-expander IS NOT INITIAL )
                           hidden     = xsdbool( ls_input-hidden IS NOT INITIAL ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD add_node.
    DATA lv_parent TYPE string.

    IF node_key IS INITIAL.
      RAISE node_key_empty.
    ENDIF.
    IF line_exists( mt_model_nodes[ node_key = node_key ] ).
      RAISE node_key_exists.
    ENDIF.
    lv_parent = relative_node_key.
    IF relative_node_key IS NOT INITIAL.
      READ TABLE mt_model_nodes INTO DATA(ls_relative)
        WITH KEY node_key = lv_parent.
      IF sy-subrc <> 0.
        RAISE relative_node_not_found.
      ENDIF.
      IF relationship = relat_prev_sibling OR relationship = relat_next_sibling
          OR relationship = relat_first_sibling OR relationship = relat_last_sibling.
        lv_parent = ls_relative-parent_key.
      ENDIF.
    ENDIF.
    DELETE mt_properties WHERE node_key = node_key.
    APPEND VALUE #( node_key   = node_key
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
                    text       = text ) TO mt_properties.
    store_node( VALUE #( node_key   = node_key
                         parent_key = lv_parent
                         text       = COND string( WHEN text IS INITIAL
                                                  THEN node_key
                                                  ELSE text )
                         expanded   = xsdbool( expander IS NOT INITIAL )
                         hidden     = xsdbool( hidden IS NOT INITIAL ) ) ).
  ENDMETHOD.

  METHOD node_get_properties.
    CLEAR properties.
* Deleted nodes leave their properties behind; only nodes still in the model count.
    IF NOT line_exists( mt_model_nodes[ node_key = node_key ] ).
      RAISE node_not_found.
    ENDIF.
    READ TABLE mt_properties INTO properties WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD set_registered_events.
    mt_registered_events = events.
  ENDMETHOD.

  METHOD get_registered_events.
    events = mt_registered_events.
  ENDMETHOD.

ENDCLASS.

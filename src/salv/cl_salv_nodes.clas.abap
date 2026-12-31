CLASS cl_salv_nodes DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_tree.
  PUBLIC SECTION.

    METHODS add_node
      IMPORTING
        related_node   TYPE salv_de_node_key OPTIONAL
        relationship   TYPE i OPTIONAL
        data_row       TYPE any OPTIONAL
        text           TYPE lvc_value OPTIONAL
        folder         TYPE abap_bool OPTIONAL
        expander       TYPE abap_bool OPTIONAL
        collapsed_icon TYPE any OPTIONAL
        expanded_icon  TYPE any OPTIONAL
        enabled        TYPE abap_bool OPTIONAL
        visible        TYPE abap_bool OPTIONAL
        row_style      TYPE salv_de_constant OPTIONAL
      RETURNING
        VALUE(node)    TYPE REF TO cl_salv_node
      RAISING
        cx_salv_msg.

    METHODS get_node
      IMPORTING
        node_key     TYPE salv_de_node_key
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_node
      RAISING
        cx_salv_msg.

    METHODS get_all_nodes
      RETURNING
        VALUE(value) TYPE salv_t_nodes.

    METHODS expand_all.

    METHODS collapse_all.

    METHODS delete_all
      RAISING
        cx_salv_error.

  PRIVATE SECTION.
    DATA mt_nodes TYPE salv_t_nodes.
* The nodes without a parent, in the order they are shown.
    DATA mt_roots TYPE salv_t_nodes.
    DATA mv_last_number TYPE i.

    METHODS insert_sibling
      IMPORTING
        node         TYPE REF TO cl_salv_node
        related_node TYPE salv_de_node_key OPTIONAL
        relationship TYPE i
      CHANGING
        siblings     TYPE salv_t_nodes.

ENDCLASS.

CLASS cl_salv_nodes IMPLEMENTATION.

  METHOD add_node.
    DATA lv_key TYPE salv_de_node_key.
    DATA lo_node TYPE REF TO cl_salv_node.
    mv_last_number = mv_last_number + 1.
    lv_key = |NODE-{ mv_last_number }|.
    IF data_row IS SUPPLIED.
      lo_node = NEW #( node_key = lv_key
                       text     = text
                       data_row = data_row ).
    ELSE.
      lo_node = NEW #( node_key = lv_key
                       text     = text ).
    ENDIF.
    lo_node->set_folder( folder ).
    lo_node->set_expander( expander ).
    lo_node->set_collapsed_icon( collapsed_icon ).
    lo_node->set_expanded_icon( expanded_icon ).
    lo_node->set_row_style( row_style ).
    IF visible IS SUPPLIED.
      lo_node->set_visible( visible ).
    ENDIF.
    IF related_node IS SUPPLIED AND related_node IS NOT INITIAL.
      READ TABLE mt_nodes INTO DATA(ls_parent) WITH KEY node_key = related_node.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE cx_salv_msg.
      ENDIF.
* A sibling goes next to the node it is related to, below the same parent.
      CASE relationship.
        WHEN cl_gui_column_tree=>relat_first_sibling
            OR cl_gui_column_tree=>relat_last_sibling
            OR cl_gui_column_tree=>relat_next_sibling
            OR cl_gui_column_tree=>relat_prev_sibling.
          DATA(lo_parent) = ls_parent-node->mr_parent.
        WHEN OTHERS.
          lo_parent = ls_parent-node.
      ENDCASE.
    ENDIF.
    IF lo_parent IS BOUND.
      lo_node->set_parent( lo_parent ).
      insert_sibling(
        EXPORTING
          node         = lo_node
          related_node = related_node
          relationship = relationship
        CHANGING
          siblings     = lo_parent->mt_children ).
    ELSE.
      insert_sibling(
        EXPORTING
          node         = lo_node
          related_node = related_node
          relationship = relationship
        CHANGING
          siblings     = mt_roots ).
    ENDIF.
    APPEND VALUE #( node_key = lv_key
                    node     = lo_node ) TO mt_nodes.
    node = lo_node.
  ENDMETHOD.

  METHOD get_node.
    READ TABLE mt_nodes INTO DATA(ls_node) WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_msg.
    ENDIF.
    value = ls_node-node.
  ENDMETHOD.

  METHOD get_all_nodes.
    value = mt_nodes.
  ENDMETHOD.

  METHOD expand_all.
    LOOP AT mt_nodes INTO DATA(ls_node).
      ls_node-node->expand( subtree = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD collapse_all.
    LOOP AT mt_nodes INTO DATA(ls_node).
      ls_node-node->collapse( ).
    ENDLOOP.
  ENDMETHOD.

  METHOD delete_all.
    CLEAR: mt_nodes, mt_roots.
  ENDMETHOD.

  METHOD insert_sibling.
    DATA(ls_node) = VALUE salv_s_node_ref( node_key = node->get_key( )
                                           node     = node ).
    CASE relationship.
      WHEN cl_gui_column_tree=>relat_first_child OR cl_gui_column_tree=>relat_first_sibling.
        INSERT ls_node INTO siblings INDEX 1.
      WHEN cl_gui_column_tree=>relat_next_sibling OR cl_gui_column_tree=>relat_prev_sibling.
        READ TABLE siblings TRANSPORTING NO FIELDS WITH KEY node_key = related_node.
        IF sy-subrc <> 0.
          APPEND ls_node TO siblings.
          RETURN.
        ENDIF.
        DATA(lv_index) = sy-tabix.
        IF relationship = cl_gui_column_tree=>relat_next_sibling.
          lv_index = lv_index + 1.
        ENDIF.
        INSERT ls_node INTO siblings INDEX lv_index.
      WHEN OTHERS.
        APPEND ls_node TO siblings.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

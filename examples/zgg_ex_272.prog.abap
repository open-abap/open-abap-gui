REPORT zgg_ex_272.

* Folders open and close together and have an own icon when open. An ALV tree
* tells which checkboxes are set, and its toolbar takes further buttons.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS expand.
    METHODS collapse.
    METHODS image.
    METHODS checked.
    METHODS tool.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_part,
             part  TYPE c LENGTH 10,
             ready TYPE c LENGTH 1,
           END OF ty_part.

    DATA mt_part TYPE STANDARD TABLE OF ty_part WITH EMPTY KEY.
    DATA mo_simple TYPE REF TO cl_gui_simple_tree.
    DATA mo_tree TYPE REF TO cl_gui_alv_tree.

    METHODS create_simple
      IMPORTING
        parent TYPE REF TO cl_gui_container.

    METHODS create_tree
      IMPORTING
        parent TYPE REF TO cl_gui_container.

    METHODS add_part
      IMPORTING
        parent        TYPE lvc_nkey OPTIONAL
        text          TYPE lvc_value
        part          TYPE ty_part OPTIONAL
        checkbox      TYPE abap_bool DEFAULT abap_false
        chosen        TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE lvc_nkey.

    METHODS on_tool FOR EVENT function_selected OF cl_gui_toolbar
      IMPORTING fcode.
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
    WHEN 'OPEN'.
      go_model->expand( ).
    WHEN 'CLOSE'.
      go_model->collapse( ).
    WHEN 'IMAGE'.
      go_model->image( ).
    WHEN 'CHECKED'.
      go_model->checked( ).
    WHEN 'TOOL'.
      go_model->tool( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA(lo_split) = NEW cl_gui_splitter_container( parent  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                                                    rows    = 1
                                                    columns = 2 ).
    create_simple( lo_split->get_container( row    = 1
                                            column = 1 ) ).
    create_tree( lo_split->get_container( row    = 1
                                          column = 2 ) ).
  ENDMETHOD.

  METHOD create_simple.
    TYPES ty_nodes TYPE STANDARD TABLE OF mtreesnode WITH EMPTY KEY.

    mo_simple = NEW #( parent              = parent
                       node_selection_mode = cl_gui_simple_tree=>node_sel_mode_single ).
    mo_simple->set_screen_update( abap_false ).
    mo_simple->add_nodes(
      table_structure_name = 'MTREESNODE'
      node_table           = VALUE ty_nodes(
        ( node_key = 'EU' isfolder = 'X' text = 'Europe' )
        ( node_key = 'PAR' relatkey = 'EU' relatship = cl_gui_simple_tree=>relat_last_child text = 'Paris' )
        ( node_key = 'US' isfolder = 'X' text = 'America' )
        ( node_key = 'NYC' relatkey = 'US' relatship = cl_gui_simple_tree=>relat_last_child text = 'New York' ) ) ).
    mo_simple->set_screen_update( abap_true ).
  ENDMETHOD.

  METHOD create_tree.
    DATA lt_fields TYPE lvc_t_fcat.

    mo_tree = NEW #( parent              = parent
                     node_selection_mode = cl_gui_column_tree=>node_sel_mode_single
                     item_selection      = abap_true
                     no_html_header      = abap_true ).
    lt_fields = VALUE #( ( fieldname = 'PART' coltext = 'Part' outputlen = 10 )
                         ( fieldname = 'READY' coltext = 'Ready' outputlen = 8 ) ).
    mo_tree->set_hierarchy_help_fields( i_doktitle  = 'Structure'
                                        i_ref_table = 'MARA'
                                        i_ref_field = 'MATNR' ).
    mo_tree->set_table_for_first_display(
      EXPORTING
        is_hierarchy_header = VALUE treev_hhdr( heading = 'Structure'
                                                width   = 25 )
      CHANGING
        it_outtab           = mt_part
        it_fieldcatalog     = lt_fields ).
    DATA(lv_engine) = add_part( text = 'Engine' ).
    add_part( parent   = lv_engine
              text     = 'Pump'
              part     = VALUE #( part = 'P-100' )
              checkbox = abap_true
              chosen   = abap_true ).
    add_part( parent   = lv_engine
              text     = 'Valve'
              part     = VALUE #( part = 'V-200' )
              checkbox = abap_true ).
    mo_tree->expand_node( i_node_key = lv_engine ).
    mo_tree->frontend_update( ).
  ENDMETHOD.

  METHOD add_part.
    DATA lt_items TYPE lvc_t_layi.

    IF checkbox = abap_true.
      APPEND VALUE #( fieldname = 'READY'
                      class     = cl_gui_column_tree=>item_class_checkbox
                      editable  = abap_true
                      chosen    = chosen ) TO lt_items.
    ENDIF.
    mo_tree->add_node(
      EXPORTING
        i_relat_node_key = parent
        i_relationship   = cl_gui_column_tree=>relat_last_child
        i_node_text      = text
        is_outtab_line   = part
        it_item_layout   = lt_items
      IMPORTING
        e_new_node_key   = result ).
  ENDMETHOD.

  METHOD expand.
    mo_simple->expand_nodes( VALUE #( ( 'EU' ) ( 'US' ) ) ).
    gv_state = 'Both folders are open'.
  ENDMETHOD.

  METHOD collapse.
    mo_simple->collapse_nodes(
      EXPORTING
        node_key_table          = VALUE #( ( 'EU' ) ( 'US' ) )
      EXCEPTIONS
        error_in_node_key_table = 1 ).
    gv_state = 'Both folders are closed'.
    mo_simple->collapse_nodes(
      EXPORTING
        node_key_table          = VALUE #( ( 'ASIA' ) )
      EXCEPTIONS
        error_in_node_key_table = 1 ).
    IF sy-subrc = 1.
      gv_state = |{ gv_state }; Asia is unknown|.
    ENDIF.
  ENDMETHOD.

  METHOD image.
    mo_simple->node_set_exp_image( node_key  = 'EU'
                                   exp_image = CONV #( icon_checked ) ).
    mo_simple->node_set_exp_image(
      EXPORTING
        node_key             = 'PAR'
        exp_image            = CONV #( icon_checked )
      EXCEPTIONS
        not_allowed_for_leaf = 1 ).
    gv_state = COND string( WHEN sy-subrc = 1 THEN `Only a folder opens` ELSE `Paris opens` ).
  ENDMETHOD.

  METHOD checked.
    DATA lt_items TYPE lvc_t_chit.
    DATA lv_text TYPE lvc_value.

    CLEAR gv_state.
    mo_tree->get_checked_items( IMPORTING et_checked_items = lt_items ).
    LOOP AT lt_items INTO DATA(ls_item).
      mo_tree->get_outtab_line(
        EXPORTING
          i_node_key  = ls_item-nodekey
        IMPORTING
          e_node_text = lv_text ).
      gv_state = |{ gv_state } { lv_text }|.
    ENDLOOP.
    gv_state = |Ready:{ gv_state }|.
  ENDMETHOD.

  METHOD tool.
    mo_tree->get_toolbar_object( IMPORTING er_toolbar = DATA(lo_toolbar) ).
    lo_toolbar->add_button( fcode     = 'STOCK'
                            icon      = icon_warehouse
                            butn_type = cntb_btype_button
                            text      = 'Stock'
                            quickinfo = 'Show the stock' ).
    SET HANDLER on_tool FOR lo_toolbar.
    gv_state = 'The toolbar has a new button'.
  ENDMETHOD.

  METHOD on_tool.
    gv_state = |{ fcode } pressed|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_234.

* The look of nodes: images of open and closed folders, nodes without a line,
* folders that are loaded later, and the options of the whole tree.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS images.
    METHODS folders.
    METHODS frame.
    METHODS keys.
    METHODS columns.

  PRIVATE SECTION.
    TYPES ty_items TYPE STANDARD TABLE OF mtreeitm WITH DEFAULT KEY.

    DATA mo_simple TYPE REF TO cl_simple_tree_model.
    DATA mo_columns TYPE REF TO cl_gui_column_tree.

    METHODS on_open
      FOR EVENT expand_no_children OF cl_simple_tree_model
      IMPORTING node_key.
    METHODS on_key
      FOR EVENT node_keypress OF cl_simple_tree_model
      IMPORTING node_key key.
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
    WHEN 'IMAGE'.
      go_model->images( ).
    WHEN 'FOLDER'.
      go_model->folders( ).
    WHEN 'FRAME'.
      go_model->frame( ).
    WHEN 'KEYS'.
      go_model->keys( ).
    WHEN 'COLUMN'.
      go_model->columns( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lo_splitter TYPE REF TO cl_gui_splitter_container.

    lo_splitter = NEW #( parent  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                         rows    = 1
                         columns = 2 ).
    mo_simple = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single
                       hide_selection      = 'X' ).
    mo_simple->add_nodes( VALUE #( ( node_key = 'MAIL'
                                     isfolder = 'X'
                                     text     = 'Mail' )
                                   relatkey  = 'MAIL'
                                   relatship = cl_tree_model=>relat_last_child
                                   ( node_key = 'IN'
                                     text     = 'Inbox' )
                                   ( node_key = 'OUT'
                                     text     = 'Outbox' ) ) ).
    mo_simple->set_registered_events( VALUE #( ( eventid = cl_tree_model=>eventid_node_keypress ) ) ).
    mo_simple->add_key_stroke( cl_tree_model=>key_insert ).
    SET HANDLER on_open FOR mo_simple.
    SET HANDLER on_key FOR mo_simple.
    mo_simple->create_tree_control( parent = lo_splitter->get_container( row    = 1
                                                                         column = 1 ) ).
    mo_simple->expand_root_nodes( ).

    mo_columns = NEW #( parent                = lo_splitter->get_container( row    = 1
                                                                            column = 2 )
                        node_selection_mode   = cl_gui_column_tree=>node_sel_mode_single
                        item_selection        = ' '
                        hierarchy_column_name = 'NAME'
                        hierarchy_header      = VALUE treev_hhdr( heading = 'File'
                                                                  width   = 20 ) ).
    mo_columns->add_column( name        = 'SIZE'
                            width       = 10
                            header_text = 'Size' ).
    mo_columns->add_nodes_and_items(
      node_table                = VALUE treev_ntab( ( node_key = 'F1' ) )
      item_table                = VALUE ty_items( node_key = 'F1'
                                                  class    = cl_gui_column_tree=>item_class_text
                                                  ( item_name = 'NAME' text = 'report.txt' )
                                                  ( item_name = 'SIZE' text = '12 KB' ) )
      item_table_structure_name = 'MTREEITM' ).
  ENDMETHOD.

  METHOD images.
    mo_simple->node_set_image( node_key = 'IN'
                               image    = '@15@' ).
    mo_simple->node_set_image( node_key = 'MAIL'
                               image    = '@01@' ).
    mo_simple->node_set_expanded_image( node_key  = 'MAIL'
                                        exp_image = '@02@' ).
    mo_simple->node_set_style( node_key = 'OUT'
                               style    = cl_tree_model=>style_emphasized_b ).
    mo_simple->node_set_text( node_key = 'OUT'
                              text     = 'Sent items' ).
    mo_simple->node_get_text(
      EXPORTING
        node_key = 'OUT'
      IMPORTING
        text     = DATA(lv_text) ).
    gv_state = |Images set, { lv_text }|.
  ENDMETHOD.

  METHOD folders.
    mo_simple->node_set_is_folder( node_key  = 'IN'
                                   is_folder = 'X' ).
    mo_simple->node_set_expander( node_key = 'IN'
                                  expander = 'X' ).
    mo_simple->node_set_no_branch( node_key  = 'OUT'
                                   no_branch = 'X' ).
    mo_simple->node_set_is_folder(
      EXPORTING
        node_key          = 'MAIL'
        is_folder         = ' '
      EXCEPTIONS
        node_not_found    = 1
        node_has_children = 2 ).
    gv_state = |A node with children stays a folder: { sy-subrc }|.
  ENDMETHOD.

  METHOD on_open.
    mo_simple->add_node( node_key          = 'NEW'
                         relative_node_key = node_key
                         relationship      = cl_tree_model=>relat_last_child
                         isfolder          = abap_false
                         text              = 'New message' ).
    mo_simple->expand_node( node_key ).
  ENDMETHOD.

  METHOD on_key.
    gv_state = |Key { key } on { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD frame.
    mo_simple->set_has_3d_frame( ' ' ).
    mo_simple->add_style_info( style = cl_tree_model=>style_emphasized_b
                               info  = 'Changed today' ).
    gv_state = |Hidden selection: { mo_simple->get_hide_selection( ) }, mode { mo_simple->get_node_selection_mode( ) }|.
  ENDMETHOD.

  METHOD keys.
    mo_simple->add_key_stroke(
      EXPORTING
        key         = 99
      EXCEPTIONS
        illegal_key = 1 ).
    gv_state = |Wrong key: { sy-subrc }|.
    mo_simple->get_key_strokes( IMPORTING key_strokes = DATA(lt_keys) ).
    mo_simple->remove_all_key_strokes( ).
    gv_state = |{ gv_state }, { lines( lt_keys ) } key removed|.
  ENDMETHOD.

  METHOD columns.
    DATA lt_widths TYPE treev_cowt.

    mo_columns->insert_hierarchy_column( name               = 'STATE'
                                         predecessor_column = 'NAME' ).
    mo_columns->update_nodes_and_items(
      item_table                = VALUE ty_items( ( node_key  = 'F1'
                                                    item_name = 'STATE'
                                                    class     = cl_gui_column_tree=>item_class_text
                                                    text      = '(draft)' ) )
      item_table_structure_name = 'MTREEITM' ).
    mo_columns->hierarchy_header_set_t_image( '@01@' ).
    mo_columns->column_set_heading_image( column_name = 'SIZE'
                                          image       = '@02@' ).
    mo_columns->column_set_heading_tooltip( column_name = 'SIZE'
                                            tooltip     = 'Size on disk' ).
    mo_columns->item_set_t_image( node_key  = 'F1'
                                  item_name = 'SIZE'
                                  t_image   = '@15@' ).
    mo_columns->column_set_disabled( column_name = 'SIZE'
                                     disabled    = 'X' ).
    mo_columns->hierarchy_header_adjust_width( include_heading = 'X' ).
    mo_columns->get_widths_of_columns( CHANGING widths_of_columns = lt_widths ).
    gv_state = |{ lt_widths[ 1 ]-name }: { lt_widths[ 1 ]-width_pix } pixels|.
  ENDMETHOD.
ENDCLASS.

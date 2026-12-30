REPORT zgg_ex_250.

* The three SALV outputs on a page of their own: a form of texts, labels and
* grids stands above and below the list, and the printout has its own header.
PARAMETERS p_table RADIOBUTTON GROUP kind DEFAULT 'X'.
PARAMETERS p_hiera RADIOBUTTON GROUP kind.
PARAMETERS p_tree RADIOBUTTON GROUP kind.

TYPES: BEGIN OF ty_plant,
         open TYPE c LENGTH 1,
         werk TYPE c LENGTH 4,
         city TYPE c LENGTH 10,
       END OF ty_plant.
TYPES: BEGIN OF ty_stock,
         werk     TYPE c LENGTH 4,
         material TYPE c LENGTH 10,
         quantity TYPE i,
       END OF ty_stock.

CLASS lcl_output DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS show_table.
    METHODS show_hierarchy.
    METHODS show_tree.

  PRIVATE SECTION.
    DATA mt_plant TYPE STANDARD TABLE OF ty_plant WITH DEFAULT KEY.
    DATA mt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
    DATA mt_tree TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
    DATA mo_table TYPE REF TO cl_salv_table.
    DATA mo_hierarchy TYPE REF TO cl_salv_hierseq_table.
    DATA mo_tree TYPE REF TO cl_salv_tree.

    METHODS header
      IMPORTING
        iv_kind       TYPE string
      RETURNING
        VALUE(result) TYPE REF TO cl_salv_form_element.

    METHODS footer
      IMPORTING
        iv_text       TYPE string
      RETURNING
        VALUE(result) TYPE REF TO cl_salv_form_element.
ENDCLASS.

CLASS lcl_output IMPLEMENTATION.
  METHOD constructor.
    mt_plant = VALUE #( ( open = 'X' werk = '1000' city = 'Oslo' ) ( open = 'X' werk = '2000' city = 'Rome' ) ).
    mt_stock = VALUE #( ( werk = '1000' material = 'Pump' quantity = 12 )
                        ( werk = '1000' material = 'Valve' quantity = 140 )
                        ( werk = '2000' material = 'Hose' quantity = 30 ) ).
  ENDMETHOD.

  METHOD header.
    DATA lo_right TYPE REF TO cl_salv_form_layout_data_grid.

    DATA(lo_grid) = NEW cl_salv_form_layout_grid( ).
    lo_grid->create_header_information( row     = 1
                                        column  = 1
                                        colspan = 2
                                        text    = |Stock as { iv_kind }|
                                        tooltip = 'Example 250' ).
    lo_grid->set_column_label_for( label_column = 1
                                   text_column  = 2 ).
    lo_grid->create_label( row    = 2
                           column = 1
                           text   = 'Lines:' ).
    lo_grid->create_text( row    = 2
                          column = 2
                          text   = lines( mt_stock ) ).
    lo_grid->create_label( row    = 3
                           column = 1
                           text   = 'Checked:' ).
    DATA(lo_flow) = lo_grid->create_flow( row    = 3
                                          column = 2 ).
    lo_flow->create_text( text = 'plants' ).
    lo_flow->create_flow( )->create_text( text = 'and materials' ).
    DATA(lo_inner) = lo_grid->create_grid( row     = 4
                                           column  = 1
                                           colspan = 2 ).
    DATA(lo_sum) = lo_inner->create_text( row    = 1
                                          column = 1
                                          text   = 'Units' ).
    lo_sum->set_tooltip( 'Pieces' ).
    lo_right ?= lo_sum->get_layout_data( ).
    lo_right->set_h_align( if_salv_form_c_h_align=>right ).
    lo_inner->add_row( )->create_text( text = |{ lo_sum->get_text( ) }: { lo_sum->get_tooltip( ) }| ).
    result = lo_grid.
  ENDMETHOD.

  METHOD footer.
    DATA(lo_flow) = NEW cl_salv_form_layout_flow( ).
    lo_flow->create_header_information( text = iv_text ).
    result = lo_flow.
  ENDMETHOD.

  METHOD show_table.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = mo_table
          CHANGING
            t_table      = mt_stock ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    mo_table->get_functions( )->set_all( ).
    mo_table->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>row_column ).
    mo_table->set_top_of_list( header( `table` ) ).
    mo_table->set_top_of_list_print( footer( `Printed table` ) ).
    mo_table->set_end_of_list( footer( `End of table` ) ).
    mo_table->set_end_of_list_print( mo_table->get_end_of_list( ) ).
    mo_table->display( ).
  ENDMETHOD.

  METHOD show_hierarchy.
    TRY.
        cl_salv_hierseq_table=>factory(
          EXPORTING
            t_binding_level1_level2 = VALUE #( ( master = 'WERK' slave = 'WERK' ) )
          IMPORTING
            r_hierseq               = mo_hierarchy
          CHANGING
            t_table_level1          = mt_plant
            t_table_level2          = mt_stock ).
        mo_hierarchy->get_columns( 1 )->set_expand_column( 'OPEN' ).
        DATA(lo_level) = mo_hierarchy->get_level( 1 ).
        lo_level->set_items_expanded( ).
        MESSAGE |{ lines( lo_level->get_binding( ) ) } field, expanded { lo_level->is_items_expanded( ) } by { lo_level->get_columns( )->get_expand_column( ) }| TYPE 'S'.
      CATCH cx_salv_data_error cx_salv_not_found.
        RETURN.
    ENDTRY.
    mo_hierarchy->set_top_of_list( header( `hierarchy` ) ).
    mo_hierarchy->set_end_of_list( footer( `End of hierarchy` ) ).
    mo_hierarchy->display( ).
  ENDMETHOD.

  METHOD show_tree.
    DATA lv_parent TYPE salv_de_node_key.

    TRY.
        cl_salv_tree=>factory(
          IMPORTING
            r_salv_tree = mo_tree
          CHANGING
            t_table     = mt_tree ).
        LOOP AT mt_plant INTO DATA(ls_plant).
          lv_parent = mo_tree->get_nodes( )->add_node( related_node = ''
                                                       relationship = if_salv_c_node_relation=>last_child
                                                       text         = CONV #( ls_plant-city ) )->get_key( ).
          LOOP AT mt_stock INTO DATA(ls_stock) WHERE werk = ls_plant-werk.
            mo_tree->get_nodes( )->add_node( related_node = lv_parent
                                             relationship = if_salv_c_node_relation=>last_child
                                             data_row     = ls_stock
                                             text         = CONV #( ls_stock-material ) ).
          ENDLOOP.
        ENDLOOP.
      CATCH cx_salv_error.
        RETURN.
    ENDTRY.
    mo_tree->set_top_of_list( header( `tree` ) ).
    mo_tree->set_end_of_list( footer( `End of tree` ) ).
    mo_tree->display( ).
  ENDMETHOD.
ENDCLASS.

DATA go_output TYPE REF TO lcl_output.

START-OF-SELECTION.
  go_output = NEW #( ).
  CASE 'X'.
    WHEN p_table.
      go_output->show_table( ).
    WHEN p_hiera.
      go_output->show_hierarchy( ).
    WHEN p_tree.
      go_output->show_tree( ).
  ENDCASE.

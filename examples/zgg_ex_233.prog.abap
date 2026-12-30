REPORT zgg_ex_233.

* What a program can ask a tree model: neighbours, children, roots and objects
* of the nodes, and which nodes are open or selected.
CLASS lcl_plant DEFINITION.
  PUBLIC SECTION.
    DATA stock TYPE i READ-ONLY.
    METHODS constructor
      IMPORTING
        stock TYPE i.
ENDCLASS.

CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS walk.
    METHODS count.
    METHODS objects.
    METHODS open_all.
    METHODS close_all.
    METHODS select.
    METHODS keys.

  PRIVATE SECTION.
    DATA mo_model TYPE REF TO cl_simple_tree_model.

    METHODS add
      IMPORTING
        node_key TYPE tm_nodekey
        parent   TYPE tm_nodekey OPTIONAL
        text     TYPE string
        isfolder TYPE abap_bool DEFAULT abap_false
        stock    TYPE i OPTIONAL.
    METHODS show_open
      IMPORTING
        text TYPE string.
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
    WHEN 'WALK'.
      go_model->walk( ).
    WHEN 'COUNT'.
      go_model->count( ).
    WHEN 'OBJECT'.
      go_model->objects( ).
    WHEN 'OPEN'.
      go_model->open_all( ).
    WHEN 'CLOSE'.
      go_model->close_all( ).
    WHEN 'SELECT'.
      go_model->select( ).
    WHEN 'KEYS'.
      go_model->keys( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_plant IMPLEMENTATION.
  METHOD constructor.
    me->stock = stock.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_model = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_multiple ).
    add( node_key = 'NORTH'
         text     = 'North'
         isfolder = abap_true ).
    add( node_key = 'HH'
         parent   = 'NORTH'
         text     = 'Hamburg'
         isfolder = abap_true
         stock    = 120 ).
    add( node_key = 'HB'
         parent   = 'NORTH'
         text     = 'Bremen'
         stock    = 40 ).
    add( node_key = 'KI'
         parent   = 'NORTH'
         text     = 'Kiel'
         stock    = 15 ).
    add( node_key = 'PORT'
         parent   = 'HH'
         text     = 'Harbour store' ).
    add( node_key = 'SOUTH'
         text     = 'South'
         isfolder = abap_true ).
    add( node_key = 'MUC'
         parent   = 'SOUTH'
         text     = 'Munich'
         stock    = 80 ).
    mo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
  ENDMETHOD.

  METHOD add.
    DATA lo_plant TYPE REF TO lcl_plant.

    IF stock > 0.
      lo_plant = NEW #( stock ).
    ENDIF.
    mo_model->add_node( node_key          = node_key
                        relative_node_key = parent
                        relationship      = cl_tree_model=>relat_last_child
                        isfolder          = isfolder
                        user_object       = lo_plant
                        text              = text ).
  ENDMETHOD.

  METHOD walk.
    DATA lv_key TYPE tm_nodekey.

    mo_model->node_get_first_child(
      EXPORTING
        node_key       = 'NORTH'
      IMPORTING
        child_node_key = lv_key ).
    CLEAR gv_state.
    WHILE lv_key IS NOT INITIAL.
      gv_state = |{ gv_state } { lv_key }|.
      mo_model->node_get_next_sibling(
        EXPORTING
          node_key         = lv_key
        IMPORTING
          sibling_node_key = lv_key ).
    ENDWHILE.
    mo_model->node_get_last_child(
      EXPORTING
        node_key       = 'NORTH'
      IMPORTING
        child_node_key = lv_key ).
    mo_model->node_get_prev_sibling(
      EXPORTING
        node_key         = lv_key
      IMPORTING
        sibling_node_key = DATA(lv_previous) ).
    gv_state = |Down:{ gv_state }, before { lv_key }: { lv_previous }|.
  ENDMETHOD.

  METHOD count.
    mo_model->node_get_nr_of_children(
      EXPORTING
        node_key       = 'NORTH'
      IMPORTING
        nr_of_children = DATA(lv_children) ).
    mo_model->get_root_nodes( IMPORTING node_key_table = DATA(lt_roots) ).
    mo_model->get_all_node_keys( IMPORTING node_key_table = DATA(lt_all) ).
    gv_state = |{ lines( lt_all ) } nodes, { lines( lt_roots ) } roots from { mo_model->get_first_root_node( )
               } to { mo_model->get_last_root_node( ) }, North has { lv_children }|.
  ENDMETHOD.

  METHOD objects.
    DATA lo_object TYPE REF TO object.
    DATA lo_plant TYPE REF TO lcl_plant.
    DATA lv_stock TYPE i.

    mo_model->node_set_user_object( node_key    = 'KI'
                                    user_object = NEW lcl_plant( 25 ) ).
    mo_model->node_get_children(
      EXPORTING
        node_key       = 'NORTH'
      IMPORTING
        node_key_table = DATA(lt_children) ).
    LOOP AT lt_children INTO DATA(lv_key).
      mo_model->node_get_user_object(
        EXPORTING
          node_key    = lv_key
        IMPORTING
          user_object = lo_object ).
      lo_plant ?= lo_object.
      lv_stock = lv_stock + lo_plant->stock.
    ENDLOOP.
    gv_state = |Stock in the north: { lv_stock }|.
  ENDMETHOD.

  METHOD show_open.
    mo_model->get_expanded_nodes( IMPORTING node_key_table = DATA(lt_open) ).
    gv_state = |{ text }:|.
    LOOP AT lt_open INTO DATA(lv_key).
      gv_state = |{ gv_state } { lv_key }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD open_all.
    mo_model->save_expand_all_nodes( IMPORTING all_nodes_expanded = DATA(lv_all) ).
    show_open( |All open { lv_all }| ).
  ENDMETHOD.

  METHOD close_all.
    mo_model->collapse_node( 'NORTH' ).
    show_open( 'North closed' ).
    mo_model->collapse_all_nodes( ).
    mo_model->expand_node_predecessors( 'PORT' ).
  ENDMETHOD.

  METHOD select.
    mo_model->select_nodes( VALUE #( ( `MUC` ) ( `HB` ) ( `PORT` ) ) ).
    mo_model->unselect_nodes( VALUE #( ( `PORT` ) ) ).
    mo_model->expand_nodes( VALUE #( ( `NORTH` ) ( `SOUTH` ) ) ).
    mo_model->get_selected_nodes( IMPORTING node_key_table = DATA(lt_selected) ).
    mo_model->get_selected_node(
      EXCEPTIONS
        control_not_existing       = 1
        control_dead               = 2
        cntl_system_error          = 3
        failed                     = 4
        single_node_selection_only = 5 ).
    gv_state = |{ lines( lt_selected ) } selected, asking for one: { sy-subrc }|.
  ENDMETHOD.

  METHOD keys.
    mo_model->node_keys_in_tree(
      EXPORTING
        node_key_table        = VALUE #( ( `HH` ) ( `CPH` ) ( `KI` ) )
      IMPORTING
        node_keys_in_tree     = DATA(lt_found)
        node_keys_not_in_tree = DATA(lt_missing) ).
    gv_state = |{ lines( lt_found ) } known, not { lt_missing[ 1 ]
               }, Oslo { COND string( WHEN mo_model->node_key_in_tree( `OSL` ) IS INITIAL THEN 'unknown' ELSE 'known' ) }|.
  ENDMETHOD.
ENDCLASS.

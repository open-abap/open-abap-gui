REPORT zgg_ex_269.

* Containers divide the screen, controls know their size, their focus and
* whether they still exist.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS pixel.
    METHODS part.
    METHODS border.
    METHODS sash.
    METHODS focus.
    METHODS size.
    METHODS caption.
    METHODS free.

  PRIVATE SECTION.
    DATA mo_rows TYPE REF TO cl_gui_splitter_container.
    DATA mo_halves TYPE REF TO cl_gui_easy_splitter_container.
    DATA mo_left TYPE REF TO cl_gui_textedit.
    DATA mo_right TYPE REF TO cl_gui_textedit.
    DATA mo_window TYPE REF TO cl_gui_dialogbox_container.

    METHODS on_close FOR EVENT close OF cl_gui_dialogbox_container
      IMPORTING sender.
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
    WHEN 'PIXEL'.
      go_model->pixel( ).
    WHEN 'PART'.
      go_model->part( ).
    WHEN 'BORDER'.
      go_model->border( ).
    WHEN 'SASH'.
      go_model->sash( ).
    WHEN 'FOCUS'.
      go_model->focus( ).
    WHEN 'SIZE'.
      go_model->size( ).
    WHEN 'CAPTION'.
      go_model->caption( ).
    WHEN 'FREE'.
      go_model->free( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_rows = NEW #( parent  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                     rows    = 2
                     columns = 1 ).
    mo_halves = NEW #( parent        = mo_rows->get_container( row    = 1
                                                               column = 1 )
                       orientation   = cl_gui_easy_splitter_container=>orientation_horizontal
                       sash_position = 30 ).
    mo_left = NEW #( parent = mo_halves->top_left_container ).
    mo_left->set_textstream( 'Left' ).
    mo_right = NEW #( parent = mo_halves->bottom_right_container ).
    mo_right->set_textstream( 'Right' ).
    DATA(lo_note) = NEW cl_gui_textedit( parent = mo_rows->get_container( row    = 2
                                                                          column = 1 ) ).
    lo_note->set_textstream( 'Note' ).
    part( ).
  ENDMETHOD.

  METHOD pixel.
    mo_rows->set_row_mode( mo_rows->mode_absolute ).
    mo_rows->set_row_height( id     = 1
                             height = 80 ).
    mo_rows->get_row_height(
      EXPORTING
        id     = 1
      IMPORTING
        result = DATA(lv_height) ).
    cl_gui_cfw=>flush( ).
    gv_state = |The first row has { lv_height } pixels|.
  ENDMETHOD.

  METHOD part.
    mo_rows->set_row_mode( mo_rows->mode_relative ).
    mo_rows->set_row_height( id     = 1
                             height = 60 ).
    gv_state = 'The first row has 60 percent'.
  ENDMETHOD.

  METHOD border.
    mo_rows->set_border( ' ' ).
    gv_state = 'The splitter has no border'.
  ENDMETHOD.

  METHOD sash.
    mo_halves->get_sash_position( IMPORTING sash_position = DATA(lv_position) ).
    gv_state = |The sash is at { lv_position }|.
  ENDMETHOD.

  METHOD focus.
    cl_gui_control=>set_focus( control = mo_right ).
    cl_gui_control=>get_focus( IMPORTING control = DATA(lo_focus) ).
    gv_state = COND string( WHEN lo_focus = mo_right THEN `The right text has the focus` ELSE `The focus is elsewhere` ).
  ENDMETHOD.

  METHOD size.
    IF mo_window IS NOT BOUND.
      caption( ).
    ENDIF.
    mo_window->set_width( 420 ).
    mo_window->set_height( 160 ).
    mo_window->get_width( IMPORTING width = DATA(lv_width) ).
    mo_window->get_height( IMPORTING height = DATA(lv_height) ).
    cl_gui_cfw=>flush( ).
    gv_state = |The window measures { lv_width } x { lv_height }|.
  ENDMETHOD.

  METHOD caption.
    IF mo_window IS NOT BOUND.
      mo_window = NEW #( width   = 300
                         height  = 120
                         top     = 80
                         left    = 200
                         caption = 'New window' ).
      SET HANDLER on_close FOR mo_window.
      gv_state = 'A window opened'.
    ELSE.
      mo_window->set_caption( 'Renamed window' ).
      gv_state = 'The window has a new title'.
    ENDIF.
  ENDMETHOD.

  METHOD on_close.
    sender->free( ).
    CLEAR mo_window.
    gv_state = 'The window is closed'.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.

  METHOD free.
    DATA lv_valid TYPE i.

    mo_left->free( ).
    mo_left->is_valid( IMPORTING result = lv_valid ).
    DATA(lv_left) = mo_left->is_alive( ).
    DATA(lv_right) = mo_right->is_alive( ).
    gv_state = |Left valid { lv_valid }, alive { xsdbool( lv_left = mo_left->state_alive ) }, right alive { xsdbool( lv_right = mo_right->state_alive ) }|.
  ENDMETHOD.
ENDCLASS.

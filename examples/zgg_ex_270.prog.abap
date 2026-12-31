REPORT zgg_ex_270.

* The calendar asks for information on the days that come into view, and takes
* a day, a week or an interval as its selection.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS day.
    METHODS week.
    METHODS interval.
    METHODS read.
    METHODS reset.
    METHODS plain.
    METHODS today.

  PRIVATE SECTION.
    DATA mo_calendar TYPE REF TO cl_gui_calendar.
    DATA mo_container TYPE REF TO cl_gui_custom_container.

    METHODS create
      IMPORTING
        style TYPE i.

    METHODS describe
      IMPORTING
        date_begin TYPE cnca_utc_date
        date_end   TYPE cnca_utc_date.

    METHODS on_selected FOR EVENT date_selected OF cl_gui_calendar
      IMPORTING date_begin date_end selection_table.
    METHODS on_info FOR EVENT info_request OF cl_gui_calendar
      IMPORTING date_begin date_end.
    METHODS on_menu FOR EVENT ctxmenu_request OF cl_gui_calendar.
    METHODS on_function FOR EVENT ctxmenu_selected OF cl_gui_calendar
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
    WHEN 'DAY'.
      go_model->day( ).
    WHEN 'WEEK'.
      go_model->week( ).
    WHEN 'INTERVAL'.
      go_model->interval( ).
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'RESET'.
      go_model->reset( ).
    WHEN 'PLAIN'.
      go_model->plain( ).
    WHEN 'TODAY'.
      go_model->today( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    day( ).
  ENDMETHOD.

  METHOD create.
    DATA lt_events TYPE cntl_simple_events.

    IF mo_calendar IS BOUND.
      mo_calendar->free( ).
    ENDIF.
    mo_calendar = NEW #( parent          = mo_container
                         view_style      = cnca_style_h_navigator
                         selection_style = style
                         focus_date      = '20260615' ).
    mo_calendar->set_today( '20260617' ).
    lt_events = VALUE #( ( eventid = cl_gui_calendar=>m_id_date_selected appl_event = abap_true )
                         ( eventid = cl_gui_calendar=>m_id_info_request appl_event = abap_true )
                         ( eventid = cl_gui_calendar=>m_id_ctxmenu_request appl_event = abap_true )
                         ( eventid = cl_gui_calendar=>m_id_ctxmenu_selected appl_event = abap_true ) ).
    mo_calendar->set_registered_events( lt_events ).
    SET HANDLER on_selected FOR mo_calendar.
    SET HANDLER on_info FOR mo_calendar.
    SET HANDLER on_menu FOR mo_calendar.
    SET HANDLER on_function FOR mo_calendar.
    describe( date_begin = mo_calendar->m_calc_date_begin
              date_end   = mo_calendar->m_calc_date_end ).
  ENDMETHOD.

  METHOD describe.
* Pay day is the last day of each month, in colour and with a text.
    DATA lt_info TYPE cnca_itab_day_info.
    DATA lv_date TYPE d.

    lv_date = date_begin.
    WHILE lv_date <= date_end.
      DATA(lv_next) = CONV d( lv_date + 1 ).
      IF lv_next+6(2) = '01'.
        APPEND VALUE #( date  = lv_date
                        color = 5
                        text  = |Pay day { lv_date DATE = ISO }| ) TO lt_info.
      ENDIF.
      lv_date = lv_next.
    ENDWHILE.
    mo_calendar->set_day_info( lt_info ).
  ENDMETHOD.

  METHOD day.
    create( cnca_sel_day ).
    gv_state = 'Days'.
  ENDMETHOD.

  METHOD week.
    create( cnca_sel_week ).
    gv_state = 'Weeks'.
  ENDMETHOD.

  METHOD interval.
    create( cnca_sel_interval ).
    gv_state = 'Intervals'.
  ENDMETHOD.

  METHOD read.
    mo_calendar->get_selection(
      IMPORTING
        date_begin      = DATA(lv_begin)
        date_end        = DATA(lv_end)
        selection_table = DATA(lt_days) ).
    gv_state = COND string( WHEN lv_begin IS INITIAL THEN `Nothing selected` ELSE |{ lines( lt_days ) } days from { lv_begin } to { lv_end }| ).
  ENDMETHOD.

  METHOD reset.
    mo_calendar->reset_selection( ).
    gv_state = 'Selection reset'.
  ENDMETHOD.

  METHOD plain.
    mo_calendar->reset_day_info( ).
    gv_state = 'No day information'.
  ENDMETHOD.

  METHOD today.
    mo_calendar->set_today( '20260618' ).
    mo_calendar->get_ctl_calendar_focused_date( IMPORTING date = DATA(lv_focus) ).
    gv_state = |Focus { lv_focus }|.
  ENDMETHOD.

  METHOD on_selected.
    gv_state = |{ lines( selection_table ) } selected: { date_begin } - { date_end }|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.

  METHOD on_info.
    describe( date_begin = date_begin
              date_end   = date_end ).
    gv_state = |Info for { date_begin } - { date_end }|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.

  METHOD on_menu.
    DATA(lo_menu) = NEW cl_ctmenu( ).
    lo_menu->add_function( fcode = 'NEXT_YEAR'
                           text  = 'Go to next year' ).
    mo_calendar->track_context_menu( lo_menu ).
  ENDMETHOD.

  METHOD on_function.
    gv_state = |{ fcode } chosen|.
    mo_calendar->go_to_date( '20270615' ).
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.
ENDCLASS.

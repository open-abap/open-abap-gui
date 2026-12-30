CLASS cl_gui_dialogbox_container DEFINITION PUBLIC INHERITING FROM cl_gui_container
    GLOBAL FRIENDS cl_salv_table cl_abap_browser cl_salv_hierseq_table.
  PUBLIC SECTION.

    EVENTS close.

    METHODS constructor
      IMPORTING
        parent                  TYPE REF TO cl_gui_container OPTIONAL
        width                   TYPE i DEFAULT 30
        height                  TYPE i DEFAULT 30
        top                     TYPE i DEFAULT 0
        left                    TYPE i DEFAULT 0
        caption                 TYPE clike OPTIONAL
        style                   TYPE i OPTIONAL
        repid                   TYPE sy-repid OPTIONAL
        dynnr                   TYPE sy-dynnr OPTIONAL
        lifetime                TYPE i OPTIONAL
        metric                  TYPE i DEFAULT 0
        name                    TYPE string OPTIONAL
        no_autodef_progid_dynnr TYPE clike OPTIONAL
      EXCEPTIONS
        cntl_error
        cntl_system_error
        create_error
        lifetime_error
        event_already_registered
        error_regist_event.

    METHODS set_caption
      IMPORTING
        caption TYPE clike
      EXCEPTIONS
        cntl_error
        cntl_system_error.

  PROTECTED SECTION.
* The close button of the window raises CLOSE, a system event: PAI does not
* run for it.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.

  PRIVATE SECTION.
* The popup of a SALV list is a window of its own in SAP: nothing else can be
* used while it is open. Positions are columns and lines of the screen.
    CLASS-METHODS open_modal
      IMPORTING
        start_column  TYPE i
        end_column    TYPE i
        start_line    TYPE i
        end_line      TYPE i
        caption       TYPE string
      RETURNING
        VALUE(result) TYPE REF TO cl_gui_dialogbox_container.

ENDCLASS.

CLASS cl_gui_dialogbox_container IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'DIALOGBOX_CONTAINER' ).
    cl_gui_control=>set_payload( control = me
                                 payload = CONV string( caption ) ).
    set_position( height = height
                  width  = width
                  left   = left
                  top    = top ).
  ENDMETHOD.

  METHOD set_caption.
    cl_gui_control=>set_payload( control = me
                                 payload = CONV string( caption ) ).
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    IF event = 'CLOSE'.
      RAISE EVENT close.
    ENDIF.
  ENDMETHOD.

  METHOD open_modal.
    result = NEW #( width   = nmax( val1 = end_column - start_column + 1
                                    val2 = 30 ) * 10
                    height  = nmax( val1 = end_line - start_line + 1
                                    val2 = 6 ) * 26
                    top     = start_line * 5
                    left    = start_column * 10
                    caption = caption ).
    result->mv_modal = abap_true.
  ENDMETHOD.

  METHOD is_application_event.
    result = abap_false.
  ENDMETHOD.

ENDCLASS.

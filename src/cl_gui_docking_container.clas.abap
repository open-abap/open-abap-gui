CLASS cl_gui_docking_container DEFINITION PUBLIC INHERITING FROM cl_gui_container.
  PUBLIC SECTION.

    CONSTANTS dock_at_left TYPE i VALUE 1.
    CONSTANTS dock_at_top TYPE i VALUE 2.
    CONSTANTS dock_at_bottom TYPE i VALUE 4.
    CONSTANTS dock_at_right TYPE i VALUE 8.

    CONSTANTS property_docking TYPE i VALUE 470.
    CONSTANTS property_floating TYPE i VALUE 480.

    METHODS constructor
      IMPORTING
        parent                  TYPE REF TO cl_gui_container OPTIONAL
        repid                   TYPE sy-repid OPTIONAL
        dynnr                   TYPE sy-dynnr OPTIONAL
        side                    TYPE i DEFAULT dock_at_left
        extension               TYPE i DEFAULT 50
        style                   TYPE i OPTIONAL
        lifetime                TYPE i OPTIONAL
        caption                 TYPE clike OPTIONAL
        metric                  TYPE i DEFAULT 0
        ratio                   TYPE i OPTIONAL
        name                    TYPE string OPTIONAL
        no_autodef_progid_dynnr TYPE clike OPTIONAL
      EXCEPTIONS
        cntl_error
        cntl_system_error
        create_error
        lifetime_error
        lifetime_dynpro_dynpro_link.

    METHODS dock_at
      IMPORTING
        side TYPE i
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS get_docking_side
      RETURNING
        VALUE(docking_side) TYPE i
      EXCEPTIONS
        not_docked.

    METHODS set_extension
      IMPORTING
        extension TYPE i
      EXCEPTIONS
        cntl_error.

    METHODS get_extension
      EXPORTING
        extension TYPE i
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS set_caption
      IMPORTING
        caption TYPE clike
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS float
      IMPORTING
        do_float TYPE i
      EXCEPTIONS
        cntl_error
        cntl_system_error.

  PROTECTED SECTION.
* The user moves the bar next to the container, or the floating window.
    METHODS receive_frontend_values REDEFINITION.

  PRIVATE SECTION.
    DATA mv_side TYPE i.
    DATA mv_extension TYPE i.
    DATA mv_ratio TYPE i.
    DATA mv_caption TYPE string.
    DATA mv_dynnr TYPE sy-dynnr.
    DATA mv_floating TYPE abap_bool.

    METHODS update.

ENDCLASS.

CLASS cl_gui_docking_container IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'DOCKING_CONTAINER' ).
    mv_side = side.
    mv_extension = nmax( val1 = 1
                         val2 = cl_gui_cfw=>metric_to_pixel( value  = extension
                                                             metric = metric ) ).
* The ratio, a percentage of the window, goes before the extension.
    mv_ratio = nmin( val1 = 100
                     val2 = ratio ).
    mv_caption = caption.
    mv_dynnr = dynnr.
    update( ).
  ENDMETHOD.

  METHOD update.
    cl_gui_control=>set_payload(
      control = me
      payload = |side={ mv_side }; extension={ mv_extension }; ratio={ mv_ratio }; dynnr={ mv_dynnr }; floating={ mv_floating }; caption={ mv_caption }| ).
  ENDMETHOD.

  METHOD dock_at.
    mv_side = side.
    mv_floating = abap_false.
    update( ).
  ENDMETHOD.

  METHOD get_docking_side.
    IF mv_floating = abap_true.
      RAISE not_docked.
    ENDIF.
    docking_side = mv_side.
  ENDMETHOD.

  METHOD set_extension.
    mv_extension = nmax( val1 = 0
                         val2 = extension ).
    mv_ratio = 0.
    update( ).
  ENDMETHOD.

  METHOD get_extension.
    extension = mv_extension.
  ENDMETHOD.

  METHOD set_caption.
    mv_caption = caption.
    update( ).
  ENDMETHOD.

  METHOD float.
    mv_floating = xsdbool( do_float <> 0 ).
    IF mv_floating = abap_true AND mv_width <= 0.
      set_position( left   = 100
                    top    = 60
                    width  = nmax( val1 = mv_extension
                                   val2 = 200 )
                    height = nmax( val1 = mv_extension
                                   val2 = 200 ) ).
    ENDIF.
    update( ).
  ENDMETHOD.

  METHOD receive_frontend_values.
    super->receive_frontend_values( values ).
    LOOP AT values INTO DATA(ls_value) WHERE name = `extension` AND value IS NOT INITIAL.
* With a leading = the page only reports how many pixels the ratio came to.
      IF ls_value-value CP `=*`.
        mv_extension = substring( val = ls_value-value
                                  off = 1 ).
      ELSEIF ls_value-value CO `0123456789`.
        mv_extension = ls_value-value.
        mv_ratio = 0.
      ENDIF.
      update( ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

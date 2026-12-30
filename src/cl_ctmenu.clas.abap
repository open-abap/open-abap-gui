CLASS cl_ctmenu DEFINITION PUBLIC.
  PUBLIC SECTION.

    DATA default_function TYPE ui_func READ-ONLY.

    METHODS hide_functions
      IMPORTING
        fcodes TYPE ui_functions.

    METHODS show_functions
      IMPORTING
        fcodes TYPE ui_functions.

    METHODS disable_functions
      IMPORTING
        fcodes TYPE ui_functions.

    METHODS enable_functions
      IMPORTING
        fcodes TYPE ui_functions.

    METHODS add_function
      IMPORTING
        fcode             TYPE ui_func
        text              TYPE gui_text
        icon              TYPE icon_d OPTIONAL
        ftype             TYPE cua_ftyp OPTIONAL
        checked           TYPE abap_bool OPTIONAL
        hidden            TYPE abap_bool OPTIONAL
        accelerator       TYPE cua_path OPTIONAL
        disabled          TYPE abap_bool OPTIONAL
        insert_at_the_top TYPE abap_bool OPTIONAL.

    METHODS modify_function_text
      IMPORTING
        fcode       TYPE ui_func
        text        TYPE gui_text OPTIONAL
        accelerator TYPE cua_path OPTIONAL.

    METHODS set_default_function
      IMPORTING
        fcode TYPE ui_func.

    METHODS add_separator.

    METHODS clear.

    METHODS reset.

    METHODS add_menu
      IMPORTING
        menu TYPE REF TO cl_ctmenu.

    METHODS add_submenu
      IMPORTING
        menu        TYPE REF TO cl_ctmenu
        text        TYPE gui_text
        icon        TYPE icon_d OPTIONAL
        disabled    TYPE any OPTIONAL
        hidden      TYPE any OPTIONAL
        accelerator TYPE any OPTIONAL.

    CLASS-METHODS load_gui_status
      IMPORTING
        program TYPE program
        status  TYPE cua_status
        menu    TYPE REF TO cl_ctmenu
        disable TYPE ui_functions OPTIONAL
      EXCEPTIONS
        read_error.

  PRIVATE SECTION.
    METHODS get_items
      RETURNING
        VALUE(items) TYPE zcl_gg_context_menu_state=>ty_items.

    METHODS sync_state.

    DATA mt_items TYPE zcl_gg_context_menu_state=>ty_items.
ENDCLASS.

CLASS cl_ctmenu IMPLEMENTATION.
  METHOD get_items.
    items = mt_items.
  ENDMETHOD.

  METHOD sync_state.
    zcl_gg_context_menu_state=>set_items(
      io_menu  = me
      it_items = mt_items ).
  ENDMETHOD.

  METHOD add_submenu.
    APPEND VALUE #( text     = text
                    icon     = icon
                    disabled = xsdbool( disabled IS NOT INITIAL )
                    hidden   = xsdbool( hidden IS NOT INITIAL )
                    submenu  = menu ) TO mt_items.
    sync_state( ).
  ENDMETHOD.

  METHOD add_menu.
    IF menu IS BOUND.
      APPEND LINES OF menu->get_items( ) TO mt_items.
      sync_state( ).
    ENDIF.
  ENDMETHOD.

  METHOD clear.
    CLEAR mt_items.
    CLEAR default_function.
    sync_state( ).
  ENDMETHOD.

  METHOD reset.
    CLEAR mt_items.
    CLEAR default_function.
    sync_state( ).
  ENDMETHOD.

  METHOD add_separator.
    APPEND VALUE #( separator = abap_true ) TO mt_items.
    sync_state( ).
  ENDMETHOD.

  METHOD add_function.
    DATA ls_item TYPE zcl_gg_context_menu_state=>ty_item.

    ls_item-fcode = fcode.
    ls_item-text = text.
    ls_item-icon = icon.
    ls_item-checked = checked.
    ls_item-disabled = disabled.
    ls_item-hidden = hidden.
    ls_item-is_default = xsdbool( fcode IS NOT INITIAL AND fcode = default_function ).
    IF insert_at_the_top = abap_true.
      INSERT ls_item INTO mt_items INDEX 1.
    ELSE.
      APPEND ls_item TO mt_items.
    ENDIF.
    sync_state( ).
  ENDMETHOD.

  METHOD modify_function_text.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>) WHERE fcode = fcode.
      IF text IS NOT INITIAL.
        <ls_item>-text = text.
      ENDIF.
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD set_default_function.
* The menu shows its default function in bold.
    default_function = fcode.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      <ls_item>-is_default = xsdbool( <ls_item>-fcode IS NOT INITIAL AND <ls_item>-fcode = fcode ).
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD hide_functions.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      IF line_exists( fcodes[ table_line = <ls_item>-fcode ] ).
        <ls_item>-hidden = abap_true.
      ENDIF.
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD show_functions.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      IF line_exists( fcodes[ table_line = <ls_item>-fcode ] ).
        CLEAR <ls_item>-hidden.
      ENDIF.
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD disable_functions.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      IF line_exists( fcodes[ table_line = <ls_item>-fcode ] ).
        <ls_item>-disabled = abap_true.
      ENDIF.
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD enable_functions.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      IF line_exists( fcodes[ table_line = <ls_item>-fcode ] ).
        CLEAR <ls_item>-disabled.
      ENDIF.
    ENDLOOP.
    sync_state( ).
  ENDMETHOD.

  METHOD load_gui_status.
* The entries of a status of type context menu, or of all menus of another one.
    DATA lo_target TYPE REF TO cl_ctmenu.
    DATA lo_submenu TYPE REF TO cl_ctmenu.
    DATA lv_submenu TYPE string.

    DATA(ls_status) = zcl_gg_gui_runtime=>find_status( iv_program = program
                                                       iv_status  = status ).
    IF ls_status IS INITIAL OR menu IS NOT BOUND.
      RAISE read_error.
    ENDIF.
    LOOP AT ls_status-menus INTO DATA(ls_menu).
      LOOP AT ls_menu-items INTO DATA(ls_item).
        lo_target = menu.
        IF ls_item-submenu IS NOT INITIAL AND ls_item-submenu <> lv_submenu.
          lo_submenu = NEW #( ).
        ENDIF.
        IF ls_item-submenu IS NOT INITIAL.
          lo_target = lo_submenu.
        ENDIF.
        IF ls_item-separator = abap_true.
          lo_target->add_separator( ).
        ELSE.
          lo_target->add_function(
            fcode    = ls_item-ucomm
            text     = CONV #( ls_item-text )
            disabled = xsdbool( line_exists( disable[ table_line = ls_item-ucomm ] ) ) ).
        ENDIF.
        IF ls_item-submenu IS NOT INITIAL AND ls_item-submenu <> lv_submenu.
          menu->add_submenu( menu = lo_submenu
                             text = CONV #( ls_item-submenu ) ).
        ENDIF.
        lv_submenu = ls_item-submenu.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

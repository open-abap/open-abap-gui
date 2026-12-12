CLASS zcl_gg_se11 DEFINITION PUBLIC FINAL CREATE PUBLIC.

* ABAP Dictionary display. Object names come from TADIR, the metadata from
* RTTI, so the initial screen offers only what both know: database tables,
* and data types - a data element, a table type or a structure, tried in that
* order as on a system. Change and Create stay unavailable until a real
* repository write, check and activation pipeline exists.

  PUBLIC SECTION.
    INTERFACES zif_gg_dynpro_v1.
    INTERFACES zif_gg_transaction_v1.

  PRIVATE SECTION.
    CONSTANTS screen_chooser TYPE zif_gg_dynpro_types_v1=>ty_screen_number VALUE '0100'.
    CONSTANTS screen_table TYPE zif_gg_dynpro_types_v1=>ty_screen_number VALUE '0200'.
    CONSTANTS screen_data_element TYPE zif_gg_dynpro_types_v1=>ty_screen_number VALUE '0220'.
    CONSTANTS screen_table_type TYPE zif_gg_dynpro_types_v1=>ty_screen_number VALUE '0270'.
    CONSTANTS max_names TYPE i VALUE 200.

    TYPES: BEGIN OF ty_kind,
             object_type TYPE string,
             field       TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             tadir       TYPE c LENGTH 4,
             type_kind   TYPE c LENGTH 1,
             screen      TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
           END OF ty_kind.
    TYPES ty_kinds TYPE STANDARD TABLE OF ty_kind WITH DEFAULT KEY.

    METHODS kinds
      RETURNING
        VALUE(rt_kinds) TYPE ty_kinds.
    METHODS selected_field
      IMPORTING
        it_values       TYPE zif_gg_dynpro_types_v1=>ty_values
      RETURNING
        VALUE(rv_field) TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    TYPES: BEGIN OF ty_choice,
             radio     TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             field     TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             text      TYPE string,
             length    TYPE i,
             row       TYPE i,
             supported TYPE abap_bool,
           END OF ty_choice.
    TYPES ty_choices TYPE STANDARD TABLE OF ty_choice WITH DEFAULT KEY.

    METHODS choices
      RETURNING
        VALUE(rt_choices) TYPE ty_choices.
    METHODS add_choice
      IMPORTING
        io_builder TYPE REF TO zif_gg_dynpro_builder_v1
        is_choice  TYPE ty_choice.
    METHODS describe
      IMPORTING
        is_kind        TYPE ty_kind
        iv_name        TYPE string
      RETURNING
        VALUE(ro_type) TYPE REF TO cl_abap_typedescr.
    METHODS normalized
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.
    METHODS put_value
      IMPORTING
        iv_name   TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_value  TYPE string
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    METHODS value_of
      IMPORTING
        it_values       TYPE zif_gg_dynpro_types_v1=>ty_values
        iv_name         TYPE zif_gg_dynpro_types_v1=>ty_field_name
      RETURNING
        VALUE(rv_value) TYPE string.
    METHODS put_cell
      IMPORTING
        iv_container TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_name      TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_row       TYPE i
        iv_value     TYPE string
      CHANGING
        ct_values    TYPE zif_gg_dynpro_types_v1=>ty_values.
    METHODS add_flow
      IMPORTING
        io_builder TYPE REF TO zif_gg_dynpro_flow_builder_v1
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        it_fields  TYPE string_table OPTIONAL.
    METHODS add_header
      IMPORTING
        io_builder TYPE REF TO zif_gg_dynpro_builder_v1
        iv_prefix  TYPE string.
    METHODS put_header
      IMPORTING
        iv_prefix TYPE string
        is_kind   TYPE ty_kind
        iv_name   TYPE string
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    METHODS put_table_detail
      IMPORTING
        io_struct TYPE REF TO cl_abap_structdescr
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    METHODS put_data_element_detail
      IMPORTING
        io_element TYPE REF TO cl_abap_elemdescr
      CHANGING
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values.
    METHODS put_table_type_detail
      IMPORTING
        io_table  TYPE REF TO cl_abap_tabledescr
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.

ENDCLASS.

CLASS zcl_gg_se11 IMPLEMENTATION.

  METHOD zif_gg_transaction_v1~get_transaction.
    rs_transaction = VALUE #( tcode = 'SE11' description = 'ABAP Dictionary' ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~get_initial_screen.
    rv_screen = screen_chooser.
  ENDMETHOD.

  METHOD kinds.
* One row per object a name field can resolve to, in the order they are
* tried. TADIR files a structure as TABL, like a database table.
    rt_kinds = VALUE #(
      ( object_type = zif_gg_system_types_v1=>ddic_table field = 'P_TABLE' tadir = 'TABL'
        type_kind = cl_abap_typedescr=>kind_struct screen = screen_table )
      ( object_type = zif_gg_system_types_v1=>ddic_data_element field = 'P_DTYPE' tadir = 'DTEL'
        type_kind = cl_abap_typedescr=>kind_elem screen = screen_data_element )
      ( object_type = zif_gg_system_types_v1=>ddic_table_type field = 'P_DTYPE' tadir = 'TTYP'
        type_kind = cl_abap_typedescr=>kind_table screen = screen_table_type )
      ( object_type = zif_gg_system_types_v1=>ddic_structure field = 'P_DTYPE' tadir = 'TABL'
        type_kind = cl_abap_typedescr=>kind_struct screen = screen_table ) ).
  ENDMETHOD.

  METHOD selected_field.
    IF value_of( it_values = it_values
                 iv_name   = 'R_DTYPE' ) = 'X'.
      rv_field = 'P_DTYPE'.
    ELSE.
      rv_field = 'P_TABLE'.
    ENDIF.
  ENDMETHOD.

  METHOD choices.
* The rows of the SAP initial screen, in its order and grouping. A row whose
* object kind has no runtime source yet - neither TADIR entries nor RTTI
* metadata in open-abap - is shown but disabled in PBO.
    rt_choices = VALUE #(
      ( radio = 'R_TABLE' field = 'P_TABLE' text = 'Database table' length = 30 row = 30 supported = abap_true )
      ( radio = 'R_VIEW' field = 'P_VIEW' text = 'View' length = 30 row = 64 )
      ( radio = 'R_DTYPE' field = 'P_DTYPE' text = 'Data type' length = 30 row = 118 supported = abap_true )
      ( radio = 'R_TGROUP' field = 'P_TGROUP' text = 'Type Group' length = 5 row = 152 )
      ( radio = 'R_DOMAIN' field = 'P_DOMAIN' text = 'Domain' length = 30 row = 206 )
      ( radio = 'R_SHLP' field = 'P_SHLP' text = 'Search help' length = 30 row = 240 )
      ( radio = 'R_ENQU' field = 'P_ENQU' text = 'Lock object' length = 16 row = 274 ) ).
  ENDMETHOD.

  METHOD add_choice.
* The field is as wide as SAP's for the name length, capped at the table field.
    io_builder->add_radiobutton( VALUE #( control = VALUE #( name = is_choice-radio position = VALUE #( row = is_choice-row + 6 column = 18 width = 210 ) )
                                          text    = is_choice-text
                                          group   = 'OBJ' ) ).
    DATA(lv_width) = nmin( val1 = 300
                           val2 = 40 + is_choice-length * 9 ).
    io_builder->add_input_field( VALUE #(
      control      = VALUE #( name     = is_choice-field
                              position = VALUE #( row = is_choice-row column = 240 width = lv_width ) )
      data_type    = VALUE #( typ = 'C' length = is_choice-length )
      value_help   = is_choice-supported
      paired_radio = is_choice-radio
      uppercase    = abap_true ) ).
  ENDMETHOD.

  METHOD normalized.
    rv_text = iv_text.
    SHIFT rv_text LEFT DELETING LEADING space.
  ENDMETHOD.

  METHOD describe.
* TADIR decides whether the object exists, RTTI what it looks like. An object
* RTTI resolves to another kind than the one chosen is unknown for that kind.
    DATA lv_name TYPE tadir-obj_name.
    DATA lv_found TYPE tadir-obj_name.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    lv_name = to_upper( normalized( iv_name ) ).
    IF lv_name IS INITIAL.
      RETURN.
    ENDIF.
    SELECT SINGLE obj_name FROM tadir INTO @lv_found
      WHERE pgmid = 'R3TR' AND object = @is_kind-tadir AND obj_name = @lv_name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = lv_name
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> is_kind-type_kind OR lo_type->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    ro_type = lo_type.
  ENDMETHOD.

  METHOD add_header.
    io_builder->add_text( VALUE #( control = VALUE #( name = |T_{ iv_prefix }_TYPE| position = VALUE #( row = 16 column = 18 width = 120 ) ) text = 'Object type' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = |O_{ iv_prefix }_TYPE| position = VALUE #( row = 12 column = 150 width = 180 ) ) data_type = VALUE #( typ = 'C' length = 20 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = |T_{ iv_prefix }_NAME| position = VALUE #( row = 50 column = 18 width = 120 ) ) text = 'Name' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = |O_{ iv_prefix }_NAME| position = VALUE #( row = 46 column = 150 width = 220 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
  ENDMETHOD.

  METHOD put_header.
    put_value( EXPORTING iv_name = CONV #( |O_{ iv_prefix }_TYPE| )
                         iv_value = is_kind-object_type CHANGING ct_values = ct_values ).
    put_value( EXPORTING iv_name = CONV #( |O_{ iv_prefix }_NAME| )
                         iv_value = to_upper( normalized( iv_name ) ) CHANGING ct_values = ct_values ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~build_screens.
    io_builder->begin_screen( VALUE #( number = screen_chooser title = 'ABAP Dictionary: Initial Screen' height = 380 ) ).
    LOOP AT choices( ) INTO DATA(ls_choice).
      add_choice( io_builder = io_builder
                  is_choice  = ls_choice ).
    ENDLOOP.
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'PB_DISPLAY' position = VALUE #( row = 330 column = 18 width = 170 ) ) text = 'Display' ucomm = 'DISPLAY' ) ).
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'PB_CHANGE' position = VALUE #( row = 330 column = 200 width = 150 ) ) text = 'Change' ucomm = 'CHANGE' ) ).
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'PB_CREATE' position = VALUE #( row = 330 column = 362 width = 178 ) ) text = 'Create' ucomm = 'CREATE' ) ).
    io_builder->end_screen( ).

    io_builder->begin_screen( VALUE #( number = screen_table title = 'Dictionary: Display Table' height = 430 ) ).
    add_header( io_builder = io_builder
                iv_prefix  = 'TAB' ).
    io_builder->begin_table_control( VALUE #( control        = VALUE #( name = 'TC_FIELDS' position = VALUE #( row = 88 column = 18 width = 700 height = 270 ) )
                                              visible_rows   = 8
                                              selection_mode = 'NONE'
                                              with_hscroll   = abap_true
                                              with_vscroll   = abap_true ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_POSITION' title = 'Pos.' data_type = VALUE #( typ = 'N' length = 4 ) width = 55 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_NAME' title = 'Field' data_type = VALUE #( typ = 'C' length = 30 ) width = 120 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_KEY' title = 'Key' data_type = VALUE #( typ = 'C' length = 3 ) width = 50 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_ELEMENT' title = 'Data element' data_type = VALUE #( typ = 'C' length = 30 ) width = 120 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_TYPE' title = 'Data type' data_type = VALUE #( typ = 'C' length = 10 ) width = 90 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_LENGTH' title = 'Length' data_type = VALUE #( typ = 'N' length = 8 ) width = 70 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_DECIMALS' title = 'Decimals' data_type = VALUE #( typ = 'N' length = 8 ) width = 80 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_FIELDS' name = 'FIELD_TEXT' title = 'Description' data_type = VALUE #( typ = 'C' length = 60 ) width = 180 ) ).
    io_builder->end_table_control( ).
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'PB_CONTENTS' position = VALUE #( row = 376 column = 18 width = 120 ) ) text = 'Table Contents' ucomm = 'CONTENTS' ) ).
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'PB_CHANGE_DETAILS' position = VALUE #( row = 376 column = 150 width = 96 ) ) text = 'Change' ucomm = 'CHANGE' ) ).
    io_builder->end_screen( ).

    io_builder->begin_screen( VALUE #( number = screen_data_element title = 'Dictionary: Display Data Element' height = 400 ) ).
    add_header( io_builder = io_builder
                iv_prefix  = 'DTE' ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_DTE_DESC' position = VALUE #( row = 84 column = 18 width = 150 ) ) text = 'Short description' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_DTE_DESC' position = VALUE #( row = 80 column = 190 width = 380 ) ) data_type = VALUE #( typ = 'C' length = 60 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_DTE_DOMAIN' position = VALUE #( row = 118 column = 18 width = 150 ) ) text = 'Domain' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_DTE_DOMAIN' position = VALUE #( row = 114 column = 190 width = 200 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_DTE_TYPE' position = VALUE #( row = 152 column = 18 width = 150 ) ) text = 'Data type' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_DTE_TYPE' position = VALUE #( row = 148 column = 190 width = 200 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_DTE_FIXED' position = VALUE #( row = 190 column = 18 width = 200 ) ) text = 'Fixed values' ) ).
    io_builder->begin_table_control( VALUE #( control        = VALUE #( name = 'TC_DTE_FIXED' position = VALUE #( row = 220 column = 18 width = 480 height = 150 ) )
                                              visible_rows   = 4
                                              selection_mode = 'NONE'
                                              with_hscroll   = abap_false
                                              with_vscroll   = abap_true ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_DTE_FIXED' name = 'FIXED_VALUE' title = 'Fixed value' data_type = VALUE #( typ = 'C' length = 30 ) width = 150 ) ).
    io_builder->add_table_column( VALUE #( table_control = 'TC_DTE_FIXED' name = 'FIXED_TEXT' title = 'Short description' data_type = VALUE #( typ = 'C' length = 60 ) width = 300 ) ).
    io_builder->end_table_control( ).
    io_builder->end_screen( ).

    io_builder->begin_screen( VALUE #( number = screen_table_type title = 'Dictionary: Display Table Type' height = 260 ) ).
    add_header( io_builder = io_builder
                iv_prefix  = 'TTY' ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_TTY_LINE' position = VALUE #( row = 88 column = 18 width = 170 ) ) text = 'Line type' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_TTY_LINE' position = VALUE #( row = 84 column = 210 width = 200 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_TTY_ACCESS' position = VALUE #( row = 122 column = 18 width = 170 ) ) text = 'Access' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_TTY_ACCESS' position = VALUE #( row = 118 column = 210 width = 200 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_TTY_KEY' position = VALUE #( row = 156 column = 18 width = 170 ) ) text = 'Key category' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_TTY_KEY' position = VALUE #( row = 152 column = 210 width = 200 ) ) data_type = VALUE #( typ = 'C' length = 30 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'T_TTY_KEY_FIELDS' position = VALUE #( row = 190 column = 18 width = 170 ) ) text = 'Key fields' ) ).
    io_builder->add_output_field( VALUE #( control = VALUE #( name = 'O_TTY_KEY_FIELDS' position = VALUE #( row = 186 column = 210 width = 340 ) ) data_type = VALUE #( typ = 'C' length = 60 ) ) ).
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD add_flow.
    io_builder->begin_screen( iv_screen ).
    io_builder->begin_pbo( ).
    io_builder->add_module( VALUE #( name = |PBO_{ iv_screen }| ) ).
    io_builder->end_processing( ).
    io_builder->begin_pai( ).
    IF iv_screen = screen_chooser.
      io_builder->begin_chain( ).
      io_builder->add_field( 'P_TABLE' ).
      io_builder->add_field( 'P_DTYPE' ).
      io_builder->add_field( 'R_TABLE' ).
      io_builder->add_field( 'R_DTYPE' ).
    ENDIF.
    io_builder->add_module( VALUE #( name = |PAI_{ iv_screen }| on_input = abap_true ) ).
    IF iv_screen = screen_chooser.
      io_builder->end_chain( ).
    ENDIF.
    io_builder->end_processing( ).
    LOOP AT it_fields INTO DATA(lv_field).
      io_builder->begin_value_request( CONV #( lv_field ) ).
      io_builder->add_module( VALUE #( name = |POV_{ iv_screen }| ) ).
      io_builder->end_processing( ).
      io_builder->begin_help_request( CONV #( lv_field ) ).
      io_builder->add_module( VALUE #( name = |POH_{ iv_screen }| ) ).
      io_builder->end_processing( ).
    ENDLOOP.
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~build_flow_logic.
    add_flow( io_builder = io_builder
              iv_screen  = screen_chooser
              it_fields  = VALUE #( ( `P_TABLE` ) ( `P_DTYPE` ) ) ).
    add_flow( io_builder = io_builder
              iv_screen  = screen_table ).
    add_flow( io_builder = io_builder
              iv_screen  = screen_data_element ).
    add_flow( io_builder = io_builder
              iv_screen  = screen_table_type ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~initialization.
    put_value( EXPORTING iv_name = 'R_TABLE'
                         iv_value = 'X' CHANGING ct_values = ct_values ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_output_module.
    io_session->get_dialog( )->set_status( VALUE #(
      status       = 'SE11'
      active_ucomm = VALUE #( ( 'BACK' ) ( 'DISPLAY' ) ( 'CHANGE' ) ( 'CREATE' ) ( 'CONTENTS' ) ) ) ).
    ct_states[ name = 'PB_CHANGE' ]-enabled = abap_false.
    ct_states[ name = 'PB_CHANGE_DETAILS' ]-enabled = abap_false.
    ct_states[ name = 'PB_CREATE' ]-enabled = abap_false.
    LOOP AT choices( ) INTO DATA(ls_choice) WHERE supported = abap_false.
      LOOP AT ct_states ASSIGNING FIELD-SYMBOL(<ls_state>)
          WHERE name = ls_choice-radio OR name = ls_choice-field.
        <ls_state>-enabled = abap_false.
        <ls_state>-input = abap_false.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_input_module.
    DATA ls_kind TYPE ty_kind.
    DATA lv_field TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lv_name TYPE string.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    IF is_context-ucomm = 'BACK'.
      IF is_context-screen = screen_chooser.
        io_session->get_navigation( )->leave_program( ).
      ELSE.
        io_session->get_dialog( )->set_next_screen( screen_chooser ).
        io_session->get_dialog( )->leave_screen( ).
      ENDIF.
      RETURN.
    ENDIF.
    IF is_context-ucomm = 'CHANGE' OR is_context-ucomm = 'CREATE'.
      io_session->message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_error
        text = 'This display-only deployment does not provide Dictionary changes or creation.' ) ).
      RETURN.
    ENDIF.
    IF is_context-ucomm = 'CONTENTS'.
      IF is_context-screen <> screen_table.
        io_session->message( VALUE #(
          type = zif_gg_session_types_v1=>message_type_error
          text = 'Table contents are only available for tables.' ) ).
        RETURN.
      ENDIF.
      DATA(lv_table) = value_of(
        it_values = ct_values
        iv_name   = 'O_TAB_NAME' ).
      DATA(lo_data) = NEW zcl_gg_system_table_data( ).
      DATA(lt_tables) = lo_data->zif_gg_table_data_service_v1~get_table_names( ).
      IF NOT line_exists( lt_tables[ table_line = lv_table ] ).
        io_session->message( VALUE #(
          type = zif_gg_session_types_v1=>message_type_error
          text = |Table contents for { lv_table } are unavailable in the Data Browser.| ) ).
        RETURN.
      ENDIF.
      io_session->get_navigation( )->call_transaction(
        is_call         = VALUE #( tcode          = 'SE16'
                                   initial_values = VALUE #( ( name = 'P_TABLE' value = lv_table ) )
                                   initial_ucomm  = 'DRILLDOWN' )
        is_continuation = VALUE #( ) ).
      RETURN.
    ENDIF.
    IF is_context-screen = screen_chooser AND is_context-ucomm = 'DISPLAY'.
* The selected radio button decides which name field is read; the first kind
* of that field which knows the name wins. A disabled kind can still arrive
* in a crafted request and is refused.
      LOOP AT choices( ) INTO DATA(ls_choice) WHERE supported = abap_false.
        IF value_of( it_values = ct_values
                     iv_name   = ls_choice-radio ) = 'X'.
          io_session->message( VALUE #(
            type  = zif_gg_session_types_v1=>message_type_error
            text  = 'Dictionary object type is not supported.'
            field = ls_choice-field ) ).
          RETURN.
        ENDIF.
      ENDLOOP.
      lv_field = selected_field( ct_values ).
      lv_name = value_of( it_values = ct_values
                          iv_name   = lv_field ).
      LOOP AT kinds( ) INTO ls_kind WHERE field = lv_field.
        lo_type = describe( is_kind = ls_kind
                            iv_name = lv_name ).
        IF lo_type IS BOUND.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lo_type IS NOT BOUND.
        io_session->message( VALUE #(
          type  = zif_gg_session_types_v1=>message_type_error
          text  = 'Dictionary object is unknown or not permitted.'
          field = lv_field ) ).
        RETURN.
      ENDIF.
      CASE ls_kind-screen.
        WHEN screen_table.
          put_header( EXPORTING iv_prefix = 'TAB'
                                is_kind   = ls_kind
                                iv_name   = lv_name
                      CHANGING  ct_values = ct_values ).
          put_table_detail( EXPORTING io_struct = CAST #( lo_type )
                            CHANGING  ct_values = ct_values ).
        WHEN screen_data_element.
          put_header( EXPORTING iv_prefix = 'DTE'
                                is_kind   = ls_kind
                                iv_name   = lv_name
                      CHANGING  ct_values = ct_values ).
          put_data_element_detail( EXPORTING io_element = CAST #( lo_type )
                                   CHANGING  ct_values  = ct_values ).
        WHEN screen_table_type.
          put_header( EXPORTING iv_prefix = 'TTY'
                                is_kind   = ls_kind
                                iv_name   = lv_name
                      CHANGING  ct_values = ct_values ).
          put_table_type_detail( EXPORTING io_table  = CAST #( lo_type )
                                 CHANGING  ct_values = ct_values ).
      ENDCASE.
      io_session->get_dialog( )->set_next_screen( ls_kind-screen ).
      io_session->get_dialog( )->leave_screen( ).
    ENDIF.
  ENDMETHOD.

  METHOD put_table_detail.
    DATA lt_ddic TYPE ddfields.
    DATA lv_row TYPE i.

* A functional call: the returning parameter has another name on a system
* than in open-abap-core; describe has ruled out non-dictionary structures.
    lt_ddic = io_struct->get_ddic_field_list( ).
    LOOP AT lt_ddic INTO DATA(ls_ddic).
      lv_row = sy-tabix.
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_POSITION'
                          iv_row = lv_row
                          iv_value = |{ CONV i( ls_ddic-position ) }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_NAME'
                          iv_row = lv_row
                          iv_value = |{ ls_ddic-fieldname }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_KEY'
                          iv_row = lv_row
                          iv_value = COND string( WHEN ls_ddic-keyflag = abap_true THEN 'X' ELSE `` ) CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_ELEMENT'
                          iv_row = lv_row
                          iv_value = |{ ls_ddic-rollname }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_TYPE'
                          iv_row = lv_row
                          iv_value = |{ ls_ddic-datatype }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_LENGTH'
                          iv_row = lv_row
                          iv_value = |{ CONV i( ls_ddic-leng ) }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_DECIMALS'
                          iv_row = lv_row
                          iv_value = |{ CONV i( ls_ddic-decimals ) }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_FIELDS'
                          iv_name = 'FIELD_TEXT'
                          iv_row = lv_row
                          iv_value = |{ ls_ddic-fieldtext }| CHANGING ct_values = ct_values ).
    ENDLOOP.
  ENDMETHOD.

  METHOD put_data_element_detail.
    DATA ls_field TYPE dfies.
    DATA lv_row TYPE i.

    io_element->get_ddic_field(
      RECEIVING
        p_flddescr   = ls_field
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    put_value( EXPORTING iv_name = 'O_DTE_DESC'
                         iv_value = |{ ls_field-fieldtext }| CHANGING ct_values = ct_values ).
    put_value( EXPORTING iv_name = 'O_DTE_DOMAIN'
                         iv_value = |{ ls_field-domname }| CHANGING ct_values = ct_values ).
    put_value( EXPORTING iv_name = 'O_DTE_TYPE'
                         iv_value = |{ ls_field-datatype } { CONV i( ls_field-leng ) }| CHANGING ct_values = ct_values ).
    LOOP AT io_element->get_ddic_fixed_values( ) INTO DATA(ls_fixed).
      lv_row = sy-tabix.
      put_cell( EXPORTING iv_container = 'TC_DTE_FIXED'
                          iv_name = 'FIXED_VALUE'
                          iv_row = lv_row
                          iv_value = |{ ls_fixed-low }| CHANGING ct_values = ct_values ).
      put_cell( EXPORTING iv_container = 'TC_DTE_FIXED'
                          iv_name = 'FIXED_TEXT'
                          iv_row = lv_row
                          iv_value = |{ ls_fixed-ddtext }| CHANGING ct_values = ct_values ).
    ENDLOOP.
  ENDMETHOD.

  METHOD put_table_type_detail.
    DATA lv_key_fields TYPE string.
    DATA lv_access TYPE string.
    DATA lv_key TYPE string.

    lv_access = SWITCH #( io_table->table_kind
                  WHEN cl_abap_tabledescr=>tablekind_std THEN `Standard table`
                  WHEN cl_abap_tabledescr=>tablekind_sorted THEN `Sorted table`
                  WHEN cl_abap_tabledescr=>tablekind_hashed THEN `Hashed table`
                  ELSE `Index table` ).
    lv_key = SWITCH #( io_table->key_defkind
               WHEN cl_abap_tabledescr=>keydefkind_default THEN `Standard key`
               WHEN cl_abap_tabledescr=>keydefkind_tableline THEN `Row type`
               WHEN cl_abap_tabledescr=>keydefkind_empty THEN `Empty key`
               ELSE `Key components` ).
    IF io_table->has_unique_key = abap_true.
      lv_key = |{ lv_key }, unique|.
    ELSE.
      lv_key = |{ lv_key }, non-unique|.
    ENDIF.
    put_value( EXPORTING iv_name = 'O_TTY_LINE'
                         iv_value = io_table->get_table_line_type( )->get_relative_name( ) CHANGING ct_values = ct_values ).
    put_value( EXPORTING iv_name = 'O_TTY_ACCESS'
                         iv_value = lv_access CHANGING ct_values = ct_values ).
    put_value( EXPORTING iv_name = 'O_TTY_KEY'
                         iv_value = lv_key CHANGING ct_values = ct_values ).
    LOOP AT io_table->key INTO DATA(ls_key).
      IF lv_key_fields IS INITIAL.
        lv_key_fields = ls_key-name.
      ELSE.
        lv_key_fields = |{ lv_key_fields }; { ls_key-name }|.
      ENDIF.
    ENDLOOP.
    put_value( EXPORTING iv_name = 'O_TTY_KEY_FIELDS'
                         iv_value = lv_key_fields CHANGING ct_values = ct_values ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_on_value_request.
* The names the field can resolve to, from the object directory; what was
* typed into the field narrows them as a prefix, or as a pattern with *.
    DATA lv_pattern TYPE string.
    DATA lt_objects TYPE RANGE OF tadir-object.
    DATA lt_names TYPE STANDARD TABLE OF tadir-obj_name WITH DEFAULT KEY.

    LOOP AT kinds( ) INTO DATA(ls_kind) WHERE field = is_context-field.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_kind-tadir ) TO lt_objects.
    ENDLOOP.
    IF lt_objects IS INITIAL.
      RETURN.
    ENDIF.
    lv_pattern = to_upper( normalized( value_of( it_values = it_values
                                                 iv_name   = is_context-field ) ) ).
    REPLACE ALL OCCURRENCES OF '*' IN lv_pattern WITH '%'.
    IF lv_pattern NA '%'.
      lv_pattern = lv_pattern && '%'.
    ENDIF.
    SELECT DISTINCT obj_name FROM tadir INTO TABLE @lt_names UP TO @max_names ROWS
      WHERE pgmid = 'R3TR' AND object IN @lt_objects AND obj_name LIKE @lv_pattern
      ORDER BY obj_name.
    LOOP AT lt_names INTO DATA(lv_name).
      APPEND VALUE #( name = is_context-field row = sy-tabix value = lv_name ) TO rt_values.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_on_help_request.
    CASE is_context-field.
      WHEN 'P_TABLE'.
        rv_text = 'Name of a database table. F4 lists the tables of the object directory;'
          && ` text already in the field narrows the list as a prefix or a pattern with *.`.
      WHEN 'P_DTYPE'.
        rv_text = 'Name of a data element, a table type or a structure, tried in that order.'
          && ` F4 lists all three; text already in the field narrows the list.`.
    ENDCASE.
  ENDMETHOD.

  METHOD put_value.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_dynpro_types_v1=>ty_value.
    READ TABLE ct_values ASSIGNING <ls_value> WITH KEY container = `` name = iv_name row = 0.
    IF sy-subrc <> 0.
      INSERT VALUE #( name = iv_name value = iv_value ) INTO TABLE ct_values.
    ELSE.
      <ls_value>-value = iv_value.
    ENDIF.
  ENDMETHOD.

  METHOD value_of.
    READ TABLE it_values INTO DATA(ls_value) WITH KEY container = `` name = iv_name row = 0.
    IF sy-subrc = 0.
      rv_value = ls_value-value.
    ENDIF.
  ENDMETHOD.

  METHOD put_cell.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_dynpro_types_v1=>ty_value.
    READ TABLE ct_values ASSIGNING <ls_value> WITH KEY container = iv_container name = iv_name row = iv_row.
    IF sy-subrc <> 0.
      INSERT VALUE #( container = iv_container name = iv_name row = iv_row value = iv_value ) INTO TABLE ct_values.
    ELSE.
      <ls_value>-value = iv_value.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

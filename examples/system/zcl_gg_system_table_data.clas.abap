CLASS zcl_gg_system_table_data DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Bounded read-only data access. A criterion addresses a field by Dictionary
* position, so no SQL fragment, field name, sort or filter expression can be
* supplied by a browser. Every value is compared and formatted here, and the
* hard row maximum is applied before any row reaches a renderer.

  PUBLIC SECTION.
    INTERFACES zif_gg_table_data_service_v1.

    CONSTANTS max_rows TYPE i VALUE 100.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_criteria_error,
             text     TYPE string,
             position TYPE i,
             input    TYPE string,
           END OF ty_criteria_error.
    METHODS criteria_error
      IMPORTING
        is_criteria     TYPE zif_gg_system_types_v1=>ty_table_criteria
        it_fields       TYPE zif_gg_system_types_v1=>ty_ddic_fields
      RETURNING
        VALUE(rs_error) TYPE ty_criteria_error.
    METHODS bound_error
      IMPORTING
        is_field        TYPE zif_gg_system_types_v1=>ty_ddic_field
        iv_value        TYPE string
      RETURNING
        VALUE(rv_error) TYPE string.
    METHODS date_key
      IMPORTING
        iv_value       TYPE string
      RETURNING
        VALUE(rv_date) TYPE string.
    METHODS compare
      IMPORTING
        iv_type         TYPE string
        iv_left         TYPE string
        iv_right        TYPE string
      RETURNING
        VALUE(rv_order) TYPE i.
    METHODS fixed_values
      IMPORTING
        iv_data_element  TYPE string
      RETURNING
        VALUE(rt_values) TYPE zif_gg_system_types_v1=>ty_ddic_fixed_values.
    METHODS internal_values
      IMPORTING
        is_row           TYPE zsflight
      RETURNING
        VALUE(rt_values) TYPE string_table.
    METHODS display_value
      IMPORTING
        is_field       TYPE zif_gg_system_types_v1=>ty_ddic_field
        iv_internal    TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.
    METHODS matches
      IMPORTING
        is_criterion    TYPE zif_gg_system_types_v1=>ty_table_criterion
        iv_type         TYPE string
        iv_value        TYPE string
      RETURNING
        VALUE(rv_match) TYPE abap_bool.
    METHODS normalized
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.
    METHODS output_fields
      IMPORTING
        is_criteria      TYPE zif_gg_system_types_v1=>ty_table_criteria
        it_fields        TYPE zif_gg_system_types_v1=>ty_ddic_fields
      RETURNING
        VALUE(rt_fields) TYPE zif_gg_system_types_v1=>ty_ddic_fields.

ENDCLASS.

CLASS zcl_gg_system_table_data IMPLEMENTATION.

  METHOD zif_gg_table_data_service_v1~get_capabilities.
    rs_capabilities = VALUE #(
      display_only = abap_true
      can_change   = abap_false
      can_create   = abap_false
      can_save     = abap_false
      can_activate = abap_false
      can_release  = abap_false
      can_export   = abap_false
      can_debug    = abap_false
      explanation  = 'Read-only Data Browser: table mutation and arbitrary SQL are unavailable.' ).
  ENDMETHOD.

  METHOD zif_gg_table_data_service_v1~get_table_names.
    rt_names = VALUE string_table( ( `ZSFLIGHT` ) ).
  ENDMETHOD.

  METHOD fixed_values.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.

    IF iv_data_element IS INITIAL.
      RETURN.
    ENDIF.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = iv_data_element
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_elem OR lo_type->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    lo_element ?= lo_type.
    LOOP AT lo_element->get_ddic_fixed_values( ) INTO DATA(ls_fixed).
      APPEND VALUE #( value = ls_fixed-low description = ls_fixed-ddtext ) TO rt_values.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_table_data_service_v1~get_fields.
* The fields are the ones RTTS describes for the table; a field typed with a
* data element also carries the fixed values of that element's domain.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lt_ddic TYPE ddfields.
    DATA ls_field TYPE zif_gg_system_types_v1=>ty_ddic_field.
    DATA lt_names TYPE string_table.
    DATA lv_table_name TYPE string.

    lv_table_name = normalized( iv_table_name ).
    lt_names = zif_gg_table_data_service_v1~get_table_names( ).
    IF NOT line_exists( lt_names[ table_line = lv_table_name ] ).
      RETURN.
    ENDIF.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = lv_table_name
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.
    lo_struct ?= lo_type.
* A functional call: the returning parameter has another name on a system
* than in open-abap-core. A structure outside the dictionary is ruled out
* before the call instead of through its exceptions.
    IF lo_struct->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    lt_ddic = lo_struct->get_ddic_field_list( ).
    IF lt_ddic IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT lt_ddic INTO DATA(ls_ddic).
      ls_field = VALUE #(
        position     = ls_ddic-position
        name         = ls_ddic-fieldname
        key_flag     = xsdbool( ls_ddic-keyflag = abap_true )
        data_element = ls_ddic-rollname
        data_type    = ls_ddic-datatype
        int_type     = ls_ddic-inttype
        length       = ls_ddic-leng
        decimals     = ls_ddic-decimals
        description  = ls_ddic-fieldtext ).
      ls_field-fixed_values = fixed_values( ls_field-data_element ).
      APPEND ls_field TO rt_fields.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_table_data_service_v1~validate.
    rv_error = criteria_error( is_criteria = is_criteria
                               it_fields   = zif_gg_table_data_service_v1~get_fields( is_criteria-table_name ) )-text.
  ENDMETHOD.

  METHOD criteria_error.
    IF it_fields IS INITIAL.
      rs_error-text = 'Table is unknown or not permitted by the data-access policy.'.
      RETURN.
    ENDIF.
    IF is_criteria-max_rows <= 0.
      rs_error = VALUE #( text = 'Maximum hits must be greater than zero.' input = 'MAX' ).
      RETURN.
    ENDIF.
    LOOP AT is_criteria-rows INTO DATA(ls_criterion).
      READ TABLE it_fields INTO DATA(ls_field)
        WITH KEY position = ls_criterion-position.
      IF sy-subrc <> 0.
        rs_error-text = 'A selection criterion does not address a field of this table.'.
        RETURN.
      ENDIF.
      IF ls_criterion-operator <> zif_gg_system_types_v1=>operator_eq
          AND ls_criterion-operator <> zif_gg_system_types_v1=>operator_bt
          AND ls_criterion-operator <> zif_gg_system_types_v1=>operator_ne
          AND ls_criterion-operator <> zif_gg_system_types_v1=>operator_nb.
        rs_error = VALUE #( text = |Operator for { ls_field-name } is not a supported comparison.| position = ls_field-position input = 'OP' ).
        RETURN.
      ENDIF.
      IF ls_criterion-low IS INITIAL AND ls_criterion-high IS NOT INITIAL.
        rs_error = VALUE #( text = |Enter a low value for { ls_field-name } before an upper limit.| position = ls_field-position input = 'LOW' ).
        RETURN.
      ENDIF.
      IF ls_criterion-low IS INITIAL.
        CONTINUE.
      ENDIF.
      DATA(lv_error) = bound_error(
        is_field = ls_field
        iv_value = ls_criterion-low ).
      IF lv_error IS NOT INITIAL.
        rs_error = VALUE #( text = lv_error position = ls_field-position input = 'LOW' ).
        RETURN.
      ENDIF.
      IF ls_criterion-high IS NOT INITIAL.
        lv_error = bound_error( is_field = ls_field
                                iv_value = ls_criterion-high ).
      ENDIF.
      IF lv_error IS INITIAL
          AND ( ls_criterion-operator = zif_gg_system_types_v1=>operator_bt OR ls_criterion-operator = zif_gg_system_types_v1=>operator_nb ).
        IF ls_criterion-high IS INITIAL.
          lv_error = |A range on { ls_field-name } needs both a low and a high value.|.
        ELSEIF compare( iv_type  = ls_field-int_type
                        iv_left  = ls_criterion-low
                        iv_right = ls_criterion-high ) > 0.
          lv_error = |The high value for { ls_field-name } must be at least the low value.|.
        ENDIF.
      ENDIF.
      IF lv_error IS NOT INITIAL.
        rs_error = VALUE #( text = lv_error position = ls_field-position input = 'HIGH' ).
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD bound_error.
    DATA lv_integer TYPE string.
    DATA lv_fraction TYPE string.

    CASE is_field-int_type.
      WHEN 'D'.
        IF date_key( iv_value ) IS INITIAL.
          rv_error = |Enter a valid date for { is_field-name } in DD.MM.YYYY, YYYY-MM-DD, or YYYYMMDD format.|.
        ENDIF.
        RETURN.
      WHEN 'P'.
        FIND FIRST OCCURRENCE OF REGEX '^[+-]?[0-9]+([.][0-9]+)?$' IN iv_value.
        IF sy-subrc <> 0.
          rv_error = |Enter a decimal number for { is_field-name } using a period as the decimal separator.|.
          RETURN.
        ENDIF.
        SPLIT iv_value AT '.' INTO lv_integer lv_fraction.
        SHIFT lv_integer LEFT DELETING LEADING '+-0'.
        IF strlen( lv_fraction ) > is_field-decimals
            OR strlen( lv_integer ) > is_field-length - is_field-decimals.
          rv_error = |{ is_field-name } allows { is_field-length - is_field-decimals } integer digits and { is_field-decimals } decimal places.|.
        ENDIF.
        RETURN.
      WHEN 'N'.
        IF iv_value CN '0123456789'.
          rv_error = |{ is_field-name } is a { is_field-data_type } field and only accepts digits.|.
          RETURN.
        ENDIF.
    ENDCASE.
    IF strlen( iv_value ) > is_field-length.
      rv_error = |A value for { is_field-name } is longer than { is_field-length } characters.|.
    ENDIF.
  ENDMETHOD.

  METHOD date_key.
    DATA lv_display TYPE c LENGTH 10.
    DATA lv_date TYPE c LENGTH 8.

    FIND FIRST OCCURRENCE OF REGEX '^([0-9]{8}|[0-9]{4}-[0-9]{2}-[0-9]{2}|[0-9]{2}[.][0-9]{2}[.][0-9]{4})$' IN iv_value.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF iv_value CS '.'.
      lv_display = iv_value.
      rv_date = |{ lv_display+6(4) }{ lv_display+3(2) }{ lv_display(2) }|.
    ELSE.
      rv_date = replace( val  = iv_value
                         sub  = '-'
                         with = ''
                         occ  = 0 ).
    ENDIF.
    IF rv_date = '00000000'.
      RETURN.
    ENDIF.
    lv_date = rv_date.
    DATA(lv_year) = CONV i( lv_date(4) ).
    DATA(lv_month) = CONV i( lv_date+4(2) ).
    DATA(lv_day) = CONV i( lv_date+6(2) ).
    DATA(lv_days) = 31.
    CASE lv_month.
      WHEN 4 OR 6 OR 9 OR 11.
        lv_days = 30.
      WHEN 2.
        lv_days = 28.
        IF lv_year MOD 400 = 0 OR ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ).
          lv_days = 29.
        ENDIF.
    ENDCASE.
    IF lv_year = 0 OR lv_month < 1 OR lv_month > 12 OR lv_day < 1 OR lv_day > lv_days.
      CLEAR rv_date.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_table_data_service_v1~read.
    DATA lt_rows TYPE STANDARD TABLE OF zsflight WITH DEFAULT KEY.
    DATA lt_fields TYPE zif_gg_system_types_v1=>ty_ddic_fields.
    DATA lt_internal TYPE string_table.
    DATA lv_limit TYPE i.
    DATA lv_row TYPE i.
    DATA lv_selected TYPE abap_bool.

    rs_result-table_name = normalized( is_criteria-table_name ).
    lt_fields = zif_gg_table_data_service_v1~get_fields( rs_result-table_name ).
    DATA(ls_error) = criteria_error(
      is_criteria = is_criteria
      it_fields   = lt_fields ).
    IF ls_error-text IS NOT INITIAL.
      rs_result-error = ls_error-text.
      rs_result-error_position = ls_error-position.
      rs_result-error_input = ls_error-input.
      RETURN.
    ENDIF.
    rs_result-fields = output_fields( is_criteria = is_criteria
                                      it_fields   = lt_fields ).
    lv_limit = is_criteria-max_rows.
    IF lv_limit <= 0 OR lv_limit > max_rows.
      lv_limit = max_rows.
    ENDIF.

    SELECT * FROM zsflight
      INTO TABLE @lt_rows
      ORDER BY carrid, connid, fldate.

    LOOP AT lt_rows INTO DATA(ls_row).
      lt_internal = internal_values( ls_row ).
      lv_selected = abap_true.
      LOOP AT is_criteria-rows INTO DATA(ls_criterion) WHERE low IS NOT INITIAL.
        READ TABLE lt_internal INTO DATA(lv_internal) INDEX ls_criterion-position.
        IF sy-subrc <> 0.
          lv_selected = abap_false.
          EXIT.
        ENDIF.
        IF matches( is_criterion = ls_criterion
                    iv_type      = lt_fields[ position = ls_criterion-position ]-int_type
                    iv_value     = lv_internal ) = abap_false.
          lv_selected = abap_false.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_selected = abap_false.
        CONTINUE.
      ENDIF.
      rs_result-total_rows = rs_result-total_rows + 1.
      IF rs_result-returned_rows >= lv_limit.
        rs_result-truncated = abap_true.
        CONTINUE.
      ENDIF.
      rs_result-returned_rows = rs_result-returned_rows + 1.
      lv_row = rs_result-returned_rows.
      LOOP AT rs_result-fields INTO DATA(ls_field).
        READ TABLE lt_internal INTO lv_internal INDEX ls_field-position.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        APPEND VALUE #( row      = lv_row
                        position = ls_field-position
                        value    = display_value( is_field    = ls_field
                                                  iv_internal = lv_internal ) ) TO rs_result-cells.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD output_fields.
    DATA lv_chosen TYPE abap_bool.

    LOOP AT is_criteria-rows INTO DATA(ls_criterion) WHERE output = abap_true.
      lv_chosen = abap_true.
      READ TABLE it_fields INTO DATA(ls_field)
        WITH KEY position = ls_criterion-position.
      IF sy-subrc = 0.
        APPEND ls_field TO rt_fields.
      ENDIF.
    ENDLOOP.
    IF lv_chosen = abap_false.
      rt_fields = it_fields.
    ENDIF.
    SORT rt_fields BY position.
  ENDMETHOD.

  METHOD internal_values.
    rt_values = VALUE string_table(
      ( CONV string( is_row-carrid ) )
      ( CONV string( is_row-connid ) )
      ( CONV string( is_row-fldate ) )
      ( |{ is_row-price SIGN = LEFT NUMBER = RAW }| )
      ( CONV string( is_row-currency ) )
      ( CONV string( is_row-planetype ) )
      ( CONV string( is_row-cityfrom ) )
      ( CONV string( is_row-cityto ) ) ).
  ENDMETHOD.

  METHOD display_value.
    DATA lv_amount TYPE p LENGTH 8 DECIMALS 2.
    DATA lv_date TYPE c LENGTH 8.

    CASE is_field-int_type.
      WHEN 'D'.
        IF strlen( iv_internal ) = 8.
          lv_date = iv_internal.
          rv_text = |{ lv_date(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }|.
        ELSE.
          rv_text = iv_internal.
        ENDIF.
      WHEN 'P'.
        lv_amount = iv_internal.
        rv_text = |{ lv_amount DECIMALS = 2 }|.
      WHEN OTHERS.
        rv_text = iv_internal.
    ENDCASE.
  ENDMETHOD.

  METHOD matches.
    DATA(lv_low) = compare( iv_type  = iv_type
                            iv_left  = iv_value
                            iv_right = is_criterion-low ).
    CASE is_criterion-operator.
      WHEN zif_gg_system_types_v1=>operator_eq.
        rv_match = xsdbool( lv_low = 0 ).
      WHEN zif_gg_system_types_v1=>operator_ne.
        rv_match = xsdbool( lv_low <> 0 ).
      WHEN OTHERS.
        DATA(lv_high) = compare( iv_type  = iv_type
                                 iv_left  = iv_value
                                 iv_right = is_criterion-high ).
        rv_match = xsdbool( lv_low >= 0 AND lv_high <= 0 ).
        IF is_criterion-operator = zif_gg_system_types_v1=>operator_nb.
          rv_match = xsdbool( rv_match = abap_false ).
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD compare.
    IF iv_type = 'N' OR iv_type = 'P'.
      DATA(lv_left_number) = CONV decfloat34( iv_left ).
      DATA(lv_right_number) = CONV decfloat34( iv_right ).
      rv_order = COND #( WHEN lv_left_number < lv_right_number THEN -1
                         WHEN lv_left_number > lv_right_number THEN 1 ELSE 0 ).
      RETURN.
    ENDIF.
    DATA(lv_left) = COND string( WHEN iv_type = 'D' THEN date_key( iv_left ) ELSE iv_left ).
    DATA(lv_right) = COND string( WHEN iv_type = 'D' THEN date_key( iv_right ) ELSE iv_right ).
    rv_order = COND #( WHEN lv_left < lv_right THEN -1 WHEN lv_left > lv_right THEN 1 ELSE 0 ).
  ENDMETHOD.

  METHOD normalized.
    rv_text = iv_text.
    SHIFT rv_text LEFT DELETING LEADING space.
    rv_text = to_upper( rv_text ).
  ENDMETHOD.

ENDCLASS.

CLASS cl_salv_column DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table cl_salv_tree cl_salv_hierseq_table.
  PUBLIC SECTION.
    METHODS set_technical IMPORTING value TYPE abap_bool DEFAULT abap_true.
    METHODS set_short_text IMPORTING value TYPE clike.
    METHODS set_medium_text IMPORTING value TYPE clike.
    METHODS set_long_text IMPORTING value TYPE clike.
    METHODS set_fixed_header_text IMPORTING VALUE(value) TYPE lvc_ddict.
    METHODS set_output_length IMPORTING value TYPE any.
    METHODS get_output_length RETURNING VALUE(value) TYPE i.
    METHODS set_sign IMPORTING value TYPE abap_bool DEFAULT abap_true.
    METHODS set_optimized IMPORTING value TYPE abap_bool DEFAULT abap_true.
    METHODS set_alignment IMPORTING value TYPE any OPTIONAL.
    METHODS set_visible IMPORTING value TYPE abap_bool.
    METHODS set_zero IMPORTING value TYPE abap_bool DEFAULT abap_true.

    METHODS set_decimals
      IMPORTING
        value TYPE lvc_decmls.

    METHODS set_round
      IMPORTING
        value TYPE any.

    METHODS set_lowercase
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_leading_zero
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS constructor
      IMPORTING
        columnname TYPE lvc_fname.

    METHODS get_columnname
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS is_technical
      RETURNING
        VALUE(value) TYPE abap_bool.
    METHODS is_visible
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS get_short_text
      RETURNING
        VALUE(value) TYPE string.

    METHODS get_medium_text
      RETURNING
        VALUE(value) TYPE string.

    METHODS get_long_text
      RETURNING
        VALUE(value) TYPE string.

    METHODS get_currency_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS get_quantity_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS get_tooltip
      RETURNING
        VALUE(value) TYPE lvc_tip.

    METHODS set_currency_column
      IMPORTING
        value TYPE any
      RAISING
        cx_salv_not_found
        cx_salv_data_error.

    METHODS set_tooltip
      IMPORTING
        value TYPE lvc_tip.

    METHODS set_quantity
      IMPORTING
        value TYPE any.

    METHODS set_quantity_column
      IMPORTING
        value TYPE any
      RAISING
        cx_salv_not_found
        cx_salv_data_error.

    METHODS set_currency
      IMPORTING
        value TYPE clike.

    METHODS get_ddic_datatype
      RETURNING
        VALUE(value) TYPE char4.

    METHODS get_ddic_inttype
      RETURNING
        VALUE(value) TYPE char1.

    METHODS get_ddic_domain
      RETURNING
        VALUE(value) TYPE char30.

    METHODS set_edit_mask
      IMPORTING
        value TYPE any.

    METHODS set_ddic_reference
      IMPORTING
        value TYPE salv_s_ddic_reference.

    METHODS get_ddic_reference
      RETURNING
        VALUE(value) TYPE salv_s_ddic_reference.


    METHODS get_alignment
      RETURNING
        VALUE(value) TYPE i.

    METHODS get_currency
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-currency.

    METHODS get_quantity
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-quantity.

    METHODS get_decimals
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-decimals_o.

    METHODS get_round
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-round.

    METHODS get_edit_mask
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-edit_mask.

    METHODS has_leading_zero
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS has_sign
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_zero
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_lowercase
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_optimized
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS get_decimals_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_decimals_column
      IMPORTING
        value TYPE any
      RAISING
        cx_salv_not_found
        cx_salv_data_error.

    METHODS get_round_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_round_column
      IMPORTING
        value TYPE any
      RAISING
        cx_salv_not_found
        cx_salv_data_error.

    METHODS has_leading_spaces
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_leading_spaces
      IMPORTING
        value TYPE abap_bool DEFAULT abap_false.

    METHODS get_row
      RETURNING
        VALUE(value) TYPE i.

    METHODS set_row
      IMPORTING
        value TYPE i.

    METHODS get_ddic_decimals
      RETURNING
        VALUE(value) TYPE i.

    METHODS get_ddic_intlen
      RETURNING
        VALUE(value) TYPE i.

    METHODS get_ddic_outputlen
      RETURNING
        VALUE(value) TYPE i.

    METHODS get_ddic_rollname
      RETURNING
        VALUE(value) TYPE char30.

    METHODS get_f1_rollname
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-dd_roll.

    METHODS set_f1_rollname
      IMPORTING
        value TYPE lvc_s_fcat-dd_roll.

    METHODS get_decfloat_style
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-decfloat_style.

    METHODS set_decfloat_style
      IMPORTING
        value TYPE lvc_s_fcat-decfloat_style.

  PROTECTED SECTION.
* The output attributes of the column in the field catalog of the grid.
    METHODS format_fieldcat
      CHANGING
        cs_fieldcat TYPE lvc_s_fcat.

    METHODS fill_by_dfies
      IMPORTING
        is_dfies TYPE dfies.

    METHODS header_text
      RETURNING
        VALUE(result) TYPE string.

    DATA mv_dfies_known TYPE abap_bool.
    DATA mv_currency TYPE string.
    DATA mv_quantity TYPE string.
    DATA mv_decimals_column TYPE lvc_fname.
    DATA mv_round_column TYPE lvc_fname.
    DATA mv_leading_spaces TYPE abap_bool.
    DATA mv_row TYPE i VALUE 1.
    DATA mv_columnname TYPE lvc_fname.
    DATA mv_short_text TYPE string.
    DATA mv_medium_text TYPE string.
    DATA mv_long_text TYPE string.
    DATA mv_fixed_header_text TYPE lvc_ddict.
    DATA mv_tooltip TYPE lvc_tip.
    DATA mv_output_length TYPE i.
    DATA mv_currency_column TYPE lvc_fname.
    DATA mv_quantity_column TYPE lvc_fname.
    DATA mv_technical TYPE abap_bool.
    DATA mv_optimized TYPE abap_bool.
    DATA mv_visible TYPE abap_bool.
    DATA mv_zero TYPE abap_bool.
    DATA mv_sign TYPE abap_bool.
    DATA mv_alignment TYPE i.
    DATA mv_edit_mask TYPE string.
    DATA mv_ddic_datatype TYPE char4.
    DATA mv_ddic_inttype TYPE char1.
    DATA mv_ddic_domain TYPE char30.
    DATA ms_ddic_reference TYPE salv_s_ddic_reference.
    DATA mv_decimals TYPE string.
    DATA mv_round TYPE i.
    DATA mv_lowercase TYPE abap_bool.
    DATA mv_leading_zero TYPE abap_bool.
    DATA mv_ddic_decimals TYPE i.
    DATA mv_ddic_intlen TYPE i.
    DATA mv_ddic_outputlen TYPE i.
    DATA mv_ddic_rollname TYPE char30.
    DATA mv_f1_rollname TYPE lvc_s_fcat-dd_roll.
    DATA mv_decfloat_style TYPE lvc_s_fcat-decfloat_style.
ENDCLASS.

CLASS cl_salv_column IMPLEMENTATION.
  METHOD format_fieldcat.
    cs_fieldcat-outputlen = mv_output_length.
    cs_fieldcat-tooltip = mv_tooltip.
    cs_fieldcat-cfieldname = mv_currency_column.
    cs_fieldcat-qfieldname = mv_quantity_column.
    cs_fieldcat-currency = mv_currency.
    cs_fieldcat-quantity = mv_quantity.
    cs_fieldcat-edit_mask = mv_edit_mask.
    cs_fieldcat-decimals_o = mv_decimals.
    cs_fieldcat-round = mv_round.
    cs_fieldcat-decmlfield = mv_decimals_column.
    cs_fieldcat-roundfield = mv_round_column.
    cs_fieldcat-lowercase = mv_lowercase.
    cs_fieldcat-decfloat_style = mv_decfloat_style.
    cs_fieldcat-ref_table = ms_ddic_reference-table.
    cs_fieldcat-ref_field = ms_ddic_reference-field.
    cs_fieldcat-lzero = mv_leading_zero.
    cs_fieldcat-col_opt = mv_optimized.
    cs_fieldcat-row_pos = mv_row.
    cs_fieldcat-dd_roll = mv_f1_rollname.
    cs_fieldcat-no_zero = xsdbool( mv_zero = abap_false ).
    cs_fieldcat-no_sign = xsdbool( mv_sign = abap_false ).
    cs_fieldcat-just = SWITCH #( mv_alignment
      WHEN if_salv_c_alignment=>left THEN 'L'
      WHEN if_salv_c_alignment=>right THEN 'R'
      WHEN if_salv_c_alignment=>centered THEN 'C' ).
  ENDMETHOD.

  METHOD fill_by_dfies.
* What the dictionary knows about the field; its labels are the texts of the
* column until the program sets others.
    IF mv_dfies_known = abap_true.
      RETURN.
    ENDIF.
    mv_dfies_known = abap_true.
    mv_ddic_inttype = is_dfies-inttype.
    mv_ddic_datatype = is_dfies-datatype.
    mv_ddic_domain = is_dfies-domname.
    mv_ddic_rollname = is_dfies-rollname.
    mv_ddic_decimals = is_dfies-decimals.
    mv_ddic_intlen = is_dfies-intlen.
    mv_ddic_outputlen = is_dfies-outputlen.
    IF mv_short_text IS INITIAL.
      mv_short_text = is_dfies-scrtext_s.
    ENDIF.
    IF mv_medium_text IS INITIAL.
      mv_medium_text = is_dfies-scrtext_m.
    ENDIF.
    IF mv_long_text IS INITIAL.
      mv_long_text = is_dfies-scrtext_l.
    ENDIF.
    IF mv_f1_rollname IS INITIAL.
      mv_f1_rollname = is_dfies-rollname.
    ENDIF.
  ENDMETHOD.

  METHOD header_text.
* The program can fix one of the three texts; otherwise the longest one wins.
    result = SWITCH #( mv_fixed_header_text
      WHEN 'S' THEN mv_short_text
      WHEN 'M' THEN mv_medium_text
      WHEN 'L' THEN mv_long_text ).
    IF result IS INITIAL.
      result = COND #( WHEN mv_long_text IS NOT INITIAL THEN mv_long_text
                       WHEN mv_medium_text IS NOT INITIAL THEN mv_medium_text
                       ELSE mv_short_text ).
    ENDIF.
  ENDMETHOD.

  METHOD get_alignment.
    value = mv_alignment.
  ENDMETHOD.

  METHOD get_currency.
    value = mv_currency.
  ENDMETHOD.

  METHOD get_quantity.
    value = mv_quantity.
  ENDMETHOD.

  METHOD get_decimals.
    value = mv_decimals.
  ENDMETHOD.

  METHOD get_round.
    value = mv_round.
  ENDMETHOD.

  METHOD get_edit_mask.
    value = mv_edit_mask.
  ENDMETHOD.

  METHOD has_leading_zero.
    value = mv_leading_zero.
  ENDMETHOD.

  METHOD has_sign.
    value = mv_sign.
  ENDMETHOD.

  METHOD is_zero.
    value = mv_zero.
  ENDMETHOD.

  METHOD is_lowercase.
    value = mv_lowercase.
  ENDMETHOD.

  METHOD is_optimized.
    value = mv_optimized.
  ENDMETHOD.

  METHOD get_decimals_column.
    value = mv_decimals_column.
  ENDMETHOD.

  METHOD set_decimals_column.
    mv_decimals_column = value.
  ENDMETHOD.

  METHOD get_round_column.
    value = mv_round_column.
  ENDMETHOD.

  METHOD set_round_column.
    mv_round_column = value.
  ENDMETHOD.

  METHOD has_leading_spaces.
    value = mv_leading_spaces.
  ENDMETHOD.

  METHOD set_leading_spaces.
    mv_leading_spaces = value.
  ENDMETHOD.

  METHOD get_row.
    value = mv_row.
  ENDMETHOD.

  METHOD set_row.
    mv_row = value.
  ENDMETHOD.

  METHOD set_edit_mask.
    mv_edit_mask = value.
  ENDMETHOD.

  METHOD set_ddic_reference.
    ms_ddic_reference = value.
  ENDMETHOD.

  METHOD get_ddic_reference.
    value = ms_ddic_reference.
  ENDMETHOD.

  METHOD get_ddic_domain.
    value = mv_ddic_domain.
  ENDMETHOD.

  METHOD get_ddic_inttype.
    value = mv_ddic_inttype.
  ENDMETHOD.

  METHOD get_ddic_datatype.
    value = mv_ddic_datatype.
  ENDMETHOD.

  METHOD get_columnname.
    value = mv_columnname.
  ENDMETHOD.

  METHOD is_technical.
    value = mv_technical.
  ENDMETHOD.

  METHOD is_visible.
    value = mv_visible.
  ENDMETHOD.

  METHOD constructor.
    mv_columnname = columnname.
    mv_visible = abap_true.
    mv_zero = abap_true.
    mv_sign = abap_true.
  ENDMETHOD.

  METHOD get_short_text.
    value = mv_short_text.
  ENDMETHOD.

  METHOD get_medium_text.
    value = mv_medium_text.
  ENDMETHOD.

  METHOD get_long_text.
    value = mv_long_text.
  ENDMETHOD.

  METHOD get_currency_column.
    value = mv_currency_column.
  ENDMETHOD.

  METHOD get_quantity_column.
    value = mv_quantity_column.
  ENDMETHOD.

  METHOD get_tooltip.
    value = mv_tooltip.
  ENDMETHOD.

  METHOD set_currency.
    mv_currency = value.
  ENDMETHOD.

  METHOD set_quantity_column.
    mv_quantity_column = value.
  ENDMETHOD.

  METHOD set_quantity.
    mv_quantity = value.
  ENDMETHOD.

  METHOD set_tooltip.
    mv_tooltip = value.
  ENDMETHOD.

  METHOD set_currency_column.
    mv_currency_column = value.
  ENDMETHOD.

  METHOD set_zero.
    mv_zero = value.
  ENDMETHOD.

  METHOD set_visible.
    mv_visible = value.
  ENDMETHOD.

  METHOD set_alignment.
    mv_alignment = value.
  ENDMETHOD.

  METHOD set_optimized.
    mv_optimized = value.
  ENDMETHOD.

  METHOD set_technical.
    mv_technical = value.
  ENDMETHOD.

  METHOD set_short_text.
    mv_short_text = value.
  ENDMETHOD.

  METHOD set_medium_text.
    mv_medium_text = value.
  ENDMETHOD.

  METHOD set_long_text.
    mv_long_text = value.
  ENDMETHOD.

  METHOD set_output_length.
    mv_output_length = value.
  ENDMETHOD.

  METHOD get_output_length.
    value = mv_output_length.
  ENDMETHOD.

  METHOD set_sign.
    mv_sign = value.
  ENDMETHOD.

  METHOD set_decimals.
    mv_decimals = condense( |{ value }| ).
  ENDMETHOD.

  METHOD set_round.
    mv_round = value.
  ENDMETHOD.

  METHOD set_lowercase.
    mv_lowercase = value.
  ENDMETHOD.

  METHOD set_leading_zero.
    mv_leading_zero = value.
  ENDMETHOD.

  METHOD set_fixed_header_text.
    mv_fixed_header_text = value.
  ENDMETHOD.

  METHOD get_ddic_decimals.
    value = mv_ddic_decimals.
  ENDMETHOD.

  METHOD get_ddic_intlen.
    value = mv_ddic_intlen.
  ENDMETHOD.

  METHOD get_ddic_outputlen.
    value = mv_ddic_outputlen.
  ENDMETHOD.

  METHOD get_ddic_rollname.
    value = mv_ddic_rollname.
  ENDMETHOD.

  METHOD get_f1_rollname.
    value = mv_f1_rollname.
  ENDMETHOD.

  METHOD set_f1_rollname.
    mv_f1_rollname = value.
  ENDMETHOD.

  METHOD get_decfloat_style.
    value = mv_decfloat_style.
  ENDMETHOD.

  METHOD set_decfloat_style.
    mv_decfloat_style = value.
  ENDMETHOD.

ENDCLASS.

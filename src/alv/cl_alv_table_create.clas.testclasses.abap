CLASS ltcl_alv_table_create DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS builds_the_line_type FOR TESTING.
    METHODS adds_a_style_table FOR TESTING.
    METHODS holds_values FOR TESTING.

    METHODS components
      IMPORTING
        it_fieldcatalog TYPE lvc_t_fcat
        iv_style        TYPE char1 OPTIONAL
      RETURNING
        VALUE(result)   TYPE string.
ENDCLASS.

CLASS ltcl_alv_table_create IMPLEMENTATION.
  METHOD components.
    DATA lr_table TYPE REF TO data.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lo_line TYPE REF TO cl_abap_structdescr.
    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        i_style_table   = iv_style
        it_fieldcatalog = it_fieldcatalog
      IMPORTING
        ep_table        = lr_table ).
    lo_table ?= cl_abap_typedescr=>describe_by_data_ref( lr_table ).
    lo_line ?= lo_table->get_table_line_type( ).
    LOOP AT lo_line->components INTO DATA(ls_component).
      result = |{ result }{ ls_component-name }:{ ls_component-type_kind } |.
    ENDLOOP.
    result = condense( result ).
  ENDMETHOD.

  METHOD builds_the_line_type.
    cl_abap_unit_assert=>assert_equals(
      act = components( VALUE #( ( fieldname = 'CARRIER' intlen = 3 )
                                 ( fieldname = 'SEATS' inttype = 'I' )
                                 ( fieldname = 'PRICE' datatype = 'CURR' intlen = 8 decimals = 2 )
                                 ( fieldname = 'FLDATE' datatype = 'DATS' )
                                 ( fieldname = 'CARRIER' ) ) )
      exp = 'CARRIER:C SEATS:I PRICE:P FLDATE:D' ).
  ENDMETHOD.

  METHOD adds_a_style_table.
    cl_abap_unit_assert=>assert_equals(
      act = components( it_fieldcatalog = VALUE #( ( fieldname = 'CARRIER' ) )
                        iv_style        = 'X' )
      exp = 'CARRIER:C STYLE:h' ).
  ENDMETHOD.

  METHOD holds_values.
    DATA lr_table TYPE REF TO data.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        it_fieldcatalog = VALUE #( ( fieldname = 'CARRIER' intlen = 3 ) )
      IMPORTING
        ep_table        = lr_table ).
    ASSIGN lr_table->* TO <table>.
    APPEND INITIAL LINE TO <table> ASSIGNING FIELD-SYMBOL(<line>).
    ASSIGN COMPONENT 'CARRIER' OF STRUCTURE <line> TO FIELD-SYMBOL(<value>).
    <value> = 'LUFT'.
    cl_abap_unit_assert=>assert_equals(
      act = <value>
      exp = 'LUF' ).
  ENDMETHOD.
ENDCLASS.

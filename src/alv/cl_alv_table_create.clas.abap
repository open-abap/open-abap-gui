CLASS cl_alv_table_create DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS create_dynamic_table
      IMPORTING
        i_style_table    TYPE char1 OPTIONAL
        it_fieldcatalog  TYPE lvc_t_fcat
        i_length_in_byte TYPE abap_bool OPTIONAL
      EXPORTING
        ep_table         TYPE REF TO data
        e_style_fname    TYPE lvc_fname
      EXCEPTIONS
        generate_subpool_dir_full.

  PRIVATE SECTION.
    CONSTANTS c_style_field TYPE lvc_fname VALUE 'STYLE'.

* The type of a column: that of its reference field or data element, else what
* its technical attributes say, else a text.
    CLASS-METHODS column_type
      IMPORTING
        is_fieldcat       TYPE lvc_s_fcat
        iv_length_in_byte TYPE abap_bool
      RETURNING
        VALUE(result)     TYPE REF TO cl_abap_datadescr.

    CLASS-METHODS dictionary_type
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_datadescr.

* The type kind for a data type of the dictionary.
    CLASS-METHODS type_kind
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE abap_typekind.
ENDCLASS.

CLASS cl_alv_table_create IMPLEMENTATION.
  METHOD create_dynamic_table.
    DATA lt_components TYPE cl_abap_structdescr=>component_table.
    DATA lt_styles TYPE lvc_t_styl.
    DATA lo_line TYPE REF TO cl_abap_structdescr.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.

    CLEAR ep_table.
    CLEAR e_style_fname.
    LOOP AT it_fieldcatalog INTO DATA(ls_fieldcat) WHERE fieldname IS NOT INITIAL.
      IF line_exists( lt_components[ name = ls_fieldcat-fieldname ] ).
        CONTINUE.
      ENDIF.
      APPEND VALUE #( name = ls_fieldcat-fieldname
                      type = column_type( is_fieldcat       = ls_fieldcat
                                          iv_length_in_byte = i_length_in_byte ) ) TO lt_components.
    ENDLOOP.
    IF lt_components IS INITIAL.
      RETURN.
    ENDIF.
    IF i_style_table = abap_true.
      e_style_fname = c_style_field.
      APPEND VALUE #( name = e_style_fname
                      type = CAST #( cl_abap_typedescr=>describe_by_data( lt_styles ) ) ) TO lt_components.
    ENDIF.
    lo_line = cl_abap_structdescr=>create( lt_components ).
    lo_table = cl_abap_tabledescr=>create( lo_line ).
    CREATE DATA ep_table TYPE HANDLE lo_table.
  ENDMETHOD.

  METHOD column_type.
    result = dictionary_type( is_fieldcat ).
    IF result IS BOUND.
      RETURN.
    ENDIF.
    DATA(lv_kind) = type_kind( is_fieldcat ).
    DATA(lv_length) = CONV i( is_fieldcat-intlen ).
    IF lv_length = 0.
      lv_length = is_fieldcat-outputlen.
    ELSEIF iv_length_in_byte = abap_true
        AND ( lv_kind = cl_abap_typedescr=>typekind_char OR lv_kind = cl_abap_typedescr=>typekind_num ).
      lv_length = lv_length / cl_abap_char_utilities=>charsize.
    ENDIF.
    IF lv_length = 0.
      lv_length = 10.
    ENDIF.
    result = SWITCH #( lv_kind
      WHEN cl_abap_typedescr=>typekind_int THEN cl_abap_elemdescr=>get_i( )
      WHEN cl_abap_typedescr=>typekind_float THEN cl_abap_elemdescr=>get_f( )
      WHEN cl_abap_typedescr=>typekind_date THEN cl_abap_elemdescr=>get_d( )
      WHEN cl_abap_typedescr=>typekind_time THEN cl_abap_elemdescr=>get_t( )
      WHEN cl_abap_typedescr=>typekind_string THEN cl_abap_elemdescr=>get_string( )
      WHEN cl_abap_typedescr=>typekind_num THEN cl_abap_elemdescr=>get_n( lv_length )
      WHEN cl_abap_typedescr=>typekind_hex THEN cl_abap_elemdescr=>get_x( lv_length )
      WHEN cl_abap_typedescr=>typekind_packed THEN cl_abap_elemdescr=>get_p( p_length   = nmin( val1 = lv_length
                                                                                                val2 = 16 )
                                                                             p_decimals = CONV #( is_fieldcat-decimals ) )
      ELSE cl_abap_elemdescr=>get_c( lv_length ) ).
  ENDMETHOD.

  METHOD dictionary_type.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    DATA(lv_name) = COND string(
      WHEN is_fieldcat-ref_table IS NOT INITIAL
      THEN |{ is_fieldcat-ref_table }-{ COND string( WHEN is_fieldcat-ref_field IS INITIAL THEN is_fieldcat-fieldname ELSE is_fieldcat-ref_field ) }|
      ELSE is_fieldcat-rollname ).
    IF lv_name IS INITIAL.
      RETURN.
    ENDIF.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = lv_name
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1 ).
    IF sy-subrc = 0 AND lo_type->kind <> cl_abap_typedescr=>kind_class AND lo_type->kind <> cl_abap_typedescr=>kind_intf.
      result ?= lo_type.
    ENDIF.
  ENDMETHOD.

  METHOD type_kind.
    IF is_fieldcat-inttype IS NOT INITIAL.
      result = is_fieldcat-inttype.
      RETURN.
    ENDIF.
    result = SWITCH #( is_fieldcat-datatype
      WHEN 'INT1' OR 'INT2' OR 'INT4' THEN cl_abap_typedescr=>typekind_int
      WHEN 'FLTP' THEN cl_abap_typedescr=>typekind_float
      WHEN 'DATS' THEN cl_abap_typedescr=>typekind_date
      WHEN 'TIMS' THEN cl_abap_typedescr=>typekind_time
      WHEN 'NUMC' THEN cl_abap_typedescr=>typekind_num
      WHEN 'STRG' OR 'SSTR' THEN cl_abap_typedescr=>typekind_string
      WHEN 'RAW' THEN cl_abap_typedescr=>typekind_hex
      WHEN 'DEC' OR 'CURR' OR 'QUAN' THEN cl_abap_typedescr=>typekind_packed
      ELSE cl_abap_typedescr=>typekind_char ).
  ENDMETHOD.
ENDCLASS.

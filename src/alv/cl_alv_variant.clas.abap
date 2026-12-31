CLASS cl_alv_variant DEFINITION PUBLIC.
  PUBLIC SECTION.

    DATA ms_layout TYPE lvc_s_layo.
    DATA mt_fieldcatalog TYPE lvc_t_fcat.
    DATA mt_sort TYPE lvc_t_sort.
    DATA mt_filter TYPE lvc_t_filt.

    METHODS constructor
      IMPORTING
        it_outtab       TYPE REF TO data OPTIONAL
        it_fieldcatalog TYPE lvc_t_fcat OPTIONAL
        is_variant      TYPE disvariant OPTIONAL
        is_layout       TYPE lvc_s_layo OPTIONAL.

    METHODS delete_variants
      IMPORTING
        it_variants    TYPE ltvariants
      RETURNING
        VALUE(boolean) TYPE abap_bool.

    METHODS get_variant_info_from_db
      IMPORTING
        is_variant  TYPE disvariant
        it_def_fcat TYPE lvc_t_fcat OPTIONAL
      EXPORTING
        es_layout   TYPE lvc_s_layo
        et_fcat     TYPE lvc_t_fcat
        et_filter   TYPE lvc_t_filt
        et_sort     TYPE lvc_t_sort.

* The empty section stays: abapGit keeps the old private section of an
* installed class when the new source has none.
  PRIVATE SECTION.
ENDCLASS.

CLASS cl_alv_variant IMPLEMENTATION.
  METHOD constructor.
    IF it_fieldcatalog IS SUPPLIED.
      mt_fieldcatalog = it_fieldcatalog.
    ENDIF.
    IF is_layout IS SUPPLIED.
      ms_layout = is_layout.
    ENDIF.
  ENDMETHOD.

  METHOD get_variant_info_from_db.
* The field catalog as the saved layout shows it, with its sort criteria,
* filter and display settings. They are in the attributes as well.
    et_fcat = COND #( WHEN it_def_fcat IS NOT INITIAL THEN it_def_fcat ELSE mt_fieldcatalog ).
    DATA(ls_saved) = zcl_gg_alv_layouts=>read_layout( is_variant ).
    IF ls_saved-variant IS NOT INITIAL.
      zcl_gg_alv_layouts=>apply_layout(
        EXPORTING
          is_layout   = ls_saved
        CHANGING
          ct_fieldcat = et_fcat
          ct_sort     = mt_sort
          ct_filter   = mt_filter
          cs_layout   = ms_layout ).
      mt_fieldcatalog = et_fcat.
    ENDIF.
    es_layout = ms_layout.
    et_filter = mt_filter.
    et_sort = mt_sort.
  ENDMETHOD.

  METHOD delete_variants.
    boolean = xsdbool( it_variants IS NOT INITIAL ).
    LOOP AT it_variants INTO DATA(ls_variant).
      DATA(ls_key) = VALUE disvariant( report  = ls_variant-report
                                       handle  = ls_variant-handle
                                       variant = ls_variant-variant ).
      IF zcl_gg_alv_layouts=>read_layout( ls_key )-variant IS INITIAL.
        boolean = abap_false.
        CONTINUE.
      ENDIF.
      zcl_gg_alv_layouts=>delete_layout( ls_key ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

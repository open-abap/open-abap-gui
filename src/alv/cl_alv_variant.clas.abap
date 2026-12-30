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
        et_fcat     TYPE lvc_t_fcat.

* The saved layouts of the grids, kept for the lifetime of the server.
* A layout belongs to a report and a handle, and
* holds the visible columns in their order, their totals, the sort criteria,
* the filter and the display settings.
    TYPES: BEGIN OF ty_total,
             fieldname TYPE lvc_fname,
             do_sum    TYPE lvc_s_fcat-do_sum,
           END OF ty_total.
    TYPES ty_totals TYPE STANDARD TABLE OF ty_total WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_layout,
             username TYPE sy-uname,
             report   TYPE disvariant-report,
             handle   TYPE disvariant-handle,
             variant  TYPE disvariant-variant,
             text     TYPE disvariant-text,
             default  TYPE abap_bool,
             fields   TYPE string_table,
             sort     TYPE lvc_t_sort,
             complete TYPE abap_bool,
             totals   TYPE ty_totals,
             filter   TYPE lvc_t_filt,
             layout   TYPE lvc_s_layo,
           END OF ty_layout.
    TYPES ty_layouts TYPE STANDARD TABLE OF ty_layout WITH DEFAULT KEY.

    CLASS-METHODS delete_layout IMPORTING is_variant TYPE disvariant.

    CLASS-METHODS save_layout
      IMPORTING
        is_layout TYPE ty_layout.

    CLASS-METHODS get_layouts
      IMPORTING
        is_variant    TYPE disvariant
      RETURNING
        VALUE(result) TYPE ty_layouts.

* The value help for layouts, with their names and descriptions.
    TYPES ty_names TYPE STANDARD TABLE OF disvariant-variant WITH DEFAULT KEY.
    CLASS-METHODS offer_layouts
      IMPORTING
        is_variant TYPE disvariant
        it_names   TYPE ty_names OPTIONAL.

    CLASS-METHODS read_layout
      IMPORTING
        is_variant    TYPE disvariant
      RETURNING
        VALUE(result) TYPE ty_layout.

    CLASS-METHODS read_default_layout
      IMPORTING
        is_variant    TYPE disvariant
      RETURNING
        VALUE(result) TYPE ty_layout.

* The layout of a field catalog: its visible columns in catalog order.
    CLASS-METHODS layout_of
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
        it_sort       TYPE lvc_t_sort
        it_filter     TYPE lvc_t_filt OPTIONAL
        is_layout     TYPE lvc_s_layo OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_layout.

    CLASS-METHODS shown_fields
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
      RETURNING
        VALUE(result) TYPE string_table.

* Shows these columns in this order and hides the others.
    CLASS-METHODS show_fields
      IMPORTING
        it_fields   TYPE string_table
      CHANGING
        ct_fieldcat TYPE lvc_t_fcat.

* Shows the layout's columns in its order and hides the others.
    CLASS-METHODS apply_layout
      IMPORTING
        is_layout   TYPE ty_layout
      CHANGING
        ct_fieldcat TYPE lvc_t_fcat
        ct_sort     TYPE lvc_t_sort
        ct_filter   TYPE lvc_t_filt OPTIONAL
        cs_layout   TYPE lvc_s_layo OPTIONAL.

  PRIVATE SECTION.
    CLASS-DATA gt_layouts TYPE ty_layouts.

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
* The field catalog as the saved layout shows it; its sort criteria, filter and
* display settings are in the attributes.
    et_fcat = COND #( WHEN it_def_fcat IS NOT INITIAL THEN it_def_fcat ELSE mt_fieldcatalog ).
    DATA(ls_saved) = read_layout( is_variant ).
    IF ls_saved-variant IS INITIAL.
      RETURN.
    ENDIF.
    apply_layout(
      EXPORTING
        is_layout   = ls_saved
      CHANGING
        ct_fieldcat = et_fcat
        ct_sort     = mt_sort
        ct_filter   = mt_filter
        cs_layout   = ms_layout ).
    mt_fieldcatalog = et_fcat.
  ENDMETHOD.

  METHOD delete_variants.
    boolean = xsdbool( it_variants IS NOT INITIAL ).
    LOOP AT it_variants INTO DATA(ls_variant).
      DATA(ls_key) = VALUE disvariant( report  = ls_variant-report
                                       handle  = ls_variant-handle
                                       variant = ls_variant-variant ).
      IF read_layout( ls_key )-variant IS INITIAL.
        boolean = abap_false.
        CONTINUE.
      ENDIF.
      delete_layout( ls_key ).
    ENDLOOP.
  ENDMETHOD.

  METHOD delete_layout.
    DELETE gt_layouts WHERE report = is_variant-report AND handle = is_variant-handle
      AND variant = is_variant-variant AND ( username = sy-uname OR username IS INITIAL ).
  ENDMETHOD.

  METHOD save_layout.
    IF is_layout-default = abap_true.
      LOOP AT gt_layouts ASSIGNING FIELD-SYMBOL(<ls_other>)
          WHERE report = is_layout-report AND handle = is_layout-handle AND username = is_layout-username.
        CLEAR <ls_other>-default.
      ENDLOOP.
    ENDIF.
    DELETE gt_layouts WHERE report = is_layout-report
                        AND handle = is_layout-handle
                        AND variant = is_layout-variant AND username = is_layout-username.
    APPEND is_layout TO gt_layouts.
    SORT gt_layouts BY report handle variant.
  ENDMETHOD.

  METHOD get_layouts.
    LOOP AT gt_layouts INTO DATA(ls_layout)
        WHERE report = is_variant-report AND handle = is_variant-handle
          AND ( username = sy-uname OR username IS INITIAL ).
      APPEND ls_layout TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD offer_layouts.
    DATA lv_row TYPE i.

    DATA(lt_offered) = VALUE zif_gg_dynpro_types_v1=>ty_values( ).
    LOOP AT get_layouts( is_variant ) INTO DATA(ls_layout).
      IF it_names IS SUPPLIED AND NOT line_exists( it_names[ table_line = ls_layout-variant ] ).
        CONTINUE.
      ENDIF.
      lv_row = lv_row + 1.
      INSERT VALUE #( row   = lv_row
                      value = ls_layout-variant
                      text  = |{ ls_layout-variant }\t{ ls_layout-text }| ) INTO TABLE lt_offered.
    ENDLOOP.
    zcl_gg_gui_runtime=>offer_help_values( lt_offered ).
  ENDMETHOD.

  METHOD read_layout.
    LOOP AT get_layouts( is_variant ) INTO DATA(ls_layout) WHERE variant = is_variant-variant.
      result = ls_layout.
      IF result-username = sy-uname.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_default_layout.
    LOOP AT get_layouts( is_variant ) INTO DATA(ls_layout) WHERE default = abap_true.
      result = ls_layout.
      IF result-username = sy-uname.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD layout_of.
    result-fields = shown_fields( it_fieldcat ).
    result-totals = VALUE #( FOR ls_fieldcat IN it_fieldcat WHERE ( do_sum IS NOT INITIAL )
                             ( fieldname = ls_fieldcat-fieldname
                               do_sum    = ls_fieldcat-do_sum ) ).
    result-sort = it_sort.
    result-filter = it_filter.
    result-layout = is_layout.
    result-complete = abap_true.
  ENDMETHOD.

  METHOD shown_fields.
    DATA(lt_fieldcat) = it_fieldcat.
    SORT lt_fieldcat STABLE BY col_pos.
    LOOP AT lt_fieldcat INTO DATA(ls_fieldcat)
        WHERE tech IS INITIAL AND no_out IS INITIAL.
      APPEND ls_fieldcat-fieldname TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD show_fields.
    DATA(lv_hidden_pos) = lines( it_fields ).
    LOOP AT ct_fieldcat ASSIGNING FIELD-SYMBOL(<ls_fieldcat>) WHERE tech IS INITIAL.
      READ TABLE it_fields TRANSPORTING NO FIELDS
        WITH KEY table_line = <ls_fieldcat>-fieldname.
      IF sy-subrc = 0.
        <ls_fieldcat>-no_out = space.
        <ls_fieldcat>-col_pos = sy-tabix.
      ELSE.
        lv_hidden_pos = lv_hidden_pos + 1.
        <ls_fieldcat>-no_out = abap_true.
        <ls_fieldcat>-col_pos = lv_hidden_pos.
      ENDIF.
    ENDLOOP.
    SORT ct_fieldcat BY col_pos.
  ENDMETHOD.

  METHOD apply_layout.
    show_fields(
      EXPORTING
        it_fields   = is_layout-fields
      CHANGING
        ct_fieldcat = ct_fieldcat ).
    ct_sort = is_layout-sort.
    IF is_layout-complete = abap_false.
      RETURN.
    ENDIF.
    LOOP AT ct_fieldcat ASSIGNING FIELD-SYMBOL(<ls_total>).
      <ls_total>-do_sum = VALUE #( is_layout-totals[ fieldname = <ls_total>-fieldname ]-do_sum OPTIONAL ).
    ENDLOOP.
    IF ct_filter IS SUPPLIED.
      ct_filter = is_layout-filter.
    ENDIF.
    IF cs_layout IS SUPPLIED.
      cs_layout-no_hgridln = is_layout-layout-no_hgridln.
      cs_layout-no_vgridln = is_layout-layout-no_vgridln.
      cs_layout-no_headers = is_layout-layout-no_headers.
      cs_layout-no_merging = is_layout-layout-no_merging.
      cs_layout-cwidth_opt = is_layout-layout-cwidth_opt.
      cs_layout-zebra = is_layout-layout-zebra.
      cs_layout-totals_bef = is_layout-layout-totals_bef.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

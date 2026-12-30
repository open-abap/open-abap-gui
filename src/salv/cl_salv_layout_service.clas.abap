CLASS cl_salv_layout_service DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS delete_layout
      IMPORTING
        report_name   TYPE disvariant-report
        handle        TYPE disvariant-handle OPTIONAL
        logical_group TYPE disvariant-log_group OPTIONAL
        layout_name   TYPE disvariant-variant.

    CLASS-METHODS f4_layouts
      IMPORTING
        s_key        TYPE salv_s_layout_key
        layout       TYPE disvariant-variant OPTIONAL
        restrict     TYPE salv_de_layout_restriction DEFAULT if_salv_c_layout=>restrict_none
      RETURNING
        VALUE(value) TYPE salv_s_layout_info.

    CLASS-METHODS get_default_layout
      IMPORTING
        s_key         TYPE salv_s_layout_key
        restrict      TYPE salv_de_layout_restriction DEFAULT if_salv_c_layout=>restrict_none
        mandt         TYPE mandt DEFAULT sy-mandt
        bypass_buffer TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(value)  TYPE salv_s_layout_info.

    CLASS-METHODS get_layouts
      IMPORTING
        s_key           TYPE salv_s_layout_key
        layout          TYPE disvariant-variant DEFAULT '*'
        restrict        TYPE salv_de_layout_restriction DEFAULT if_salv_c_layout=>restrict_none
        with_default    TYPE abap_bool DEFAULT abap_true
        with_text       TYPE abap_bool DEFAULT abap_true
        mandt           TYPE mandt DEFAULT sy-mandt
        bypass_buffer   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(t_layout) TYPE salv_t_layout_info.
ENDCLASS.

CLASS cl_salv_layout_service IMPLEMENTATION.
  METHOD delete_layout.
    zcl_gg_alv_layouts=>delete_layout( VALUE #( report    = report_name
                                                handle    = handle
                                                log_group = logical_group
                                                variant   = layout_name ) ).
  ENDMETHOD.

  METHOD f4_layouts.
* The page shows the layouts when the event is through, and the one the user
* picks goes into the field. The program goes on before that, as if the user
* had left the list.
    zcl_gg_alv_layouts=>offer_layouts( is_variant = VALUE #( report    = s_key-report
                                                             handle    = s_key-handle
                                                             log_group = s_key-logical_group )
                                       it_names   = VALUE #( FOR ls_layout IN get_layouts( s_key    = s_key
                                                                                           restrict = restrict )
                                                             ( ls_layout-layout ) ) ).
    CLEAR value.
  ENDMETHOD.

  METHOD get_default_layout.
    LOOP AT get_layouts( s_key    = s_key
                         restrict = restrict ) INTO value WHERE default = abap_true.
      RETURN.
    ENDLOOP.
    CLEAR value.
  ENDMETHOD.

  METHOD get_layouts.
    DATA ls_info TYPE salv_s_layout_info.

    LOOP AT zcl_gg_alv_layouts=>get_layouts( VALUE #( report = s_key-report
                                                      handle = s_key-handle ) ) INTO DATA(ls_layout).
      IF layout IS NOT INITIAL AND ls_layout-variant NP layout.
        CONTINUE.
      ENDIF.
      IF restrict = if_salv_c_layout=>restrict_user_dependant AND ls_layout-username IS INITIAL
          OR restrict = if_salv_c_layout=>restrict_user_independant AND ls_layout-username IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      CLEAR ls_info.
      ls_info-layout = ls_layout-variant.
      ls_info-user_specific = xsdbool( ls_layout-username IS NOT INITIAL ).
      IF with_text = abap_true.
        ls_info-text = ls_layout-text.
      ENDIF.
      IF with_default = abap_true.
        ls_info-default = ls_layout-default.
      ENDIF.
      APPEND ls_info TO t_layout.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

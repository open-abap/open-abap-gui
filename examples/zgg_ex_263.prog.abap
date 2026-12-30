REPORT zgg_ex_263.

* The layout parameter of an ALV report: its default comes from the saved
* layouts, F4 lists them, and an unknown one is an error.
PARAMETERS p_vari TYPE disvariant-variant.
PARAMETERS p_vari2 TYPE disvariant-variant.

TYPES: BEGIN OF ty_order,
         vbeln TYPE c LENGTH 10,
         name  TYPE c LENGTH 20,
         netwr TYPE i,
       END OF ty_order.

DATA gt_orders TYPE STANDARD TABLE OF ty_order WITH DEFAULT KEY.
DATA go_alv TYPE REF TO cl_salv_table.
DATA gs_variant TYPE disvariant.
DATA gv_exit TYPE c LENGTH 1.

INITIALIZATION.
  gs_variant-report = 'ZGG_EX_263'.
  CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
    EXPORTING
      i_save     = 'A'
    CHANGING
      cs_variant = gs_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 0.
    p_vari = gs_variant-variant.
  ENDIF.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari.
  CLEAR gs_variant.
  gs_variant-report = 'ZGG_EX_263'.
  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = gs_variant
      i_save     = 'A'
    IMPORTING
      e_exit     = gv_exit
      es_variant = gs_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 2.
    MESSAGE 'No layouts saved yet' TYPE 'S' DISPLAY LIKE 'E'.
  ELSEIF gv_exit = space.
    p_vari = gs_variant-variant.
  ENDIF.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari2.
  p_vari2 = cl_salv_layout_service=>f4_layouts( s_key = VALUE #( report = 'ZGG_EX_263' ) )-layout.

AT SELECTION-SCREEN ON p_vari.
  IF p_vari IS NOT INITIAL.
    CLEAR gs_variant.
    gs_variant-report = 'ZGG_EX_263'.
    gs_variant-variant = p_vari.
    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save     = 'A'
      CHANGING
        cs_variant = gs_variant
      EXCEPTIONS
        not_found  = 2.
    IF sy-subrc <> 0.
      MESSAGE |Layout { p_vari } does not exist| TYPE 'E'.
    ENDIF.
  ENDIF.

START-OF-SELECTION.
  gt_orders = VALUE #( ( vbeln = '4711' name = 'Bakery North' netwr = 300 )
                       ( vbeln = '4712' name = 'City Hotel' netwr = 100 ) ).
  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = go_alv
        CHANGING
          t_table      = gt_orders ).
      go_alv->get_layout( )->set_key( VALUE #( report = 'ZGG_EX_263' ) ).
      go_alv->get_layout( )->set_save_restriction( if_salv_c_layout=>restrict_none ).
      go_alv->get_layout( )->set_default( abap_true ).
      IF p_vari IS NOT INITIAL.
        go_alv->get_layout( )->set_initial_layout( p_vari ).
      ENDIF.
      go_alv->get_functions( )->set_all( ).
      go_alv->display( ).
    CATCH cx_salv_msg.
      WRITE / 'No list'.
  ENDTRY.

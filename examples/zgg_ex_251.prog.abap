REPORT zgg_ex_251.

* The classic function modules show the same full screen list as the object
* model, described with the types of the pool SLIS or of the grid control.
PARAMETERS p_slis RADIOBUTTON GROUP kind DEFAULT 'X'.
PARAMETERS p_lvc RADIOBUTTON GROUP kind.
PARAMETERS p_type RADIOBUTTON GROUP kind.
PARAMETERS p_excl AS CHECKBOX.

TYPES: BEGIN OF ty_stock,
         plant    TYPE c LENGTH 4,
         material TYPE c LENGTH 10,
         quantity TYPE i,
         price    TYPE p LENGTH 7 DECIMALS 2,
         color    TYPE c LENGTH 4,
         internal TYPE c LENGTH 10,
       END OF ty_stock.

DATA gt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
DATA gt_plain TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
DATA gt_fieldcat TYPE slis_t_fieldcat_alv.
DATA gs_layout TYPE slis_layout_alv.
DATA gt_sort TYPE slis_t_sortinfo_alv.
DATA gt_excluding TYPE slis_t_extab.
DATA gt_fieldcat_lvc TYPE lvc_t_fcat.
DATA gs_layout_lvc TYPE lvc_s_layo.

START-OF-SELECTION.
  gt_stock = VALUE #( ( plant = '1000' material = 'Pump' quantity = 12 price = '250.00' )
                      ( plant = '2000' material = 'Hose' quantity = 30 price = '12.50' color = 'C610' )
                      ( plant = '1000' material = 'Valve' quantity = 140 price = '9.90' ) ).
  IF p_excl = 'X'.
    gt_excluding = VALUE #( ( fcode = '&OUP' ) ( fcode = '&ODN' ) ( fcode = '%PC' ) ).
  ENDIF.
  CASE 'X'.
    WHEN p_slis.
      gt_fieldcat = VALUE #(
        ( fieldname = 'PLANT' seltext_l = 'Plant' key = 'X' )
        ( fieldname = 'MATERIAL' seltext_l = 'Name of the material' seltext_s = 'Material' ddictxt = 'S' hotspot = 'X' )
        ( fieldname = 'QUANTITY' seltext_m = 'Quantity' do_sum = 'X' )
        ( fieldname = 'PRICE' seltext_l = 'Price' just = 'C' )
        ( fieldname = 'INTERNAL' seltext_l = 'Internal' no_out = 'X' ) ).
      gs_layout-zebra = 'X'.
      gs_layout-colwidth_optimize = 'X'.
      gs_layout-info_fieldname = 'COLOR'.
      gt_sort = VALUE #( ( fieldname = 'PLANT' up = 'X' subtot = 'X' ) ).
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program = sy-repid
          i_grid_title       = 'Stock by plant'
          is_layout          = gs_layout
          it_fieldcat        = gt_fieldcat
          it_sort            = gt_sort
          it_excluding       = gt_excluding
          i_save             = 'A'
        TABLES
          t_outtab           = gt_stock
        EXCEPTIONS
          program_error      = 1
          OTHERS             = 2.
    WHEN p_lvc.
      gt_fieldcat_lvc = VALUE #( ( fieldname = 'MATERIAL' coltext = 'Material' )
                                 ( fieldname = 'QUANTITY' coltext = 'Quantity' edit = 'X' ) ).
      gs_layout_lvc-grid_title = 'Stock to correct'.
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
        EXPORTING
          is_layout_lvc   = gs_layout_lvc
          it_fieldcat_lvc = gt_fieldcat_lvc
          it_excluding    = gt_excluding
        TABLES
          t_outtab        = gt_stock.
    WHEN p_type.
      gt_plain = gt_stock.
      CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
        TABLES
          t_outtab = gt_plain.
  ENDCASE.

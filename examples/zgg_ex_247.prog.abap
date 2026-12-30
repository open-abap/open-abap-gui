REPORT zgg_ex_247.

* The user finds cells and filters columns with the dialogs of the grid. A sort
* criterion the program made obligatory stays, and a column can refuse totals.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS read.
    METHODS preset.
    METHODS sorts.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_language,
             code     TYPE c LENGTH 2,
             class    TYPE c LENGTH 1,
             name     TYPE c LENGTH 20,
             speakers TYPE i,
             rank     TYPE i,
             number   TYPE n LENGTH 4,
           END OF ty_language.
    DATA mt_language TYPE STANDARD TABLE OF ty_language WITH DEFAULT KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'PRESET'.
      go_model->preset( ).
    WHEN 'SORTS'.
      go_model->sorts( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA lt_sort TYPE lvc_t_sort.

    mt_language = VALUE #( ( code = 'ZH' class = 'D' name = 'Chinese' speakers = 1100 rank = 1 number = 1 )
                           ( code = 'KO' class = 'D' name = 'Korean' speakers = 80 rank = 8 number = 2 )
                           ( code = 'DE' class = 'S' name = 'German' speakers = 95 rank = 6 number = 3 )
                           ( code = 'EN' class = 'S' name = 'English' speakers = 380 rank = 2 number = 4 )
                           ( code = 'ZF' class = 'D' name = 'Chinese trad.' speakers = 25 rank = 9 number = 5 )
                           ( code = 'JA' class = 'D' name = 'Japanese' speakers = 125 rank = 4 number = 6 )
                           ( code = 'DA' class = 'S' name = 'Danish' speakers = 6 rank = 12 number = 7 ) ).
    lt_fieldcat = VALUE #( ( fieldname = 'CODE' coltext = 'Code' scrtext_l = 'Language Code' outputlen = 6 )
                           ( fieldname = 'CLASS' coltext = 'Class' scrtext_l = 'Language specifications' outputlen = 6 )
                           ( fieldname = 'NAME' coltext = 'Name' scrtext_l = 'Name of Language' outputlen = 20 )
                           ( fieldname = 'SPEAKERS' coltext = 'Speakers' scrtext_l = 'Speakers in Millions' inttype = 'I' outputlen = 10 )
                           ( fieldname = 'RANK' coltext = 'Rank' scrtext_l = 'Rank' inttype = 'I' outputlen = 6 no_sum = abap_true )
                           ( fieldname = 'NUMBER' coltext = 'Number' scrtext_l = 'Number' inttype = 'N' outputlen = 6 ) ).
    lt_sort = VALUE #( ( spos = 1 fieldname = 'CLASS' up = abap_true obligatory = abap_true ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = mt_language
        it_fieldcatalog = lt_fieldcat
        it_sort         = lt_sort ).
  ENDMETHOD.

  METHOD read.
    DATA lt_filter TYPE lvc_t_filt.

    mo_grid->get_filter_criteria( IMPORTING et_filter = lt_filter ).
    CLEAR gv_state.
    LOOP AT lt_filter INTO DATA(ls_filter).
      gv_state = |{ gv_state } { ls_filter-fieldname } { ls_filter-sign }{ ls_filter-option } { ls_filter-low } { ls_filter-high };|.
    ENDLOOP.
    IF gv_state IS INITIAL.
      gv_state = 'No filter'.
    ENDIF.
  ENDMETHOD.

  METHOD preset.
    mo_grid->set_filter_criteria( VALUE #( ( fieldname = 'SPEAKERS' sign = 'E' option = 'LT' low = '90' ) ) ).
    mo_grid->refresh_table_display( ).
    gv_state = 'Filter set'.
  ENDMETHOD.

  METHOD sorts.
    DATA lt_sort TYPE lvc_t_sort.

    mo_grid->get_sort_criteria( IMPORTING et_sort = lt_sort ).
    CLEAR gv_state.
    LOOP AT lt_sort INTO DATA(ls_sort).
      gv_state = |{ gv_state } { CONV i( ls_sort-spos ) } { ls_sort-fieldname } { COND string( WHEN ls_sort-down = abap_true THEN `down` ELSE `up` ) }|.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_gg_host_compatibility DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_gg_compatibility_v1.

    TYPES: BEGIN OF ty_selection_list,
             id     TYPE string,
             values TYPE vrm_values,
           END OF ty_selection_list.
    TYPES ty_selection_lists TYPE STANDARD TABLE OF ty_selection_list WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_parameter,
             id    TYPE string,
             value TYPE string,
           END OF ty_parameter.
    TYPES ty_parameters TYPE STANDARD TABLE OF ty_parameter WITH DEFAULT KEY.

    CLASS-METHODS clear_selection_list_values.
    CLASS-METHODS clear_parameters.
    CLASS-METHODS get_selection_list_values
      RETURNING VALUE(rt_lists) TYPE ty_selection_lists.

    "! The fixed values of a data element's domain, read at runtime for a
    "! listbox; empty when the type is unknown or has none.
    CLASS-METHODS domain_fixed_values
      IMPORTING iv_rollname      TYPE csequence
      RETURNING VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_fixed_values.

* The file dialogs and transfers of cl_gui_frontend_services, as a browser
* offers them: a dialog is a popup of the screen, an upload carries the bytes
* the user picked in it, and a download is handed to the browser with the page.
* An entry with a URL is a web document EXECUTE opens in a new browser tab.
    TYPES: BEGIN OF ty_download,
             filename  TYPE string,
             content   TYPE xstring,
             clipboard TYPE abap_bool,
             url       TYPE string,
           END OF ty_download.
    TYPES ty_downloads TYPE STANDARD TABLE OF ty_download WITH DEFAULT KEY.

    "! The compatibility layer of the screen being processed; unbound outside
    "! of dialog processing.
    CLASS-METHODS current
      RETURNING VALUE(ro_current) TYPE REF TO zcl_gg_host_compatibility.

    "! Ends dialog processing: the screen that ran hands back the layer that
    "! was current before it, unbound at the top level. A frontend service
    "! called after that has no page to reach the browser with.
    CLASS-METHODS set_current
      IMPORTING io_current TYPE REF TO zcl_gg_host_compatibility OPTIONAL.

    "! A FILE_OPEN or FILE_SAVE dialog; the chosen file name, empty on cancel.
    METHODS file_dialog
      IMPORTING iv_kind            TYPE string
                iv_title           TYPE string OPTIONAL
                iv_default_name    TYPE string OPTIONAL
      RETURNING VALUE(rv_filename) TYPE string.

    METHODS uploaded_file
      IMPORTING iv_filename       TYPE string
      RETURNING VALUE(rv_content) TYPE xstring.

    METHODS add_download
      IMPORTING iv_filename  TYPE string
                iv_content   TYPE xstring
                iv_clipboard TYPE abap_bool DEFAULT abap_false.

    "! A web document the page opens in a new browser tab; the caller has
    "! checked that it is an http or https URL.
    METHODS add_url
      IMPORTING iv_url TYPE string.

    METHODS clipboard_input RETURNING VALUE(rv_text) TYPE string.

    METHODS get_downloads
      RETURNING VALUE(rt_downloads) TYPE ty_downloads.

  PRIVATE SECTION.
    CLASS-DATA go_current TYPE REF TO zcl_gg_host_compatibility.
    DATA mt_downloads TYPE ty_downloads.
    CLASS-DATA mt_selection_lists TYPE ty_selection_lists.
    CLASS-DATA mt_parameters TYPE ty_parameters.
    DATA mv_context_report TYPE string.
    DATA mt_context_values TYPE zif_gg_selection_screen_types=>ty_values.
    DATA mt_context_states TYPE zif_gg_selection_screen_types=>ty_states.
    DATA mv_context_screen TYPE zif_gg_selection_screen_types=>ty_screen_number.
    DATA mv_dynamic_action TYPE string.
    DATA mt_dynamic_input TYPE zif_gg_selection_screen_types=>ty_values.
    DATA ms_dynamic_selection TYPE zif_gg_compatibility_v1=>ty_dynamic_selection.
    DATA mv_popup_action TYPE string.
    DATA mv_popup_interactive TYPE abap_bool.
    DATA mt_popup_input TYPE zif_gg_dynpro_types_v1=>ty_values.
    DATA ms_popup TYPE zif_gg_compatibility_v1=>ty_popup.
    DATA mt_value_help_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    DATA mt_classic_blocks TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    METHODS append_parameter
      IMPORTING
        iv_name   TYPE string
        iv_kind   TYPE string
        iv_sign   TYPE string
        iv_option TYPE string
        iv_low    TYPE string
        iv_high   TYPE string
      CHANGING
        ct_table  TYPE zif_gg_compatibility_v1=>ty_variant_parameters.

    METHODS values_to_table
      IMPORTING
        it_values TYPE zif_gg_selection_screen_types=>ty_values
      CHANGING
        ct_table  TYPE zif_gg_compatibility_v1=>ty_variant_parameters.

    METHODS table_to_values
      IMPORTING
        it_table         TYPE zif_gg_compatibility_v1=>ty_variant_parameters
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

    METHODS capture_dynamic_fields
      IMPORTING it_fields TYPE STANDARD TABLE.

    METHODS load_dynamic_ranges
      IMPORTING it_ranges TYPE any.

    METHODS write_dynamic_ranges
      CHANGING ct_ranges TYPE any.

    METHODS write_dynamic_where
      CHANGING ct_where TYPE any.

    METHODS capture_popup_fields
      IMPORTING it_fields TYPE STANDARD TABLE.

    METHODS render_classic_table
      IMPORTING
        is_request TYPE zif_gg_compatibility_v1=>ty_alv_request
      EXPORTING
        ev_html    TYPE string
      CHANGING
        ct_outtab  TYPE STANDARD TABLE.

    METHODS append_classic_event
      IMPORTING
        iv_name   TYPE string
      CHANGING
        ct_events TYPE STANDARD TABLE.
ENDCLASS.

CLASS zcl_gg_host_compatibility IMPLEMENTATION.

  METHOD zif_gg_compatibility_v1~popup_to_confirm.
    DATA lv_action TYPE string.
    DATA lv_answer TYPE string.

    IF mv_popup_interactive = abap_false.
      rv_answer = '1'.
      sy-subrc = 0.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_answer.
    IF lv_action = 'CONFIRM'.
      rv_answer = lv_answer.
      sy-subrc = 0.
      RETURN.
    ENDIF.
    ms_popup = VALUE #(
      kind         = 'CONFIRM'
      title        = is_request-titlebar
      text_lines   = VALUE #( ( is_request-text_question ) )
      buttons      = VALUE #(
        ( value = '1' text = COND string( WHEN is_request-text_button_1 IS INITIAL THEN 'OK' ELSE is_request-text_button_1 ) )
        ( value = '2' text = COND string( WHEN is_request-text_button_2 IS INITIAL THEN 'Cancel' ELSE is_request-text_button_2 ) ) )
      start_column = is_request-start_column
      start_row    = is_request-start_row ).
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'POPUP TO CONFIRM'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~popup_to_inform.
    DATA lv_action TYPE string.
    DATA lv_disposition TYPE string.

    IF mv_popup_interactive = abap_false.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_disposition.
    IF lv_action = 'INFORM'.
      RETURN.
    ENDIF.
    ms_popup = VALUE #(
      kind       = 'INFORM'
      title      = is_request-title
      text_lines = VALUE #( ( is_request-text1 ) ( is_request-text2 ) ( is_request-text3 ) ( is_request-text4 ) )
      buttons    = VALUE #( ( value = 'CLOSE' text = 'Close' ) ) ).
    DELETE ms_popup-text_lines WHERE table_line IS INITIAL.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'POPUP TO INFORM'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~popup_get_values.
    DATA lv_action TYPE string.
    DATA lv_disposition TYPE string.

    CLEAR ev_returncode.
    IF mv_popup_interactive = abap_false.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_disposition.
    IF lv_action = 'VALUE'.
* Cancel is no exception: the function module returns A.
      IF lv_disposition = 'CANCEL'.
        ev_returncode = 'A'.
        sy-subrc = 0.
        RETURN.
      ENDIF.
      LOOP AT ct_fields ASSIGNING FIELD-SYMBOL(<ls_field>).
        DATA(lv_index) = sy-tabix.
        ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_field> TO FIELD-SYMBOL(<lv_field_name>).
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        READ TABLE mt_popup_input INTO DATA(ls_popup_value)
          WITH KEY name = <lv_field_name>.
        IF sy-subrc <> 0.
          READ TABLE mt_popup_input INTO ls_popup_value INDEX lv_index.
        ENDIF.
        IF sy-subrc = 0.
          ASSIGN COMPONENT 'VALUE' OF STRUCTURE <ls_field> TO FIELD-SYMBOL(<lv_value>).
          IF sy-subrc = 0.
            <lv_value> = ls_popup_value-value.
          ENDIF.
        ENDIF.
      ENDLOOP.
      sy-subrc = 0.
      RETURN.
    ENDIF.
    capture_popup_fields( it_fields = ct_fields ).
    ms_popup-kind = 'VALUES'.
    ms_popup-title = is_request-title.
    ms_popup-buttons = VALUE #( ( value = 'APPLY' text = 'Apply' ) ( value = 'CANCEL' text = 'Cancel' ) ).
    ms_popup-start_column = is_request-start_column.
    ms_popup-start_row = is_request-start_row.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'POPUP GET VALUES'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~popup_with_table_display.
    DATA lv_action TYPE string.
    DATA lv_choice TYPE string.

    CLEAR ev_choice.
    IF mv_popup_interactive = abap_false.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_choice.
    IF lv_action = 'TABLE'.
* Cancel raises BREAK_OFF, the function module's first exception.
      IF lv_choice IS INITIAL OR lv_choice CN '0123456789' OR lv_choice = '0'.
        sy-subrc = 1.
      ELSE.
        ev_choice = CONV i( lv_choice ).
        sy-subrc = 0.
      ENDIF.
      RETURN.
    ENDIF.

    ms_popup = VALUE #(
      kind         = 'TABLE'
      title        = is_request-title
      start_column = is_request-start_column
      start_row    = is_request-start_row ).
* A line is chosen by clicking it; the popup itself only offers Cancel.
    LOOP AT ct_values ASSIGNING FIELD-SYMBOL(<lv_value>).
      APPEND <lv_value> TO ms_popup-table_values.
    ENDLOOP.
    APPEND VALUE #( value = '0' text = 'Cancel' ) TO ms_popup-buttons.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'POPUP WITH TABLE DISPLAY'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~popup_to_select_month.
    DATA lv_action TYPE string.
    DATA lv_month TYPE string.

    IF mv_popup_interactive = abap_false.
      IF cv_return_code IS SUPPLIED.
        CLEAR cv_return_code.
      ENDIF.
      IF cv_selected_month IS SUPPLIED.
        cv_selected_month = is_request-actual_month.
      ENDIF.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_month.
    IF lv_action = 'MONTH'.
      IF lv_month = 'CANCEL'.
        IF cv_return_code IS SUPPLIED.
          cv_return_code = 1.
        ENDIF.
        sy-subrc = 1.
      ELSE.
        IF cv_return_code IS SUPPLIED.
          CLEAR cv_return_code.
        ENDIF.
        IF cv_selected_month IS SUPPLIED.
          cv_selected_month = is_request-actual_month.
        ENDIF.
        sy-subrc = 0.
      ENDIF.
      RETURN.
    ENDIF.
    ms_popup = VALUE #(
      kind         = 'MONTH'
      title        = 'Select month'
      text_lines   = VALUE #( ( |Current month: { is_request-actual_month }| )
                              ( |Language: { is_request-language }| ) )
      buttons      = VALUE #( ( value = 'APPLY' text = 'Use month' )
                              ( value = 'CANCEL' text = 'Cancel' ) )
      start_column = is_request-start_column
      start_row    = is_request-start_row ).
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'POPUP TO SELECT MONTH'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~f4_table_value_request.
* Each line shows all its columns; choosing it returns the column RETFIELD
* names, as F4IF_INT_TABLE_VALUE_REQUEST does.
    FIELD-SYMBOLS <lv_component> TYPE any.
    DATA lv_text TYPE string.

    CLEAR mt_value_help_values.
    LOOP AT ct_value_tab ASSIGNING FIELD-SYMBOL(<lv_value>).
      DATA(lv_row) = sy-tabix.
      DATA(lv_value) = ``.
      CLEAR lv_text.
      IF cl_abap_typedescr=>describe_by_data( <lv_value> )->kind = cl_abap_typedescr=>kind_struct.
        ASSIGN COMPONENT COND string( WHEN is_request-retfield IS INITIAL THEN 'FIELDVAL' ELSE to_upper( is_request-retfield ) )
          OF STRUCTURE <lv_value> TO <lv_component>.
        IF sy-subrc = 0.
          lv_value = condense( CONV string( <lv_component> ) ).
        ENDIF.
        DO.
          ASSIGN COMPONENT sy-index OF STRUCTURE <lv_value> TO <lv_component>.
          IF sy-subrc <> 0.
            EXIT.
          ENDIF.
          lv_text = condense( |{ lv_text } { condense( CONV string( <lv_component> ) ) }| ).
        ENDDO.
      ELSE.
        lv_value = <lv_value>.
      ENDIF.
      IF lv_value IS NOT INITIAL.
        INSERT VALUE #(
          name  = is_request-dynprofield
          row   = lv_row
          value = lv_value
          text  = COND #( WHEN lv_text <> lv_value THEN lv_text ) ) INTO TABLE mt_value_help_values.
      ENDIF.
    ENDLOOP.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~set_popup_request.
    mv_popup_interactive = abap_true.
    mv_popup_action = iv_action.
    mt_popup_input = it_values.
    go_current = me.
  ENDMETHOD.

  METHOD current.
    ro_current = go_current.
  ENDMETHOD.

  METHOD set_current.
    go_current = io_current.
  ENDMETHOD.

  METHOD file_dialog.
    DATA lv_action TYPE string.
    DATA lv_disposition TYPE string.

    IF mv_popup_interactive = abap_false.
      RETURN.
    ENDIF.
    SPLIT mv_popup_action AT ':' INTO lv_action lv_disposition.
    IF lv_action = iv_kind.
      IF lv_disposition = 'OK'.
        READ TABLE mt_popup_input INTO DATA(ls_input) WITH KEY name = 'FILENAME'.
        rv_filename = ls_input-value.
      ENDIF.
      RETURN.
    ENDIF.
    ms_popup = VALUE #(
      kind    = iv_kind
      title   = iv_title
      fields  = VALUE #( ( name = 'FILENAME' text = 'File name' value = iv_default_name ) )
      buttons = VALUE #( ( value = 'OK' text = COND string( WHEN iv_kind = 'FILE_SAVE' THEN 'Save' ELSE 'Open' ) )
                         ( value = 'CANCEL' text = 'Cancel' ) ) ).
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = iv_kind.
  ENDMETHOD.

  METHOD uploaded_file.
    READ TABLE mt_popup_input INTO DATA(ls_name) WITH KEY name = 'FILENAME'.
    IF sy-subrc <> 0 OR ls_name-value <> iv_filename.
      RETURN.
    ENDIF.
    READ TABLE mt_popup_input INTO DATA(ls_content) WITH KEY name = 'CONTENT'.
    IF sy-subrc = 0 AND ls_content-value IS NOT INITIAL.
      rv_content = cl_http_utility=>decode_x_base64( ls_content-value ).
    ENDIF.
  ENDMETHOD.

  METHOD add_download.
    APPEND VALUE #( filename = iv_filename content = iv_content clipboard = iv_clipboard ) TO mt_downloads.
  ENDMETHOD.

  METHOD add_url.
    APPEND VALUE #( url = iv_url ) TO mt_downloads.
  ENDMETHOD.

  METHOD clipboard_input.
    IF mv_popup_interactive = abap_false.
      RETURN.
    ENDIF.
    CASE mv_popup_action.
      WHEN 'CLIPBOARD:OK'.
        rv_text = VALUE #( mt_popup_input[ name = 'CONTENT' ]-value OPTIONAL ).
        RETURN.
      WHEN 'CLIPBOARD:CANCEL'.
        RETURN.
    ENDCASE.
    ms_popup = VALUE #( kind = 'CLIPBOARD' title = 'Paste from clipboard'
      buttons = VALUE #( ( value = 'OK' text = 'Paste' ) ( value = 'CANCEL' text = 'Cancel' ) ) ).
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING iv_kind = zcx_gg_control_flow=>kind_popup
                                             iv_operation      = 'CLIPBOARD'.
  ENDMETHOD.

  METHOD get_downloads.
    rt_downloads = mt_downloads.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~get_popup.
    rs_popup = ms_popup.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~get_value_help_values.
    rt_values = mt_value_help_values.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~clear_value_help_values.
    CLEAR mt_value_help_values.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~set_selection_list_values.
    READ TABLE mt_selection_lists ASSIGNING FIELD-SYMBOL(<ls_list>)
      WITH KEY id = iv_id.
    IF sy-subrc = 0.
      <ls_list>-values = it_values.
    ELSE.
      APPEND VALUE #( id = iv_id values = it_values ) TO mt_selection_lists.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~refresh_selection_list_values.
    CLEAR mt_selection_lists.
  ENDMETHOD.

  METHOD clear_selection_list_values.
    CLEAR mt_selection_lists.
  ENDMETHOD.

  METHOD clear_parameters.
    CLEAR mt_parameters.
  ENDMETHOD.

  METHOD get_selection_list_values.
    rt_lists = mt_selection_lists.
  ENDMETHOD.

  METHOD domain_fixed_values.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.

    IF iv_rollname IS INITIAL.
      RETURN.
    ENDIF.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = iv_rollname
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.
    lo_element ?= lo_type.
    LOOP AT lo_element->get_ddic_fixed_values( ) INTO DATA(ls_fixed).
      APPEND VALUE #( key  = condense( CONV string( ls_fixed-low ) )
                      text = ls_fixed-ddtext ) TO rt_values.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_fieldcatalog_merge.
    IF ct_fieldcat IS SUPPLIED AND ct_fieldcat IS INITIAL.
      APPEND INITIAL LINE TO ct_fieldcat ASSIGNING FIELD-SYMBOL(<ls_fieldcat>).
      ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_fieldname>).
      IF sy-subrc = 0.
        <lv_fieldname> = 'FIELD1'.
      ENDIF.
      ASSIGN COMPONENT 'TABNAME' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_tabname>).
      IF sy-subrc = 0.
        <lv_tabname> = is_request-tabname_header.
      ENDIF.
      ASSIGN COMPONENT 'COLTEXT' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_coltext>).
      IF sy-subrc = 0.
        <lv_coltext> = COND string( WHEN is_request-title IS INITIAL THEN 'Field 1' ELSE is_request-title ).
      ENDIF.
      ASSIGN COMPONENT 'SELTEXT_L' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_seltext>).
      IF sy-subrc = 0.
        <lv_seltext> = COND string( WHEN is_request-title IS INITIAL THEN 'Field 1' ELSE is_request-title ).
      ENDIF.
      ASSIGN COMPONENT 'INTTYPE' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_inttype>).
      IF sy-subrc = 0.
        <lv_inttype> = 'C'.
      ENDIF.
      ASSIGN COMPONENT 'OUTPUTLEN' OF STRUCTURE <ls_fieldcat> TO FIELD-SYMBOL(<lv_outputlen>).
      IF sy-subrc = 0.
        <lv_outputlen> = 20.
      ENDIF.
    ENDIF.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_display.
    DATA lv_html TYPE string.
    DATA lt_empty TYPE string_table.
    IF ct_outtab IS SUPPLIED.
      render_classic_table(
        EXPORTING
          is_request = is_request
        IMPORTING
          ev_html    = lv_html
        CHANGING
          ct_outtab  = ct_outtab ).
    ELSE.
      render_classic_table(
        EXPORTING
          is_request = is_request
        IMPORTING
          ev_html    = lv_html
        CHANGING
          ct_outtab  = lt_empty ).
    ENDIF.
    zcl_gg_gui_runtime=>set_external_html(
      |<section class="gg-classic-alv" aria-label="Classic ALV" data-list-type="{ is_request-list_type }"><header><h2>|
      && |{ zcl_gg_gui_runtime=>escape_html( COND string( WHEN is_request-grid_title IS INITIAL THEN is_request-title ELSE is_request-grid_title ) ) }</h2><p>Classic function-module ALV routed through the semantic |
      && |renderer; callbacks remain server-owned.</p></header>{ lv_html }</section>| ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_display_hierseq.
    DATA lo_hierseq TYPE REF TO cl_salv_hierseq_table.
    DATA lt_binding TYPE salv_t_hierseq_binding.
    TRY.
        cl_salv_hierseq_table=>factory(
          EXPORTING
            t_binding_level1_level2 = lt_binding
          IMPORTING
            r_hierseq               = lo_hierseq
          CHANGING
            t_table_level1          = ct_header
            t_table_level2          = ct_item ).
        lo_hierseq->display( ).
      CATCH cx_salv_error cx_salv_no_check cx_salv_method_not_supported INTO DATA(lx_error).
        zcl_gg_gui_runtime=>set_external_html(
          |<section class="gg-classic-alv gg-classic-alv-hierseq" aria-label="Classic hierarchical ALV"><h2>{ zcl_gg_gui_runtime=>escape_html( is_request-title ) }</h2><p>Hierarchical ALV fallback: |
          && |{ zcl_gg_gui_runtime=>escape_html( lx_error->get_text( ) ) }</p><p>Header and item tables remain separate; no native success is claimed.</p></section>| ).
    ENDTRY.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_block_init.
    CLEAR mt_classic_blocks.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_block_append.
    DATA lv_html TYPE string.
    DATA lt_empty TYPE string_table.
    IF ct_outtab IS SUPPLIED.
      render_classic_table(
        EXPORTING
          is_request = is_request
        IMPORTING
          ev_html    = lv_html
        CHANGING
          ct_outtab  = ct_outtab ).
    ELSE.
      render_classic_table(
        EXPORTING
          is_request = is_request
        IMPORTING
          ev_html    = lv_html
        CHANGING
          ct_outtab  = lt_empty ).
    ENDIF.
    APPEND |<section class="gg-classic-alv-block" aria-label="Classic ALV block { lines( mt_classic_blocks ) + 1 }"><h2>{ zcl_gg_gui_runtime=>escape_html( is_request-title ) }</h2>{ lv_html }|
           && |</section>| TO mt_classic_blocks.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_block_display.
    DATA lv_html TYPE string.
    CONCATENATE LINES OF mt_classic_blocks INTO lv_html.
    IF lv_html IS INITIAL.
      lv_html = '<p data-native-capability="unavailable">No classic ALV block was appended.</p>'.
    ENDIF.
    zcl_gg_gui_runtime=>set_external_html(
      |<section class="gg-classic-alv-blocks" aria-label="Classic ALV blocks"><h2>Classic block list</h2><div class="gg-classic-alv-scroll">{ lv_html }</div></section>| ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_popup_to_select.
    DATA lv_action TYPE string.
    DATA lv_choice TYPE string.
    IF mv_popup_interactive = abap_true.
      SPLIT mv_popup_action AT ':' INTO lv_action lv_choice.
      IF lv_action = 'ALV'.
        IF cv_exit IS SUPPLIED.
          CLEAR cv_exit.
        ENDIF.
        IF lv_choice IS INITIAL OR lv_choice CN '0123456789'.
          sy-subrc = 4.
        ELSE.
          IF cs_selfield IS SUPPLIED.
            ASSIGN COMPONENT 'TABINDEX' OF STRUCTURE cs_selfield TO FIELD-SYMBOL(<lv_tabindex>).
            IF sy-subrc = 0.
              <lv_tabindex> = CONV i( lv_choice ).
            ENDIF.
            ASSIGN COMPONENT 'SEL_TABIX' OF STRUCTURE cs_selfield TO FIELD-SYMBOL(<lv_sel_tabix>).
            IF sy-subrc = 0.
              <lv_sel_tabix> = CONV i( lv_choice ).
            ENDIF.
          ENDIF.
          sy-subrc = 0.
        ENDIF.
        RETURN.
      ENDIF.
    ENDIF.
    CLEAR ms_popup.
    ms_popup-kind = 'ALV_SELECT'.
    ms_popup-title = COND string( WHEN is_request-title IS INITIAL THEN 'Select ALV row' ELSE is_request-title ).
    IF ct_outtab IS SUPPLIED.
      LOOP AT ct_outtab ASSIGNING FIELD-SYMBOL(<ls_row>).
        APPEND |Row { sy-tabix }| TO ms_popup-table_values.
        APPEND VALUE #( value = |{ sy-tabix }| text = |Select row { sy-tabix }| ) TO ms_popup-buttons.
      ENDLOOP.
    ENDIF.
    APPEND VALUE #( value = '0' text = 'Cancel' ) TO ms_popup-buttons.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_popup
      iv_operation = 'CLASSIC ALV POPUP TO SELECT'.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_events_get.
    IF ct_events IS NOT SUPPLIED.
      sy-subrc = 0.
      RETURN.
    ENDIF.
    append_classic_event( EXPORTING iv_name = 'PF_STATUS_SET' CHANGING ct_events = ct_events ).
    append_classic_event( EXPORTING iv_name = 'USER_COMMAND' CHANGING ct_events = ct_events ).
    append_classic_event( EXPORTING iv_name = 'TOP_OF_PAGE' CHANGING ct_events = ct_events ).
    append_classic_event( EXPORTING iv_name = 'END_OF_LIST' CHANGING ct_events = ct_events ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_variant_f4.
    IF cs_variant IS SUPPLIED.
      ASSIGN COMPONENT 'REPORT' OF STRUCTURE cs_variant TO FIELD-SYMBOL(<lv_report>).
      IF sy-subrc = 0 AND <lv_report> IS INITIAL.
        <lv_report> = is_request-report.
      ENDIF.
      ASSIGN COMPONENT 'VARIANT' OF STRUCTURE cs_variant TO FIELD-SYMBOL(<lv_variant>).
      IF sy-subrc = 0.
        <lv_variant> = 'DEFAULT'.
      ENDIF.
      ASSIGN COMPONENT 'USERNAME' OF STRUCTURE cs_variant TO FIELD-SYMBOL(<lv_username>).
      IF sy-subrc = 0.
        <lv_username> = 'GG_BROWSER'.
      ENDIF.
    ENDIF.
    IF cv_exit IS SUPPLIED.
      CLEAR cv_exit.
    ENDIF.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~alv_commentary_write.
    IF ct_list_commentary IS NOT SUPPLIED.
      sy-subrc = 0.
      RETURN.
    ENDIF.
    APPEND INITIAL LINE TO ct_list_commentary ASSIGNING FIELD-SYMBOL(<ls_commentary>).
    ASSIGN COMPONENT 'TYP' OF STRUCTURE <ls_commentary> TO FIELD-SYMBOL(<lv_type>).
    IF sy-subrc = 0.
      <lv_type> = 'H'.
    ENDIF.
    ASSIGN COMPONENT 'KEY' OF STRUCTURE <ls_commentary> TO FIELD-SYMBOL(<lv_key>).
    IF sy-subrc = 0.
      <lv_key> = 'gg-gui'.
    ENDIF.
    ASSIGN COMPONENT 'INFO' OF STRUCTURE <ls_commentary> TO FIELD-SYMBOL(<lv_info>).
    IF sy-subrc = 0.
      <lv_info> = 'Classic ALV semantic renderer'.
    ENDIF.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~select_options_restrict.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~free_selections_init.
    IF cv_selection_id IS INITIAL.
      cv_selection_id = 'GGSEL'.
    ENDIF.
    ms_dynamic_selection-selection_id = cv_selection_id.
    capture_dynamic_fields( ct_fields ).
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~free_selections_dialog.
    ms_dynamic_selection-open = abap_true.
    ms_dynamic_selection-as_window = is_request-as_window.
    ms_dynamic_selection-title = COND string(
      WHEN is_request-title IS INITIAL THEN 'Dynamic selections'
      ELSE is_request-title ).
    ms_dynamic_selection-selection_id = is_request-selection_id.
    capture_dynamic_fields( ct_fields ).
    load_dynamic_ranges( ct_field_ranges ).

    IF mv_dynamic_action = 'CANCEL'.
      ms_dynamic_selection-open = abap_false.
      sy-subrc = 2.
      RETURN.
    ENDIF.

    IF mv_dynamic_action = 'APPLY'.
      LOOP AT ms_dynamic_selection-fields ASSIGNING FIELD-SYMBOL(<ls_field>).
        READ TABLE mt_dynamic_input INTO DATA(ls_input)
          WITH KEY name = <ls_field>-name.
        <ls_field>-active = xsdbool(
          sy-subrc = 0 AND ( ls_input-value = 'X' OR ls_input-value = '1'
            OR ls_input-ranges IS NOT INITIAL ) ).
        CLEAR: <ls_field>-sign, <ls_field>-option,
               <ls_field>-low, <ls_field>-high.
        IF sy-subrc = 0 AND ls_input-ranges IS NOT INITIAL.
          READ TABLE ls_input-ranges INTO DATA(ls_range) INDEX 1.
          IF sy-subrc = 0.
            <ls_field>-sign = COND string( WHEN ls_range-sign IS INITIAL THEN 'I' ELSE ls_range-sign ).
            <ls_field>-option = COND string( WHEN ls_range-option IS INITIAL THEN 'EQ' ELSE ls_range-option ).
            <ls_field>-low = ls_range-low.
            <ls_field>-high = ls_range-high.
          ENDIF.
        ENDIF.
      ENDLOOP.
      write_dynamic_ranges( CHANGING ct_ranges = ct_field_ranges ).
      ms_dynamic_selection-open = abap_false.
      sy-subrc = 0.
      RETURN.
    ENDIF.

    cv_active_fields = ms_dynamic_selection-active_fields.
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~free_selections_range_to_where.
    load_dynamic_ranges( it_field_ranges ).
    write_dynamic_where( CHANGING ct_where = ct_where_clauses ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~set_dynamic_selection_request.
    mv_dynamic_action = iv_action.
    mv_dynamic_action = to_upper( mv_dynamic_action ).
    mt_dynamic_input = it_values.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~get_dynamic_selection.
    rs_selection = ms_dynamic_selection.
  ENDMETHOD.

  METHOD capture_dynamic_fields.
    CLEAR ms_dynamic_selection-fields.
    LOOP AT it_fields ASSIGNING FIELD-SYMBOL(<ls_input_field>).
      DATA(lv_table_name) = ``.
      DATA(lv_field_name) = ``.
      ASSIGN COMPONENT 'TABLENAME' OF STRUCTURE <ls_input_field> TO FIELD-SYMBOL(<lv_table_name>).
      IF sy-subrc = 0.
        lv_table_name = <lv_table_name>.
      ENDIF.
      ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_input_field> TO FIELD-SYMBOL(<lv_field_name>).
      IF sy-subrc = 0.
        lv_field_name = <lv_field_name>.
      ENDIF.
      IF lv_field_name IS INITIAL.
        CONTINUE.
      ENDIF.
      APPEND VALUE #(
        table_name = lv_table_name
        name       = lv_field_name
        text       = |{ lv_table_name }-{ lv_field_name }|
        sign       = 'I'
        option     = 'EQ' ) TO ms_dynamic_selection-fields.
    ENDLOOP.
    IF ms_dynamic_selection-fields IS INITIAL.
      APPEND VALUE #( table_name = 'T100' name = 'SPRAS' text = 'T100-SPRAS' sign = 'I' option = 'EQ' ) TO ms_dynamic_selection-fields.
      APPEND VALUE #( table_name = 'T100' name = 'ARBGB' text = 'T100-ARBGB' sign = 'I' option = 'EQ' ) TO ms_dynamic_selection-fields.
      APPEND VALUE #( table_name = 'T100' name = 'MSGNR' text = 'T100-MSGNR' sign = 'I' option = 'EQ' ) TO ms_dynamic_selection-fields.
    ENDIF.
  ENDMETHOD.

  METHOD capture_popup_fields.
    CLEAR ms_popup-fields.
    LOOP AT it_fields ASSIGNING FIELD-SYMBOL(<ls_field>).
      DATA(lv_name) = ``.
      DATA(lv_text) = ``.
      DATA(lv_value) = ``.
      ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_field> TO FIELD-SYMBOL(<lv_name>).
      IF sy-subrc = 0.
        lv_name = <lv_name>.
      ENDIF.
      ASSIGN COMPONENT 'FIELDTEXT' OF STRUCTURE <ls_field> TO FIELD-SYMBOL(<lv_text>).
      IF sy-subrc = 0.
        lv_text = <lv_text>.
      ENDIF.
      ASSIGN COMPONENT 'VALUE' OF STRUCTURE <ls_field> TO FIELD-SYMBOL(<lv_value>).
      IF sy-subrc = 0.
        lv_value = <lv_value>.
      ENDIF.
      APPEND VALUE #( name = lv_name text = lv_text value = lv_value ) TO ms_popup-fields.
    ENDLOOP.
  ENDMETHOD.

  METHOD load_dynamic_ranges.
    FIELD-SYMBOLS <lt_ranges> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_range_group> TYPE any.
    FIELD-SYMBOLS <lt_field_ranges> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_field_range> TYPE any.
    FIELD-SYMBOLS <lt_selopts> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_selopt> TYPE any.
    FIELD-SYMBOLS <ls_field> TYPE zif_gg_compatibility_v1=>ty_dynamic_selection_field.
    FIELD-SYMBOLS <lv_table_name> TYPE any.
    FIELD-SYMBOLS <lv_field_name> TYPE any.
    FIELD-SYMBOLS <lv_sign> TYPE any.
    FIELD-SYMBOLS <lv_option> TYPE any.
    FIELD-SYMBOLS <lv_low> TYPE any.
    FIELD-SYMBOLS <lv_high> TYPE any.
    ASSIGN it_ranges TO <lt_ranges>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT <lt_ranges> ASSIGNING <ls_range_group>.
      DATA(lv_table_name) = ``.
      ASSIGN COMPONENT 'TABLENAME' OF STRUCTURE <ls_range_group> TO <lv_table_name>.
      IF sy-subrc = 0.
        lv_table_name = <lv_table_name>.
      ENDIF.
      ASSIGN COMPONENT 'FRANGE_T' OF STRUCTURE <ls_range_group> TO <lt_field_ranges>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      LOOP AT <lt_field_ranges> ASSIGNING <ls_field_range>.
        DATA(lv_field_name) = ``.
        ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_field_range> TO <lv_field_name>.
        IF sy-subrc = 0.
          lv_field_name = <lv_field_name>.
        ENDIF.
        ASSIGN COMPONENT 'SELOPT_T' OF STRUCTURE <ls_field_range> TO <lt_selopts>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        UNASSIGN <ls_selopt>.
        LOOP AT <lt_selopts> ASSIGNING <ls_selopt>.
          EXIT.
        ENDLOOP.
        IF <ls_selopt> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.
        READ TABLE ms_dynamic_selection-fields ASSIGNING <ls_field>
          WITH KEY table_name = lv_table_name name = lv_field_name.
        IF sy-subrc <> 0.
          APPEND VALUE #( table_name = lv_table_name name = lv_field_name text = |{ lv_table_name }-{ lv_field_name }| )
            TO ms_dynamic_selection-fields.
          READ TABLE ms_dynamic_selection-fields ASSIGNING <ls_field>
            WITH KEY table_name = lv_table_name name = lv_field_name.
        ENDIF.
        <ls_field>-active = abap_true.
        ASSIGN COMPONENT 'SIGN' OF STRUCTURE <ls_selopt> TO <lv_sign>.
        IF sy-subrc = 0.
          <ls_field>-sign = <lv_sign>.
        ENDIF.
        ASSIGN COMPONENT 'OPTION' OF STRUCTURE <ls_selopt> TO <lv_option>.
        IF sy-subrc = 0.
          <ls_field>-option = <lv_option>.
        ENDIF.
        ASSIGN COMPONENT 'LOW' OF STRUCTURE <ls_selopt> TO <lv_low>.
        IF sy-subrc = 0.
          <ls_field>-low = <lv_low>.
        ENDIF.
        ASSIGN COMPONENT 'HIGH' OF STRUCTURE <ls_selopt> TO <lv_high>.
        IF sy-subrc = 0.
          <ls_field>-high = <lv_high>.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    ms_dynamic_selection-active_fields = 0.
    LOOP AT ms_dynamic_selection-fields INTO DATA(ls_active_field) WHERE active = abap_true.
      ms_dynamic_selection-active_fields = ms_dynamic_selection-active_fields + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD write_dynamic_ranges.
    FIELD-SYMBOLS <lt_ranges> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_group> TYPE any.
    FIELD-SYMBOLS <lt_franges> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_frange> TYPE any.
    FIELD-SYMBOLS <lt_options> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_option> TYPE any.
    FIELD-SYMBOLS <lv_group_table> TYPE any.
    FIELD-SYMBOLS <lv_frange_field> TYPE any.
    FIELD-SYMBOLS <lv_option_sign> TYPE any.
    FIELD-SYMBOLS <lv_option_option> TYPE any.
    FIELD-SYMBOLS <lv_option_low> TYPE any.
    FIELD-SYMBOLS <lv_option_high> TYPE any.
    ASSIGN ct_ranges TO <lt_ranges>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CLEAR <lt_ranges>.
    LOOP AT ms_dynamic_selection-fields INTO DATA(ls_field) WHERE active = abap_true.
      APPEND INITIAL LINE TO <lt_ranges> ASSIGNING <ls_group>.
      ASSIGN COMPONENT 'TABLENAME' OF STRUCTURE <ls_group> TO <lv_group_table>.
      IF sy-subrc = 0.
        <lv_group_table> = ls_field-table_name.
      ENDIF.
      ASSIGN COMPONENT 'FRANGE_T' OF STRUCTURE <ls_group> TO <lt_franges>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      APPEND INITIAL LINE TO <lt_franges> ASSIGNING <ls_frange>.
      ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE <ls_frange> TO <lv_frange_field>.
      IF sy-subrc = 0.
        <lv_frange_field> = ls_field-name.
      ENDIF.
      ASSIGN COMPONENT 'SELOPT_T' OF STRUCTURE <ls_frange> TO <lt_options>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      APPEND INITIAL LINE TO <lt_options> ASSIGNING <ls_option>.
      ASSIGN COMPONENT 'SIGN' OF STRUCTURE <ls_option> TO <lv_option_sign>.
      IF sy-subrc = 0.
        <lv_option_sign> = COND string( WHEN ls_field-sign IS INITIAL THEN 'I' ELSE ls_field-sign ).
      ENDIF.
      ASSIGN COMPONENT 'OPTION' OF STRUCTURE <ls_option> TO <lv_option_option>.
      IF sy-subrc = 0.
        <lv_option_option> = COND string( WHEN ls_field-option IS INITIAL THEN 'EQ' ELSE ls_field-option ).
      ENDIF.
      ASSIGN COMPONENT 'LOW' OF STRUCTURE <ls_option> TO <lv_option_low>.
      IF sy-subrc = 0.
        <lv_option_low> = ls_field-low.
      ENDIF.
      ASSIGN COMPONENT 'HIGH' OF STRUCTURE <ls_option> TO <lv_option_high>.
      IF sy-subrc = 0.
        <lv_option_high> = ls_field-high.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD write_dynamic_where.
    FIELD-SYMBOLS <lt_where> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_where> TYPE any.
    FIELD-SYMBOLS <lt_where_lines> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_where_line> TYPE any.
    FIELD-SYMBOLS <lv_where_table> TYPE any.
    FIELD-SYMBOLS <lv_where_line> TYPE any.
    ASSIGN ct_where TO <lt_where>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CLEAR <lt_where>.
    LOOP AT ms_dynamic_selection-fields INTO DATA(ls_field) WHERE active = abap_true.
      IF ls_field-low IS INITIAL AND ls_field-high IS INITIAL.
        CONTINUE.
      ENDIF.
      APPEND INITIAL LINE TO <lt_where> ASSIGNING <ls_where>.
      ASSIGN COMPONENT 'TABLENAME' OF STRUCTURE <ls_where> TO <lv_where_table>.
      IF sy-subrc = 0.
        <lv_where_table> = ls_field-table_name.
      ENDIF.
      ASSIGN COMPONENT 'WHERE_TAB' OF STRUCTURE <ls_where> TO <lt_where_lines>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      APPEND INITIAL LINE TO <lt_where_lines> ASSIGNING <ls_where_line>.
      ASSIGN COMPONENT 'LINE' OF STRUCTURE <ls_where_line> TO <lv_where_line>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      DATA(lv_expression) = COND string(
        WHEN ls_field-high IS INITIAL
        THEN |{ ls_field-name } { COND string( WHEN ls_field-option = 'EQ' OR ls_field-option IS INITIAL THEN '=' ELSE ls_field-option ) } '{ ls_field-low }'|
        ELSE |{ ls_field-name } BETWEEN '{ ls_field-low }' AND '{ ls_field-high }'| ).
      IF ls_field-sign = 'E'.
        lv_expression = |NOT ( { lv_expression } )|.
      ENDIF.
      <lv_where_line> = lv_expression.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~set_selection_context.
    mv_context_report = iv_report.
* Only input fields, the ones with a state, are selections; a tab label in the
* values is not.
    CLEAR mt_context_values.
    LOOP AT it_values INTO DATA(ls_value).
      IF it_states IS INITIAL OR line_exists( it_states[ name = ls_value-name ] ).
        INSERT ls_value INTO TABLE mt_context_values.
      ENDIF.
    ENDLOOP.
    mt_context_states = it_states.
    mv_context_screen = iv_screen.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~selection_table_to_values.
    DATA lt_selection TYPE zif_gg_compatibility_v1=>ty_variant_parameters.
    lt_selection = it_selection.
    rt_values = table_to_values( it_table = lt_selection ).
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_refresh.
    CLEAR ct_selection.
    IF mv_context_report IS INITIAL OR mt_context_values IS INITIAL.
      sy-subrc = 4.
      RETURN.
    ENDIF.
    values_to_table(
      EXPORTING
        it_values = mt_context_values
      CHANGING
        ct_table  = ct_selection ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_catalog.
    DATA(lv_report) = is_request-report.
    IF lv_report IS INITIAL.
      lv_report = mv_context_report.
    ENDIF.
    rv_variant = zcl_gg_host_variant=>first_name(
      iv_report = lv_report
      iv_owner  = 'GG_BROWSER' ).
    sy-subrc = COND #( WHEN rv_variant IS INITIAL THEN 4 ELSE 0 ).
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_contents.
    DATA(lv_report) = is_request-report.
    IF lv_report IS INITIAL.
      lv_report = mv_context_report.
    ENDIF.
    DATA(ls_record) = zcl_gg_host_variant=>load_record(
      iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
      iv_report = lv_report
      iv_owner  = 'GG_BROWSER' ).
    IF ls_record-name IS INITIAL.
      CLEAR ct_contents.
      sy-subrc = 4.
      RETURN.
    ENDIF.
    values_to_table(
      EXPORTING
        it_values = ls_record-values
      CHANGING
        ct_table  = ct_contents ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_create.
    DATA(lv_report) = is_request-report.
    IF lv_report IS INITIAL.
      lv_report = mv_context_report.
    ENDIF.
    IF zcl_gg_host_variant=>exists(
        iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
        iv_report = lv_report
        iv_owner  = 'GG_BROWSER' ) = abap_true.
      sy-subrc = 7.
      RETURN.
    ENDIF.
    DATA(lt_values) = mt_context_values.
    IF lt_values IS INITIAL.
      lt_values = table_to_values( it_table = ct_contents ).
    ENDIF.
    zcl_gg_host_variant=>save(
      iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
      it_values = lt_values
      iv_report = lv_report
      iv_owner  = 'GG_BROWSER'
      it_states = mt_context_states
      iv_screen = mv_context_screen ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_change.
    DATA(lv_report) = is_request-report.
    IF lv_report IS INITIAL.
      lv_report = mv_context_report.
    ENDIF.
    IF zcl_gg_host_variant=>exists(
        iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
        iv_report = lv_report
        iv_owner  = 'GG_BROWSER' ) = abap_false.
      sy-subrc = 7.
      RETURN.
    ENDIF.
    DATA(lt_values) = mt_context_values.
    IF lt_values IS INITIAL.
      lt_values = table_to_values( it_table = ct_contents ).
    ENDIF.
    zcl_gg_host_variant=>save(
      iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
      it_values = lt_values
      iv_report = lv_report
      iv_owner  = 'GG_BROWSER'
      it_states = mt_context_states
      iv_screen = mv_context_screen ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~variant_delete.
    DATA(lv_report) = is_request-report.
    IF lv_report IS INITIAL.
      lv_report = mv_context_report.
    ENDIF.
    IF zcl_gg_host_variant=>exists(
        iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
        iv_report = lv_report
        iv_owner  = 'GG_BROWSER' ) = abap_false.
      sy-subrc = 6.
      RETURN.
    ENDIF.
    zcl_gg_host_variant=>delete(
      iv_name   = CONV zif_gg_session_types_v1=>ty_variant( is_request-variant )
      iv_report = lv_report
      iv_owner  = 'GG_BROWSER' ).
    sy-subrc = 0.
  ENDMETHOD.

  METHOD append_parameter.
    APPEND VALUE #( selname = iv_name
                    kind    = iv_kind
                    sign    = iv_sign
                    option  = iv_option
                    low     = iv_low
                    high    = iv_high ) TO ct_table.
  ENDMETHOD.

  METHOD values_to_table.
    CLEAR ct_table.
    LOOP AT it_values INTO DATA(ls_value).
      IF ls_value-ranges IS INITIAL.
        APPEND VALUE #( selname = ls_value-name
                        kind    = 'P'
                        sign    = 'I'
                        option  = 'EQ'
                        low     = ls_value-value
                        high    = '' ) TO ct_table.
      ELSE.
        LOOP AT ls_value-ranges INTO DATA(ls_range).
          APPEND VALUE #( selname = ls_value-name
                          kind    = 'S'
                          sign    = ls_range-sign
                          option  = ls_range-option
                          low     = ls_range-low
                          high    = ls_range-high ) TO ct_table.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD table_to_values.
    DATA lv_name TYPE string.
    DATA lv_kind TYPE string.
    DATA lv_sign TYPE string.
    DATA lv_option TYPE string.
    DATA lv_low TYPE string.
    DATA lv_high TYPE string.

    LOOP AT it_table INTO DATA(ls_row).
      CLEAR: lv_name, lv_kind, lv_sign, lv_option, lv_low, lv_high.
      lv_name = ls_row-selname.
      IF lv_name IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_kind = to_upper( ls_row-kind ).
      lv_sign = ls_row-sign.
      lv_option = ls_row-option.
      lv_low = ls_row-low.
      lv_high = ls_row-high.

      READ TABLE rt_values ASSIGNING FIELD-SYMBOL(<ls_value>)
        WITH KEY name = lv_name.
      IF sy-subrc <> 0.
        INSERT VALUE #( name = lv_name )
          INTO TABLE rt_values.
        READ TABLE rt_values ASSIGNING <ls_value>
          WITH KEY name = lv_name.
      ENDIF.
      IF lv_kind = 'S'.
        APPEND VALUE #(
          sign   = lv_sign
          option = lv_option
          low    = lv_low
          high   = lv_high ) TO <ls_value>-ranges.
      ELSE.
        <ls_value>-value = lv_low.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD render_classic_table.
    DATA lo_salv TYPE REF TO cl_salv_table.
    DATA lv_title TYPE string.
    CLEAR ev_html.
    lv_title = COND string( WHEN is_request-grid_title IS INITIAL
                            THEN is_request-title
                            ELSE is_request-grid_title ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            list_display = abap_true
          IMPORTING
            r_salv_table = lo_salv
          CHANGING
            t_table      = ct_outtab ).
        lo_salv->set_list_header( lv_title ).
        ev_html = lo_salv->get_html( ).
      CATCH cx_salv_error cx_salv_no_check cx_salv_method_not_supported INTO DATA(lx_error).
        ev_html = |<p data-native-capability="unavailable">Classic ALV semantic renderer failed safely: { zcl_gg_gui_runtime=>escape_html( lx_error->get_text( ) ) }</p>|.
    ENDTRY.
  ENDMETHOD.

  METHOD append_classic_event.
    APPEND INITIAL LINE TO ct_events ASSIGNING FIELD-SYMBOL(<ls_event>).
    ASSIGN COMPONENT 'NAME' OF STRUCTURE <ls_event> TO FIELD-SYMBOL(<lv_name>).
    IF sy-subrc = 0.
      <lv_name> = iv_name.
    ENDIF.
    ASSIGN COMPONENT 'EVENT' OF STRUCTURE <ls_event> TO FIELD-SYMBOL(<lv_event>).
    IF sy-subrc = 0.
      <lv_event> = iv_name.
    ENDIF.
    ASSIGN COMPONENT 'FORM' OF STRUCTURE <ls_event> TO FIELD-SYMBOL(<lv_form>).
    IF sy-subrc = 0.
      <lv_form> = iv_name.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~xstring_to_binary.
    CLEAR cv_output_length.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~create_url.
    cv_url = |gg-data:{ is_request-type }/{ is_request-subtype }|.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~publish_url.
    rv_url = |gg-published:{ iv_object }|.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~set_parameter.
    READ TABLE mt_parameters ASSIGNING FIELD-SYMBOL(<ls_parameter>)
      WITH KEY id = iv_id.
    IF sy-subrc <> 0.
      APPEND VALUE #( id = iv_id value = iv_value ) TO mt_parameters.
    ELSE.
      <ls_parameter>-value = iv_value.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~get_parameter.
    READ TABLE mt_parameters INTO DATA(ls_parameter)
      WITH KEY id = iv_id.
    IF sy-subrc = 0.
      rv_value = ls_parameter-value.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~authority_check.
    rv_authorized = abap_false.
  ENDMETHOD.

  METHOD zif_gg_compatibility_v1~supports.
    rv_supported = abap_false.
    CASE to_upper( iv_family ).
      WHEN 'POPUP' OR 'DIALOG' OR 'ALV' OR 'DYNAMIC_SELECTION' OR 'F4'
          OR 'VARIANT' OR 'LIST_NAVIGATION' OR 'FRONTEND'
          OR 'MEMORY' OR 'AUTHORITY'.
        rv_supported = abap_true.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

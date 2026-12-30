REPORT zgg_ex_255.

* A dynamic document is built from texts, tables, links and forms. Its elements
* tell the program what the user does with them.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS texts.
    METHODS columns.
    METHODS cells.
    METHODS links.
    METHODS form.
    METHODS split.
    METHODS toggle.
    METHODS lock.
    METHODS reset.
    METHODS nowhere.
    METHODS print.

  PRIVATE SECTION.
    DATA mo_document TYPE REF TO cl_dd_document.
    DATA mo_input TYPE REF TO cl_dd_input_element.
    DATA mo_select TYPE REF TO cl_dd_select_element.
    DATA mo_button TYPE REF TO cl_dd_button_element.
    DATA mo_form TYPE REF TO cl_dd_form_area.
    DATA mo_result TYPE REF TO cl_dd_area.

    METHODS start
      IMPORTING
        title TYPE sdydo_text_element.

    METHODS show.

    METHODS on_link FOR EVENT clicked OF cl_dd_link_element
      IMPORTING sender.
    METHODS on_enter FOR EVENT entered OF cl_dd_input_element
      IMPORTING sender.
    METHODS on_help FOR EVENT help_f1 OF cl_dd_input_element
      IMPORTING sender.
    METHODS on_select FOR EVENT selected OF cl_dd_select_element
      IMPORTING sender.
    METHODS on_button FOR EVENT clicked OF cl_dd_button_element
      IMPORTING sender.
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
    WHEN 'TEXTS'.
      go_model->texts( ).
    WHEN 'TABLE'.
      go_model->columns( ).
    WHEN 'LIGHT'.
      go_model->cells( ).
    WHEN 'LINKS'.
      go_model->links( ).
    WHEN 'FORM'.
      go_model->form( ).
    WHEN 'SPLIT'.
      go_model->split( ).
    WHEN 'TOGGLE'.
      go_model->toggle( ).
    WHEN 'LOCK'.
      go_model->lock( ).
    WHEN 'RESET'.
      go_model->reset( ).
    WHEN 'EMPTY'.
      go_model->nowhere( ).
    WHEN 'PRINT'.
      go_model->print( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_document = NEW #( background_color = cl_dd_area=>col_background_level2 ).
    texts( ).
  ENDMETHOD.

  METHOD start.
    mo_document->initialize_document( ).
    mo_document->add_text( text      = title
                           sap_style = 'heading' ).
    mo_document->new_line( ).
    mo_document->underline( ).
  ENDMETHOD.

  METHOD show.
    mo_document->display_document(
      EXPORTING
        container          = 'CC_MAIN'
        reuse_control      = abap_true
        reuse_registration = abap_false
      EXCEPTIONS
        html_display_error = 1 ).
    IF sy-subrc <> 0.
      gv_state = 'Not displayed'.
    ENDIF.
  ENDMETHOD.

  METHOD texts.
    DATA lt_lines TYPE sdydo_text_table.

    start( 'Texts' ).
    lt_lines = VALUE #( ( 'Line 1' ) ( 'Line 2' ) ).
    mo_document->add_text( text_table = lt_lines ).
    mo_document->new_line( repeat = 1 ).
    mo_document->add_text( text_table = lt_lines
                           fix_lines  = abap_true ).
    mo_document->new_line( ).
    mo_document->add_text( text         = 'Strong'
                           sap_emphasis = cl_dd_area=>strong
                           sap_fontsize = cl_dd_area=>large ).
    mo_document->add_gap( width = 5 ).
    mo_document->add_text( text         = 'Emphasis'
                           sap_emphasis = 'emphasis' ).
    mo_document->add_gap( width_like = 'Gap' ).
    mo_document->add_text( text          = 'Serif'
                           sap_fontstyle = cl_dd_area=>serif
                           sap_color     = cl_dd_area=>list_negative_int
                           a11y_tooltip  = 'Another font' ).
    mo_document->new_line( ).
    mo_document->no_linebreak( start = abap_true ).
    mo_document->add_text( text = 'One line' ).
    mo_document->no_linebreak( end = abap_true ).
    mo_document->add_text_as_heading( text          = 'Section'
                                      heading_level = 2 ).
    mo_document->add_icon( sap_icon         = 'ICON_OKAY'
                           sap_size         = cl_dd_area=>large
                           alternative_text = 'Done' ).
    show( ).
  ENDMETHOD.

  METHOD columns.
    DATA lo_table TYPE REF TO cl_dd_table_element.
    DATA lo_flight TYPE REF TO cl_dd_area.
    DATA lo_seats TYPE REF TO cl_dd_area.
    DATA lo_note TYPE REF TO cl_dd_area.

    start( 'Table' ).
    mo_document->add_table(
      EXPORTING
        no_of_columns               = 3
        with_heading                = abap_true
        cell_background_transparent = abap_false
        width                       = '100%'
        a11y_label                  = 'Flights'
      IMPORTING
        table                       = lo_table ).
    lo_table->add_column(
      EXPORTING
        heading = 'Flight'
        width   = '30%'
      IMPORTING
        column  = lo_flight ).
    lo_table->add_column(
      EXPORTING
        heading = 'Seats'
      IMPORTING
        column  = lo_seats ).
    lo_table->add_column(
      EXPORTING
        heading = 'Note'
      IMPORTING
        column  = lo_note ).
    lo_table->set_column_style( col_no    = 1
                                sap_color = cl_dd_area=>list_key ).
    lo_table->set_column_style( col_no     = 2
                                sap_align  = 'right'
                                sap_valign = 'top' ).
    lo_table->span_rows( col_with_span = lo_note
                         no_of_rows    = 2 ).
    lo_flight->add_text( text = 'LH 400' ).
    lo_seats->add_text( text = '12' ).
    lo_note->add_text( text = 'Two flights a day' ).
    lo_table->new_row( sap_color = cl_dd_area=>list_positive ).
    lo_flight->add_text( text = 'LH 402' ).
    lo_seats->add_text( text = '7' ).
    lo_table->new_row( ).
    lo_table->span_columns( col_start_span = lo_flight
                            no_of_cols     = 3 ).
    lo_flight->add_text( text = 'No more flights' ).
    lo_table->set_row_style( row_no       = 3
                             sap_emphasis = cl_dd_area=>strong ).
    show( ).
  ENDMETHOD.

  METHOD cells.
    DATA lo_area TYPE REF TO cl_dd_table_area.
    DATA lo_link TYPE REF TO cl_dd_link_element.

    start( 'Light table' ).
    mo_document->add_table(
      EXPORTING
        no_of_columns = 3
        border        = '0'
      IMPORTING
        tablearea     = lo_area ).
    lo_area->add_heading( 'Name' ).
    lo_area->add_heading( 'State' ).
    lo_area->add_heading( 'Action' ).
    lo_area->new_row( ).
    lo_area->span_rows( col_with_span = 1
                        no_of_rows    = 2 ).
    lo_area->add_text( text      = 'Engine'
                       sap_color = cl_dd_area=>list_key_int ).
    lo_area->add_icon( sap_icon = 'ICON_OKAY' ).
    lo_area->add_link(
      EXPORTING
        text = 'Check'
        name = 'ENGINE'
      IMPORTING
        link = lo_link ).
    SET HANDLER on_link FOR lo_link.
    lo_area->new_row( ).
    lo_area->add_text( text = 'Oil' ).
    lo_area->add_text( text = 'Refill' ).
    lo_area->new_row( sap_color = cl_dd_area=>list_total ).
    lo_area->span_columns( col_start_span = 1
                           no_of_cols     = 3 ).
    lo_area->add_text( text = 'All checked' ).
    show( ).
  ENDMETHOD.

  METHOD links.
    DATA lo_link TYPE REF TO cl_dd_link_element.

    start( 'Links' ).
    mo_document->add_link(
      EXPORTING
        text    = 'Details <1>'
        name    = 'DETAILS'
        tooltip = 'Shows the details'
      IMPORTING
        link    = lo_link ).
    SET HANDLER on_link FOR lo_link.
    mo_document->new_line( ).
    mo_document->add_link( text = 'Web page'
                           url  = 'https://example.com/flights' ).
    mo_document->new_line( ).
    mo_document->add_link( text                   = 'To the end'
                           destination_in_doc_set = 'end' ).
    mo_document->new_line( repeat = 60 ).
    mo_document->add_link( destination_in_doc_pos = 'end' ).
    mo_document->add_text( text = 'The end' ).
    show( ).
  ENDMETHOD.

  METHOD form.
    start( 'Form' ).
    mo_document->add_form( IMPORTING formarea = mo_form ).
    mo_form->line_with_layout( start = abap_true ).
    mo_form->add_text( text = 'City:' ).
    mo_form->add_gap( width = 2 ).
    mo_form->add_input_element(
      EXPORTING
        name          = 'CITY'
        value         = 'Berlin'
        size          = 20
        maxlength     = 10
        a11y_label    = 'City'
      IMPORTING
        input_element = mo_input ).
    SET HANDLER on_enter FOR mo_input.
    SET HANDLER on_help FOR mo_input.
    mo_input->set_focus( ).
    mo_form->add_select_element(
      EXPORTING
        name           = 'CLASS'
        value          = 'C'
        options        = VALUE #( ( value = 'Y'
                                    text  = 'Economy' )
                                  ( value = 'C'
                                    text  = 'Business' ) )
        a11y_label     = 'Class'
      IMPORTING
        select_element = mo_select ).
    SET HANDLER on_select FOR mo_select.
    mo_form->add_button(
      EXPORTING
        label    = 'Book'
        sap_icon = 'ICON_EXECUTE_OBJECT'
        tooltip  = 'Books the flight'
        name     = 'BOOK'
      IMPORTING
        button   = mo_button ).
    SET HANDLER on_button FOR mo_button.
    mo_form->line_with_layout( end = abap_true ).
    show( ).
  ENDMETHOD.

  METHOD split.
    start( 'Two parts' ).
    mo_document->vertical_split(
      EXPORTING
        split_area  = mo_document
        split_width = '30%'
      IMPORTING
        right_area  = mo_result ).
    mo_document->add_text( text = 'Left' ).
    mo_result->add_text( text = 'Right' ).
    show( ).
  ENDMETHOD.

  METHOD toggle.
    IF mo_input IS BOUND.
      mo_input->set_display( suppress_display = xsdbool( mo_input->display_suppressed = abap_false ) ).
      show( ).
    ENDIF.
  ENDMETHOD.

  METHOD lock.
    IF mo_form IS BOUND.
      mo_form->disable_button( mo_button ).
      mo_input->set_display( read_only = abap_true
                             maxlength = 4 ).
      mo_select->set_display( disabled = abap_true ).
      show( ).
    ENDIF.
  ENDMETHOD.

  METHOD reset.
    IF mo_input IS BOUND.
      mo_input->set_value( 'Rome' ).
      mo_select->set_value( 'Y' ).
      mo_button->enable_button( ).
      mo_input->set_display( read_only = abap_false ).
      mo_select->set_display( disabled = abap_false ).
      show( ).
    ENDIF.
  ENDMETHOD.

  METHOD nowhere.
    DATA(lo_document) = NEW cl_dd_document( ).
    lo_document->add_text( text = 'Unseen' ).
    lo_document->display_document( EXCEPTIONS html_display_error = 1 ).
    gv_state = |Display ended with { sy-subrc }|.
  ENDMETHOD.

  METHOD print.
    DATA(lo_document) = NEW cl_dd_document( ).
    lo_document->print_document( EXCEPTIONS html_print_error = 1 ).
    gv_state = |Print ended with { sy-subrc }|.
  ENDMETHOD.

  METHOD on_link.
    gv_state = |Link { sender->name }|.
  ENDMETHOD.

  METHOD on_enter.
    gv_state = |Enter in { sender->name }: { sender->value }|.
  ENDMETHOD.

  METHOD on_help.
    gv_state = |Help for { sender->name }|.
  ENDMETHOD.

  METHOD on_select.
    gv_state = |Selected { sender->value }|.
  ENDMETHOD.

  METHOD on_button.
    gv_state = |{ sender->name } { mo_input->value } { mo_select->value }|.
  ENDMETHOD.
ENDCLASS.

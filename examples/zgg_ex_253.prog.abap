REPORT zgg_ex_253.

* Programs keep temporary files on the frontend: they ask for its directories,
* write, copy, list and read files there, and delete them again.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS paths.
    METHODS write.
    METHODS extend.
    METHODS copy.
    METHODS list.
    METHODS size.
    METHODS load.
    METHODS open.
    METHODS delete.
    METHODS make.
    METHODS drop.
    METHODS browse.
    METHODS clip.
    METHODS computer.

  PRIVATE SECTION.
    DATA mv_directory TYPE string.
    DATA mv_file TYPE string.

    METHODS save
      IMPORTING
        text   TYPE string
        append TYPE abap_bool.

    METHODS clean_up.

    METHODS last_part
      IMPORTING
        path        TYPE string
      RETURNING
        VALUE(part) TYPE string.

    METHODS result
      IMPORTING
        action TYPE string
        subrc  TYPE sy-subrc.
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
    WHEN 'PATHS'.
      go_model->paths( ).
    WHEN 'WRITE'.
      go_model->write( ).
    WHEN 'ADD'.
      go_model->extend( ).
    WHEN 'COPY'.
      go_model->copy( ).
    WHEN 'LIST'.
      go_model->list( ).
    WHEN 'SIZE'.
      go_model->size( ).
    WHEN 'LOAD'.
      go_model->load( ).
    WHEN 'OPEN'.
      go_model->open( ).
    WHEN 'DEL'.
      go_model->delete( ).
    WHEN 'MKDIR'.
      go_model->make( ).
    WHEN 'RMDIR'.
      go_model->drop( ).
    WHEN 'BROWSE'.
      go_model->browse( ).
    WHEN 'CLIP'.
      go_model->clip( ).
    WHEN 'PC'.
      go_model->computer( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lv_temp TYPE string.
    DATA lv_separator TYPE c LENGTH 1.

    cl_gui_frontend_services=>get_temp_directory( CHANGING temp_dir = lv_temp ).
    cl_gui_frontend_services=>get_file_separator( CHANGING file_separator = lv_separator ).
    cl_gui_cfw=>flush( ).
    mv_directory = |{ lv_temp }{ lv_separator }flights|.
    mv_file = |{ mv_directory }{ lv_separator }plan.txt|.
    clean_up( ).
  ENDMETHOD.

  METHOD clean_up.
* Files stay on the frontend when a program ends.
    DATA lt_files TYPE STANDARD TABLE OF file_info WITH DEFAULT KEY.
    DATA lv_count TYPE i.
    DATA lv_rc TYPE i.

    IF cl_gui_frontend_services=>directory_exist( mv_directory ) = abap_false.
      RETURN.
    ENDIF.
    cl_gui_frontend_services=>directory_list_files(
      EXPORTING
        directory  = mv_directory
      CHANGING
        file_table = lt_files
        count      = lv_count ).
    LOOP AT lt_files INTO DATA(ls_file).
      cl_gui_frontend_services=>file_delete(
        EXPORTING
          filename = |{ mv_directory }/{ ls_file-filename }|
        CHANGING
          rc       = lv_rc ).
    ENDLOOP.
    cl_gui_frontend_services=>directory_delete(
      EXPORTING
        directory = mv_directory
      CHANGING
        rc        = lv_rc ).
  ENDMETHOD.

  METHOD result.
    gv_state = |{ action }: { COND string( WHEN subrc = 0 THEN `done` ELSE |exception { subrc }| ) }|.
  ENDMETHOD.

  METHOD last_part.
    part = substring_after( val = path
                            sub = `/`
                            occ = -1 ).
  ENDMETHOD.

  METHOD paths.
    DATA lv_desktop TYPE string.
    DATA lv_work TYPE string.
    DATA lv_upload TYPE string.
    DATA lv_download TYPE string.
    DATA lv_current TYPE string.
    DATA lv_rc TYPE i.

    cl_gui_frontend_services=>get_desktop_directory( CHANGING desktop_directory = lv_desktop ).
    cl_gui_frontend_services=>get_sapgui_workdir( CHANGING sapworkdir = lv_work ).
    cl_gui_frontend_services=>get_upload_download_path(
      CHANGING
        upload_path   = lv_upload
        download_path = lv_download ).
    cl_gui_frontend_services=>directory_set_current(
      EXPORTING
        current_directory = lv_desktop
      CHANGING
        rc                = lv_rc ).
    cl_gui_frontend_services=>directory_get_current( CHANGING current_directory = lv_current ).
    gv_state = |{ last_part( lv_desktop ) } { last_part( lv_work ) }|
      && | { xsdbool( lv_upload = lv_work AND lv_download = lv_work ) }{ xsdbool( lv_current = lv_desktop ) }|.
    cl_gui_frontend_services=>directory_set_current(
      EXPORTING
        current_directory = lv_work
      CHANGING
        rc                = lv_rc ).
  ENDMETHOD.

  METHOD save.
    DATA lt_lines TYPE string_table.

    APPEND text TO lt_lines.
    cl_gui_frontend_services=>gui_download(
      EXPORTING
        filename = mv_file
        append   = append
      CHANGING
        data_tab = lt_lines
      EXCEPTIONS
        OTHERS   = 1 ).
  ENDMETHOD.

  METHOD write.
    save( text   = `LH 0400`
          append = abap_false ).
    gv_state = |Written: { cl_gui_frontend_services=>file_exist( mv_file ) }|.
  ENDMETHOD.

  METHOD extend.
    save( text   = `SK 0901`
          append = abap_true ).
    gv_state = `Line appended`.
  ENDMETHOD.

  METHOD copy.
    cl_gui_frontend_services=>file_copy(
      EXPORTING
        source             = mv_file
        destination        = |{ mv_directory }/copy.txt|
      EXCEPTIONS
        file_not_found     = 1
        destination_exists = 2
        path_not_found     = 3
        OTHERS             = 4 ).
    result( action = `Copy`
            subrc  = sy-subrc ).
  ENDMETHOD.

  METHOD list.
    DATA lt_files TYPE STANDARD TABLE OF file_info WITH DEFAULT KEY.
    DATA lv_count TYPE i.

    cl_gui_frontend_services=>directory_list_files(
      EXPORTING
        directory  = mv_directory
        filter     = '*.TXT'
        files_only = abap_true
      CHANGING
        file_table = lt_files
        count      = lv_count
      EXCEPTIONS
        OTHERS     = 1 ).
    gv_state = |{ lv_count } files:|.
    LOOP AT lt_files INTO DATA(ls_file).
      gv_state = |{ gv_state } { ls_file-filename } ({ ls_file-filelength })|.
    ENDLOOP.
  ENDMETHOD.

  METHOD size.
    DATA lv_size TYPE i.

    cl_gui_frontend_services=>file_get_size(
      EXPORTING
        file_name            = mv_file
      IMPORTING
        file_size            = lv_size
      EXCEPTIONS
        file_get_size_failed = 1
        OTHERS               = 2 ).
    gv_state = COND #( WHEN sy-subrc = 0 THEN |{ lv_size } bytes| ELSE `No size` ).
  ENDMETHOD.

  METHOD load.
    DATA lt_lines TYPE string_table.

    cl_gui_frontend_services=>gui_upload(
      EXPORTING
        filename = mv_file
      CHANGING
        data_tab = lt_lines
      EXCEPTIONS
        OTHERS   = 1 ).
    gv_state = COND #( WHEN sy-subrc = 0 THEN concat_lines_of( table = lt_lines
                                                               sep   = ` / ` )
                       ELSE `Cannot open` ).
  ENDMETHOD.

  METHOD open.
    cl_gui_frontend_services=>execute(
      EXPORTING
        document       = mv_file
      EXCEPTIONS
        file_not_found = 1
        OTHERS         = 2 ).
    result( action = `Open`
            subrc  = sy-subrc ).
  ENDMETHOD.

  METHOD delete.
    DATA lv_rc TYPE i.

    cl_gui_frontend_services=>file_delete(
      EXPORTING
        filename       = mv_file
      CHANGING
        rc             = lv_rc
      EXCEPTIONS
        file_not_found = 1
        OTHERS         = 2 ).
    result( action = `Delete`
            subrc  = sy-subrc ).
  ENDMETHOD.

  METHOD make.
    DATA lv_rc TYPE i.

    cl_gui_frontend_services=>directory_create(
      EXPORTING
        directory                = mv_directory
      CHANGING
        rc                       = lv_rc
      EXCEPTIONS
        directory_already_exists = 1
        path_not_found           = 2
        OTHERS                   = 3 ).
    result( action = `Create`
            subrc  = sy-subrc ).
  ENDMETHOD.

  METHOD drop.
    DATA lv_rc TYPE i.

    cl_gui_frontend_services=>directory_delete(
      EXPORTING
        directory               = mv_directory
      CHANGING
        rc                      = lv_rc
      EXCEPTIONS
        directory_delete_failed = 1
        path_not_found          = 2
        OTHERS                  = 3 ).
    result( action = `Delete directory`
            subrc  = sy-subrc ).
    IF cl_gui_frontend_services=>directory_exist( mv_directory ) = abap_true.
      gv_state = |{ gv_state }, still there|.
    ENDIF.
  ENDMETHOD.

  METHOD browse.
    DATA lv_folder TYPE string.

    cl_gui_frontend_services=>directory_browse(
      EXPORTING
        window_title    = 'Folder for the plan'
        initial_folder  = mv_directory
      CHANGING
        selected_folder = lv_folder ).
    gv_state = COND #( WHEN lv_folder IS INITIAL THEN `No folder` ELSE |Folder { lv_folder }| ).
  ENDMETHOD.

  METHOD clip.
    DATA lt_text TYPE STANDARD TABLE OF char255 WITH DEFAULT KEY.
    DATA lv_rc TYPE i.

    lt_text = VALUE #( ( 'LH 0400' ) ( 'SK 0901' ) ).
    cl_gui_frontend_services=>clipboard_export(
      IMPORTING
        data = lt_text
      CHANGING
        rc   = lv_rc ).
    gv_state = |Clipboard { lv_rc }|.
  ENDMETHOD.

  METHOD computer.
    DATA lv_name TYPE string.
    DATA lv_user TYPE string.
    DATA lv_windows TYPE string.
    DATA lv_system TYPE string.
    DATA lt_version TYPE filetable.
    DATA lv_rc TYPE i.

* A browser tells nothing about the computer it runs on.
    cl_gui_frontend_services=>get_computer_name( CHANGING computer_name = lv_name ).
    cl_gui_frontend_services=>get_user_name( CHANGING user_name = lv_user ).
    cl_gui_frontend_services=>get_windows_directory( CHANGING windows_directory = lv_windows ).
    cl_gui_frontend_services=>get_system_directory( CHANGING system_directory = lv_system ).
    cl_gui_frontend_services=>get_gui_version(
      CHANGING
        version_table = lt_version
        rc            = lv_rc ).
    gv_state = |Known: "{ lv_name }{ lv_user }{ lv_windows }{ lv_system }{ cl_gui_frontend_services=>get_ip_address( ) }"|.
  ENDMETHOD.
ENDCLASS.

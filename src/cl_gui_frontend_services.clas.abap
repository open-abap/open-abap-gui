CLASS cl_gui_frontend_services DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS filetype_all   TYPE string VALUE 'abc'.
    CONSTANTS filetype_xml   TYPE string VALUE 'xml'.
    CONSTANTS filetype_text  TYPE string VALUE 'txt'.
    CONSTANTS filetype_excel TYPE string VALUE 'xls'.

    CONSTANTS action_cancel TYPE i VALUE 9.
    CONSTANTS action_ok     TYPE i VALUE 0.

    CONSTANTS platform_unknown TYPE i VALUE -1.
    CONSTANTS platform_windows95 TYPE i VALUE 1.
    CONSTANTS platform_windows98 TYPE i VALUE 2.
    CONSTANTS platform_nt351 TYPE i VALUE 3.
    CONSTANTS platform_nt40 TYPE i VALUE 4.
    CONSTANTS platform_nt50 TYPE i VALUE 5.
    CONSTANTS platform_mac TYPE i VALUE 6.
    CONSTANTS platform_os2 TYPE i VALUE 7.
    CONSTANTS platform_linux TYPE i VALUE 8.
    CONSTANTS platform_hpux TYPE i VALUE 9.
    CONSTANTS platform_tru64 TYPE i VALUE 10.
    CONSTANTS platform_aix TYPE i VALUE 11.
    CONSTANTS platform_solaris TYPE i VALUE 12.
    CONSTANTS platform_macosx TYPE i VALUE 13.
    CONSTANTS platform_windowsxp TYPE i VALUE 14.

    CONSTANTS hkey_classes_root TYPE i VALUE 0.
    CONSTANTS hkey_current_user TYPE i VALUE 1.
    CONSTANTS hkey_local_machine TYPE i VALUE 2.
    CONSTANTS hkey_users TYPE i VALUE 3.

    CLASS-METHODS get_temp_directory
      CHANGING
        temp_dir TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_computer_name
      CHANGING
        computer_name TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_drive_type
      IMPORTING
        drive      TYPE string
      CHANGING
        drive_type TYPE string
      EXCEPTIONS
        cntl_error
        bad_parameter
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS file_copy
      IMPORTING
        source      TYPE string
        destination TYPE string
        overwrite   TYPE abap_bool DEFAULT abap_false
      EXCEPTIONS
        cntl_error
        error_no_gui
        wrong_parameter
        disk_full
        access_denied
        file_not_found
        destination_exists
        unknown_error
        path_not_found
        disk_write_protect
        drive_not_ready
        not_supported_by_gui.

    CLASS-METHODS
      gui_download
        IMPORTING
          bin_filesize              TYPE i OPTIONAL
          filename                  TYPE string
          filetype                  TYPE clike DEFAULT 'ASC'
          write_lf                  TYPE abap_bool DEFAULT abap_true
          write_field_separator     TYPE char1 OPTIONAL
          show_transfer_status      TYPE char1 OPTIONAL
          codepage                  TYPE abap_encoding OPTIONAL
          confirm_overwrite         TYPE abap_bool OPTIONAL
          trunc_trailing_blanks     TYPE abap_bool OPTIONAL
          trunc_trailing_blanks_eol TYPE abap_bool OPTIONAL
          append                    TYPE abap_bool OPTIONAL
          no_auth_check             TYPE abap_bool OPTIONAL
          col_select                TYPE char1 OPTIONAL
          col_select_mask           TYPE clike OPTIONAL
          write_bom                 TYPE abap_bool OPTIONAL
          fieldnames                TYPE STANDARD TABLE OPTIONAL
        EXPORTING
          filelength                TYPE i
        CHANGING
          data_tab                  TYPE STANDARD TABLE
        EXCEPTIONS
          file_write_error
          no_batch
          gui_refuse_filetransfer
          invalid_type
          no_authority
          unknown_error
          header_not_allowed
          separator_not_allowed
          filesize_not_allowed
          header_too_long
          dp_error_create
          dp_error_send
          dp_error_write
          unknown_dp_error
          access_denied
          dp_out_of_memory
          disk_full
          dp_timeout
          file_not_found
          dataprovider_exception
          control_flush_error
          not_supported_by_gui
          error_no_gui.

    CLASS-METHODS file_exist
      IMPORTING
        file          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool
      EXCEPTIONS
        cntl_error
        error_no_gui
        wrong_parameter
        not_supported_by_gui.

    CLASS-METHODS file_get_size
      IMPORTING
        file_name TYPE string
      EXPORTING
        file_size TYPE i
      EXCEPTIONS
        file_get_size_failed
        cntl_error
        error_no_gui
        not_supported_by_gui
        invalid_default_file_name.

    CLASS-METHODS
      directory_list_files
        IMPORTING
          directory        TYPE string
          files_only       TYPE abap_bool OPTIONAL
          directories_only TYPE abap_bool OPTIONAL
          filter           TYPE string DEFAULT '*.*'
        CHANGING
          file_table       TYPE STANDARD TABLE
          count            TYPE i
        EXCEPTIONS
          cntl_error
          directory_list_files_failed
          wrong_parameter
          error_no_gui
          not_supported_by_gui.

    CLASS-METHODS
      gui_upload
        IMPORTING
          filename            TYPE string
          filetype            TYPE char10 DEFAULT 'ASC'
          codepage            TYPE abap_encoding DEFAULT space
          has_field_separator TYPE abap_bool OPTIONAL
          header_length       TYPE i DEFAULT 0
          read_by_line        TYPE abap_bool DEFAULT abap_true
          dat_mode            TYPE char1 DEFAULT space
          ignore_cerr         TYPE abap_bool DEFAULT abap_true
          replacement         TYPE char1 DEFAULT '#'
          virus_scan_profile  TYPE clike OPTIONAL
        EXPORTING
          filelength          TYPE i
          header              TYPE xstring
        CHANGING
          data_tab            TYPE STANDARD TABLE
        EXCEPTIONS
          file_open_error
          file_read_error
          no_batch
          gui_refuse_filetransfer
          invalid_type
          no_authority
          unknown_error
          bad_data_format
          header_not_allowed
          separator_not_allowed
          header_too_long
          unknown_dp_error
          access_denied
          dp_out_of_memory
          disk_full
          dp_timeout
          not_supported_by_gui
          error_no_gui.

    CLASS-METHODS
      file_open_dialog
        IMPORTING
          window_title      TYPE string OPTIONAL
          default_filename  TYPE string OPTIONAL
          default_extension TYPE string OPTIONAL
          multiselection    TYPE abap_bool OPTIONAL
          file_filter       TYPE string OPTIONAL
          initial_directory TYPE string OPTIONAL
          with_encoding     TYPE abap_bool OPTIONAL
        CHANGING
          file_table        TYPE filetable
          rc                TYPE i
          user_action       TYPE i OPTIONAL
          file_encoding     TYPE abap_encoding OPTIONAL
        EXCEPTIONS
          file_open_dialog_failed
          cntl_error
          error_no_gui
          not_supported_by_gui.

    CLASS-METHODS
      get_platform
        RETURNING
          VALUE(platform) TYPE i.

    CLASS-METHODS
      file_save_dialog
        IMPORTING
          window_title        TYPE string OPTIONAL
          default_extension   TYPE string OPTIONAL
          default_file_name   TYPE string OPTIONAL
          file_filter         TYPE string OPTIONAL
          initial_directory   TYPE string OPTIONAL
          prompt_on_overwrite TYPE abap_bool OPTIONAL
          with_encoding       TYPE abap_bool OPTIONAL
        CHANGING
          filename            TYPE string
          path                TYPE string
          fullpath            TYPE string
          user_action         TYPE i OPTIONAL
          file_encoding       TYPE abap_encoding OPTIONAL
        EXCEPTIONS
          cntl_error
          error_no_gui
          not_supported_by_gui
          invalid_default_file_name.

    CLASS-METHODS
      directory_browse
        IMPORTING
          window_title    TYPE string OPTIONAL
          initial_folder  TYPE string OPTIONAL
        CHANGING
          selected_folder TYPE string
        EXCEPTIONS
          cntl_error
          error_no_gui
          not_supported_by_gui.

    CLASS-METHODS
      execute
        IMPORTING
          document          TYPE string OPTIONAL
          application       TYPE string OPTIONAL
          parameter         TYPE string OPTIONAL
          default_directory TYPE string OPTIONAL
          maximized         TYPE string OPTIONAL
          minimized         TYPE string OPTIONAL
          synchronous       TYPE string OPTIONAL
          operation         TYPE string DEFAULT 'OPEN'
        EXCEPTIONS
          cntl_error
          error_no_gui
          bad_parameter
          file_not_found
          path_not_found
          file_extension_unknown
          error_execute_failed
          synchronous_failed
          not_supported_by_gui.

    CLASS-METHODS
      get_file_separator
        CHANGING
          file_separator TYPE clike.

    CLASS-METHODS
      directory_exist
        IMPORTING
          directory     TYPE string
        RETURNING
          VALUE(result) TYPE abap_bool
        EXCEPTIONS
          cntl_error
          error_no_gui
          wrong_parameter
          not_supported_by_gui.

    CLASS-METHODS
      directory_create
        IMPORTING
          directory TYPE string
        CHANGING
          rc        TYPE i
        EXCEPTIONS
          directory_create_failed
          cntl_error
          error_no_gui
          path_not_found
          directory_access_denied
          directory_already_exists
          unknown_error
          not_supported_by_gui
          wrong_parameter.

    CLASS-METHODS
      clipboard_export
        IMPORTING
          no_auth_check TYPE abap_bool OPTIONAL
        EXPORTING
          data          TYPE STANDARD TABLE
        CHANGING
          rc            TYPE i.

    CLASS-METHODS
      get_system_directory
        CHANGING
          system_directory TYPE string.

    CLASS-METHODS
      get_gui_version
        CHANGING
          version_table TYPE filetable
          rc            TYPE i.

    CLASS-METHODS get_desktop_directory
      CHANGING
        desktop_directory TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS clipboard_import
      EXPORTING
        data   TYPE STANDARD TABLE
        length TYPE i.

    CLASS-METHODS get_sapgui_directory
      CHANGING
        sapgui_directory TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS directory_set_current
      IMPORTING
        current_directory TYPE string
      CHANGING
        rc                TYPE i
      EXCEPTIONS
        cntl_error
        directory_set_current_failed
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS file_delete
      IMPORTING
        filename TYPE string
      CHANGING
        rc       TYPE i
      EXCEPTIONS
        file_delete_failed
        cntl_error
        error_no_gui
        file_not_found
        access_denied
        unknown_error
        not_supported_by_gui
        wrong_parameter.

    CLASS-METHODS get_sapgui_workdir
      CHANGING
        sapworkdir TYPE string
      EXCEPTIONS
        get_sapworkdir_failed
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS registry_get_value
      IMPORTING
        root      TYPE i
        key       TYPE string
        value     TYPE string OPTIONAL
        no_flush  TYPE c OPTIONAL
      EXPORTING
        reg_value TYPE string.

    CLASS-METHODS directory_delete
      IMPORTING
        directory TYPE string
      CHANGING
        rc        TYPE i
      EXCEPTIONS
        directory_delete_failed
        cntl_error
        error_no_gui
        path_not_found
        directory_access_denied
        unknown_error
        not_supported_by_gui
        wrong_parameter.

    CLASS-METHODS directory_get_current
      CHANGING
        current_directory TYPE string
      EXCEPTIONS
        directory_get_current_failed
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_upload_download_path
      CHANGING
        upload_path   TYPE string
        download_path TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui
        gui_upload_download_path
        upload_download_path_failed.

    CLASS-METHODS get_user_name
      CHANGING
        user_name TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_ip_address
      RETURNING
        VALUE(ip_address) TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_gui_properties
      CHANGING
        stream TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS show_document
      IMPORTING
        document_name  TYPE clike
        mime_type      TYPE clike
        data_length    TYPE i
        keep_file      TYPE abap_bool OPTIONAL
      EXPORTING
        temp_file_path TYPE string
      CHANGING
        document_data  TYPE STANDARD TABLE
      EXCEPTIONS
        cntl_error
        error_no_gui
        bad_parameter
        error_writing_data
        error_starting_viewer
        unknown_mimetype
        not_supported_by_gui
        access_denied
        no_authority.

    CLASS-METHODS get_windows_directory
      CHANGING
        windows_directory TYPE string
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui.

    CLASS-METHODS get_saplogon_encoding
      CHANGING
        file_encoding TYPE abap_encoding
        rc            TYPE i
      EXCEPTIONS
        cntl_error
        error_no_gui
        not_supported_by_gui
        cannot_initialize_globalstate.

  PRIVATE SECTION.
* The files of the frontend; unbound while no screen is processed.
    CLASS-METHODS files
      RETURNING
        VALUE(result) TYPE REF TO zcl_gg_host_files.
* A browser saves a download under the last segment of the path only.
    CLASS-METHODS file_name_only
      IMPORTING
        iv_path        TYPE string
      RETURNING
        VALUE(rv_name) TYPE string.

    CLASS-METHODS line_text
      IMPORTING
        is_line        TYPE any
        iv_separator   TYPE abap_bool
      RETURNING
        VALUE(rv_text) TYPE string.

ENDCLASS.

CLASS cl_gui_frontend_services IMPLEMENTATION.
  METHOD get_drive_type.
    CLEAR drive_type.
  ENDMETHOD.

  METHOD get_computer_name.
    CLEAR computer_name.
  ENDMETHOD.

  METHOD get_desktop_directory.
    desktop_directory = zcl_gg_host_files=>c_desktop.
  ENDMETHOD.

  METHOD get_upload_download_path.
    upload_path = zcl_gg_host_files=>c_work.
    download_path = zcl_gg_host_files=>c_work.
  ENDMETHOD.

  METHOD directory_get_current.
    CLEAR current_directory.
    IF files( ) IS BOUND.
      current_directory = files( )->get_current( ).
    ENDIF.
  ENDMETHOD.

  METHOD file_copy.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF file_exist( source ) = abap_false.
      RAISE file_not_found.
    ENDIF.
    IF file_exist( destination ) = abap_true AND overwrite = abap_false.
      RAISE destination_exists.
    ENDIF.
    IF directory_exist( |{ destination }/..| ) = abap_false.
      RAISE path_not_found.
    ENDIF.
    IF files( )->write( iv_path    = destination
                        iv_content = files( )->find( source )-content ) = abap_false.
      RAISE disk_full.
    ENDIF.
  ENDMETHOD.

  METHOD directory_delete.
    rc = action_cancel.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF directory_exist( directory ) = abap_false.
      RAISE path_not_found.
    ENDIF.
* Only an empty directory can be deleted.
    IF files( )->list( directory ) IS NOT INITIAL.
      RAISE directory_delete_failed.
    ENDIF.
    files( )->remove( directory ).
    rc = 0.
  ENDMETHOD.

  METHOD file_get_size.
    CLEAR file_size.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF file_exist( file_name ) = abap_false.
      RAISE file_get_size_failed.
    ENDIF.
    file_size = xstrlen( files( )->find( file_name )-content ).
  ENDMETHOD.

  METHOD registry_get_value.
    CLEAR reg_value.
  ENDMETHOD.

  METHOD get_temp_directory.
    temp_dir = zcl_gg_host_files=>c_temp.
  ENDMETHOD.

  METHOD directory_exist.
    CLEAR result.
    IF files( ) IS BOUND.
      result = files( )->exists( iv_path      = directory
                                 iv_directory = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD get_sapgui_workdir.
    sapworkdir = zcl_gg_host_files=>c_work.
  ENDMETHOD.

  METHOD file_exist.
    CLEAR result.
    IF files( ) IS BOUND.
      result = files( )->exists( iv_path      = file
                                 iv_directory = abap_false ).
    ENDIF.
  ENDMETHOD.

  METHOD file_delete.
    rc = action_cancel.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF file_exist( filename ) = abap_false.
      RAISE file_not_found.
    ENDIF.
    files( )->remove( filename ).
    rc = 0.
  ENDMETHOD.

  METHOD get_sapgui_directory.
    CLEAR sapgui_directory.
  ENDMETHOD.

  METHOD directory_set_current.
    rc = action_cancel.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF directory_exist( current_directory ) = abap_false.
      RAISE directory_set_current_failed.
    ENDIF.
    files( )->set_current( current_directory ).
    rc = 0.
  ENDMETHOD.

  METHOD clipboard_import.
    DATA lt_lines TYPE string_table.
    CLEAR data.
    CLEAR length.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA(lv_text) = lo_host->clipboard_input( ).
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT replace( val = lv_text
                   sub = cl_abap_char_utilities=>cr_lf
      with             = cl_abap_char_utilities=>newline
                   occ = 0 ) AT cl_abap_char_utilities=>newline INTO TABLE lt_lines.
    LOOP AT lt_lines INTO DATA(lv_line).
      APPEND lv_line TO data.
    ENDLOOP.
    length = lines( data ).
  ENDMETHOD.

  METHOD directory_list_files.
    FIELD-SYMBOLS <ls_file> TYPE any.
    FIELD-SYMBOLS <lv_name> TYPE any.

    CLEAR file_table.
    count = 0.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF directory_exist( directory ) = abap_false.
      count = -1.
      RAISE directory_list_files_failed.
    ENDIF.
    DATA(lv_pattern) = COND string( WHEN filter = '*.*' OR filter IS INITIAL THEN `*` ELSE to_upper( filter ) ).
    LOOP AT files( )->list( directory ) INTO DATA(ls_entry).
      IF ( ls_entry-directory = abap_true AND files_only = abap_true )
          OR ( ls_entry-directory = abap_false AND directories_only = abap_true )
          OR to_upper( ls_entry-name ) NP lv_pattern.
        CONTINUE.
      ENDIF.
      count = count + 1.
      DATA(ls_info) = VALUE file_info( filename   = ls_entry-name
                                       filelength = xstrlen( ls_entry-content )
                                       isdir      = COND #( WHEN ls_entry-directory = abap_true THEN 1 )
                                       isnormal   = COND #( WHEN ls_entry-directory = abap_false THEN 1 )
                                       createdate = ls_entry-date
                                       createtime = ls_entry-time
                                       accessdate = ls_entry-date
                                       accesstime = ls_entry-time
                                       writedate  = ls_entry-date
                                       writetime  = ls_entry-time ).
      APPEND INITIAL LINE TO file_table ASSIGNING <ls_file>.
      ASSIGN COMPONENT 'FILENAME' OF STRUCTURE <ls_file> TO <lv_name>.
      IF sy-subrc = 0.
        MOVE-CORRESPONDING ls_info TO <ls_file>.
      ELSE.
        <ls_file> = ls_info-filename.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD directory_create.
    rc = action_cancel.
    IF files( ) IS NOT BOUND.
      RETURN.
    ENDIF.
    IF directory_exist( directory ) = abap_true OR file_exist( directory ) = abap_true.
      RAISE directory_already_exists.
    ENDIF.
    IF directory_exist( |{ directory }/..| ) = abap_false.
      RAISE path_not_found.
    ENDIF.
    files( )->create_directory( directory ).
    rc = 0.
  ENDMETHOD.

  METHOD gui_download.
    FIELD-SYMBOLS <lv_line> TYPE any.
    DATA lv_text TYPE string.
    DATA lv_content TYPE xstring.

    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RAISE not_supported_by_gui.
    ENDIF.
    IF to_upper( filetype ) = 'BIN'.
      LOOP AT data_tab ASSIGNING <lv_line>.
        CONCATENATE lv_content <lv_line> INTO lv_content IN BYTE MODE.
      ENDLOOP.
      IF bin_filesize > 0 AND bin_filesize < xstrlen( lv_content ).
        lv_content = lv_content(bin_filesize).
      ENDIF.
    ELSE.
      LOOP AT fieldnames ASSIGNING <lv_line>.
        IF sy-tabix > 1.
          lv_text = lv_text && cl_abap_char_utilities=>horizontal_tab.
        ENDIF.
        lv_text = lv_text && line_text( is_line      = <lv_line>
                                        iv_separator = abap_false ).
      ENDLOOP.
      IF fieldnames IS NOT INITIAL.
        lv_text = lv_text && cl_abap_char_utilities=>cr_lf.
      ENDIF.
      LOOP AT data_tab ASSIGNING <lv_line>.
        lv_text = lv_text && line_text( is_line      = <lv_line>
                                        iv_separator = xsdbool( write_field_separator IS NOT INITIAL ) ).
        IF write_lf = abap_true.
          lv_text = lv_text && cl_abap_char_utilities=>cr_lf.
        ENDIF.
      ENDLOOP.
      lv_content = cl_abap_codepage=>convert_to( lv_text ).
      IF write_bom = abap_true.
        CONCATENATE cl_abap_char_utilities=>byte_order_mark_utf8 lv_content INTO lv_content IN BYTE MODE.
      ENDIF.
    ENDIF.
* The browser gets the file, and the session keeps it when it is written to a
* directory of its own.
    IF append = abap_true AND file_exist( filename ) = abap_true.
      lo_host->files( )->write( iv_path    = filename
                                iv_content = lv_content
                                iv_append  = abap_true ).
      lo_host->add_download( iv_filename = file_name_only( filename )
                             iv_content  = lo_host->files( )->find( filename )-content ).
    ELSE.
      lo_host->files( )->write( iv_path    = filename
                                iv_content = lv_content ).
      lo_host->add_download( iv_filename = file_name_only( filename )
                             iv_content  = lv_content ).
    ENDIF.
    filelength = xstrlen( lv_content ).
  ENDMETHOD.

  METHOD files.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS BOUND.
      result = lo_host->files( ).
    ENDIF.
  ENDMETHOD.

  METHOD file_name_only.
    DATA lt_parts TYPE string_table.

    SPLIT replace( val  = iv_path
                   sub  = `\`
                   with = `/`
                   occ  = 0 ) AT '/' INTO TABLE lt_parts.
    rv_name = VALUE #( lt_parts[ lines( lt_parts ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD line_text.
    FIELD-SYMBOLS <lv_component> TYPE any.

    IF cl_abap_typedescr=>describe_by_data( is_line )->kind <> cl_abap_typedescr=>kind_struct.
      rv_text = is_line.
      RETURN.
    ENDIF.
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE is_line TO <lv_component>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      IF sy-index > 1 AND iv_separator = abap_true.
        rv_text = rv_text && cl_abap_char_utilities=>horizontal_tab.
      ENDIF.
      rv_text = rv_text && condense( CONV string( <lv_component> ) ).
    ENDDO.
  ENDMETHOD.

  METHOD get_file_separator.
    file_separator = '/'.
  ENDMETHOD.

  METHOD execute.
* A browser opens a web document in a new tab, after the screen is sent. It
* cannot start an application, pass it parameters, reach the local file system,
* run another operation than OPEN or wait until the document is closed.
    DATA lv_scheme TYPE string.
    DATA lv_rest TYPE string.
    DATA lv_control TYPE string.

    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RAISE error_no_gui.
    ENDIF.
    DATA(lv_document) = shift_left( shift_right( document ) ).
    IF lv_document IS INITIAL AND application IS INITIAL.
      RAISE bad_parameter.
    ENDIF.
    IF application IS NOT INITIAL
        OR parameter IS NOT INITIAL
        OR synchronous = abap_true
        OR ( operation IS NOT INITIAL AND to_upper( operation ) <> 'OPEN' ).
      RAISE not_supported_by_gui.
    ENDIF.
* A file the session keeps goes to the browser, which opens it or saves it.
    IF lo_host->files( )->owns( lv_document ) = abap_true.
      IF file_exist( lv_document ) = abap_false.
        RAISE file_not_found.
      ENDIF.
      lo_host->add_download( iv_filename = file_name_only( lv_document )
                             iv_content  = lo_host->files( )->find( lv_document )-content ).
      RETURN.
    ENDIF.
* A path, a drive letter or file: is a local file; any other scheme than http
* and https, javascript: and data: among them, is nothing a tab should open.
    SPLIT lv_document AT ':' INTO lv_scheme lv_rest.
    lv_scheme = to_lower( lv_scheme ).
    IF lv_scheme <> 'https' AND lv_scheme <> 'http'.
      RAISE not_supported_by_gui.
    ENDIF.
* An address with a host, and no blanks, control characters, backslashes or
* credentials, which browsers would repair or show in a misleading way. The
* control characters are checked without a regex: open-abap's matches( ) takes
* no POSIX classes and SAP's POSIX regex knows no \xhh.
    DO 32 TIMES.
      lv_control = lv_control && cl_abap_conv_in_ce=>uccpi( sy-index - 1 ).
    ENDDO.
    lv_control = lv_control && cl_abap_conv_in_ce=>uccpi( 127 ).
    IF lv_document CA lv_control
        OR NOT matches( val   = lv_document
                        regex = `[A-Za-z]+://[A-Za-z0-9\[][^/?#@\\ ]*([/?#][^\\ ]*)?` ).
      RAISE bad_parameter.
    ENDIF.
    lo_host->add_url( lv_document ).
  ENDMETHOD.

  METHOD directory_browse.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    CLEAR selected_folder.
    IF lo_host IS BOUND.
      selected_folder = lo_host->file_dialog( iv_kind         = 'DIRECTORY'
                                              iv_title        = COND #( WHEN window_title IS INITIAL THEN `Browse For Folder` ELSE window_title )
                                              iv_default_name = initial_folder ).
    ENDIF.
  ENDMETHOD.

  METHOD gui_upload.
    FIELD-SYMBOLS <lv_line> TYPE any.
    FIELD-SYMBOLS <lv_component> TYPE any.
    DATA lt_lines TYPE string_table.
    DATA lt_fields TYPE string_table.
    DATA lv_length TYPE i.
    DATA lv_offset TYPE i.

    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RAISE not_supported_by_gui.
    ENDIF.
    DATA(lv_content) = lo_host->uploaded_file( filename ).
    IF lv_content IS INITIAL AND file_exist( filename ) = abap_true.
      lv_content = lo_host->files( )->find( filename )-content.
    ELSEIF lv_content IS INITIAL.
      RAISE file_open_error.
    ENDIF.
    filelength = xstrlen( lv_content ).
    CLEAR header.
    IF to_upper( filetype ) = 'BIN'.
      WHILE lv_offset < filelength.
        APPEND INITIAL LINE TO data_tab ASSIGNING <lv_line>.
        DESCRIBE FIELD <lv_line> LENGTH lv_length IN BYTE MODE.
        lv_length = nmin( val1 = lv_length
                          val2 = filelength - lv_offset ).
        <lv_line> = lv_content+lv_offset(lv_length).
        lv_offset = lv_offset + lv_length.
      ENDWHILE.
      RETURN.
    ENDIF.
    SPLIT replace( val  = cl_abap_codepage=>convert_from( lv_content )
                   sub  = cl_abap_char_utilities=>cr_lf
                   with = cl_abap_char_utilities=>newline
                   occ  = 0 ) AT cl_abap_char_utilities=>newline INTO TABLE lt_lines.
* A last line break ends the last line, it does not start an empty one.
    IF lt_lines IS NOT INITIAL AND lt_lines[ lines( lt_lines ) ] IS INITIAL.
      DELETE lt_lines INDEX lines( lt_lines ).
    ENDIF.
    LOOP AT lt_lines INTO DATA(lv_text).
      APPEND INITIAL LINE TO data_tab ASSIGNING <lv_line>.
      IF has_field_separator = abap_true
          AND cl_abap_typedescr=>describe_by_data( <lv_line> )->kind = cl_abap_typedescr=>kind_struct.
        SPLIT lv_text AT cl_abap_char_utilities=>horizontal_tab INTO TABLE lt_fields.
        LOOP AT lt_fields INTO DATA(lv_field).
          ASSIGN COMPONENT sy-tabix OF STRUCTURE <lv_line> TO <lv_component>.
          IF sy-subrc = 0.
            <lv_component> = lv_field.
          ENDIF.
        ENDLOOP.
      ELSE.
        <lv_line> = lv_text.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD file_open_dialog.
    DATA lv_filename TYPE string.

    CLEAR: file_table, rc.
    user_action = action_cancel.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS BOUND.
      lv_filename = lo_host->file_dialog( iv_kind         = 'FILE_OPEN'
                                          iv_title        = window_title
                                          iv_default_name = default_filename ).
    ENDIF.
    IF lv_filename IS NOT INITIAL.
      APPEND VALUE #( filename = lv_filename ) TO file_table.
      rc = 1.
      user_action = action_ok.
    ENDIF.
  ENDMETHOD.

  METHOD file_save_dialog.
    CLEAR: filename, path, fullpath.
    user_action = action_cancel.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS BOUND.
      filename = lo_host->file_dialog( iv_kind         = 'FILE_SAVE'
                                       iv_title        = window_title
                                       iv_default_name = default_file_name ).
    ENDIF.
    IF filename IS INITIAL.
      RETURN.
    ENDIF.
    IF default_extension IS NOT INITIAL AND filename NS '.'.
      filename = |{ filename }.{ default_extension }|.
    ENDIF.
    fullpath = filename.
    user_action = action_ok.
  ENDMETHOD.

  METHOD get_platform.
    platform = platform_unknown.
  ENDMETHOD.

  METHOD clipboard_export.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <clipboard> TYPE STANDARD TABLE.
    DATA lr_clipboard TYPE REF TO data.
    DATA lv_text TYPE string.
    rc = -1.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RETURN.
    ENDIF.
* The signature declares this input table as EXPORTING by reference. Keep its content;
* treating it as an ordinary output parameter would erase what must be copied.
    GET REFERENCE OF data INTO lr_clipboard.
    ASSIGN lr_clipboard->* TO <clipboard>.
    LOOP AT <clipboard> ASSIGNING <line>.
      IF sy-tabix > 1.
        lv_text = lv_text && cl_abap_char_utilities=>cr_lf.
      ENDIF.
      lv_text = lv_text && line_text( is_line      = <line>
                                      iv_separator = abap_false ).
    ENDLOOP.
    lo_host->add_download( iv_filename = 'Copy to clipboard'
                           iv_content  = cl_abap_codepage=>convert_to( lv_text )
      iv_clipboard                     = abap_true ).
    rc = 0.
  ENDMETHOD.

  METHOD get_system_directory.
    CLEAR system_directory.
  ENDMETHOD.

  METHOD get_user_name.
    CLEAR user_name.
  ENDMETHOD.

  METHOD get_ip_address.
    CLEAR ip_address.
  ENDMETHOD.

  METHOD get_gui_properties.
    CLEAR stream.
  ENDMETHOD.

  METHOD show_document.
* The browser opens the document the way it opens a download.
    FIELD-SYMBOLS <lv_line> TYPE any.
    DATA lv_content TYPE xstring.

    CLEAR temp_file_path.
    DATA(lo_host) = zcl_gg_host_compatibility=>current( ).
    IF lo_host IS NOT BOUND.
      RAISE not_supported_by_gui.
    ENDIF.
    LOOP AT document_data ASSIGNING <lv_line>.
      CONCATENATE lv_content <lv_line> INTO lv_content IN BYTE MODE.
    ENDLOOP.
    IF data_length > 0 AND data_length < xstrlen( lv_content ).
      lv_content = lv_content(data_length).
    ENDIF.
    lo_host->add_download( iv_filename = file_name_only( CONV string( document_name ) )
                           iv_content  = lv_content ).
  ENDMETHOD.

  METHOD get_windows_directory.
    CLEAR windows_directory.
  ENDMETHOD.

  METHOD get_saplogon_encoding.
    CLEAR file_encoding.
    rc = action_cancel.
  ENDMETHOD.

  METHOD get_gui_version.
    CLEAR version_table.
    rc = action_cancel.
  ENDMETHOD.
ENDCLASS.

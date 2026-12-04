CLASS cl_salv_columns_table DEFINITION PUBLIC INHERITING FROM cl_salv_columns_list GLOBAL FRIENDS cl_salv_table.
  PUBLIC SECTION.

  PROTECTED SECTION.
    METHODS create_column REDEFINITION.

ENDCLASS.

CLASS cl_salv_columns_table IMPLEMENTATION.
  METHOD create_column.
    value = NEW cl_salv_column_table( columnname = columnname ).
  ENDMETHOD.
ENDCLASS.

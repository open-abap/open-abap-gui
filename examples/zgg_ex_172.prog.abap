REPORT zgg_ex_172.

* A transaction display that reads the transaction's attributes with the
* function module RPY_TRANSACTION_READ.

PARAMETERS p_tcode TYPE c LENGTH 20 DEFAULT 'SE38'.

START-OF-SELECTION.
  CALL FUNCTION 'RPY_TRANSACTION_READ'
    EXPORTING
      transaction = p_tcode.
  WRITE / |Transaction { p_tcode } read|.

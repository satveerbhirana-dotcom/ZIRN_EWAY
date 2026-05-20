CLASS zcl_irndata DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_IRNDATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
DATA : ittab type table of zirn_table.

ittab = VALUE #( ( docno = ''  ) ) .


MODIFY  zirn_table FROM TABLE @ITTAB.

  ENDMETHOD.
ENDCLASS.

CLASS zcl_irn_json_check DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS :
      JSON_check
        IMPORTING invoice       TYPE I_BillingDocument-BillingDocument
        RETURNING VALUE(review) TYPE string .

    CLASS-DATA: it_json_data TYPE TABLE OF  yqwerty,
                wa_json_data TYPE yqwerty.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_IRN_JSON_CHECK IMPLEMENTATION.


  METHOD  JSON_check.
    DATA : it_data TYPE STANDARD TABLE OF yinv_stu,
           wa_data TYPE  yinv_stu.
    DATA:vbeln1 TYPE zchar10.

  ENDMETHOD.
ENDCLASS.

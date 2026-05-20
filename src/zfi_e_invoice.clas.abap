CLASS zfi_e_invoice DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-DATA : final_message_irn TYPE string .
    CLASS-DATA : final_message_ewaybill TYPE string .

    CLASS-METHODS :
      get_table_fields
        IMPORTING VALUE(invoice)     TYPE belnr_d
                  VALUE(companycode) TYPE string
                  VALUE(year)        TYPE string
        RETURNING VALUE(result)      TYPE string.
  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.



CLASS ZFI_E_INVOICE IMPLEMENTATION.


  METHOD get_table_fields .
    DATA(lv_string)  =  zfi_invoice_irn_data=>get_table_fields( invoice = invoice year = year companycode = companycode  ) .

    TRY.
        ztoken_authentication=>generate_authentication_token(
     EXPORTING
     vbeln = invoice
     companycode = companycode
     year = year
     button = 'FIIRNGENERATE'
     CHANGING
     lv_string = lv_string
     RECEIVING
     result911 = data(result911) ).
      CATCH cx_web_http_client_error cx_web_message_error.
        "handle exception
    ENDTRY.


    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    REPLACE ALL OCCURRENCES OF '[{"custom_fields"' IN result911  WITH '{"custom_fields"'.
    REPLACE ALL OCCURRENCES OF 'nll}]' IN result911  WITH 'nll}'.

    DATA :  wa_irn TYPE zirn_table .

    FIELD-SYMBOLS:
      <data>            TYPE data,
      <data1>           TYPE data,
      <data2>           TYPE data,
      <data3>           TYPE data,
      <data4>           TYPE any,
      <field>           TYPE any,
      <field_ackdt>     TYPE any,
      <field_ackno>     TYPE any,
      <field_irn>       TYPE any,
      <field_signedinv> TYPE any,
      <field_signedqr>  TYPE any,
      <field_status>    TYPE any,
      <field_success>   TYPE any,
      <field_info>      TYPE any.

    DATA irn TYPE string .
    DATA ackdt TYPE string .
    DATA ackno TYPE string .
    DATA signdinv TYPE string .
    DATA signdqr TYPE string .
    DATA status1 TYPE string .
    DATA success TYPE string .

    DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_d1 IS BOUND.
      ASSIGN lr_d1->* TO <data>.

      ASSIGN COMPONENT `govt_response` OF STRUCTURE <data>  TO   <field>    .
     IF sy-subrc = 0 .
        ASSIGN <field>->* TO <data2>  .
        IF sy-subrc = 0 .
          ASSIGN COMPONENT `Irn` OF STRUCTURE <data2>  TO   <field_irn>    .
          IF sy-subrc = 0 .
            ASSIGN <field_irn>->* TO <field_irn> .
            irn = <field_irn> .

            ASSIGN COMPONENT `AckDt` OF STRUCTURE <data2>  TO   <field_ackdt>    .
            ASSIGN  <field_ackdt>->* TO  <field_ackdt> .
            ackdt =  <field_ackdt> .

            ASSIGN COMPONENT `AckNo` OF STRUCTURE <data2>  TO   <field_ackno>     .
            ASSIGN  <field_ackno>->* TO  <field_ackno>  .
            ackno =  <field_ackno>  .

            ASSIGN COMPONENT `SignedInvoice` OF STRUCTURE <data2>  TO   <field_signedinv>     .
            ASSIGN  <field_signedinv>->* TO  <field_signedinv>  .
            signdinv =  <field_signedinv>  .

            ASSIGN COMPONENT `SignedQRCode` OF STRUCTURE <data2>  TO   <field_signedqr>     .
            ASSIGN  <field_signedqr>->* TO  <field_signedqr>  .
            signdqr =  <field_signedqr>  .

            ASSIGN COMPONENT `Status` OF STRUCTURE <data2>  TO   <field_status>     .
            ASSIGN  <field_status>->* TO  <field_status>  .
            status1 =  <field_status>  .

            ASSIGN COMPONENT `Success` OF STRUCTURE <data2>  TO   <field_success>     .
            ASSIGN  <field_success>->* TO  <field_success>  .
            success =  <field_success>  .
          ENDIF.
        ENDIF .



        IF irn IS NOT INITIAL.

        SELECT SINGLE accountingdocumenttype  FROM i_operationalacctgdocitem  WHERE accountingdocument = @invoice
            AND companycode = @companycode AND fiscalyear = @year INTO   @DATA(accountingdocumenttype).

          wa_irn-bukrs    = companycode .
          invoice         =    |{ invoice ALPHA = IN }|.
          wa_irn-docno    = invoice .
          wa_irn-doc_year = year.
          wa_irn-type     = 'FI'.
          wa_irn-doc_type = accountingdocumenttype.
          wa_irn-irn      = irn.
          wa_irn-odn_date = cl_abap_context_info=>get_system_date( ).
          wa_irn-ack_no   = ackno.
          wa_irn-ack_date = ackdt.
          wa_irn-irn_status    = status1 .
          wa_irn-signed_inv    =  signdinv .
          wa_irn-signed_qrcode =  signdqr .
          MODIFY zirn_table FROM @wa_irn  .
          COMMIT WORK AND WAIT.

          final_message_irn = |Part 1 Irn Suscessfully Generate IRN { irn } ' ' Ackno { ackno }  Ackdate {  ackdt }   | .

        ELSE .


          REPLACE ALL OCCURRENCES OF '{"custom_fields":null,"deleted":false,"document_status":"NOT_CREATED","error_response":null,"errors":null,"govt_response":{"Success":"N","ErrorDetails":' IN result911  WITH '['.
          REPLACE ALL OCCURRENCES OF 'nll}]' IN result911  WITH 'nll}'.
          """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          final_message_irn = result911 .

        ENDIF .
        result = final_message_irn .

      ELSE .
        result = result911 .

      ENDIF.
    ENDIF.

  ENDMETHOD.
ENDCLASS.

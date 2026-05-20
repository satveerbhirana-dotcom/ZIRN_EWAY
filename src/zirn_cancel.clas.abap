CLASS zirn_cancel DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.
    "Class for Cancel Irn AND EWAY-BILL_CANCEL
    CLASS-METHODS :
      cancel_irn
        IMPORTING invvoice      TYPE char10
                  companycode   TYPE string OPTIONAL
                  year          TYPE string OPTIONAL
                  invtype       TYPE string OPTIONAL

        RETURNING VALUE(status) TYPE string ,
      eway_bill_cancel
        IMPORTING invvoice      TYPE char10 OPTIONAL
                  companycode   TYPE string OPTIONAL
        RETURNING VALUE(status) TYPE string .


    CLASS-DATA : final_message_irn TYPE string .
    CLASS-DATA : final_message_ewaybill TYPE string .
    CLASS-DATA : final_message_ewaybill2 TYPE string .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZIRN_CANCEL IMPLEMENTATION.


  METHOD cancel_irn.
    TYPES: BEGIN OF ty_result,
             str TYPE c LENGTH 5000,
           END   OF ty_result.

    TYPES: BEGIN OF ty_scope,
             scope TYPE string,
           END OF ty_scope.
    TYPES: BEGIN OF ty_response_auth,
             access_token(60).
             INCLUDE TYPE ty_scope.
    TYPES: resourceownerid(60),
             token_type(40),
             orgid(60),
           END OF ty_response_auth.
    DATA: lt_itab_result TYPE TABLE OF ty_result,
          gs_resp_auth   TYPE ty_response_auth.

    DATA : eway TYPE string .
    DATA : json1 TYPE string .
    DATA : json TYPE string .


    TYPES: BEGIN OF ty_auth,
             access_token TYPE string,
             token_type   TYPE string,
             expires_in   TYPE string,
             scope        TYPE string,
             jti          TYPE string,
           END OF ty_auth.


    DATA: lv_service_url TYPE string,
          lv_http_status TYPE i,
          lv_token       TYPE string,
          ls_json        TYPE string,
          ls_json_temp   TYPE string.

    DATA reqid TYPE string.
    DATA : ls_service_url TYPE string.
    DATA lv_response TYPE string.
    DATA ls_test_content TYPE string.
    DATA: auth_json TYPE ty_auth.

    IF invvoice IS NOT INITIAL.

      DATA(bracket1_o) = '[' .
      DATA(bracket2_o) = '{' .
      DATA(bracket1_c) = ']' .
      DATA(bracket2_c) = '}' .
      DATA(cm)     = '"' .
      DATA veria TYPE string .
      DATA : inv_voice  TYPE c LENGTH 10.
      inv_voice = invvoice.
      inv_voice = |{ inv_voice ALPHA = IN }|.

      IF  invtype = 'SD' .
        SELECT SINGLE * FROM  zirn_table WHERE docno = @inv_voice  INTO @DATA(irn_billdata) .
      ELSE.
        SELECT SINGLE * FROM  zirn_table WHERE docno = @inv_voice AND bukrs = @companycode AND doc_year = @year INTO @irn_billdata  .
      ENDIF.

      json1 = |{ bracket1_o }{ bracket2_o }{ cm }irn{ cm }:{ cm }{ irn_billdata-irn }{ cm },| && |"CnlRsn": "2","CnlRem": "Data entry mistake" { bracket2_c }{ bracket1_c }|         .

      CALL METHOD ztoken_authentication=>generate_authentication_token
        EXPORTING
          vbeln       = inv_voice
          companycode = companycode
          year        = year
          button      = 'IRNCANCEL'
        CHANGING
          lv_string   = json1
        RECEIVING
          result911   = DATA(result911).


      FIELD-SYMBOLS:
        <data>  TYPE data,
        <data1> TYPE data,
        <data2> TYPE data,
        <field> TYPE any.

      FIELD-SYMBOLS:
        <datacan>        TYPE any,
        <datacan2>       TYPE data,
        <datacan3>       TYPE data,
        <datacan4>       TYPE any,
        <fieldcan>       TYPE any,
        <field_ackdtcan> TYPE any,
        <field_acknocan> TYPE any,
        <field_irncan>   TYPE any,
        <field_status>   TYPE any,
        <canceldate>     TYPE any,
        <field_success>  TYPE any.

      DATA irncan TYPE string .
      DATA ackdtcan TYPE string .
      DATA acknocan TYPE string .
      DATA successcan TYPE string .
      DATA canceldate TYPE string .
      DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).



      IF lr_d1 IS BOUND.

        ASSIGN lr_d1->* TO <datacan>.

        LOOP AT <datacan> ASSIGNING FIELD-SYMBOL(<fs111>)  .

          ASSIGN <fs111>->* TO <datacan3>.

          ASSIGN COMPONENT `DOCUMENT_STATUS` OF STRUCTURE  <datacan3>  TO   <field_status>     .
          IF sy-subrc = 0 .
            ASSIGN <field_status>->* TO <field_status>   .
            IF sy-subrc = 0 .
              successcan = <field_status> .
            ENDIF.
          ENDIF.

          ASSIGN COMPONENT `GOVT_RESPONSE` OF STRUCTURE <datacan3>  TO  <datacan4>    .
          IF sy-subrc = 0 .
            ASSIGN <datacan4>->* TO <datacan2> .
            IF sy-subrc = 0 .

              ASSIGN COMPONENT `IRN` OF STRUCTURE <datacan2>  TO   <field_irncan>    .
              IF sy-subrc = 0 .
                ASSIGN  <field_irncan>->* TO  <field_irncan> .
                IF sy-subrc = 0 .
                  irncan =  <field_irncan> .
                ENDIF.
              ENDIF.

              ASSIGN COMPONENT `ACKNO` OF STRUCTURE <datacan2>  TO   <field_acknocan>     .
              IF sy-subrc = 0 .
                ASSIGN  <field_acknocan>->* TO  <field_acknocan>  .
                IF sy-subrc = 0 .
                  acknocan =  <field_acknocan>  .
                ENDIF.
              ENDIF.

              ASSIGN COMPONENT `ACKDT` OF STRUCTURE <datacan2>  TO   <field_ackdtcan>    .
              IF sy-subrc = 0 .
                ASSIGN  <field_ackdtcan>->* TO  <field_ackdtcan> .
                IF sy-subrc = 0 .
                  ackdtcan =  <field_ackdtcan> .
                ENDIF.
              ENDIF.

              ASSIGN COMPONENT `CANCELDATE` OF STRUCTURE <datacan2>  TO   <canceldate>    .
              IF sy-subrc = 0 .
                ASSIGN  <canceldate>->* TO  <canceldate> .
                IF sy-subrc = 0 .
                  canceldate =  <canceldate> .
                ENDIF.
              ENDIF.

            ENDIF.
          ENDIF.

        ENDLOOP .
      ENDIF.

      IF irncan IS NOT INITIAL.

        irn_billdata-irn            = irncan .
        irn_billdata-cancel_date    = sy-datum .
        irn_billdata-irn_status     = 'CANCEL'   .
        irn_billdata-cancel         = 'X'   .

        MODIFY zirn_table FROM  @irn_billdata   .
        COMMIT WORK AND WAIT.

        final_message_irn = successcan .
        status = final_message_irn .

      ELSE .
*        final_message_ewaybill = result911 .
        status = result911 .

      ENDIF  .
    ENDIF.
  ENDMETHOD.


  METHOD eway_bill_cancel.


    TYPES: BEGIN OF ty_result,
             str TYPE c LENGTH 5000,
           END   OF ty_result.

    TYPES: BEGIN OF ty_scope,
             scope TYPE string,
           END OF ty_scope.
    TYPES: BEGIN OF ty_response_auth,
             access_token(60).
             INCLUDE TYPE ty_scope.
    TYPES: resourceownerid(60),
             token_type(40),
*           expires_in          TYPE p DECIMALS 0,
             orgid(60),
           END OF ty_response_auth.
    DATA: lt_itab_result TYPE TABLE OF ty_result,
          gs_resp_auth   TYPE ty_response_auth.

    DATA : eway TYPE string .
    DATA : json1 TYPE string .
    DATA : json TYPE string .

    eway = invvoice .



    DATA: lv_service_url TYPE string,
          lv_http_status TYPE i,
          lv_token       TYPE string,
          ls_json        TYPE string,
          ls_json_temp   TYPE string.

    DATA: x1 TYPE string VALUE '{'  .
    DATA: x2 TYPE string VALUE '}'  .


    SELECT SINGLE * FROM  zeway_table WHERE docno = @invvoice  INTO @DATA(eway_billdata)  .

    IF eway IS NOT INITIAL.

      json1 =   | "ewbNo" : | && eway_billdata-ebillno && | ,"cancelRsnCode": "DATA_ENTRY_MISTAKE","cancelRmrk": "DATA_ENTRY_MISTAKE" |         .

      CONCATENATE x1  json1  x2 INTO json1 .

    ELSE .

      DATA: v1 TYPE string VALUE   '{"irn": "',
            v2 TYPE string VALUE '","cnlrsn": "1","cnlrem": "wrong entry" }'.

      CONCATENATE v1 eway v2 INTO json1 .


    ENDIF.

    DATA ewaybilldata TYPE zeway_table .
    CALL METHOD ztoken_authentication=>generate_authentication_token
      EXPORTING
        vbeln       = invvoice
        companycode = companycode
        button      = 'EWAYCANCEL'
      CHANGING
        lv_string   = json1
      RECEIVING
        result911   = DATA(result911).



    FIELD-SYMBOLS:

      <datacan2>          TYPE data,
      <errordetails1>     TYPE any,
      <field_ewaybillcan> TYPE any,
      <errordetails>      TYPE any,
      <errordemassage>    TYPE any,
      <field_status>      TYPE any,
      <canceldate>        TYPE any,
      <field_success>     TYPE any.

    DATA ewaybillcan     TYPE string .
    DATA ackdtcan   TYPE string .
    DATA acknocan   TYPE string .
    DATA successcan TYPE string .
    DATA errormassage   TYPE string .

    DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).

    IF lr_d1 IS BOUND.
      ASSIGN lr_d1->* TO <datacan2>.

      ASSIGN COMPONENT `ewbNumber` OF STRUCTURE <datacan2>  TO   <field_ewaybillcan>    .
      IF sy-subrc = 0 .
        ASSIGN  <field_ewaybillcan>->* TO  <field_ewaybillcan> .
        ewaybillcan =  <field_ewaybillcan> .
      ENDIF.
      ASSIGN COMPONENT `ewbStatus` OF STRUCTURE <datacan2>  TO   <field_success>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_success>->* TO  <field_success>  .
        IF  sy-subrc = 0 .
          successcan =  <field_success>  .
        ELSE.
          ASSIGN COMPONENT `errorDetails` OF STRUCTURE <datacan2>  TO  <errordetails>    .
          IF sy-subrc = 0 .
            ASSIGN  <errordetails>->* TO  <errordetails1>  .
            IF  sy-subrc = 0 .
              ASSIGN COMPONENT `error_message` OF STRUCTURE <errordetails1>  TO  <errordemassage>    .
              IF  sy-subrc = 0 .
                ASSIGN  <errordemassage>->* TO  <errordemassage>  .
                IF  sy-subrc = 0 .
                  errormassage = <errordemassage> .
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.


    IF ewaybillcan IS NOT INITIAL AND errormassage  IS INITIAL.
      SELECT SINGLE sddocumentcategory, companycode FROM i_billingdocumentbasic
            WHERE billingdocument = @invvoice  INTO (@DATA(bill_typ),@DATA(comp) )   .

      SELECT SINGLE * FROM zeway_table WHERE  docno = @invvoice INTO @DATA(billdsta).
      ewaybilldata-bukrs       =  comp.
      ewaybilldata-doctyp      =  billdsta-doctyp.
      ewaybilldata-docno       =  invvoice  .
      ewaybilldata-gjahr       =  billdsta-gjahr  .
      ewaybilldata-ebillno     =  ewaybillcan .
      ewaybilldata-status      =  'CANCEL' .
      ewaybilldata-cancel      =  'X' .

      MODIFY zeway_table FROM @ewaybilldata  .
      COMMIT WORK AND WAIT.

      status = successcan .

    ELSE .

      IF errormassage IS INITIAL .
*    {
        "error_code": "100202",
        "error_message": "NIC Servers not responding",
        "error_source": "GOVT"
*    }

        IF lr_d1 IS BOUND.
          ASSIGN lr_d1->* TO <datacan2>.
          IF  sy-subrc = 0 .
            ASSIGN COMPONENT `error_message` OF STRUCTURE <datacan2>  TO  <errordemassage>    .
            IF  sy-subrc = 0 .
              ASSIGN  <errordemassage>->* TO  <errordemassage>  .
              IF  sy-subrc = 0 .
                errormassage = <errordemassage> .
              ENDIF.
            ENDIF.
          ENDIF .
        ENDIF .

      ENDIF .

*      final_message_ewaybill = errormassage .
      status = errormassage .
    ENDIF.
  ENDMETHOD.
ENDCLASS.

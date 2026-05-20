CLASS zcl_sd_eway_bill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

CLASS-METHODS : UpdateBill
      IMPORTING VALUE(bill) type vbeln
      EXPORTING VALUE(flag) type abap_boolean
                VALUE(error) type string.

    CLASS-METHODS :generated_eway_bill
      IMPORTING zinvoice        TYPE i_billingdocument-billingdocument
                companycode     TYPE string OPTIONAL
                distance        TYPE string OPTIONAL
                transpoter_name TYPE string OPTIONAL
                transportid     TYPE string OPTIONAL
                transportdoc    TYPE string OPTIONAL
                vehiclenumber   TYPE string OPTIONAL
                eway_generate   TYPE string OPTIONAL
                jsonboolean TYPE c OPTIONAL
      RETURNING VALUE(status)   TYPE string.


    CLASS-DATA : gstin    TYPE string,
                 user     TYPE string,
                 password TYPE string.


    CLASS-DATA: BEGIN OF w_ewaybill,
                  ackdt        TYPE string,
                  ackno        TYPE string,
                  ewbno        TYPE string,
                  ewbdt        TYPE string,
                  status2      TYPE string,
                  success      TYPE string,
                  ewbvalidtill TYPE string,
                  km(30)       TYPE c,
                END OF w_ewaybill.



    CLASS-DATA :error_msg_part1 TYPE string,
                error_msg_part2 TYPE string.

    CLASS-DATA: BEGIN OF i_eway,
                  ewbnumber      TYPE string,
                  fromplace      TYPE string, "C length 100,
                  fromstate      TYPE string, "N length 2,
                  reasoncode     TYPE string,
                  reasonremark   TYPE string,
                  transdocno     TYPE string,
                  transdocdt     TYPE string,
                  transmode      TYPE string,
                  documentnumber TYPE string,
                  documenttype   TYPE string,
                  documentdate   TYPE string,
                  vehicletype    TYPE string,
                  vehno          TYPE string,
                  updateddate    TYPE string,
                  validupto      TYPE string,
                  errors         TYPE string,
                END OF  i_eway.
  PROTECTED  SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_SD_EWAY_BILL IMPLEMENTATION.


  METHOD generated_eway_bill .
DATA : invno TYPE i_billingdocument-billingdocument .
invno = |{ zinvoice ALPHA = IN  }| .

SELECT SINGLE from i_billingdocumentitem as a
INNER JOIN I_BillingDocument as c on (  C~BillingDocument = a~BillingDocument )
left OUTER join zmat_destmg as b on a~Material = b~material
LEFT OUTER JOIN zirn_table AS D ON ( D~docno = C~BillingDocument and d~bukrs = c~CompanyCode )
LEFT OUTER JOIN I_Customer   AS DD ON (   DD~Customer =   A~BillToParty  )
FIELDS a~BillingDocument,A~Division,A~Material,b~customermaterialdec , c~AccountingTransferStatus,
c~BillingDocumentType , c~yy1_pgi_status_bdh , d~irn_status,
DD~FreeDefinedAttribute01
WHERE a~BillingDocument = @invno
and a~Division in ( '10' , '11' )
into @data(check_des).


*if check_des is initial.
*DATA : flag type abap_boolean,
*       error type string.
*updatebill(
*  EXPORTING
*    bill  =  invno
*  IMPORTING
*    flag  = flag
*    error = error
*).
*if flag = abap_false.
*status = error.
*exit.
*endif.
*
*endif.
*



if jsonboolean <> 'X' .

if (  check_des-Division = '10' or check_des-Division = '11' ) and check_des-customermaterialdec is  INITIAL .
status = |Error : Please Maintain Customer Material Description|.
exit.
ELSEIF check_des-AccountingTransferStatus <> 'C' and (  check_des-yy1_pgi_status_bdh = '01' or check_des-yy1_pgi_status_bdh = '03' ) and check_des-BillingDocumentType = 'F2'  .
status = |Error : Document  is Pending for Accountinging| .
exit .
endif.

IF  check_des-FreeDefinedAttribute01 <> '01' . " Bypass in B2c Case it can only generate eway
IF check_des-BillingDocumentType = 'F2' and (  check_des-yy1_pgi_status_bdh = '01' or check_des-yy1_pgi_status_bdh = '03' ) and check_des-irn_status <> 'ACT' .
status = |Error : Generate IRN First| .
exit .
ENDIF.
ENDIF.

ENDIF.

SELECT SINGLE PLANT , Billingdocumenttype,DistributionChannel FROM I_BillingDocumentItem   WHERE BillingDocument  =  @invno  INTO  @DATA(WA_DATA)  .
"" WITHOUT IRN
DATA(lv_string) = zcl_sd_eway_bill_data=>eway_bill_data( invoice = invno
                                              CCODE           = companycode
                                              vehiclenumber   = vehiclenumber
                                              transpoter_name = transpoter_name
                                              transportid     = transportid
                                              transportdoc     = transportdoc
                                              distance        = distance        ).

if jsonboolean <> 'X' .
TRY.
        ztoken_authentication=>generate_authentication_token(
     EXPORTING
     vbeln = invno
     button = 'EWAYGENERATE'
     CHANGING
     lv_string = lv_string
     RECEIVING
     result911 = data(result911) ).
      CATCH cx_web_http_client_error cx_web_message_error.
        "handle exception
ENDTRY.


    FIELD-SYMBOLS:
      <datax>              TYPE data,
      <datay>              TYPE data,
      <dataz>              TYPE data,
      <data2>              TYPE data,
      <data3>              TYPE any,
      <field>              TYPE any,
      <field_ackdt>        TYPE any,
      <field_ackno>        TYPE any,
      <field_irn>          TYPE any,
      <field_ewbno>        TYPE any,
      <field_ewbdt>        TYPE any,
      <field_status>       TYPE any,
      <field_success>      TYPE any,
      <field_ewbvalidtill> TYPE any.

CLEAR : w_ewaybill.
    DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_d1 IS BOUND.
      ASSIGN lr_d1->* TO <datax>.
      IF sy-subrc = 0 .
        ASSIGN COMPONENT 'error_message' OF STRUCTURE <datax> TO FIELD-SYMBOL(<error_msg1>).
        IF <error_msg1> IS ASSIGNED.
          error_msg_part1 = <error_msg1>->*.
        ELSE.
          ASSIGN COMPONENT `GOVT_RESPONSE` OF STRUCTURE <datax> TO <field>    .
        ENDIF.

        IF <field> IS ASSIGNED.
          ASSIGN <field>->* TO <data2>  .
          IF sy-subrc = 0 .
            ASSIGN COMPONENT `EwbNo` OF STRUCTURE <data2>  TO   <field_ewbno>     .
            IF sy-subrc = 0.
              ASSIGN  <field_ewbno>->* TO  <field_ewbno>  .
              w_ewaybill-ewbno  = <field_ewbno> .
            ENDIF.

            ASSIGN COMPONENT `EwbDt` OF STRUCTURE <data2>  TO   <field_ewbdt>     .
            IF sy-subrc = 0.
              ASSIGN  <field_ewbdt>->* TO  <field_ewbdt>  .
              w_ewaybill-ewbdt  = <field_ewbdt> .
            ENDIF.

            ASSIGN COMPONENT `status` OF STRUCTURE <data2>  TO   <field_status>     .
            IF sy-subrc = 0.
              ASSIGN  <field_status>->* TO  <field_status>  .
              w_ewaybill-status2  = <field_status> .
            ENDIF.

            ASSIGN COMPONENT `Success` OF STRUCTURE <data2>  TO   <field_success>     .
            IF sy-subrc = 0.
              ASSIGN  <field_success>->* TO  <field_success>  .
              w_ewaybill-success  = <field_success> .
            ENDIF.


            ASSIGN COMPONENT `ewbvalidtill` OF STRUCTURE <data2>  TO FIELD-SYMBOL(<field_validupto>)   .
            IF sy-subrc = 0.
              ASSIGN <field_validupto>->* TO <field_validupto> .
              i_eway-validupto = <field_validupto> .
            ENDIF.

            ASSIGN COMPONENT `alert` OF STRUCTURE <data2>  TO  FIELD-SYMBOL(<km>)     .
            IF sy-subrc = 0.
              IF <km> IS BOUND.
                w_ewaybill-km = reverse( <km>->* ).
                SPLIT w_ewaybill-km+1(*) AT '' INTO w_ewaybill-km DATA(other).
                w_ewaybill-km = w_ewaybill-km+1(*).
                w_ewaybill-km = reverse( w_ewaybill-km ).
              ENDIF.
            ENDIF.
          ENDIF.

        ENDIF .
      ENDIF.

IF w_ewaybill-ewbno IS NOT INITIAL.

DATA :   wa_eway TYPE zeway_table .
        DATA :   i_typ TYPE c LENGTH 10 .
        DATA :   suptyp TYPE c LENGTH 10 .

      SELECT SINGLE sddocumentcategory, companycode FROM i_billingdocumentbasic
              WHERE billingdocument = @invno  INTO (@DATA(bill_typ),@DATA(comp) )   .

        IF bill_typ EQ 'M' .
         i_typ = 'INV'.
         suptyp     = 'B2B'.
        ELSEIF bill_typ = 'O'.
          i_typ = 'CRN'.
          suptyp     = 'B2B'.
        ELSEIF bill_typ = 'P'.
          i_typ = 'DBN'.
          suptyp     = 'B2B'.
        ELSEIF bill_typ = 'U'.
          i_typ = 'PINV'.
        ENDIF.


        DATA distance1 TYPE string.
        IF distance IS INITIAL .
          distance1 =  w_ewaybill-km.
        ELSE.
          distance1 = distance.
        ENDIF.

        wa_eway-distance    =  distance1 .
        wa_eway-transporter  = transpoter_name .
        wa_eway-transportid = transportid .

        DATA(userid) = cl_abap_context_info=>get_user_technical_name( ) .
        wa_eway-createdby = userid.

        wa_eway-bukrs       =  comp.
        wa_eway-doctyp      =  i_typ.
        wa_eway-docno       =  invno  .
        wa_eway-gjahr       =  sy-datum+0(4)  .
        wa_eway-ebillno     =  w_ewaybill-ewbno .
        wa_eway-egen_dat    =  sy-datum .
        wa_eway-status      =  'ACT'   .
        wa_eway-vehiclenum  =  vehiclenumber .
        IF  i_eway-validupto  IS NOT INITIAL .
          wa_eway-vdtodate    =  i_eway-validupto+0(4) &&  i_eway-validupto+5(2) &&  i_eway-validupto+8(2).
          wa_eway-vdfmtime    =  i_eway-validupto+11(2) && i_eway-validupto+14(2) && i_eway-validupto+17(2).
        ENDIF.

        IF w_ewaybill-ewbdt IS NOT INITIAL .
          wa_eway-vdfmdate  =  w_ewaybill-EwbDt+0(4) && w_ewaybill-EwbDt+5(2) && w_ewaybill-EwbDt+8(2).
          wa_eway-vdfmtime  =  w_ewaybill-EwbDt+11(2) && w_ewaybill-EwbDt+14(2) && w_ewaybill-EwbDt+17(2).
        ENDIF.

        MODIFY zeway_table FROM @wa_eway  .
        COMMIT WORK AND WAIT.


        DATA ewaypartb TYPE zeway_part_b  .
*        IF i_eway-ewbnumber IS NOT INITIAL.
        ewaypartb-docno       = invno .
        ewaypartb-ewbnumber   = w_ewaybill-ewbno.
        ewaypartb-updateddate = i_eway-updateddate.
        ewaypartb-validupto   = i_eway-validupto.
        ewaypartb-validupto = |{ ewaypartb-validupto+8(2) }/{ ewaypartb-validupto+5(2) }/{ ewaypartb-validupto+0(4) }|.
        MODIFY zeway_part_b FROM @ewaypartb  .
         COMMIT WORK AND WAIT .
      ELSE .
      ENDIF  .
    ENDIF.
    IF  w_ewaybill-ewbno  IS NOT INITIAL.
        status = |EWAY Bill { w_ewaybill-ewbno } Generated Successfully| .
    ELSEIF error_msg_part1 IS NOT INITIAL.
      status = |Error : EWAY Bill -{ error_msg_part1 } |.
    ELSE.
      status = |{ result911 } |.
    ENDIF.
else .
status = lv_string .
clear : lv_string , ewaypartb  , wa_eway.
exit.
ENDIF.
  ENDMETHOD.


  METHOD IF_OO_ADT_CLASSRUN~MAIN.

  ENDMETHOD.


  METHOD UPDATEBILL.
SELECT SINGLE FROM I_BillingDocument WITH PRIVILEGED ACCESS FIELDS BillingDocumentDate , YY1_BillingDocument_BDH
WHERE BillingDocument = @bill
INTO @DATA(billingdate).

if billingdate-YY1_BillingDocument_BDH is initial.

MODIFY ENTITIES OF I_BillingDocumentTP
 ENTITY BillingDocument
 UPDATE FROM VALUE #( ( %key-BillingDocument = bill
 BillingDocumentDate = billingdate-BillingDocumentDate
 YY1_BillingDocument_BDH = bill
 %control-BillingDocumentDate = if_abap_behv=>mk-on
 %control-YY1_BillingDocument_BDH = if_abap_behv=>mk-on  ) )
 REPORTED DATA(ls_reported_modify)
 FAILED DATA(ls_failed_modify).

 COMMIT ENTITIES BEGIN
 RESPONSE OF I_BillingDocumentTP
 REPORTED DATA(ls_reported_commit)
 FAILED DATA(ls_failed_commit).
 COMMIT ENTITIES END.

if ls_failed_modify is NOT INITIAL .
flag = abap_false.
error = |Error : {  ls_reported_modify-billingdocument[ 1 ]-%msg->if_message~get_text(  ) }|.
else.
flag = abap_true.
ENDIF.

COMMIT WORK AND WAIT.
CLEAR : billingdate.

endif.

  ENDMETHOD.
ENDCLASS.

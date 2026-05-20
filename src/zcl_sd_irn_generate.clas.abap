CLASS zcl_sd_irn_generate DEFINITION
PUBLIC
FINAL
CREATE PUBLIC .
PUBLIC SECTION.
CLASS-DATA : gstin    TYPE string,
             user     TYPE string,
             password TYPE string,
             result911 TYPE STRING.
CLASS-METHODS :
      generate_irn
      IMPORTING VALUE(invoice)       TYPE i_billingdocument-billingdocument
                      JSONBOOLEAN TYPE C
      RETURNING VALUE(review) TYPE string ,
      validateirn
      IMPORTING VALUE(bill) TYPE vbeln
      RETURNING VALUE(ERROR) TYPE string,
      UpdateBill
      IMPORTING VALUE(bill) type vbeln
      EXPORTING VALUE(flag) type abap_boolean
                VALUE(error) type string.
 CLASS-DATA :  wa_irn TYPE zirn_table .

PROTECTED SECTION.
PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SD_IRN_GENERATE IMPLEMENTATION.


METHOD  generate_irn.

***************************** First We Can Validate The IRN *****************
 validateirn( " To More Validation Done in this Method
  EXPORTING
    bill  = invoice
  RECEIVING
    error = review ).

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*IF review IS INITIAL.
*DATA : flag  TYPE abap_boolean,
*         error TYPE string.
*updatebill(  EXPORTING bill  = invoice IMPORTING flag  = flag error = error
*  ).
*IF flag = abap_false.
*review = error.
*ENDIF.
*ENDIF.

if review is not iniTIAL AND jsonboolean <> 'X'.
exit.
endif.

"""""""""""""" Put an condition to generate b2c or B2b IRN """""""""""""""""""""
SELECT SINGLE FROM I_BillingDocumentItem WITH PRIVILEGED ACCESS AS A
INNER JOIN I_Customer WITH PRIVILEGED ACCESS AS B ON ( B~Customer = A~BillToParty )
FIELDS B~FreeDefinedAttribute01
WHERE A~BillingDocument = @invoice
INTO @DATA(customercode) .

IF customercode <> '01' .
data(lv_string)  =  zcl_sd_irn_data=>get_table_fields( invoice = invoice ) .  " Collect the JSON
ELSEIF customercode = '01' .
lv_string  = zcl_createqrcode=>getb2cjson( invoice = invoice ) .
ENDIF.

IF jsonboolean = 'X' . "" JSON button Click then Send the response of JSON
CONDENSE lv_string NO-GAPS .
review = |{ lv_string }|.
EXIT .
else .

TRY.
ztoken_authentication=>generate_authentication_token(
EXPORTING
vbeln = invoice
button = SWITCH #( customercode WHEN '01' then 'SDB2CQRCODE' else 'SDIRNGENERATE'   )
CHANGING
lv_string = lv_string
RECEIVING
result911 = result911 ).
CATCH cx_web_http_client_error cx_web_message_error.
        "handle exception
ENDTRY.

if customercode = '01'. "" AT the time of B2C
data : wa type zstr_b2cresp .
  xco_cp_json=>data->from_string( result911 )->write_to( REF #( wa ) ).


IF wa-error is INITIAL.
SELECT SINGLE FROM i_billingdocumentbasic WITH PRIVILEGED ACCESS AS a
FIELDS
a~billingdocumenttype,
a~companycode ,
a~fiscalyear
WHERE a~billingdocument = @invoice  INTO @data(comp1)   .
wa_irn-bukrs         = comp1-companycode .
wa_irn-docno         = invoice.
wa_irn-doc_year      = comp1-fiscalyear.
wa_irn-type          = 'SD'.
wa_irn-doc_type      = comp1-billingdocumenttype.
wa_irn-irn           = ''.
wa_irn-odn_date      = sy-datum.
wa_irn-ack_no        = ''.
wa_irn-ack_date      = ''.
wa_irn-irn_status    = '' .
wa_irn-signed_inv    = wa-raw_qrcode .
wa_irn-signed_qrcode = wa-qr_code .
wa_irn-b2ctransactionid = wa-transaction_id.
MODIFY zirn_table FROM @wa_irn  .
COMMIT WORK AND WAIT.
review = |Success:- Doc. { invoice ALPHA = OUT } Successfully Generated| .
exit.
ELSE .
 review = |Error :- { result911 }| .
 exit.
endif.

else .
    FIELD-SYMBOLS:
      <data>            TYPE data,
      <data1>           TYPE data,
      <datag1>          TYPE data,
      <datag2>          TYPE data,
      <data2>           TYPE data,
      <data3>           TYPE data,
      <data4>           TYPE any,
      <field>           TYPE any,
      <field_dup>       TYPE any,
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


    REPLACE ALL OCCURRENCES OF '[{"custom_fields"' IN result911 WITH '{"custom_fields"'.
    REPLACE ALL OCCURRENCES OF 'nll}]' IN result911 WITH 'nll}'.
    DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_d1 IS BOUND.
      ASSIGN lr_d1->* TO <data>.

      ASSIGN COMPONENT `govt_response` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <data2>  .
      ENDIF.

      ASSIGN COMPONENT `Irn` OF STRUCTURE <data2>  TO   <field_irn>    .
      IF sy-subrc = 0 .
        ASSIGN <field_irn>->* TO <field_irn> .
        irn = <field_irn> .
      ENDIF.
      ASSIGN COMPONENT `AckDt` OF STRUCTURE <data2>  TO   <field_ackdt>    .
      IF sy-subrc = 0 .
        ASSIGN  <field_ackdt>->* TO  <field_ackdt> .
        ackdt =  <field_ackdt> .
      ENDIF.
      ASSIGN COMPONENT `AckNo` OF STRUCTURE <data2>  TO   <field_ackno>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_ackno>->* TO  <field_ackno>  .
        ackno =  <field_ackno>  .
      ENDIF.
      ASSIGN COMPONENT `SignedInvoice` OF STRUCTURE <data2>  TO   <field_signedinv>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_signedinv>->* TO  <field_signedinv>  .
        signdinv =  <field_signedinv>  .
      ENDIF.
      ASSIGN COMPONENT `SignedQRCode` OF STRUCTURE <data2>  TO   <field_signedqr>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_signedqr>->* TO  <field_signedqr>  .
        signdqr =  <field_signedqr>  .
      ENDIF.
      ASSIGN COMPONENT `Status` OF STRUCTURE <data2>  TO   <field_status>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_status>->* TO  <field_status>  .
        status1 =  <field_status>  .
      ENDIF.
      ASSIGN COMPONENT `Success` OF STRUCTURE <data2>  TO   <field_success>     .
      IF sy-subrc = 0 .
        ASSIGN  <field_success>->* TO  <field_success>  .
        success =  <field_success>  .
      ENDIF.
    ENDIF.

IF irn IS NOT INITIAL.
SELECT SINGLE FROM i_billingdocumentbasic WITH PRIVILEGED ACCESS AS a
FIELDS
a~billingdocumenttype,
a~companycode ,
a~fiscalyear
WHERE a~billingdocument = @invoice  INTO @comp1   .
wa_irn-bukrs         = comp1-companycode .
wa_irn-docno         = invoice.
wa_irn-doc_year      = comp1-fiscalyear.
wa_irn-type          = 'SD'.
wa_irn-doc_type      = comp1-billingdocumenttype.
wa_irn-irn           = irn.
wa_irn-odn_date      = sy-datum.
wa_irn-ack_no        = ackno.
wa_irn-ack_date      = ackdt.
wa_irn-irn_status    = status1 .
wa_irn-signed_inv    = signdinv .
wa_irn-signed_qrcode = signdqr .
MODIFY zirn_table FROM @wa_irn  .
COMMIT WORK AND WAIT.
review = |Success:- Doc. { invoice ALPHA = OUT } Successfully Generated| .
ELSE .
  review = |Error :- { result911 }| .
ENDIF.

ENDIF.

endif.

ENDMETHOD.


METHOD VALIDATEIRN.

SELECT FROM zvalidate_irn( p_bil = @bill ) WITH PRIVILEGED ACCESS AS A
LEFT OUTER JOIN i_billingdocumentitem AS B ON (   B~BillingDocument = @bill  )
LEFT JOIN I_Customer AS C ON (   C~Customer = B~BillToParty )
FIELDS a~BillingDocument , a~legalname , a~tradename , a~irn_unit  , a~customermaterialdec , a~ProductType , a~BaseUnit ,
a~yy1_pgi_status_bdh , a~Division , a~BillingDocumentType , a~AccountingTransferStatus , C~FreeDefinedAttribute01
WHERE A~BillingDocument = @bill
into TABLE @data(it) .
SORT IT BY BillingDocument .

error = REDUCE #(
INIT result = ||
FOR fs IN it
NEXT result = COND #(
    WHEN fs-legalname IS INITIAL AND fs-tradename IS INITIAL
      THEN | Error : Please Maintain Legal Name or Trade Name in (EInvoice Business Place TMG)|
    WHEN fs-irn_unit IS INITIAL
      THEN |Error : Please Maintain { fs-BaseUnit } Unit of Measurement (EInvoice Unit of Measure TMG)|
    WHEN ( fs-ProductType = 'ZFRT' OR fs-ProductType = 'ZHLD' ) AND fs-customermaterialdec IS INITIAL
      THEN |Error : Please Customer Material Description in (EInvoice Material Description TMG)|
    WHEN  fs-yy1_pgi_status_bdh = '02'
      THEN |Error : Can't Create EInvoice of IRN in (PGI Status 02)|
     WHEN ( fs-Division = '10' or fs-Division = '11' ) and fs-customermaterialdec is iNITIAL
     thEN |Error : Please Maintain Customer Material Description(EInvoice Material Description TMG)|
     WHEN ( ( fs-BillingDocumentType = 'F2' or fs-BillingDocumentType = 'G2' or fs-BillingDocumentType = 'L2' or fs-BillingDocumentType = 'CBRE' or fs-BillingDocumentType = 'JSTO' )  and fs-AccountingTransferStatus <> 'C'  )
     then |Error : Document  is Pending for Accountinging |
    ELSE result
  ) ).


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

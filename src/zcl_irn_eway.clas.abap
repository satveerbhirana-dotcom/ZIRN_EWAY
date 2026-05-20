CLASS zcl_irn_eway DEFINITION
  PUBLIC
  CREATE PUBLIC .


  PUBLIC SECTION.

    INTERFACES if_http_service_extension .
    inTERFACES if_oo_adt_classrun .

    TYPES : BEGIN OF ty_pay,
              BillingDocument              TYPE i_billingdocument-billingdocument,
              vehiclenumber           TYPE string,
              transportdocumentnumber TYPE string,
              transportname           TYPE string,
              distance                TYPE string,
            END OF ty_pay.




   TYPES: BEGIN OF ty_ewaybill_request,
         BillingDocument    TYPE STANDARD TABLE OF string WITH EMPTY KEY,
         eWayBillType       TYPE string,
         SalesOrgnisation   TYPE string,
       END OF ty_ewaybill_request.

     TYPES : BEGIN OF TY1,
             FromBillingDocument TYPE vbeln,
             ToBillingDocument type vbeln,
             FromBillingDocumentDate type string,
             ToBillingDocumentDate type string,
             eWayBillType type string ,
             SalesOrgnisation(4) type n,
             eND OF ty1.

DATA : LV_STR TYPE TY1 .
DATA lv_request TYPE ty_ewaybill_request.

   TYPES: BEGIN OF ty_ewaybill_request1,
         BillingDocument    TYPE  string ,
         eWayBillType       TYPE string,
         SalesOrgnisation   TYPE string,
       END OF ty_ewaybill_request1.

DATA lv_request1 TYPE ty_ewaybill_request1.





    TYPES : BEGIN OF ty_print,
              print TYPE string,
            END OF ty_print.
    CLASS-DATA : it_print        TYPE TABLE OF ty_print .


    CLASS-DATA : it_pay        TYPE TABLE OF ty_pay,
                 wa_user_respo TYPE zuser_responce,
                 it_user_respo TYPE TABLE OF zuser_responce,
                 multyprint(1) type c  .
    CLASS-DATA : BEGIN               OF wa_pay,
                   fiscalyear       TYPE string,
                   salesorgnisation TYPE string,
                   ewaybilltype     TYPE string,
                   lineitem         LIKE it_pay,
                 END OF wa_pay.

    CLASS-DATA : multi_pdf   TYPE string,
                 pdf_xstring TYPE xstring,
                 fi_invst type zfi_ein_print ,
                 FLAG TYPE ABAP_BOOL .

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_IRN_EWAY IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

DATA(req) = request->get_form_fields(  ).
response->set_header_field( i_name = 'ACCESS-CONTROL-ALLOW-ORIGIN' i_value = '*' ).
response->set_header_field( i_name = 'ACCESS-CONTROL-ALLOW-CREDENTIALS' i_value = 'TRUE' ).


DATA  : companycode  TYPE  string,
        profitcenter TYPE  c LENGTH 10,
        fromdate     TYPE  sy-datum,
        todate       TYPE  sy-datum,
        fraccdoc     TYPE  c LENGTH 10,
        toaccdoc     TYPE  c LENGTH 10,
        fiscalyear   TYPE  string,
        jsonboolean TYPE C LENGTH 1.

DATA(cancel) = VALUE #( req[ name = 'cancel' ]-value OPTIONAL ) .
fiscalyear   = VALUE #( req[ name = 'fiscalyear' ]-value OPTIONAL ) .
companycode  = VALUE #( req[ name = 'companycode' ]-value OPTIONAL ) .
profitcenter = VALUE #( req[ name = 'profitcenter' ]-value OPTIONAL ) .
fromdate     = VALUE #( req[ name = 'frompostingdate' ]-value OPTIONAL ) .
todate       = VALUE #( req[ name = 'topostingdate' ]-value OPTIONAL ) .
fraccdoc     = VALUE #( req[ name = 'fromaccountingdocument' ]-value OPTIONAL ) .
toaccdoc     = VALUE #( req[ name = 'toaccountingdocument' ]-value OPTIONAL ) .
jsonboolean     = VALUE #( req[ name = 'json' ]-value OPTIONAL ) .


it_print = VALUE #( ( print = 'ORIGINAL' ) ( print = 'DUPLICATE' ) ( print = 'SUPPLIER C' ) ( print = 'EXTRA' ) ) .
DATA(l_merger) = cl_rspo_pdf_merger=>create_instance( ).

DATA:json TYPE REF TO if_xco_cp_json_data.
DATA(body)  = request->get_text(  )  .
xco_cp_json=>data->from_string( body )->write_to( REF #( wa_pay ) ).


DELETE ADJACENT DUPLICATES FROM wa_pay-lineitem COMPARING BillingDocument .
LOOP AT wa_pay-lineitem ASSIGNING FIELD-SYMBOL(<WA_1>) .
 <WA_1>-BillingDocument = |{ <WA_1>-BillingDocument ALPHA = IN }| .
ENDLOOP.

SELECT FROM i_billingdocument AS a
FIELDS
a~billingdocument ,
a~billingdocumenttype ,
a~salesorganization ,
a~distributionchannel ,
a~division ,
a~accountingpostingstatus
FOR ALL ENTRIES IN @wa_pay-lineitem
 WHERE a~billingdocument = @wa_pay-lineitem-BillingDocument
INTO TABLE @DATA(it_acc).


SELECT FROM i_billingdocumentitem AS a
FIELDS
a~billingdocument ,
a~billingdocumentitem
FOR ALL ENTRIES IN @wa_pay-lineitem
 WHERE a~billingdocument = @wa_pay-lineitem-BillingDocument
INTO TABLE @DATA(it_Itm).


SELECT FROM i_billingdocumentitemprcgelmnt AS a
LEFT JOIN i_billingdocument AS B ON ( B~BillingDocument = A~BillingDocument )
FIELDS
a~billingdocument ,
a~billingdocumentitem ,
a~conditionamount ,
B~DistributionChannel ,
a~conditiontype
FOR ALL ENTRIES IN @wa_pay-lineitem
 WHERE a~billingdocument = @wa_pay-lineitem-BillingDocument
   AND a~conditiontype   IN ( 'JOCG','JOSG','JOIG' )
   AND a~conditionamount IS NOT INITIAL
INTO TABLE @DATA(it_tax).

SORT it_tax BY BillingDocumentItem .
DELETE ADJACENT DUPLICATES FROM it_tax COMPARING  BillingDocumentItem .
if lines( it_Itm ) > lines( it_tax ) .
data(GSTERR) = 'X' .
endif .

data : DISTCHNL TYPE C LENGTH 10 .
DATA : taxamt TYPE p LENGTH 16 DECIMALS 2 .

**********************************IRN***************************

IF wa_pay-ewaybilltype = 'eInvoice' .   "" SD IRN GENERATE

LOOP AT wa_pay-lineitem INTO DATA(wa_invoice).

DISTCHNL = VALUE #( it_acc[ BillingDocument = wa_invoice-BillingDocument ]-DistributionChannel OPTIONAL ) .

DATA(review) = zcl_sd_irn_generate=>generate_irn( invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|  jsonboolean = jsonboolean ).
IF jsonboolean <> 'X' .
wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
wa_user_respo-msg = review.
APPEND   wa_user_respo TO it_user_respo.
CLEAR : review,wa_user_respo , wa_invoice.
ENDIF.
ENDLOOP.
if jsonboolean <> 'X' .
xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).
ENDIF.


*******************************IRN PRINTS ****************************

ELSEIF wa_pay-ewaybilltype = 'EInvoice Print' .

""""""""""""""""""""""""""""""""""""" Start SD Side Einvoice Print """""""""""""""""""""""""""""""""""""""""""
/ui2/cl_json=>deserialize(
EXPORTING json = body
CHANGING data = LV_STR  ).

IF lv_str-frombillingdocument is not iNITIAL . " Trigger From SD Side

IF lv_str-tobillingdocument is NOT INITIAL .
SELECT FROM I_BillingDocument WITH PRIVILEGED ACCESS AS A
INNER JOIN zirn_table WITH PRIVILEGED ACCESS AS B ON ( B~docno = A~BillingDocument AND b~doc_year = a~FiscalYear and b~bukrs = a~CompanyCode )
FIELDS A~BillingDocument
WHERE A~BillingDocument BETWEEN @LV_STR-frombillingdocument AND @LV_STR-tobillingdocument
AND B~irn_status = 'ACT'
 INTO TABLE @data(itbill) .
SORT itbill ASCENDING BY BillingDocument .
DELETE ADJACENT DUPLICATES FROM itbill cOMPARING BillingDocument .
if itbill[] is not initial .
multyprint = 'X' .
endif.
ELSE.
SELECT FROM I_BillingDocument WITH PRIVILEGED ACCESS AS A
INNER JOIN zirn_table WITH PRIVILEGED ACCESS AS B ON ( B~docno = A~BillingDocument AND b~doc_year = a~FiscalYear and b~bukrs = a~CompanyCode )
FIELDS A~BillingDocument
WHERE A~BillingDocument = @LV_STR-frombillingdocument
AND B~irn_status = 'ACT' INTO TABLE @itbill .
SORT itbill ASCENDING BY BillingDocument .
DELETE ADJACENT DUPLICATES FROM itbill cOMPARING BillingDocument .
ENDIF.

IF itbill[] is not initial .
LOOP  AT itbill ASSIGNING FIELD-SYMBOL(<sd>) .
review = zeway_print=>read_postsinv( variable = |{ <sd>-billingdocument ALPHA = IN }| ).
pdf_xstring = xco_cp=>string( review )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
l_merger->add_document( pdf_xstring ).
ENDLOOP.
else.
flag = abap_true .
response->set_text( 'Error Kindly Generate The IRN First' ) . " IRN Not Generated Then the Error was Come
EXIT .
endif.
""""""""""""""""""""""""""""""""""""" End  SD Side Einvoice Print """""""""""""""""""""""""""""""""""""""""""

else .

""""""""""""""""""""""""""""""""""""" Start FI Side Einvoice Print """""""""""""""""""""""""""""""""""""""""""
/ui2/cl_json=>deserialize(
EXPORTING json = body
CHANGING data = fi_invst  ).

IF fi_invst-toaccountingdocument IS NOT INITIAL .
SELECT FROM I_JournalEntry WITH PRIVILEGED ACCESS AS A
INNER JOIN zirn_table WITH PRIVILEGED ACCESS AS B ON ( B~docno = A~AccountingDocument AND b~doc_year = a~FiscalYear and b~bukrs = a~CompanyCode )
FIELDS A~AccountingDocument
WHERE A~AccountingDocument BETWEEN @fi_invst-fromaccountingdocument AND @fi_invst-toaccountingdocument
AND A~CompanyCode = @fi_invst-comanycode INTO TABLE @data(itac) .
SORT itac ASCENDING BY AccountingDocument .
DELETE ADJACENT DUPLICATES FROM itac cOMPARING AccountingDocument .
if itac[] is not initial .
multyprint = 'X' .
endif.
ELSE .
SELECT FROM I_JournalEntry WITH PRIVILEGED ACCESS AS A
INNER JOIN zirn_table WITH PRIVILEGED ACCESS AS B ON ( B~docno = A~AccountingDocument AND b~doc_year = a~FiscalYear and b~bukrs = a~CompanyCode )
FIELDS A~AccountingDocument
WHERE A~AccountingDocument = @fi_invst-fromaccountingdocument
AND A~CompanyCode = @fi_invst-comanycode INTO TABLE @itac.
SORT itac ASCENDING BY AccountingDocument .
DELETE ADJACENT DUPLICATES FROM itac cOMPARING AccountingDocument .
ENDIF.

IF itac[] is not initial .
LOOP  AT itac ASSIGNING FIELD-SYMBOL(<FI>) .
review = zeway_print=>read_postsinv( variable = |{ <FI>-AccountingDocument ALPHA = IN }| ).
pdf_xstring = xco_cp=>string( review )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
l_merger->add_document( pdf_xstring ).
ENDLOOP.
else.
flag = abap_true .
response->set_text( 'Error Kindly Generate The IRN First' ) . " IRN Not Generated Then the Error was Come
EXIT .
endif.
endif.
""""""""""""""""""""""""""""""""""""" End of FI Side Einvoice Print """""""""""""""""""""""""""""""""""""""""""
CLEAR : wa_invoice .
ELSEIF wa_pay-ewaybilltype = 'eBill'. "" Generate The Eway Bill
LOOP AT wa_pay-lineitem  INTO wa_invoice.
DISTCHNL = VALUE #( it_acc[ BillingDocument = wa_invoice-BillingDocument ]-DistributionChannel OPTIONAL ) .
review = zcl_sd_eway_bill=>generated_eway_bill( zinvoice = |{ wa_invoice-BillingDocument ALPHA = IN }|  "Create EWay Bill
companycode     = wa_pay-salesorgnisation
vehiclenumber   = wa_invoice-vehiclenumber
transpoter_name = wa_invoice-transportname
transportdoc    = wa_invoice-transportdocumentnumber
distance        = wa_invoice-distance
jsonboolean = jsonboolean
 ).
if jsonboolean <> 'X' .
wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
wa_user_respo-msg = review.
APPEND   wa_user_respo TO it_user_respo.
CLEAR : review,wa_user_respo , wa_invoice .
ENDIF.
ENDLOOP.
IF jsonboolean <> 'X' .
xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).
ENDIF.

ELSEIF wa_pay-ewaybilltype = 'I-JSON'.
LOOP AT wa_pay-lineitem INTO wa_invoice.
  review = zcl_sd_irn_data=>get_table_fields( invoice = |{ wa_invoice-BillingDocument ALPHA = IN }| ).
  wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
  wa_user_respo-msg = review.
  APPEND   wa_user_respo TO it_user_respo.
  CLEAR : review,wa_user_respo.
ENDLOOP.

xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).
REPLACE ALL OCCURRENCES OF '\' IN review WITH ''.
REPLACE ALL OCCURRENCES OF '"MSG":"[{'    IN review WITH '{'.
REPLACE ALL OCCURRENCES OF '}}}]'    IN review WITH '}}}'.


ELSEIF wa_pay-ewaybilltype = 'eSalseInvoice'  . " Cancel SD Invoice

LOOP AT wa_pay-lineitem INTO wa_invoice.

SELECT SiNGLE FROM I_BillingDocument WITH PRIVILEGED ACCESS AS A
INNER JOIN zeway_table WITH PRIVILEGED ACCESS AS B ON (  B~docno = A~BillingDocument AND B~bukrs = A~CompanyCode  )
FIELDS B~ebillno , B~status
WHERE A~BillingDocument = @wa_invoice-billingdocument
INTO @DATA(EBILL).

IF ebill-status = 'ACT' .
FLAG = ABAP_TRUE .
response->set_text( 'Error Please Cancel the Eway Bill First' ) .
EXIT.
ELSE .
review = zirn_cancel=>cancel_irn( invvoice = |{ wa_invoice-BillingDocument ALPHA = IN }| invtype = 'SD' companycode =  wa_pay-salesorgnisation  ).
wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
wa_user_respo-msg = review.
APPEND   wa_user_respo TO it_user_respo.
CLEAR : review,wa_user_respo.
ENDIF.

ENDLOOP.


xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).

ELSEIF wa_pay-ewaybilltype = 'eSalseBill'  . " cancel E-Way bill .

LOOP AT wa_pay-lineitem INTO wa_invoice.
review = zirn_cancel=>eway_bill_cancel( invvoice =  |{ wa_invoice-BillingDocument ALPHA = IN }|   ).
wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
wa_user_respo-msg = review.
APPEND   wa_user_respo TO it_user_respo.
CLEAR : review,wa_user_respo.
ENDLOOP.

xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).
"""""""""""""""""""""""""""""""""""""""""""" SD Eway Bill Print """"""""""""""""""""""""""""
ELSEIF wa_pay-ewaybilltype = 'EwayBillPrint'.
multyprint = 'X' .

/ui2/cl_json=>deserialize(
EXPORTING json = body
CHANGING data = lv_request  ).

if lv_request-billingdocument[] is not initial .
LOOP AT lv_request-billingdocument INTO data(wa_acc)  .
data : bill type vbeln .
bill = |{ wa_acc ALPHA = IN }| .
SELECT SINGLE  FROM zeway_portalprint( p_vbeln = @bill ) wiTH PRIVILEGED ACCESS as a
fIELDS a~Ebillno WHERE docno = @bill and Status = 'ACT' INTO @DATA(EWAY).

if eway is not iNITIAL.
TRY.
review = zeway_print=>read_posts( variable = |{ wa_acc ALPHA = IN }| ).
  CATCH cx_static_check."handle exception
ENDTRY.
pdf_xstring = xco_cp=>string( review )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
l_merger->add_document( pdf_xstring ).
wa_user_respo-invoice = |{ wa_acc ALPHA = IN }|.
else .
flag = abap_true.
response->set_text( 'Error Kindly Generate the Eway First' ) .
EXIT .
eNDIF.
ENDLOOP.
ELSE .
flag = abap_true .
response->set_text( 'Error Please Enter the Billing Documement' ).
EXIT .
endif.
****************"""""""""""""""""""""""""""" End of SD Eway Bill Print  """"""""""""""""""""""""""""""
************************** FI E-INVOICE ***************
ELSEIF wa_pay-ewaybilltype = 'eFIInvoice'  AND cancel = '' . "" FI IRN GENERATE

LOOP AT wa_pay-lineitem INTO wa_invoice.
review = zfi_e_invoice=>get_table_fields( invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|
                                         year = fiscalyear  companycode = companycode  ) .
wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
wa_user_respo-msg = review.
APPEND   wa_user_respo TO it_user_respo.
CLEAR : review,wa_user_respo.
ENDLOOP.

xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).

**************************************************** FI-IRN JSON  ************************
ELSEIF wa_pay-ewaybilltype = 'E-JSONFI' .  "" FI IRN JSON

LOOP AT wa_pay-lineitem INTO wa_invoice.

  review  =  zfi_invoice_irn_data=>get_table_fields( invoice = |{ wa_invoice-BillingDocument ALPHA = IN }| year = fiscalyear companycode = wa_pay-salesorgnisation  ) .
  wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
  wa_user_respo-msg = review.
  APPEND   wa_user_respo TO it_user_respo.
  CLEAR : review,wa_user_respo.
ENDLOOP.

xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).
REPLACE ALL OCCURRENCES OF '\' IN review WITH ''.
REPLACE ALL OCCURRENCES OF '"MSG":"[{'    IN review WITH ' '.
REPLACE ALL OCCURRENCES OF '}}}]'    IN review WITH '}}'.

"""""""""""""""""""""" CANCEL FI E-INVOICE """"""""""""""""""""
ELSEIF wa_pay-ewaybilltype = 'eFIInvoice'  AND cancel = 'X' .

LOOP AT wa_pay-lineitem INTO wa_invoice.
  review = zirn_cancel=>cancel_irn( invvoice = |{ wa_invoice-BillingDocument ALPHA = IN }| invtype = 'FI' companycode =  wa_pay-salesorgnisation year = fiscalyear  ).

  wa_user_respo-invoice = |{ wa_invoice-BillingDocument ALPHA = IN }|.
  wa_user_respo-msg = review.
  APPEND   wa_user_respo TO it_user_respo.
  CLEAR : review,wa_user_respo.
ENDLOOP.

xco_cp_json=>data->from_abap( EXPORTING ia_abap = it_user_respo RECEIVING ro_json_data = json ).
json->to_string( RECEIVING rv_string = review ).

ENDIF.
""""" Send the Response
if flag = abap_true .
else .
IF multyprint <> 'X' .
      response->set_text( review ).
ELSE .
TRY .
DATA(l_poczone_pdf) = l_merger->merge_documents( ).
CATCH cx_rspo_pdf_merger INTO DATA(l_exception).
ENDTRY.
response->set_text( xco_cp=>xstring( l_poczone_pdf )->as_string( xco_cp_binary=>text_encoding->base64 )->value ) .
ENDIF.


endif.
  ENDMETHOD.


  METHOD IF_OO_ADT_CLASSRUN~MAIN.
DELETE FROM  zeway_table  WHERE bukrs = '1000' AND docno = '2510100005' AND status = '' .
COMMIT WORK AND WAIT .
  ENDMETHOD.
ENDCLASS.

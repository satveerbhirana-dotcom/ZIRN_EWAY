CLASS zeway_print DEFINITION
PUBLIC
FINAL
CREATE PUBLIC .
PUBLIC SECTION.
CLASS-DATA : irnpdfURL type string .
CLASS-METHODS :
    read_posts
      IMPORTING variable        TYPE string
        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check ,
        create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check ,
        read_postsinv
        IMPORTING variable tYPE vbeln
        RETURNING VALUE(result12) tyPE string .

CLASS-DATA :  result9 TYPE xstring,
              ewaylink TYPE STRING ,
              gstno type string,
              token type string .

PROTECTED SECTION.
PRIVATE SECTION.
ENDCLASS.



CLASS ZEWAY_PRINT IMPLEMENTATION.


METHOD read_postsinv .

SELECT SINGLE FROM zirn_table  wiTH PRIVILEGED ACCESS AS A
INNER JOIN zirn_token( p_bil = @variable ) wiTH PRIVILEGED ACCESS as b on (  b~BillingDocument = a~Docno and b~CompanyCode = a~Bukrs )
 fiELDS irn , bukrs , b~gstno , b~token  , a~b2ctransactionid
  WHERE docno = @variable
  AND A~irn_status = 'ACT' INTO @DATA(irn).
 if irn  is not iNITIAL .
 gstno = irn-gstno .
 token = irn-token .
 ELSE .
 EXIT.
 eNDIF.


 SELECT SINGLE FROM I_BillingDocumentItem WITH PRIVILEGED ACCESS AS A
INNER JOIN I_Customer WITH PRIVILEGED ACCESS AS B ON ( B~Customer = A~BillToParty )
FIELDS B~FreeDefinedAttribute01
WHERE A~BillingDocument = @variable
INTO @DATA(customercode) .


 if customercode = '01'.
 irnpdfURL = SWITCH #(  sy-sysid
               whEN 'ALZ' or 'B1H' " development tenant
               THEN
               |https://api-sandbox.clear.in/einv/v1/b2c/download-pdf?format=PDF|
               ELSE  " Production tenant
               |https://api-sandbox.clear.in/einv/v1/b2c/download-pdf?format=PDF| ) .
 data(json) = '["' && irn-b2ctransactionid && '"]' .
 condeNSE json no-gaps.
 else .
irnpdfURL = SWITCH #(  sy-sysid
               whEN 'ALZ' or 'B1H' " development tenant
               THEN
               |https://api-sandbox.clear.in/einv/v2/eInvoice//download?format=PDF&irns={ irn-irn }|
               ELSE  " Production tenant
               |https://api.clear.in/einv/v2/eInvoice//download?format=PDF&irns={ irn-irn }| ) .
endif.
DATA(url) = |{ irnpdfURL }|.
TRY.
DATA(client) = create_client( url ).
DATA(req) = client->get_http_request(  ).
req->set_header_field( i_name = 'gstin'    i_value = gstno ).
req->set_header_field( i_name = 'X-Cleartax-Auth-Token' i_value = token   ).
req->set_content_type( 'application/json' ).
if customercode = '01'.
req->set_text( json ).
result9 = client->execute( if_web_http_client=>post )->to_xstring(  ).
else.
result9 = client->execute( if_web_http_client=>get )->to_xstring(  ).
endif.
data(ls_data_xml) = cl_web_http_utility=>encode_x_base64( result9 ).
RESULT12 = ls_data_xml.
client->close(  )  .
CATCH cx_static_check into data(lv_exception) .
ENDTRY .

ENDMETHOD.


METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


METHOD read_posts.
SELECT SINGLE  FROM zeway_portalprint( p_vbeln = @variable ) wiTH PRIVILEGED ACCESS as a
fIELDS a~Ebillno , a~Status , A~Bukrs , a~Gstno , a~Token , a~id , a~Password WHERE docno = @variable
AND A~Status = 'ACT'
 INTO @DATA(EWAY).
IF eway is not inITIAL .
token = EWAY-Token .
gstno = eway-Gstno .
ELSE .
EXIT .
eNDIF.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
DATA(EJSON) =  '{' && |"ewb_numbers":[ { EWAY-ebillno } ], "print_type": "DETAILED"| && '}' .
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
ewaylink = SWITCH #(  sy-sysid whEN 'ALZ' or 'B1H'  THEN
                       |https://api-sandbox.clear.in/einv/v2/eInvoice/ewaybill/print?format=PDF|
                       ELSE  " Production tenant
                       |https://api.clear.in/einv/v2/eInvoice/ewaybill/print?format=PDF| ) .
DATA(url) = |{ ewaylink }|.
DATA(client) = create_client( url ).
DATA(req) = client->get_http_request(  ).
req->set_header_field( i_name = 'gstin' i_value = gstno ) .
req->set_header_field( i_name = 'X-Cleartax-Auth-Token'    i_value = token ).
req->set_content_type( 'application/json' ).

DATA: result9 TYPE xstring.
req->set_text( ejson ) .
result9 = client->execute( if_web_http_client=>post )->to_xstring(  ).
data(ls_data_xml) = cl_web_http_utility=>encode_x_base64( result9 ).
RESULT12 = ls_data_xml.
client->close(  )  .
ENDMETHOD.
ENDCLASS.

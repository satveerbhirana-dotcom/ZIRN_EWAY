CLASS ztoken_authentication DEFINITION
PUBLIC
FINAL
CREATE PUBLIC .
PUBLIC SECTION.
CLASS-DATA : access_token TYPE string ,
             uuid TYPE string,
             user_name TYPE string,
             password  TYPE string,
             token     TYPE string,
             gstin_d   TYPE string,
             lv_service_url type string ,
             invoice(10) TYPE c.
CLASS-METHODS :generate_authentication_token
      IMPORTING vbeln            LIKE invoice
                year             TYPE string OPTIONAL
                companycode      TYPE string OPTIONAL
                button           TYPE string
      CHANGING
                lv_string        TYPE string
      RETURNING VALUE(result911) TYPE string
      RAISING
        cx_web_http_client_error
        cx_web_message_error.
CLASS-METHODS: create_client
      IMPORTING url           TYPE string
      RETURNING VALUE(result) TYPE REF TO if_web_http_client
      RAISING   cx_static_check .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZTOKEN_AUTHENTICATION IMPLEMENTATION.


  METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD generate_authentication_token .

"""" Note assignment Get ID - Password and Gstin From TMG """""""""""
SELECT SINGLE FROM zirn_token( p_bil = @vbeln ) WITH PRIVILEGED ACCESS AS a
 FIELDS a~companycode , a~id , a~password , a~gstno , a~token
 WHERE a~billingdocument = @vbeln
 AND a~logicalsystem = @sy-sysid
 INTO @DATA(idpass) .

IF idpass IS NOT INITIAL.
USER_NAME = idpass-id.
Password  = idpass-password.
GSTIN_D =  idpass-gstno.
token     = idpass-token .
ENDIF.
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

IF sy-sysid = 'ALZ' or sy-sysid = 'B1H'   .  """ DEVELOPMENT
IF button   = 'SDIRNGENERATE' .
lv_service_url = 'https://api-sandbox.clear.in/einv/v2/eInvoice/generate'.
ELSEIF button = 'EWAYGENERATE'.
lv_service_url       =  'https://api-sandbox.clear.in/einv/v3/ewaybill/generate' . "" WITHOUT IRN
ELSEIF button   = 'FIIRNGENERATE' .
lv_service_url = 'https://api-sandbox.clear.in/einv/v2/eInvoice/generate'.
ELSEIF button     = 'EWAYCANCEL'.
lv_service_url  =  'https://api-sandbox.clear.in/einv/v2/eInvoice/ewaybill/cancel' .
ELSEIF button     = 'IRNCANCEL'.
lv_service_url  =  'https://api-sandbox.clear.in/einv/v2/eInvoice/cancel' .
ELSEIF button = 'SDB2CQRCODE'.
lv_service_url = 'https://api-sandbox.clear.in/einv/v1/b2c/generate-qr-code'.
ENDIF.
CONDENSE: lv_service_url.
TRY.
    uuid = cl_system_uuid=>create_uuid_x16_static(  ).
  CATCH cx_uuid_error.
    "handle exception
ENDTRY.

DATA(url) = |{ lv_service_url }|.
TRY.
    data(client) = create_client( url ).
  CATCH cx_static_check.
    "handle exception
ENDTRY.
DATA(req) = client->get_http_request(  ).

"""""""""""""""""""""""" In B2c only two header value Required """""""""
IF button = 'SDB2CQRCODE'.
req->set_header_field( i_name = 'gstin'     i_value = gstin_d ).
req->set_header_field( i_name = 'X-Cleartax-Auth-Token' i_value = token ).
ELSE."" B2b """""""""
req->set_header_field( i_name = 'user_id'   i_value = user_name  ).
req->set_header_field( i_name = 'password'  i_value = password ).
req->set_header_field( i_name = 'requestid' i_value = uuid ).
req->set_header_field( i_name = 'gstin'     i_value = gstin_d ).
req->set_header_field( i_name = 'X-Cleartax-Auth-Token' i_value = token ).
ENDIF.
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

ELSE  . "PRO """" PRD SERVER
IF button   = 'SDIRNGENERATE' .
lv_service_url = 'https://api.clear.in/einv/v2/eInvoice/generate'.
ELSEIF button = 'EWAYGENERATE'.
lv_service_url       =  'https://api.clear.in/einv/v3/ewaybill/generate' . "" WITHOUT IRN
ELSEIF button   = 'FIIRNGENERATE' .
lv_service_url = 'https://api.clear.in/einv/v2/eInvoice/generate'.
ELSEIF button     = 'EWAYCANCEL'.
lv_service_url  =  'https://api.clear.in/einv/v2/eInvoice/ewaybill/cancel' .
ELSEIF button     = 'IRNCANCEL'.
lv_service_url  =  'https://api.clear.in/einv/v2/eInvoice/cancel' .
ELSEIF button = 'SDB2CQRCODE'.
lv_service_url = 'https://api.clear.in/einv/v1/b2c/generate-qr-code'.
ENDIF.
CONDENSE: lv_service_url.
TRY.
uuid = cl_system_uuid=>create_uuid_x16_static(  ).
CATCH cx_uuid_error.
ENDTRY.
url = |{ lv_service_url }|.
TRY.
client = create_client( url ).
CATCH cx_static_check.
ENDTRY.
req = client->get_http_request(  ).
"""""""""""""""""""""""" In B2c only two header value Required """""""""
IF button = 'SDB2CQRCODE'.
req->set_header_field( i_name = 'gstin'     i_value = gstin_d ).
req->set_header_field( i_name = 'X-Cleartax-Auth-Token' i_value = token ).
ELSE."" B2b """""""""
req->set_header_field( i_name = 'user_id'   i_value = user_name  ).
req->set_header_field( i_name = 'password'  i_value = password ).
req->set_header_field( i_name = 'requestid' i_value = uuid ).
req->set_header_field( i_name = 'gstin'     i_value = gstin_d ).
req->set_header_field( i_name = 'X-Cleartax-Auth-Token' i_value = token ).
ENDIF.
ENDIF.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
req->set_content_type( 'application/json' ).
req->set_text( lv_string ) .
DATA: result9 TYPE string.
IF button = 'EWAYGENERATE'   .
result9 = client->execute( if_web_http_client=>put )->get_text( ) . "" WITHOUT IRN
ELSEif  button = 'EWAYCANCEL'.
result9 = client->execute( if_web_http_client=>post )->get_text( ) . "" WITHOUT IRN
ELSEIF button = 'SDB2CQRCODE'.
result9 = client->execute( if_web_http_client=>post )->get_text( ) .
ELSE.
  result9 = client->execute( if_web_http_client=>put )->get_text( ).
ENDIF .
client->close(  ) .
result911 = result9 .
ENDMETHOD.
ENDCLASS.

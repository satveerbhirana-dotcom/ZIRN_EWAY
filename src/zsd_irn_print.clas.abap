CLASS zsd_irn_print DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
CLASS-METHODS :
    read_posts
      IMPORTING variable        TYPE string
        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check ,
        create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check .


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_IRN_PRINT IMPLEMENTATION.


METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD read_posts.

  DATA(BRCT_OPEN)  = '{'.
  DATA(BRCT_CLOSE) = '}'.

 SELECT SINGLE * FROM zirn_table WHERE docno = @variable INTO @DATA(irn).

  SELECT SINGLE * FROM zsd_plant_address AS a INNER JOIN i_billingdocumentitembasic AS b ON ( a~plant =  b~plant )
    WHERE billingdocument =  @variable INTO @DATA(plantaddress) .




""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

   DATA(EJSON) = | { BRCT_OPEN } "Irn": "{ irn-irn }" { BRCT_close }|.

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
     IF sy-sysid = 'ALZ' OR sy-sysid = 'B1H' .
*      DATA : ewaylink  TYPE  string VALUE 'https://api-sandbox.clear.in/einv/v2/eInvoice/download'  .
      DATA : ewaylink  TYPE  string VALUE 'https://api-sandbox.clear.in/einv/v2/eInvoice/print?format=PDF'  .
      DATA : uuid TYPE string.

      uuid = cl_system_uuid=>create_uuid_x16_static(  ).

      DATA(url) = |{ ewaylink }|.
      DATA(client) = create_client( url ).
      DATA(req) = client->get_http_request(  ).

      req->set_header_field( i_name = 'gstin'    i_value = '07AAFCD5862R007' ).
      req->set_header_field( i_name = 'X-Cleartax-Auth-Token'    i_value = 'sandbox.3.b315fa30-31e3-44fa-a8a6-528bbfac18db_2b92f2a54137ff856514d0a89dfde4a27123c62e14e8b956fe9a92cf6545d7fc' ).
      req->set_content_type( 'application/json' ).
*      REQ->set_query( query = '' ).

      DATA: result9 TYPE xstring.
      req->set_query( query =  ejson  ).
      result9 = client->execute( if_web_http_client=>post )->to_xstring(  ).
      data(ls_data_xml) = cl_web_http_utility=>encode_x_base64( result9 ).
      RESULT12 = ls_data_xml.
      client->close(  )  .
    ELSE.

   ewaylink = 'https://api.clear.in/einv/v2/eInvoice/ewaybill/print?format=PDF' .
 DATA GSTIN TYPE STRING.
      uuid = cl_system_uuid=>create_uuid_x16_static(  ).
      url = |{ ewaylink }|.
      client = create_client( url ).

      req = client->get_http_request(  ).
      req->set_header_field( i_name = 'gstin'    i_value = GSTIN  ).
      req->set_header_field( i_name = 'X-Cleartax-Auth-Token'    i_value = '1.b8ceb830-484b-460a-8a86-7f926c760de9_91947033b9f1003d5fdc9e8634428be3f7dae3ff4659e98ba089ba5ca22ec410' ).
      req->set_content_type( 'application/json' ).

      req->set_text( ejson ) .
      DATA: result911 TYPE xstring.
      result911 = client->execute( if_web_http_client=>post )->to_xstring(  ) .
      ls_data_xml = cl_web_http_utility=>encode_x_base64( result911 ).
      RESULT12 = ls_data_xml.
      client->close(  )  .
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS zirnewaythroughportal DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

   INTERFACES if_oo_adt_classrun .

   CLASS-DATA : access_token TYPE string .

    CLASS-METHODS :
      read_posts
        IMPORTING
                  invoice TYPE string
        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check ,

     generate_authentication_token
        RETURNING VALUE(auth_token) TYPE string ,

      create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZIRNEWAYTHROUGHPORTAL IMPLEMENTATION.


    METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD generate_authentication_token.
    IF sy-sysid = 'C82' OR sy-sysid = 'CCG'.
       auth_token = '1.9b87773c-d01e-4944-a011-9d9d1ad76dee_c972e27583c71c227ebdc8829aec200b50c011b2ab0a4c141516dea36a7f74bb' .
     ELSE.
       auth_token = '1.b8ceb830-484b-460a-8a86-7f926c760de9_91947033b9f1003d5fdc9e8634428be3f7dae3ff4659e98ba089ba5ca22ec410' .
    ENDIF.
  ENDMETHOD.


  METHOD read_posts.

 DATA: vbeln1 TYPE c LENGTH 10.
       vbeln1  =   |{ invoice ALPHA = IN }|.
* DATA(invoice1) = | { invoice alpha = in }|.

  DATA(BRCT_OPEN)  = '{'.
  DATA(BRCT_CLOSE) = '}'.

 SELECT SINGLE * FROM zeway_table WHERE  docno = @vbeln1 INTO @DATA(EWAY).

  SELECT SINGLE * FROM zsd_plant_address AS a INNER JOIN i_billingdocumentitembasic AS b ON ( a~plant =  b~plant )
    WHERE billingdocument =  @vbeln1 INTO @DATA(plantaddress) .

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

   DATA(EJSON) = | { BRCT_OPEN } "ewb_numbers":[ { EWAY-ebillno } ], "print_type": "DETAILED" { BRCT_CLOSE } |.

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
   DATA(token)  = generate_authentication_token(  )  .
     IF sy-sysid = 'C82' OR sy-sysid = 'CCG' .

      DATA : ewaylink  TYPE  string VALUE 'https://api-sandbox.clear.in/einv/v2/eInvoice/ewaybill/print?format=PDF'  .
      DATA : uuid TYPE string.

      uuid = cl_system_uuid=>create_uuid_x16_static(  ).

      DATA(url) = |{ ewaylink }|.
      DATA(client) = create_client( url ).
      DATA(req) = client->get_http_request(  ).

      req->set_header_field( i_name = 'gstin'    i_value = '09AAFCD5862R006' ).
      req->set_header_field( i_name = 'X-Cleartax-Auth-Token'    i_value = '1.9b87773c-d01e-4944-a011-9d9d1ad76dee_c972e27583c71c227ebdc8829aec200b50c011b2ab0a4c141516dea36a7f74bb' ).
*      req->set_header_field( i_name = 'requestid' i_value = uuid ).
*      CONCATENATE 'X-Cleartax-Auth-Token'  token INTO access_token SEPARATED BY space.
*      req->set_header_field( i_name = 'Authorization' i_value = access_token ).
      req->set_content_type( 'application/json' ).

*      req->set_text( ejson ) .
*      DATA: result911 TYPE xstring.
      DATA: result9 TYPE string.
*      result911 = client->execute( if_web_http_client=>post )->to_xstring(  ) .
*      DATA(ls_data_xml) = cl_web_http_utility=>encode_x_base64( result911 ).
*      client->close(  )  .

      req->set_text( ejson ) .
      result9 = client->execute( if_web_http_client=>post )->get_text( ).
      result12 = xco_cp=>string( result9 )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
      client->close(  )  .
    ELSE.

   ewaylink = 'https://api.clear.in/einv/v2/eInvoice/ewaybill/print?format=PDF' .

 DATA GSTIN TYPE STRING.

 IF plantaddress-a-Plant >= '1001' and plantaddress-a-Plant <= '1006' .
          GSTIN          = '09AABCR1008H1ZQ' .

 ELSEIF plantaddress-a-Plant >= '1007' and plantaddress-a-Plant <= '1013' .
        GSTIN            = '09AABCR1008H1ZQ' .

 ELSEIF plantaddress-a-Plant >= '1014' and plantaddress-a-Plant <= '1018' .
        GSTIN            = '10AABCR1008H2Z6' .

 ELSEIF plantaddress-a-Plant = '1019' .
        GSTIN            = '20AABCR1008H1Z6' .

 ELSEIF plantaddress-a-Plant = '1020' .
        GSTIN            = '19AABCR1008H1ZP' .

 ELSEIF plantaddress-a-Plant = '1021' .
        GSTIN            = '23AABCR1008H1Z0' .

 ELSEIF plantaddress-a-Plant = '2001' .
        GSTIN            = '10AADCR6101R2ZF' .

 ELSEIF plantaddress-a-Plant >= '3001' or plantaddress-a-Plant <= '3003'.
        GSTIN            = '10ABGPC3022M2ZA' .

  ENDIF.

      uuid = cl_system_uuid=>create_uuid_x16_static(  ).
      url = |{ ewaylink }|.
      client = create_client( url ).

      req = client->get_http_request(  ).
      req->set_header_field( i_name = 'gstin'    i_value = GSTIN  ).
      req->set_header_field( i_name = 'X-Cleartax-Auth-Token'    i_value = '1.b8ceb830-484b-460a-8a86-7f926c760de9_91947033b9f1003d5fdc9e8634428be3f7dae3ff4659e98ba089ba5ca22ec410' ).
*      req->set_header_field( i_name = 'requestid' i_value = uuid ).
*      CONCATENATE 'X-Cleartax-Auth-Token'  token INTO access_token SEPARATED BY space.
*      req->set_header_field( i_name = 'Authorization' i_value = access_token ).
      req->set_content_type( 'application/json' ).

      req->set_text( ejson ) .
      DATA: result911 TYPE xstring.
*      DATA: result9 TYPE string.
      result911 = client->execute( if_web_http_client=>post )->to_xstring(  ) .
      DATA(ls_data_xml) = cl_web_http_utility=>encode_x_base64( result911 ).
      RESULT12 = ls_data_xml.
      client->close(  )  .


*      req->set_text( ejson ) .
*      result9 = client->execute( if_web_http_client=>post )->get_text( ).
*      result12 = xco_cp=>string( result9 )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
*      client->close(  )  .
    ENDIF.


  ENDMETHOD.
ENDCLASS.

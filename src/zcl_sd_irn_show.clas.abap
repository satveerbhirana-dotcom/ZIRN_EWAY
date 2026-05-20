CLASS zcl_sd_irn_show DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES : if_http_service_extension , if_oo_adt_classrun .
    TYPES:BEGIN OF ty_final,
            documentdate    TYPE string,
            postingdate     TYPE string,
            headertext      TYPE string,
            plant           TYPE string,
            material        TYPE i_product-product,
            quantity        TYPE string,
            wbselement      TYPE string,
            storagelocation TYPE string,
            warehouse       TYPE string,
            stbin           TYPE string,
            item_text       TYPE string,
            grrecipeint     TYPE string,
            unloading       TYPE string,
          END OF ty_final.
    CLASS-DATA:it_final TYPE TABLE OF ty_final.
    TYPES : BEGIN OF ty1,
              myfirst_table LIKE it_final,
            END OF ty1.

    CLASS-DATA: respo  TYPE ty1,
                itemno TYPE i_materialdocumentitem_2-materialdocumentitem.

    CLASS-DATA: fin_json TYPE string,
                return   TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SD_IRN_SHOW IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA(req) = request->get_form_fields( ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Origin'
                                i_value = '*' ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Credentials'
                                i_value = 'true' ).
    DATA(body) = request->get_text( ).

    xco_cp_json=>data->from_string( body )->write_to( REF #( respo ) ).

    DATA json TYPE string.
    IF respo IS INITIAL.
      RETURN.
    ENDIF.


    SELECT FROM    i_billingdocumentBASIC     AS a
       INNER JOIN  i_billingdocumentitem AS b ON ( b~billingdocument = a~billingdocument )
    FIELDS
    a~billingdocument,
    b~billingdocumentitem,
    a~billingdocumentdate,
    a~billingdocumentiscancelled,
    a~salesorganization,
    a~sddocumentcategory,
    a~distributionchannel,
    a~totalnetamount,
    A~SDPricingProcedure,
    b~transactioncurrency,
    b~BillingQuantity,
    CASE WHEN a~totaltaxamount IS INITIAL
      THEN a~totalnetamount
      ELSE a~totaltaxamount END AS totaltaxamount
WHERE
      a~billingdocumentiscancelled <> 'X'
  AND a~billingdocumenttype        <> 'S1'
  AND a~billingdocumenttype        <> 'S2'
  AND a~billingdocumenttype        <> 'S3'
  AND a~sddocumentcategory         <> 'N'
  AND b~salesdocumentitemcategory  <> 'TAP' INTO TABLE @DATA(it_inv).

IF IT_INV IS NOT INITIAL.

*SELECT * FROM zsd_condtype_tab AS A INNER JOIN @IT_INV AS B ON (  ) INTO TABLE @DATA(IT_CONDITION)



ENDIF.


  ENDMETHOD.
ENDCLASS.

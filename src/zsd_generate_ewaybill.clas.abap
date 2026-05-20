CLASS zsd_generate_ewaybill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    CLASS-DATA : access_token TYPE string .
    CLASS-DATA : final_message_ewaybill TYPE string .

    CLASS-METHODS :
      generate_ewaybill
        IMPORTING billingdocument TYPE char10 OPTIONAL
                  companycode     TYPE string OPTIONAL
                  distance        TYPE string OPTIONAL
                  transpoter_name TYPE string OPTIONAL
                  vehiclenumber   TYPE string  OPTIONAL
                  transportid     TYPE string  OPTIONAL
                  transportdoc    TYPE string OPTIONAL
        RETURNING VALUE(status)   TYPE string  .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_GENERATE_EWAYBILL IMPLEMENTATION.


  METHOD generate_ewaybill.

    DATA gv TYPE string .
    DATA gv1 TYPE string .
    DATA gv2 TYPE string .
    DATA gv3 TYPE string .


    SELECT SINGLE * FROM  i_billingdocumentbasic WHERE billingdocument = @billingdocument  INTO @DATA(invoicedate)   .
    SELECT SINGLE * FROM  i_billingdocumentpartner WHERE billingdocument = @billingdocument
                          AND partnerfunction =  'ZT' INTO @DATA(transportpartrner) .
    SELECT SINGLE * FROM i_supplier WHERE supplier = @transportpartrner-supplier  INTO @DATA(transportpartrner1)   .
    SELECT SINGLE * FROM  zirn_table WHERE  docno = @billingdocument    INTO @DATA(irn_deatils)   .

*    Shipping Partner Details
    SELECT SINGLE * FROM  i_billingdocumentpartner AS a  INNER JOIN i_customer AS b ON   ( a~customer = b~customer  )
                         WHERE a~billingdocument = @billingdocument AND a~partnerfunction = 'WE' INTO @DATA(shippingadd)   .
*    Dispatch Details

    SELECT SINGLE  FROM zsd_plant_address AS a
         INNER JOIN i_billingdocumentitembasic AS b ON ( a~plant =  b~plant )
         FIELDS
         a~plant ,
         a~plantname ,
         a~addresseefullname ,
         a~streete,
         a~city ,
         a~post ,
         b~ShippingPoint ,
         a~regcode

    where billingdocument =  @billingdocument INTO @DATA(plantaddress) .


*    ************Billing partener "BUYER'
    SELECT SINGLE * FROM   i_billingdocumentpartner AS a  INNER JOIN i_customer AS
                b ON   ( a~customer = b~customer  ) WHERE a~billingdocument = @billingdocument
                 AND a~partnerfunction = 'RE' INTO  @DATA(buyeradd)   .

    gv = |{ invoicedate-billingdocumentdate+6(2) }/{ invoicedate-billingdocumentdate+4(2) }/{ invoicedate-billingdocumentdate+0(4) }| .

    DATA  trsprt TYPE ytransport_det   .
    DATA : shipdtls TYPE yei_shipdtls_tt.
    DATA : dispdtls TYPE yei_dispdtls_t1.
    DATA : it_data2 TYPE STANDARD TABLE OF yinv_stu,
           wa_data2 TYPE  yinv_stu.
    DATA     irn   TYPE string .
    DATA     ejson TYPE string .

    DATA : line1  TYPE string VALUE '[{"Irn":" ' ,                      "IRN..............
           line2  TYPE string VALUE  '","Distance":',
           line3  TYPE string VALUE  ',"TransMode":"',
           line4  TYPE string VALUE  '","TransId":"',
           line5  TYPE string VALUE  '","TransName":"',
           line6  TYPE string VALUE  '","TransDocDt":"',
           line7  TYPE string VALUE  '","TransDocNo":"',
           line8  TYPE string VALUE  '","VehNo":"',
           line9  TYPE string VALUE  '","VehType":"',
           line10 TYPE string VALUE  '","ExpShipDtls":{"Addr1":"' ,     "ExpShipDtls......
           line11 TYPE string VALUE  '","Addr2":"',
           line12 TYPE string VALUE  '","Loc":"',
           line13 TYPE string VALUE  '","Pin":',
           line14 TYPE string VALUE  ',"Stcd":"',
           line15 TYPE string VALUE  '"},"DispDtls": {"Nm": "',         "DispDtls.........
           line16 TYPE string VALUE  '","Addr1":"',
           line17 TYPE string VALUE  '","Addr2":"',
           line18 TYPE string VALUE  '","Loc":"',
           line19 TYPE string VALUE  '","Pin":',
           line20 TYPE string VALUE  ',"Stcd":"',
           line21 TYPE string VALUE  '"}}]'.

    DATA  : vehitype TYPE  string .
    DATA  : kjj TYPE  string .


    trsprt-transdocno    =    transportdoc .
    trsprt-transid       =    transportid .
    trsprt-transname     =    transpoter_name .
*    IF invoicedate-yy1_vehiclenumber_bdh IS NOT INITIAL .
*      trsprt-transdocdt    =    gv  .
*    ENDIF.
*    trsprt-vehno         =    invoicedate-yy1_vehiclenumber_bdh .
    if trsprt-vehno is INITIAL .
    trsprt-vehno = vehiclenumber .
    endif .
*    trsprt-transmode     =    |{ invoicedate-yy1_transportmode_bdh ALPHA = OUT }| .
    trsprt-vehtype       =    'R'  .
    irn                  =    irn_deatils-irn .

    """"""""""""""""""""""""""""""""""""""""""""""""""Postal & State Code for Port Of Loading""""""""""""""""""""""""""""""""""""""""
*    SELECT SINGLE yy1_portofloading_bdh FROM i_billingdocumentbasic WHERE billingdocument = @billingdocument INTO @DATA(portdata)  .
data:portdata type char2.
    DATA: postal    TYPE string,
          loc       TYPE string,
          statecode TYPE string.

    IF portdata  = '01' .      " New Delhi Airport
      postal    = '110037'.
      statecode = '07' .
      loc = 'New Delhi Airport'.
    ELSEIF portdata  = '02' .   " Mundra
      postal    = '370421'.
      statecode = '24' .
      loc = 'Mundra'.
    ELSEIF portdata  = '03' .     " Pipavav
      postal    = '365560'.
      statecode = '24' .
      loc = 'Pipavav'.
    ELSEIF portdata  = '04' .      " Nhava Sheva
      postal    = '400707'.
      statecode = '27' .
      loc = 'Nhava Sheva'.
    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""" 02042025
      SELECT SINGLE FROM zship_add_tab AS a
   LEFT JOIN i_customer WITH PRIVILEGED ACCESS AS ab ON ab~customer = a~customr_code
   LEFT JOIN i_address_2 WITH PRIVILEGED ACCESS AS b ON b~addressid = ab~addressid
   LEFT JOIN i_regiontext WITH PRIVILEGED ACCESS AS c ON c~region = b~region AND c~country = b~country AND c~language = 'E'

    FIELDS
     a~customr_code  ,
     a~shipping_code  ,
     a~customr_name       ,
     a~shiptopartyaddress ,
     a~postalcode         ,
     a~regioncode         ,
     c~regionname         ,
     a~cityname

   WHERE a~customr_code =  @shippingadd-b-customer
*    AND a~shipping_code =  @invoicedate-yy1_shippingaddress_bdh
    INTO @DATA(ship_tab) .

  if ship_tab is NOT INITIAL .

    IF ( invoicedate-distributionchannel = '02' OR invoicedate-distributionchannel = '07' ) AND buyeradd-b-country NE 'IN' .
        invoicedate-customergroup = '02' .  """ for Export
      IF buyeradd-b-country NE 'IN' AND buyeradd-b-taxnumber3 IS   INITIAL.
        wa_data2-taxsch     =  'GST'.
        wa_data2-version    =  '1.1'.
        wa_data2-irn        =  'GST'.
        IF invoicedate-customergroup = '01'.
          wa_data2-suptyp     = 'EXPWP'.
        ELSEIF invoicedate-customergroup = '02'.
          wa_data2-suptyp     = 'EXPWOP'.
        ENDIF.

        wa_data2-regrev     =  'N'.
        wa_data2-ecmgstin   =  ' '.
        "BUYER DETAILS
        shipdtls-addr1 = ship_tab-customr_name .
        shipdtls-addr2 = ship_tab-cityname .
        shipdtls-loc   = loc .
        shipdtls-pin1  = postal .
        shipdtls-stcd  = statecode .
      ENDIF .

    ELSE.
      wa_data2-taxsch     =  'GST'.
      wa_data2-version    =  '1.1'.
      wa_data2-irn        =  'GST'.
      wa_data2-suptyp     = 'B2B'.
      wa_data2-regrev     =  'N'.
      wa_data2-ecmgstin   =  ' '.
      "BUYER DETAILS
      shipdtls-addr1 = ship_tab-customr_name .
      shipdtls-addr2 = ship_tab-customr_name .
      shipdtls-loc   = ship_tab-cityname .
      shipdtls-pin1  = ship_tab-postalcode .
      shipdtls-stcd  = ship_tab-regioncode .
    ENDIF.

  ELSE .

    IF ( invoicedate-distributionchannel = '02' OR invoicedate-distributionchannel = '07' ) AND buyeradd-b-country NE 'IN' .
        invoicedate-customergroup = '02' . """ for Export
      IF buyeradd-b-country NE 'IN' AND buyeradd-b-taxnumber3 IS   INITIAL.
        wa_data2-taxsch     =  'GST'.
        wa_data2-version    =  '1.1'.
        wa_data2-irn        =  'GST'.
        IF invoicedate-customergroup = '01'.
          wa_data2-suptyp     = 'EXPWP'.
        ELSEIF invoicedate-customergroup = '02'.
          wa_data2-suptyp     = 'EXPWOP'.
        ENDIF.
        wa_data2-regrev     =  'N'.
        wa_data2-ecmgstin   =  ' '.
        "BUYER DETAILS
        shipdtls-addr1 = shippingadd-b-customername .
        shipdtls-addr2 = shippingadd-b-streetname .
        shipdtls-loc   = loc .
        shipdtls-pin1  = postal .
        shipdtls-stcd  = statecode .
      ENDIF .

    ELSE.
      wa_data2-taxsch     =  'GST'.
      wa_data2-version    =  '1.1'.
      wa_data2-irn        =  'GST'.
      wa_data2-suptyp     = 'B2B'.
      wa_data2-regrev     =  'N'.
      wa_data2-ecmgstin   =  ' '.
      "BUYER DETAILS
      shipdtls-addr1 = shippingadd-b-customername .
      shipdtls-addr2 = shippingadd-b-streetname .
      shipdtls-loc   = shippingadd-b-cityname .
      shipdtls-pin1   = shippingadd-b-postalcode .
      shipdtls-stcd  = shippingadd-b-region .
    ENDIF.

 endif . "" shipping TMG


    IF plantaddress-plant = '2100' .
     if plantaddress-ShippingPoint = '2101' .
      dispdtls-nm         =  'KRN HVAC PRODUCTS PRIVATE LIMITED'.
      dispdtls-addr1      =  'Plot No. F-50 EPIP RIICO Industrial Area' .
      dispdtls-addr2      =  'Neemrana, Alwar, Rajasthan' .
      dispdtls-loc        =  'Neemrana' .
      dispdtls-stcd       =  '08'.
      dispdtls-pin1       =  '301705' .

      ELSEIF plantaddress-ShippingPoint = '2100' .
      dispdtls-nm         =  'KRN HVAC PRODUCTS PRIVATE LIMITED'.
      dispdtls-addr1      =  'Plot No. SP1-24, KRN HVAC Products Private Limited,' .
      dispdtls-addr2      =  'Neemrana, Kolila Joga, Alwar, Rajasthan' .
      dispdtls-loc        =  'Neemrana' .
      dispdtls-stcd       =  '08'.
      dispdtls-pin1       =  '301020' .

      endif .

    ELSE .

    dispdtls-nm    = plantaddress-plantname .
    dispdtls-addr1 = plantaddress-addresseefullname .
    dispdtls-addr2 = plantaddress-streete.
    dispdtls-loc   = plantaddress-city .
    dispdtls-pin1   = plantaddress-post .
    dispdtls-stcd  = plantaddress-regcode .
   ENDIF.


    IF distance IS INITIAL.
      SELECT SINGLE * FROM  zirn_table WHERE docno = @billingdocument  INTO @DATA(dist)   .

      IF   trsprt-transid  IS INITIAL .

        CONCATENATE line1 irn line2 dist-distance line3 trsprt-transmode line4 'null' line5 trsprt-transname
        line6 trsprt-transdocdt line7 trsprt-transdocno line8 trsprt-vehno line9 trsprt-vehtype  line10 shipdtls-addr1
        line11 shipdtls-addr2 line12 shipdtls-loc line13 shipdtls-pin1 line14 shipdtls-stcd line15 dispdtls-nm
        line16 dispdtls-addr1 line17 dispdtls-addr2 line18 dispdtls-loc line19 dispdtls-pin1 line20 dispdtls-stcd
        line21  INTO ejson .
        REPLACE ALL OCCURRENCES OF '"null"' IN ejson WITH 'null'.
        CONDENSE ejson.

      ELSE .

        CONCATENATE line1 irn line2 dist-distance line3 trsprt-transmode line4 trsprt-transid  line5 trsprt-transname
        line6 trsprt-transdocdt line7 trsprt-transdocno line8 trsprt-vehno line9 trsprt-vehtype  line10 shipdtls-addr1
        line11 shipdtls-addr2 line12 shipdtls-loc line13 shipdtls-pin1 line14 shipdtls-stcd line15 dispdtls-nm
        line16 dispdtls-addr1 line17 dispdtls-addr2 line18 dispdtls-loc line19 dispdtls-pin1 line20 dispdtls-stcd
        line21  INTO ejson .
        CONDENSE ejson.

      ENDIF .

    ELSE.

      IF   trsprt-transid  IS INITIAL .

        CONCATENATE line1 irn line2 distance line3 trsprt-transmode line4 'null' line5 trsprt-transname
        line6 trsprt-transdocdt line7 trsprt-transdocno line8 trsprt-vehno line9 trsprt-vehtype  line10 shipdtls-addr1
        line11 shipdtls-addr2 line12 shipdtls-loc line13 shipdtls-pin1 line14 shipdtls-stcd line15 dispdtls-nm
        line16 dispdtls-addr1 line17 dispdtls-addr2 line18 dispdtls-loc line19 dispdtls-pin1 line20 dispdtls-stcd
        line21  INTO ejson .
        REPLACE ALL OCCURRENCES OF '"null"' IN ejson WITH 'null'.
        CONDENSE ejson.

      ELSE .

        CONCATENATE line1 irn line2 distance line3 trsprt-transmode line4 trsprt-transid  line5 trsprt-transname
        line6 trsprt-transdocdt line7 trsprt-transdocno line8 trsprt-vehno line9 trsprt-vehtype  line10 shipdtls-addr1
        line11 shipdtls-addr2 line12 shipdtls-loc line13 shipdtls-pin1 line14 shipdtls-stcd line15 dispdtls-nm
        line16 dispdtls-addr1 line17 dispdtls-addr2 line18 dispdtls-loc line19 dispdtls-pin1 line20 dispdtls-stcd
        line21  INTO ejson .
        CONDENSE ejson.

      ENDIF .

    ENDIF.

    REPLACE ALL OCCURRENCES OF '"Distance":,' IN ejson WITH '"Distance": "0",'.

    CALL METHOD ztoken_authentication=>generate_authentication_token
      EXPORTING
        vbeln     = billingdocument
        button    = 'EWAYGENERATE'
      CHANGING
        lv_string = ejson
      RECEIVING
        result911 = DATA(result911).


*******************************************************************************************************************
    REPLACE ALL OCCURRENCES OF '[{"TransId":"' IN result911  WITH '{"TransId":"'.

    FIELD-SYMBOLS:
      <datax>              TYPE any,
      <datay>              TYPE any,
      <dataz>              TYPE any,
      <data2>              TYPE any,
      <data3>              TYPE any,
      <field>              TYPE any,
      <field_ackdt>        TYPE any,
      <field_ackno>        TYPE any,
      <field_irn>          TYPE any,
      <field_ewbno>        TYPE any,
      <field_ewbdt>        TYPE any,
      <field_status>       TYPE any,
      <field_success>      TYPE any,
      <error_message>      TYPE any,
      <field_ewbvalidtill> TYPE any.

    DATA  ackdt   TYPE string .
    DATA  ackno   TYPE string .
    DATA  ewbno   TYPE string .
    DATA  ewbdt   TYPE string .
    DATA  status2 TYPE string .
    DATA  success TYPE string .
    DATA  km TYPE string .
    DATA  ewbvalidtill TYPE string .
    DATA  error_message TYPE string .
    DATA: lr_str TYPE REF TO data.

    DATA(lr_d1) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_d1 IS BOUND.
      ASSIGN lr_d1->* TO <datax>.
      ASSIGN COMPONENT `ERROR_MESSAGE` OF STRUCTURE <datax> TO <error_message> .
      IF sy-subrc = 0 .
        ASSIGN <error_message>->* TO <error_message>  .
        error_message = <error_message> .
      ENDIF.
      IF error_message IS INITIAL .
        ASSIGN COMPONENT `GOVT_RESPONSE` OF STRUCTURE <datax> TO <field> .
        IF sy-subrc <> 0.
          LOOP AT <datax> ASSIGNING FIELD-SYMBOL(<fs>).
            ASSIGN <fs>->* TO FIELD-SYMBOL(<fs1>) .
            ASSIGN COMPONENT `GOVT_RESPONSE` OF STRUCTURE <fs1> TO <field>    .
            EXIT.
          ENDLOOP.
        ENDIF.
        IF sy-subrc = 0 .
          ASSIGN <field>->* TO <data2>  .
          IF sy-subrc = 0 .

            ASSIGN COMPONENT `Irn` OF STRUCTURE <data2> TO <field_irn>    .
            IF sy-subrc = 0 .
              ASSIGN <field_irn>->* TO <field_irn> .
              irn = <field_irn> .
            ENDIF.
            ASSIGN COMPONENT `EwbNo` OF STRUCTURE <data2>  TO   <field_ewbno>     .
            IF sy-subrc = 0 .
              ASSIGN  <field_ewbno>->* TO  <field_ewbno>  .
              ewbno  = <field_ewbno> .
            ENDIF.
            ASSIGN COMPONENT `EwbDt` OF STRUCTURE <data2>  TO   <field_ewbdt>     .
            IF sy-subrc = 0 .
              ASSIGN  <field_ewbdt>->* TO  <field_ewbdt>  .
              ewbdt  = <field_ewbdt> .
            ENDIF.
            ASSIGN COMPONENT `status` OF STRUCTURE <data2>  TO   <field_status>     .
            IF sy-subrc = 0 .
              ASSIGN  <field_status>->* TO  <field_status>  .
              status2  = <field_status> .
            ENDIF.
            ASSIGN COMPONENT `Success` OF STRUCTURE <data2>  TO   <field_success>     .
            IF sy-subrc = 0 .
              ASSIGN  <field_success>->* TO  <field_success>  .
              success  = <field_success> .
            ENDIF.
            ASSIGN COMPONENT `EWBVALIDTILL` OF STRUCTURE <data2>  TO   <field_ewbvalidtill>     .
            IF sy-subrc = 0 .
              ASSIGN  <field_ewbvalidtill>->* TO  <field_ewbvalidtill>  .
              ewbvalidtill  = <field_ewbvalidtill> .
            ENDIF.

            ASSIGN COMPONENT `alert` OF STRUCTURE <data2>  TO  FIELD-SYMBOL(<km>)     .
            IF sy-subrc = 0.
              IF <km> IS BOUND.
                km = reverse( <km>->* ).
                SPLIT km+1(*) AT '' INTO km DATA(other).
                km = km+1(*).
                km = reverse( km ).
              ENDIF.
            ENDIF.

          ENDIF.
        ENDIF.
      ENDIF.

      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      DATA respo         TYPE  yewayrescoll .
      DATA ewaybilldata  TYPE  zeway_table .

      IF ewbno IS NOT INITIAL.
        SELECT SINGLE sddocumentcategory, companycode FROM i_billingdocumentbasic
              WHERE billingdocument = @billingdocument  INTO (@DATA(bill_typ),@DATA(comp) )   .

        IF bill_typ EQ 'M' .
          wa_data2-i_typ = 'INV'.
          wa_data2-suptyp     = 'B2B'.
        ELSEIF bill_typ = 'O'.
          wa_data2-i_typ = 'CRN'.
          wa_data2-suptyp     = 'B2B'.
        ELSEIF bill_typ = 'P'.
          wa_data2-i_typ = 'DBN'.
          wa_data2-suptyp     = 'B2B'.
        ELSEIF bill_typ = 'U'.
          wa_data2-i_typ = 'PINV'.
        ENDIF.

        ewaybilldata-bukrs       =  comp.
        ewaybilldata-doctyp      =  wa_data2-i_typ.
        ewaybilldata-docno       =  billingdocument  .
        ewaybilldata-gjahr       =  sy-datum+0(4)  .
        ewaybilldata-ebillno     =  ewbno .
        ewaybilldata-egen_dat    =  sy-datum .
        ewaybilldata-status      =  'ACT'   .
        ewaybilldata-vehiclenum  =  vehiclenumber .

        DATA distance1 TYPE string.
        IF distance IS INITIAL .
          distance1 = km.
        ELSE.
          distance1 = distance.
        ENDIF.

        ewaybilldata-distance    =  distance1 .
        ewaybilldata-transporter = transpoter_name .
        ewaybilldata-transportid = transportid .

        DATA(userid) = cl_abap_context_info=>get_user_technical_name( ) .
        ewaybilldata-createdby = userid.

        IF ewbvalidtill IS NOT INITIAL . " 2024-07-10 13:18:00
          ewaybilldata-vdtodate    =  ewbvalidtill+0(4) && ewbvalidtill+5(2) && ewbvalidtill+8(2).
          ewaybilldata-vdfmtime    =  ewbvalidtill+11(2) && ewbvalidtill+14(2) && ewbvalidtill+17(2).
        ENDIF.
        IF EwbDt IS NOT INITIAL .
          ewaybilldata-vdfmdate    =  EwbDt+0(4) && EwbDt+5(2) && EwbDt+8(2).
          ewaybilldata-vdfmtime    =  EwbDt+11(2) && EwbDt+14(2) && EwbDt+17(2).
        ENDIF.

        MODIFY zeway_table FROM @ewaybilldata  .
        COMMIT WORK AND WAIT.

        status = |Eway Bill { ewbno } Generated Successfully| .

      ELSE .

        final_message_ewaybill = result911 .
        status = final_message_ewaybill .
      ENDIF.

    ENDIF.

   CLEAR : final_message_ewaybill  .
  ENDMETHOD.
ENDCLASS.

CLASS zsd_tax_inv_print DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.



    CLASS-METHODS :
      read_posts
        IMPORTING variable        TYPE string
                  print           TYPE string

        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check ,



      dat_format
        IMPORTING zdate         TYPE sy-datum
                  sep           TYPE c
        RETURNING VALUE(f_date) TYPE string .

    INTERFACES if_oo_adt_classrun .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_TAX_INV_PRINT IMPLEMENTATION.


  METHOD dat_format .

    f_date = |{  zdate+6(2) }{ sep }{ zdate+4(2) }{ sep }{ zdate+0(4) }| .

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(test)  = read_posts( variable =  '0090000024' print = 'ORIGINAL' ) .
  ENDMETHOD.


  METHOD read_posts.
    DATA(sp_len) = 10.
****************************** SELECT DATA FROM DATA BASE
    SELECT SINGLE
                    FROM i_billingdocumentbasic AS a
                     LEFT JOIN zeway_cds AS ewaybill ON (   ewaybill~docno = a~billingdocument AND ewaybill~cancel <> 'X' )
                     LEFT JOIN zirn_cds AS irn ON (   irn~docno = a~billingdocument )
                     LEFT JOIN  i_regiontext AS reg ON ( reg~region = a~region AND reg~language = 'E' )
                     LEFT JOIN i_billingdocumentpartnerbasic AS za ON ( za~billingdocument = a~billingdocument AND za~partnerfunction = 'ZT' )
                     LEFT JOIN i_supplier AS zas ON ( zas~supplier = za~supplier )

                   FIELDS a~billingdocument ,
                   a~billingdocumentdate,
                   a~distributionchannel,
                   a~billingdocumenttype,
                   a~createdbyuser,
*                   a~yy1_lrdate_bdh,
*                   a~yy1_lrnumber_bdh,
*                   a~yy1_vehiclenumber_bdh,
*                   a~yy1_vendorcode_bdh,
*                   a~yy1_shippingaddress_bdh,
*                   a~yy1_shippingpoint_bdh,
                   a~totalnetamount ,
                   a~totaltaxamount ,
                   a~transactioncurrency ,
                   a~accountingexchangerate ,
                   za~supplier ,
                   zas~suppliername ,
                   irn~ackdate,
                   irn~ackno,
                   irn~signedqrcode,
                   irn~irn,
                   ewaybill~ebillno,
                   ewaybill~egendat ,
                   a~salesorganization
                     WHERE a~billingdocument =  @variable
                     AND a~billingdocumentiscancelled = ''
                     AND a~cancelledbillingdocument = ''
                      INTO  @DATA(billhead) .


    SELECT SINGLE FROM zbillto AS a
    FIELDS
    a~billingdocument,
    a~customer,
    a~customername,
    a~region,
    a~regionname,
    a~streetprefixname1,
    a~streetprefixname2,
    a~streetsuffixname1,
    a~streetsuffixname2,
    a~taxnumber3,
    a~PostalCode,
    a~panno,
    a~mob_no,
    a~cityname     " Destination

    WHERE a~billingdocument =  @variable
    INTO @DATA(bill_data) .

    SELECT SINGLE FROM zshipto AS a
    FIELDS
    a~billingdocument,
    a~customer,
    a~customername,
    a~region,
    a~regionname,
    a~streetprefixname1,
    a~streetprefixname2,
    a~streetsuffixname1,
    a~streetsuffixname2,
    a~taxnumber3,
    a~PostalCode,
    a~panno,
    a~mob_no,
    a~cityname     " Destination

   WHERE a~billingdocument =  @variable
    INTO @DATA(ship_data) .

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

   WHERE a~customr_code =  @ship_data-customer
*    AND a~shipping_code = @billhead-yy1_shippingaddress_bdh
    INTO @DATA(ship_tab) .

    """""""""""""""""""""""""""""""""""""""""""""""

    DATA : s_name       TYPE c LENGTH 100,
           s_add        TYPE c LENGTH 200,
           s_panno      TYPE c LENGTH 50,
           PINCODE      TYPE c LENGTH 50,
           s_mob_no     TYPE c LENGTH 50,
           s_city       TYPE c LENGTH 50,
           s_postal     TYPE c LENGTH 50,
           s_regionname TYPE c LENGTH 50,
           s_taxnumber3 TYPE c LENGTH 50.

    IF ship_tab IS NOT INITIAL .
      s_name = ship_tab-customr_name .
      s_add  = ship_tab-shiptopartyaddress .
*      s_city  = ship_tab-cityname .
*      s_postal  = ship_tab-postalcode .
      s_regionname = |{ ship_tab-regionname }/{ ship_tab-regioncode }| .
    ELSE .
      s_name = ship_data-customername .
      s_add  = |{ ship_data-streetprefixname1 } { ship_data-streetprefixname2 } { ship_data-streetsuffixname1 } { ship_data-streetsuffixname2 }| .
      s_regionname = |{ ship_data-regionname }/{ ship_data-region }| .
*      s_city  = ship_data-cityname .
*      s_postal  = ship_data-postalcode .
    ENDIF.

 """""""""""""""""""""""""""""""""""""""""""
 SELECT SINGLE * FROM I_BillingDocument AS A WHERE BillingDocument = @variable INTO @DATA(BILLL).

* SELECT SINGLE * FROM ZSHIP_ADD_TAB_CDS WHERE CustomrCode =  @ship_data-Customer AND ShippingCode = @billl-YY1_ShippingAddress_BDH INTO @DATA(VN).

*IF BILLL-YY1_ShippingAddress_BDH IS NOT INITIAL.
*  PINCODE = |{ VN-CityName } ({ VN-postalCode })|.
*ELSE.
  PINCODE = |{ ship_data-CityName } ({ ship_data-PostalCode })|.

*ENDIF.






    s_panno  = ship_data-panno.
*    PINCODE  = |{ ship_data-CityName } ({ ship_data-PostalCode })|.
    s_mob_no = ship_data-mob_no .
    s_taxnumber3 = ship_data-taxnumber3 .








    """""""""""""""""""""""""""""""""""""""""""""""

    SELECT  FROM i_billingdocumentitembasic AS a
    LEFT JOIN  i_salesdocument AS d ON ( d~salesdocument = a~salesdocument )
    LEFT JOIN  i_salesdocumentitem AS e ON ( e~salesdocument = a~salesdocument AND e~salesdocumentitem = a~salesdocumentitem )
    LEFT JOIN  i_deliverydocumentitem AS f ON ( f~deliverydocument = a~referencesddocument AND f~deliverydocumentitem = a~referencesddocumentitem )
    LEFT JOIN i_paymenttermstext AS c ON ( c~paymentterms = d~customerpaymentterms AND c~language = 'E' )
     FIELDS
     a~billingdocument ,
     a~salesdocument,
     a~ShippingPoint,
     D~SalesDocumentType,
     e~salesdocumentitem,
     e~materialbycustomer,
     e~salesdocumentitemtext ,
     a~referencesddocument,
     a~referencesddocumentitem,
     f~materialbycustomer AS del_materialbycustomer,
     c~paymenttermsname,
     c~paymenttermsdescription,
*     e~yy1_rev2_sdi ,
     d~purchaseorderbycustomer AS refpo,
     d~customerpurchaseorderdate


     WHERE  a~billingdocument = @variable
     INTO TABLE @DATA(it_so_ref) .

    DATA : paymenterms TYPE c LENGTH 400.

    READ TABLE it_so_ref INTO DATA(wa_ref) INDEX 1 .

    IF wa_ref-paymenttermsname <> ' ' .
      paymenterms = wa_ref-paymenttermsname .
    ELSE.
      paymenterms = wa_ref-paymenttermsdescription .
    ENDIF.

*    data(ShippPoint) = wa_ref-ShippingPoint .


    SELECT FROM i_billingdocumentitembasic  AS a
 INNER JOIN i_billingdocument AS hed ON ( hed~billingdocument = a~billingdocument )
 LEFT OUTER JOIN zbill_price_cond AS b ON ( b~billingdocument = a~billingdocument AND b~billingdocumentitem = a~billingdocumentitem )
 LEFT JOIN i_productdescription_2 AS e ON ( e~product = a~material AND e~language = 'E' )
 LEFT JOIN i_productplantbasic AS h ON ( h~product = a~material AND h~plant = a~plant )
* LEFT JOIN ztaxcode_summary AS tax ON ( tax~taxcode = a~taxcode )
 LEFT JOIN i_unitofmeasure AS um ON ( um~unitofmeasure = a~billingquantityunit   )
 FIELDS
      a~referencesddocument,
      a~referencesddocumentitem,
      a~salesdocument,
      a~salesdocumentitem,
      a~billingdocument,
      a~billingdocumentitem,
      a~billingdocumentitemtext,
      a~billingquantity,
      a~billingquantityunit,
*      a~PriceDetnExchangeRate,
      um~unitofmeasure_e AS uom ,
      a~material,
      a~taxcode,
*      tax~taxcodedescription,
*      tax~gstrate ,
*      tax~gstrate_gst ,
*      tax~gst_type ,
      e~productdescription ,
      a~plant,
      h~consumptiontaxctrlcode AS hsn,
*      a~yy1_rev2_bdi ,
*      HED~YY1_ShippingAddress_BDH,

      a~taxamount,
      a~netamount,
      b~jocg_amt ,
      b~josg_amt ,
      b~joig_amt ,
      b~zr00_rate ,
      b~zr00_amt ,
      b~zd01_amt ,
      b~zd02_amt ,
      b~zrof_amt ,
*      b~zf01_amt + b~zi01_amt + b~zp01_amt + b~zbas_amt + b~zp02_amt + b~zpos_amt + b~zc01_amt   AS totaltaxableamount ,
      0 AS totaltaxableamount ,
      b~zbas_amt ,
      b~ztcs_amt ,
      b~zf01_amt ,
      b~zi01_amt ,
      b~zp01_amt ,
      b~zp02_amt ,
      b~zpos_amt ,
      b~zc01_amt



 WHERE a~billingdocument = @variable
     AND hed~billingdocumentiscancelled = ''
     AND hed~cancelledbillingdocument = ''
     AND a~billingquantity > 0
 INTO TABLE @DATA(it_item).

    DATA : inv TYPE i_billingdocument-billingdocument  .
    inv = variable .
*    DATA(longtexthead) = zsd_invoice_hed_text_data=>inv_headtext_data( invoiceno = inv  inv_textid = 'TX05' )  .


******************************** DATA ADJUST

    DATA : gstin TYPE string,
           add1  TYPE string,
           add2  TYPE string,
           add3  TYPE string,
           add4  TYPE string,
           add5  TYPE string.
    IF billhead-salesorganization = '1000' .
      gstin = '08AAGCK7380J1Z2' .
      add1  = 'KRN HEAT EXCHANGER AND REFRIGERATION LIMITED' .
      add2  = '(Formerly Known As KRN Heat Exchanger And Refrigeration Pvt. Ltd.)' .
      add3  = 'Plot No. F-46,47,48 & 49, EPIP, RIICO Industrial Area Neemrana Rajasthan 301705' .
      add4  = 'CIN:U29309RJ2017PLC058905, PAN :AAGCK7380J' .
      add5  = 'Email:info@krnheatexchanger.com' .

    ELSEIF billhead-salesorganization = '2000' .
      gstin = '08AAKCK1357R1ZT' .
      add1  = 'KRN HVAC PRODUCTS PRIVATE LIMITED' .
      add2  = 'Plot No. SP1-24, KRN HVAC Products Private Limited,' .
      add3  = 'Neemrana, Kolila Joga, Alwar, Rajasthan' .
*      add3  = 'Plot No. SP1-24, KRN HVAC Products Private Limited, Neemrana, Kolila Joga, Alwar, Rajasthan' .
      add4  = 'CIN : U29309RJ2017PLC058905, PAN : AAKCK1357R' .
      add5  = 'Email:info@krnheatexchanger.com' .

    ENDIF.

    DATA it_fin LIKE it_item .
    DATA(it_hsn) = it_item[] .
    SORT it_hsn BY hsn .
    DELETE ADJACENT DUPLICATES FROM it_hsn COMPARING hsn .




    it_fin  =  VALUE #( FOR wa_sum IN it_hsn (
                            hsn = wa_sum-hsn

*                            gstrate_gst = wa_sum-gstrate_gst
*                            taxamount   =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
*                            WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-jocg_amt + wa_sum2-josg_amt + wa_sum2-joig_amt )
*                            totaltaxableamount =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
*                            WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-zf01_amt + wa_sum2-zi01_amt + wa_sum2-zp01_amt
*                                          + wa_sum2-zbas_amt + wa_sum2-zp02_amt + wa_sum2-zpos_amt + wa_sum2-zc01_amt
*                            )
*                            zr00_amt   =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
*                              WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-zr00_amt  )
                            taxamount   =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
                            WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-taxamount )

                            zbas_amt   =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
                            WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-zbas_amt + wa_sum2-zf01_amt + wa_sum2-zi01_amt
                                         + wa_sum2-zp01_amt + wa_sum2-zp02_amt + wa_sum2-zpos_amt    )
*                            zbas_amt   =  REDUCE #(  INIT y TYPE zdec16     FOR  wa_sum2 IN it_item
*                            WHERE ( hsn = wa_sum-hsn ) NEXT y = y + wa_sum2-zbas_amt )

                               ) ) .

    DATA(it_tax) = it_item[] .
*    SORT it_tax BY gstrate .
    DELETE ADJACENT DUPLICATES FROM it_tax." COMPARING gstrate .
    it_tax  =  VALUE #( FOR wa_sum IN it_tax (
                            taxcode = wa_sum-taxcode
*                            gstrate = wa_sum-gstrate
*                            gstrate_gst = wa_sum-gstrate_gst
                            taxamount   =  REDUCE #( INIT y TYPE zdec16 FOR wa_sum2 IN it_item
*                            WHERE ( gstrate = wa_sum-gstrate )
                            NEXT y = y + wa_sum2-jocg_amt + wa_sum2-joig_amt )
                               ) ) .






    DATA : srno       TYPE i,
           freight    TYPE p DECIMALS 2,
           discount   TYPE p DECIMALS 2,
           roundof    TYPE p DECIMALS 2,
           taxableamt TYPE p DECIMALS 2,
           taxableamt_HSN TYPE p DECIMALS 2,
           gtotal     TYPE p DECIMALS 2,
           ztcsamt    TYPE p DECIMALS 2,
           tax_amt    TYPE p DECIMALS 2.

    DATA : matbycusttext TYPE string .
    DATA : refpono TYPE string .
    DATA : refpodt TYPE string .

    SORT it_so_ref BY salesdocument.
    DATA(it_rf) = it_so_ref[].
    DELETE ADJACENT DUPLICATES FROM it_rf COMPARING salesdocument .
    LOOP AT it_rf INTO wa_ref WHERE refpo IS NOT INITIAL .
      refpono = |{ refpono }, { wa_ref-refpo }| .
      refpodt = |{ refpodt }, { zsd_tax_inv_print=>dat_format( zdate = wa_ref-CustomerPurchaseOrderDate sep = '/'  ) }| .
    ENDLOOP.

   refpono = CONDENSE( refpono ) .
    IF refpono IS NOT INITIAL .
      refpono = refpono+2(*) .
    ENDIF.
    IF refpodt IS NOT INITIAL .
      refpodt = refpodt+2(*) .
    ENDIF.


if billhead-salesorganization = '2000' .
*   DATA(PLANTT) = billhead-yy1_shippingpoint_bdh . "" 2101 = EPIP and 2100 = KOLILA
ELSE .
   data(PLANTT) = billhead-salesorganization .
ENDIF .


*READ TABLE it_item INTO DATA(WA_ITE1) INDEX 1 .
DATA(exchangerate) = billhead-accountingexchangerate .

    DATA(lv_xml) =

    |<form1>| &&
    |   <Header>| &&
    |      <LOGO>| &&
    |         <GSTIN>{ gstin }</GSTIN>| &&
    |      </LOGO>| &&
    |      <header>{ add1 }</header>| &&""PLANTT
    |      <type>{ print }</type>| &&
    |      <ADD1>{ add1 }</ADD1>| &&
    |      <ADD2>{ add2 }</ADD2>| &&
    |      <ADD3>{ add3 }</ADD3>| &&
    |      <ADD4>{ add4 }</ADD4>| &&
    |      <ADD5>{ add5 }</ADD5>| &&
    |   </Header>| &&
    |   <Subform2>| &&
    |      <INVDET>| &&
    |         <INVDET1>| &&
    |            <INVNO>{ billhead-billingdocument }</INVNO>| &&
    |            <INVDAT>{ zsd_tax_inv_print=>dat_format( zdate = billhead-billingdocumentdate sep = '/'  ) }</INVDAT>| &&
    |            <PLACEONSUPP>{ bill_data-regionname }/{ bill_data-region }</PLACEONSUPP>| &&
*    |            <GRNO>{ billhead-yy1_lrnumber_bdh }</GRNO>| &&
*    |            <VEHNO>{ billhead-yy1_vehiclenumber_bdh }</VEHNO>| &&
    |            <DISP>{ billhead-suppliername }</DISP>| &&
    |            <ACKNO>{ billhead-ackno }</ACKNO>| &&
    |         </INVDET1>| &&
    |         <INVDET2>| &&
    |            <PONO>{ refpono }</PONO>| &&
    |            <PODAT>{ refpodt }</PODAT>| &&
    |            <PAYTERM>{ paymenterms }</PAYTERM>| &&
    |            <EBILL>{ billhead-ebillno }</EBILL>| &&
    |            <Destination>{ bill_data-cityname }</Destination>| &&
*    |            <Vendor>{ billhead-yy1_vendorcode_bdh }</Vendor>| &&
    |            <AckDate>{ billhead-ackdate }</AckDate>| &&
    |         </INVDET2>| &&
    |         <IRNNO>{ billhead-irn }</IRNNO>| &&
    |         <CURRENCYY>{ billhead-transactioncurrency }</CURRENCYY>| &&
    |         <Exrate>{ exchangerate }</Exrate>| &&
    |      </INVDET>| &&
    |      <QRCODE>| &&
    |         <QRCodeBarcode1>{ billhead-signedqrcode }</QRCodeBarcode1>| &&
    |      </QRCODE>| &&
    |   </Subform2>| &&
    |   <Subform3>| &&
    |      <BILLTO>| &&
    |         <BILLTONAME>{ bill_data-customername }</BILLTONAME>| &&
    |         <ADDRESS>{ bill_data-streetprefixname1 } { bill_data-streetprefixname2 } { bill_data-streetsuffixname1 } { bill_data-streetsuffixname2 }</ADDRESS>| &&
    |         <PIN>{ bill_data-CityName } ({ bill_data-PostalCode })</PIN>| &&
    |         <PANNO>{ bill_data-panno }</PANNO>| &&
    |         <MOBNO>{ bill_data-mob_no }</MOBNO>| &&
    |         <STATE>{ bill_data-regionname }/{ bill_data-region }</STATE>| &&
    |         <GSTIN>{ bill_data-taxnumber3 }</GSTIN>| &&
    |      </BILLTO>| &&
    |      <SHIPTO>| &&
    |         <BILLTONAME>{ s_name }</BILLTONAME>| &&
    |         <ADDRESS>{ s_add }</ADDRESS>| &&
    |         <PIN>{ pincode }</PIN>| &&
    |         <PANNO>{ s_panno }</PANNO>| &&
    |         <MOBNO>{ s_mob_no }</MOBNO>| &&
    |         <STATE>{ s_regionname }</STATE>| &&
    |         <GSTIN>{ s_taxnumber3 }</GSTIN>| &&
    |      </SHIPTO>| &&
    |   </Subform3>| &&
    |   <TABLEFORM>| &&
    |      <Table{ '1' }>| &&

    | <HeaderRow>| &&
    |    <CURR>{ billhead-transactioncurrency }</CURR>| &&
    | </HeaderRow>| .

    LOOP AT it_item INTO DATA(wa_item) .
      tax_amt  += wa_item-jocg_amt  + wa_item-joig_amt . " + wa_item-josg_amt
      freight += wa_item-zf01_amt .
      ztcsamt += wa_item-ztcs_amt .
      roundof += wa_item-zrof_amt .
      taxableamt += wa_item-zbas_amt + wa_item-zf01_amt + wa_item-zi01_amt + wa_item-zp01_amt
                                     + wa_item-zp02_amt + wa_item-zpos_amt .
      discount += wa_item-zd01_amt + wa_item-zd02_amt .
      srno     += 1 .

      DATA(sotext) = VALUE #( it_so_ref[ salesdocument = wa_item-salesdocument salesdocumentitem = wa_item-salesdocumentitem ]-salesdocumentitemtext OPTIONAL ) .

*      DATA(yy1_rev2_sdi) = VALUE #( it_so_ref[ salesdocument = wa_item-salesdocument salesdocumentitem = wa_item-salesdocumentitem ]-yy1_rev2_sdi OPTIONAL ) .

      DATA(matbycust) = VALUE #( it_so_ref[ salesdocument = wa_item-salesdocument salesdocumentitem = wa_item-salesdocumentitem ]-materialbycustomer OPTIONAL ) .
      IF matbycust IS INITIAL .
        matbycust = VALUE #( it_so_ref[ referencesddocument = wa_item-referencesddocument  referencesddocumentitem = wa_item-referencesddocumentitem ]-del_materialbycustomer OPTIONAL ) .
      ENDIF.

      IF matbycust IS INITIAL .
        matbycust = |{  wa_item-material ALPHA = OUT }| .
      ENDIF.

*      IF yy1_rev2_sdi = '1'  .
*        yy1_rev2_sdi = '' .
*      ELSEIF yy1_rev2_sdi IS INITIAL .
*        yy1_rev2_sdi  = wa_item-yy1_rev2_bdi .
*      ENDIF.

      lv_xml = lv_xml &&
  |         <Row1>| &&
  |            <Cell1>{ srno }</Cell1>| &&
  |            <Cell2>{ matbycust }</Cell2>| &&
*  |            <Cell3>{ yy1_rev2_sdi }</Cell3>| &&
*  |            <Cell4>{ wa_item-billingdocumentitemtext }</Cell4>| &&
  |            <Cell4>{ sotext }</Cell4>| &&
  |            <Cell5>{ wa_item-hsn }</Cell5>| &&
  |            <Cell6>{ wa_item-billingquantity }</Cell6>| &&
  |            <Cell7>{ wa_item-uom }</Cell7>| &&
  |            <Cell8>{ wa_item-zr00_rate }</Cell8>| &&
*  |            <Cell10>{ wa_item-zd01_amt + wa_item-zd02_amt }</Cell10>| &&
  |            <Cell9>{ wa_item-zr00_amt }</Cell9>| &&
  |         </Row1>| .

    ENDLOOP.

    IF discount IS NOT INITIAL .
      lv_xml = lv_xml &&
  |         <Row2>| &&
  |            <Cell1> Discount </Cell1>| &&
  |            <Cell9>{ discount }</Cell9>| &&
  |         </Row2>| .
    ENDIF.
    IF freight IS NOT INITIAL .
      lv_xml = lv_xml &&
  |         <Row2>| &&
  |            <Cell1> Freight Charge </Cell1>| &&
  |            <Cell9>{ freight }</Cell9>| &&
  |         </Row2>| .
    ENDIF.
    IF taxableamt IS NOT INITIAL AND wa_ref-SalesDocumentType <> 'CBFD' .
      gtotal += taxableamt.

      lv_xml = lv_xml &&
  |         <Row2>| &&
  |            <Cell1>Taxable Amount</Cell1>| &&
*  |            <Cell9>{ billhead-totaltaxableamount }</Cell9>| &&
  |            <Cell9>{ taxableamt * exchangerate }</Cell9>| &&
*  |            <Cell9>{ TaxableAmt }</Cell9>| &&
  |         </Row2>| .
    ENDIF.


    """"" MS 25042025
*    IF wa_item-gst_type = 'IGST' .
*      gtotal += tax_amt.
*
*      lv_xml = lv_xml &&
*  |         <Row2>| &&
*  |            <Cell1> Add : { wa_item-gstrate }% IGST </Cell1>| &&
*  |            <Cell9>{ tax_amt }</Cell9>| &&
*  |         </Row2>| .
*
*    ELSEIF wa_item-gst_type = 'CSGST' .
*      gtotal += tax_amt + tax_amt .
*
*      lv_xml = lv_xml &&
*  |         <Row2>| &&
*  |            <Cell1> Add : { wa_item-gstrate }% CGST </Cell1>| &&
*  |            <Cell9>{ tax_amt }</Cell9>| &&
*  |         </Row2>| &&
*  |         <Row2>| &&
*  |            <Cell1> Add : { wa_item-gstrate }% SGST </Cell1>| &&
*  |            <Cell9>{ tax_amt }</Cell9>| &&
*  |         </Row2>| .
*    ENDIF.




    IF ztcsamt IS NOT INITIAL .
      gtotal += ztcsamt .

      lv_xml = lv_xml &&
  |         <Row2>| &&
  |            <Cell1> TCS Amount </Cell1>| &&
  |            <Cell9>{ ztcsamt }</Cell9>| &&
  |         </Row2>| .
    ENDIF.
    IF roundof IS NOT INITIAL .
      gtotal += roundof .

      lv_xml = lv_xml &&
  |         <Row2>| &&
  |            <Cell1> Round Off </Cell1>| &&
  |            <Cell9>{ roundof }</Cell9>| &&
  |         </Row2>| .
    ENDIF.

    lv_xml = lv_xml &&
|      </Table1>| &&


      |<TOTTAB>| &&
      |   <TOT>| &&
      |      <Cell8>{ gtotal * exchangerate }</Cell8>| && "" GRAND TOTAL
      |   </TOT>| &&
      |</TOTTAB>| &&

|      <Table2>| .
*|         <HeaderRow>| &&
*|            <GST>GST Amt.</GST>| &&
*|         </HeaderRow>| .

    LOOP AT it_fin INTO DATA(wa_fin) .
    IF wa_ref-SalesDocumentType = 'CBFD'.
    taxableamt_HSN = 0 .
    ELSE.
    taxableamt_HSN = wa_fin-zbas_amt * exchangerate  .
    ENDIF.

      lv_xml = lv_xml &&
  |         <Row1>| &&
  |            <Cell1>{ wa_fin-hsn }</Cell1>| &&
*  |            <Cell2>{ wa_fin-gstrate_gst }</Cell2>| &&
*  |            <Cell3>{ wa_fin-totaltaxableamount }</Cell3>| &&
  |            <Cell3>{ taxableamt_HSN }</Cell3>| &&
  |            <Cell5>{ wa_fin-taxamount }</Cell5>| &&
  |         </Row1> | .

    CLEAR taxableamt_HSN .
    ENDLOOP.

if billhead-salesorganization = '1000' .

*    SELECT SINGLE * FROM zinspolicy_tab AS a
*
*     WHERE a~checkbox = 'X'
*     INTO   @DATA(wa_policy) .
 ELSE.
* wa_policy-insurancepolicy = '376010212410000007 DTD 24.09.2024'.

 endif .

    lv_xml = lv_xml &&
|      </Table2>| &&
|   </TABLEFORM>| &&
|   <Subform4> | &&
*|     <Remarks>{ longtexthead }</Remarks>| &&
*|     <InsurancePolicies>{ wa_policy-insurancepolicy }</InsurancePolicies>| &&

|<Table3>| .

    lv_xml = lv_xml &&
  |</Table3>| &&

  |</Subform4>| &&

   |<Hidden>| &&
   |   <Dchnl>{ billhead-distributionchannel }</Dchnl>| &&
   |</Hidden>| &&

  |</form1>| .


*    CALL METHOD zadobe_print=>adobe(
*      EXPORTING
*        form_name = 'ZSD_TAX_INVOICE'
*        xml       = lv_xml
*      RECEIVING
*        result    = result12 ).



    CLEAR :   s_name       ,
              s_add        ,
              s_panno      ,
              s_mob_no     ,
              s_regionname ,
              s_taxnumber3 ,
              srno     ,
              freight  ,
              discount ,
              tax_amt  ,
*              longtexthead  ,
              matbycusttext .


  ENDMETHOD.
ENDCLASS.

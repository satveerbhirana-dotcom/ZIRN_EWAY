CLASS zsd_credit_debit_memo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.



    CLASS-METHODS :
      read_posts
        IMPORTING variable        TYPE string
        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check .

    INTERFACES if_oo_adt_classrun .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_CREDIT_DEBIT_MEMO IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA(test)  = read_posts( variable =  '0090000024'  ) .
  ENDMETHOD.


  METHOD read_posts.
    DATA(sp_len) = 10.
****************************** SELECT DATA FROM DATA BASE
    SELECT SINGLE
                    FROM i_billingdocumentbasic AS a
                     LEFT OUTER JOIN zeway_cds AS ewaybill ON (   ewaybill~docno = a~billingdocument )
                     LEFT OUTER JOIN zirn_cds AS irn ON (   irn~docno = a~billingdocument )
                     LEFT OUTER JOIN  i_regiontext AS reg ON ( reg~region = a~region AND reg~language = 'E' )

                   FIELDS a~billingdocument ,
                   a~billingdocumentdate,
                   a~distributionchannel,
                   a~billingdocumenttype,
                   a~createdbyuser,
*                   a~yy1_shippingaddress_bdh,
                   a~transactioncurrency,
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
    a~panno,
    a~mob_no,
    a~cityname     " Destination

   WHERE a~billingdocument =  @variable
    INTO @DATA(ship_data) .

     SELECT SINGLE FROM zship_add_tab AS a
   LEFT JOIN i_customer AS ab ON ab~customer = a~customr_code
   LEFT JOIN i_address_2 AS b ON b~addressid = ab~addressid
   LEFT JOIN i_regiontext AS c ON c~region = b~region AND c~country = b~country AND c~language = 'E'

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
           s_mob_no     TYPE c LENGTH 50,
           s_regionname TYPE c LENGTH 50,
           s_taxnumber3 TYPE c LENGTH 50.

    IF ship_tab IS NOT INITIAL .
      s_name = ship_tab-customr_name .
      s_add  = ship_tab-shiptopartyaddress .
      s_regionname = |{ ship_tab-regionname }/{ ship_tab-regioncode }| .
    ELSE .
      s_name = ship_data-customername .
      s_add  = |{ ship_data-streetprefixname1 } { ship_data-streetprefixname2 } { ship_data-streetsuffixname1 } { ship_data-streetsuffixname2 }| .
      s_regionname = |{ ship_data-regionname }/{ ship_data-region }| .
    ENDIF.

    s_panno  = ship_data-panno.
    s_mob_no = ship_data-mob_no .
    s_taxnumber3 = ship_data-taxnumber3 .


    """""""""""""""""""""""""""""""""""""""""""""""

    SELECT SINGLE FROM zsoldto AS a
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
    a~panno,
    a~mob_no,
    a~cityname     " Destination

   WHERE a~billingdocument =  @variable
    INTO @DATA(shold_data) .


    SELECT SINGLE FROM i_billingdocumentitem AS a
    LEFT JOIN  i_salesdocument AS d ON ( d~salesdocument = a~salesdocument )
    LEFT JOIN i_paymenttermstext AS c ON ( c~paymentterms = d~customerpaymentterms AND c~language = 'E' )
    LEFT JOIN  i_billingdocument AS ref ON ( ref~billingdocument = d~assignmentreference )
     FIELDS
     a~billingdocument ,
     a~salesdocument,
     a~ShippingPoint,
     d~assignmentreference,
     c~paymenttermsname,
     c~paymenttermsdescription,
     d~purchaseorderbycustomer AS refpo,
     d~customerpurchaseorderdate,

     ref~billingdocument AS ref_billno,
     ref~billingdocumentdate AS ref_billdate


     WHERE  a~billingdocument = @variable
     INTO @DATA(so_ref) .

    DATA : paymenterms TYPE c LENGTH 400.
    IF so_ref-paymenttermsname <> ' ' .
      paymenterms = so_ref-paymenttermsname .
    ELSE.
      paymenterms = so_ref-paymenttermsdescription .
    ENDIF.

    data(ShippPoint) = so_ref-ShippingPoint .

    SELECT FROM i_billingdocumentitem  AS a
 INNER JOIN i_billingdocument AS hed ON ( hed~billingdocument = a~billingdocument )
 LEFT OUTER JOIN zbill_price_cond AS b ON ( b~billingdocument = a~billingdocument AND b~billingdocumentitem = a~billingdocumentitem )
 LEFT JOIN i_productdescription_2 AS e ON ( e~product = a~material AND e~language = 'E' )
 LEFT JOIN i_productplantbasic AS h ON ( h~product = a~material AND h~plant = a~plant )
* LEFT JOIN ztaxcode_summary AS tax ON ( tax~taxcode = a~taxcode )
 LEFT JOIN I_UnitOfMeasure as u on ( u~UnitOfMeasure = a~billingquantityunit )
 FIELDS
      a~referencesddocument,
      a~referencesddocumentitem,
      a~billingdocument,
      a~SalesDocument,
      a~SalesDocumentItem,
      a~billingdocumentitem,
      a~billingdocumentitemtext,
      a~billingquantity,
      a~billingquantityunit,
      u~UnitOfMeasure_E as uom ,
      a~material,
      a~taxcode,
*      tax~taxcodedescription,
*      tax~gstrate,
      e~productdescription ,
      a~plant,
      h~consumptiontaxctrlcode AS hsn,

      a~taxamount,
      b~zd01_amt ,
      b~zf01_amt ,
      b~ZI01_amt ,
      b~jocg_amt ,
      b~josg_amt ,
      b~joig_amt ,
      b~zr00_rate ,
      b~zr00_amt



 WHERE a~billingdocument = @variable
     AND hed~billingdocumentiscancelled = ''
     AND hed~cancelledbillingdocument = ''
     AND a~billingquantity > 0
 INTO TABLE @DATA(it_item).

    DATA : inv TYPE i_billingdocument-billingdocument  .
    inv = variable .
*    DATA(longtexthead) = zsd_invoice_hed_text_data=>inv_headtext_data( invoiceno = inv  inv_textid = 'TX05' )  .


******************************** DATA ADJUST

*    DATA it_fin LIKE it_item .
*    DATA(it_hsn) = it_item[] .
*    SORT it_hsn BY hsn .
*    DELETE ADJACENT DUPLICATES FROM it_hsn COMPARING hsn .



    DATA : srno      TYPE i,
           igstreate TYPE p DECIMALS 2,
           cgstreate TYPE p DECIMALS 2,
           Freight   TYPE p DECIMALS 2,
           Insurance   TYPE p DECIMALS 2,
           tax_amt   TYPE p DECIMALS 2.

    IF billhead-billingdocumenttype = 'G2' or billhead-billingdocumenttype = 'CBRE' .
      DATA(printname) = 'AR Credit Memo  ' .
    ELSEIF billhead-billingdocumenttype = 'L2' .
      printname =  'GST Debit Memo' .
    ENDIF.

  if billhead-salesorganization = '2000' .
   DATA(PLANTT) = ShippPoint . "" 2101 = EPIP and 2100 = KOLILA
ELSE .
   PLANTT = billhead-salesorganization .
ENDIF .

    DATA(lv_xml) =
|<Form>| &&
|   <hidden>| &&
|      <creditmemono>{ billhead-billingdocument }</creditmemono>| &&
|      <creditmemodate>{ billhead-billingdocumentdate }</creditmemodate>| &&
|      <custrefno>{ so_ref-refpo }</custrefno>| &&
|      <CCODE>{ PLANTT }</CCODE>| &&
|      <PTINTNAME>{ printname }</PTINTNAME>| &&
|   </hidden>| &&
|   <Billtoparty>| &&
|      <billto_add_1>{ bill_data-customername }</billto_add_1>| &&
|      <billto_add_2>{ bill_data-streetprefixname1 } { bill_data-streetprefixname2 } { bill_data-streetsuffixname1 } { bill_data-streetsuffixname2 }</billto_add_2>| &&
|      <billto_add_3>{ bill_data-panno }</billto_add_3>| &&
|      <billto_add_4>{ bill_data-mob_no }</billto_add_4>| &&
|      <billto_add_5>{ bill_data-regionname }/{ bill_data-region }</billto_add_5>| &&
|      <billto_add_6>{ bill_data-taxnumber3 }</billto_add_6>| &&
|   </Billtoparty>| &&
|   <Shiiptoparty>| &&
*|      <shipto_add_1>{ ship_data-customername }</shipto_add_1>| &&
*|      <shipto_add_2>{ ship_data-streetprefixname1 } { ship_data-streetprefixname2 } { ship_data-streetsuffixname1 } { ship_data-streetsuffixname2 }</shipto_add_2>| &&
*|      <shipto_add_3>{ ship_data-panno }</shipto_add_3>| &&
*|      <shipto_add_4>{ ship_data-mob_no }</shipto_add_4>| &&
*|      <shipto_add_5>{ ship_data-regionname }/{ ship_data-region }</shipto_add_5>| &&
*|      <shipto_add_6>{ ship_data-taxnumber3 }</shipto_add_6>| &&
|      <shipto_add_1>{ s_name }</shipto_add_1>| &&
|      <shipto_add_2>{ s_add }</shipto_add_2>| &&
|      <shipto_add_3>{ s_panno }</shipto_add_3>| &&
|      <shipto_add_4>{ s_mob_no }</shipto_add_4>| &&
|      <shipto_add_5>{ s_regionname }</shipto_add_5>| &&
|      <shipto_add_6>{ s_taxnumber3 }</shipto_add_6>| &&
|   </Shiiptoparty>| &&
|   <CUST>| &&
|      <CUSTCODE>{ shold_data-customer }</CUSTCODE>| &&
|      <CUSTNAME>{ shold_data-customername }</CUSTNAME>| &&
|      <CUSTGSTIN>{ shold_data-taxnumber3 }</CUSTGSTIN>| &&
|      <CUST_PLACE>{ shold_data-regionname }/{ shold_data-region }</CUST_PLACE>| &&
|      <CUST5></CUST5>| &&
|   </CUST>| &&
|   <SUB4>| &&
|      <SUB4A>| &&
|         <REFNO>{ so_ref-ref_billno }</REFNO>| &&
|         <REFDT>{ so_ref-ref_billdate }</REFDT>| &&
|      </SUB4A>| &&
|      <SUB4B>| &&
|         <CONCTDET></CONCTDET>| &&
|         <NAME></NAME>| &&
|         <CONCTNO></CONCTNO>| &&
|         <EMAIL></EMAIL>| &&
|      </SUB4B>| &&
|   </SUB4>| &&
|  <Table11>| .

    LOOP AT it_item INTO DATA(wa_item) .

 select single * from I_SalesDocumentItem WHERE SalesDocument = @wa_item-SalesDocument
  and SalesDocumentItem = @wa_item-SalesDocumentItem  into @data(prd_cod_des).
      srno += 1 .

      IF wa_item-jocg_amt IS NOT INITIAL .
*        cgstreate = wa_item-gstrate .
      ELSE .
*        igstreate = wa_item-gstrate .
      ENDIF.

      DATA(mat) = condense( wa_item-material ) .

      lv_xml = lv_xml &&
|     <Row1>| &&
|        <sno>{ srno }</sno>| &&
*|        <product>{ mat ALPHA = OUT }/{ wa_item-productdescription }</product>| &&
|        <product>{ prd_cod_des-MaterialByCustomer }</product>| &&
|        <productdes>{ prd_cod_des-SalesDocumentItemText }</productdes>| &&
|        <hsn>{ wa_item-hsn }</hsn>| &&
|        <qty>{ wa_item-billingquantity }</qty>| &&
|        <uom>{ wa_item-uom }</uom>| &&
|        <unitprice>{ wa_item-zr00_rate }</unitprice>| &&
|        <totbeforedis>{ wa_item-zr00_amt }</totbeforedis>| &&
|        <discount>{ wa_item-zd01_amt }</discount>| &&
|        <total>{ wa_item-zr00_amt + wa_item-zd01_amt }</total>| &&
|        <cgst_p>{ cgstreate }</cgst_p>| &&
|        <cgst_a>{ wa_item-jocg_amt }</cgst_a>| &&
|        <sgst_p>{ cgstreate }</sgst_p>| &&
|        <sgst_a>{ wa_item-josg_amt }</sgst_a>| &&
|        <igst_p>{ igstreate }</igst_p>| &&
|        <igst_a>{ wa_item-joig_amt }</igst_a>| &&
|        <tottal></tottal>| &&
|     </Row1>| .

clear: prd_cod_des.
    ENDLOOP.

    lv_xml = lv_xml &&
|     <TOT_ROW/>| &&
|  </Table11>| &&
|  <TOT_AMTS>| &&
|     <REMART>| &&
|        <REMARK>{ igstreate }</REMARK>| &&  "longtexthead
|     </REMART>| .



  freight =  REDUCE #( INIT y TYPE zdec16  FOR  wa_sum IN it_item
                      NEXT y = y + wa_sum-zf01_amt  ) .
  Insurance =  REDUCE #( INIT y TYPE zdec16  FOR  wa_sum IN it_item
                      NEXT y = y + wa_sum-zi01_amt  ) .

    lv_xml = lv_xml &&
    |   <AMOUNTS>| &&
    |      <Freight>{ freight }</Freight>| &&
    |      <Insurance>{ Insurance }</Insurance>| &&
    |   </AMOUNTS>| &&

    |  </TOT_AMTS> | &&
    |  <FOOTER>| &&
    |     <IRNNo>{ billhead-Irn }</IRNNo>| &&
    |     <ACKNO>{ billhead-AckNo }</ACKNO>| &&
    |     <ACKDATE>{ billhead-AckDate }</ACKDATE>| &&
    |     <QRCODE>| &&
    |        <QRCodeBarcode1>{ billhead-SignedQrcode }</QRCodeBarcode1>| &&
    |     </QRCODE>| &&
    |  </FOOTER>| &&
    |  <Currency>{ billhead-transactioncurrency }</Currency>| &&
    |</Form>| .




*    CALL METHOD zadobe_print=>adobe(
*      EXPORTING
*        form_name = 'ZSD_CREDIT_DEBIT_NOTE'
*        xml       = lv_xml
*      RECEIVING
*        result    = result12 ).


  ENDMETHOD.
ENDCLASS.

CLASS zcl_b2cqrcode DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.
    CLASS-DATA : qr_str TYPE zmn_str_b2cqr.
    CLASS-METHODS : generateb2cqr
      IMPORTING VALUE(invoice) TYPE vbeln
      RETURNING VALUE(resp)    TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_B2CQRCODE IMPLEMENTATION.


  METHOD generateb2cqr.

SELECT *  FROM zsd_invoice_service WITH PRIVILEGED ACCESS
    WHERE billingdocument = @invoice
     INTO TABLE @DATA(billing_item).
IF sy-subrc = 0.
  DATA(bill_head) =  billing_item[ 1 ].
ENDIF.
SELECT FROM i_billingdocumentitemprcgelmnt AS a
    INNER JOIN   i_billingdocumentitem AS b ON ( a~billingdocument = b~billingdocument AND a~billingdocumentitem = b~billingdocumentitem  )
    LEFT OUTER JOIN I_Customer AS C ON (  C~Customer = B~BillToParty )
     FIELDS
     a~billingdocument ,
     a~billingdocumentitem ,
     a~conditiontype ,
     a~conditionratevalue ,
     a~conditionrateratio ,
     a~conditionamount,
     C~FreeDefinedAttribute01

     WHERE a~billingdocument  = @invoice
    AND billingquantity NE ''
    AND a~conditioninactivereason <> 'X'
    AND a~conditioninactivereason <> 'M'
    AND a~conditioninactivereason <> 'T'
    AND a~conditioninactivereason <> 'K'
    AND a~conditioninactivereason <> 'Y'
    INTO TABLE @DATA(b_item)   .

qr_str-transaction-version = '1.1' .
qr_str-transaction-trandtls = VALUE #( taxsch = 'GST'
                                       suptyp = 'B2C'
                                       regrev = 'Y'
                                       igstonintra = 'N'
                                       ecmgstin = '' ) .
qr_str-transaction-docdtls = VALUE #( typ = COND #( WHEN bill_head-sddocumentcategory = 'M' OR bill_head-billingdocumenttype = 'F2'
                                                    THEN  'INV'
                                                    WHEN bill_head-sddocumentcategory = 'O'
                                                    THEN 'CRN'
                                                    WHEN bill_head-sddocumentcategory = 'P'
                                                    THEN 'DBN'
                                                    WHEN bill_head-sddocumentcategory = 'U'
                                                    THEN 'PINV' )
                                      no = invoice
                                      dt = bill_head-billingdocumentdate  ) .
DATA(zsystid) = sy-sysid .
READ TABLE billing_item INTO DATA(wa_bill) INDEX 1.
IF sy-subrc IS INITIAL .
  SELECT SINGLE FROM zdb_plantadd_tmg AS a
  INNER JOIN i_billingdocumentitembasic AS b ON ( a~plant =  b~plant )
  INNER JOIN zsd_plant_address AS c ON (  c~plant = a~plant )
  FIELDS
  a~plant ,
  a~address2 AS plantname ,
  concat_with_space( a~address1 , a~address3 , 1 ) AS addresseefullname,
  a~city ,
  c~regcode ,
  a~address4 AS streete ,
  b~shippingpoint ,
  a~postalcode,
  a~gst
  WHERE billingdocument =  @invoice AND a~plant = @wa_bill-plant INTO @DATA(sellerplantaddress) .
ENDIF.
"""""""""""""""""""""" PLANT ADDRESS""""""""""""""""""""""""""""""
SELECT SINGLE FROM i_billingdocumentitem AS a
INNER JOIN i_plant AS c ON ( c~plant = a~plant )
INNER JOIN zeinv_busplace WITH PRIVILEGED ACCESS AS b ON ( b~businessplace = c~businessplace )
FIELDS b~legalname , b~tradename
WHERE a~billingdocument = @bill_head-billingdocument
INTO @DATA(supp) .
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
SELECT SINGLE FROM zirn_gst_id_pass WITH PRIVILEGED ACCESS AS a
FIELDS a~*
WHERE a~companycode =  @bill_head-companycode
AND a~plant = @bill_head-plant
AND a~logicalsystem = @sy-sysid
INTO @DATA(itpasstmg) .


SELECT SINGLE FROM i_billingdocument WITH PRIVILEGED ACCESS AS a
FIELDS a~billingdocument , a~companycode
WHERE a~billingdocument = @bill_head-billingdocument
INTO @DATA(companycode) .
qr_str-transaction-sellerdtls = VALUE #( gstin = itpasstmg-gstno " Seller Details Structure
                                         lglnm = supp-legalname
                                         trdnm = supp-tradename
                                         addr1 = sellerplantaddress-addresseefullname
                                         addr2 = sellerplantaddress-streete
                                         loc   = itpasstmg-location
                                         stcd  = itpasstmg-statecode
                                         pin   = itpasstmg-pincode  ) .
qr_str-transaction-buyerdtls = VALUE #( gstin = COND #( WHEN bill_head-billtocountry = 'IN' THEN '' ELSE 'URP' ) " Buyer Details Structure
                                        lglnm = bill_head-payertoname
                                        trdnm = bill_head-payertoname
                                        addr1 = bill_head-payertoname
                                        addr2 = bill_head-payeradd
                                        loc   = bill_head-payercity
                                        stcd  =  COND #( WHEN bill_head-billtocountry = 'IN' THEN bill_head-payerregion ELSE '96' )
                                        pos   = COND #( WHEN bill_head-billtocountry = 'IN' THEN bill_head-payerregion ELSE '96' )
                                        pin   = COND #( WHEN bill_head-billtocountry = 'IN' THEN bill_head-payerpostal ELSE '999999' )
                                        ).

""""""""""""""""""""""" First Check For Customer
SELECT SINGLE FROM zeway_disp_customer WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument = @invoice
INTO @DATA(dispatchd) .

if dispatchd-BillingDocument is iNITIAL . """""""" Check for Supplier
SELECT SINGLE FROM ZEWAY_DISP_SUPPLIER WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument = @invoice
INTO @dispatchd .
enDIF.

IF dispatchd-BillingDocument IS INITIAL."" IF Both are null then run old logic
if bill_head-BillingDocumentType = 'G2' or bill_head-BillingDocumentType = 'L2' .
SELECT SINGLE FROM ZDISPATCH_DETAILS_cb WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument =  @invoice
into @dispatchd .
ELSE .
SELECT SINGLE FROM ZDISPATCH_DETAILS WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument =  @invoice
into @dispatchd .
ENDIF.
ENDIF.

qr_str-transaction-dispdtls = VALUE #( nm = dispatchd-Dispatchname  " Dispatch Structure
                                       addr1 = dispatchd-Dispatchaddress
                                       addr2 =  dispatchd-Dispatchaddress
                                       stcd = dispatchd-Dispatch_stcd
                                       loc = dispatchd-Dispatch_city
                                       pin = dispatchd-Dispatch_pincode
                                        ) .
qr_str-transaction-shipdtls = VALUE #( gstin = ''             " Shipping structure
                                       lglnm = bill_head-shiptopartyname
                                       trdnm = bill_head-shiptopartyname
                                       addr1 = bill_head-shiptopartyname
                                       addr2 = bill_head-S_ShipToadd
                                       loc   = bill_head-shiptocity
                                       stcd = bill_head-shiptoregion
                                       pin = bill_head-shiptopostal ).

DATA : wa_itemlist1 TYPE  YEI_ITEMLIST_TT.
DATA : igstamttot TYPE yinv_stu-igstamt.
    DATA : cgstamttot TYPE yinv_stu-igstamt.
    DATA : sgstamttot TYPE yinv_stu-igstamt.
    DATA : othamounttot  TYPE     yinv_stu-igstamt .
    DATA : assamttot     TYPE     yinv_stu-igstamt .
    DATA : rndoffamttot  TYPE     yinv_stu-igstamt .
    DATA : totinvvaltot  TYPE     yinv_stu-igstamt .
    DATA : tcsamttot     TYPE     yinv_stu-igstamt .

LOOP AT  billing_item INTO DATA(bill_item) .  "Item List  IRN
data : meterial TYPE c LENGTH 18 .
meterial = |{ bill_item-Material ALPHA = IN }| .

SELECT SINGLE FROM i_productplantbasic AS a
      inner JOIN i_product AS b ON ( a~product = b~product )
       FIELDS
       a~consumptiontaxctrlcode ,
       b~product,
       b~producttype
       WHERE a~product = @meterial
       AND a~plant = @bill_item-plant
        INTO @DATA(hsnsac).  " Fetch Hsn Code

IF BILL_ITEM-Division = '10' or bill_item-Division = '11' .
 SELECT SINGLE FROM zmat_destmg WITH PRIVILEGED ACCESS AS A
  FIELDS a~material ,
  a~matdes,
  A~customermaterialdec
  WHERE a~material = @meterial
  INTO @data(mat) .
wa_itemlist1-prddesc    =  mat-customermaterialdec .
else .
  wa_itemlist1-prddesc    =  bill_item-BillingDocumentItemText . .
ENDIF.
      wa_itemlist1-slno       =  bill_item-billingdocumentitem .

      IF hsnsac-ProductType = 'ZSER'.
        wa_itemlist1-isservc    =  'Y' .
      ELSE.
        wa_itemlist1-isservc    =  'N' .
      ENDIF.
      wa_itemlist1-hsncd      =  hsnsac-consumptiontaxctrlcode .
      wa_itemlist1-barcde     =  ' ' .
      wa_itemlist1-qty        =  bill_item-total_qty .
      wa_itemlist1-unit       =  bill_item-billingquantityunit.
      """""""""""""""""""""BASIC PRICE""""""""""""""""""""""""""
      SELECT SINGLE conditionbaseamount FROM i_billingdocumentitemprcgelmnt
     WHERE billingdocument     = @bill_item-billingdocument
       AND billingdocumentitem = @bill_item-billingdocumentitem
      AND  conditioninactivereason <> 'X'
      AND  conditioninactivereason <> 'M'
      AND  conditioninactivereason <> 'T'
      AND  conditioninactivereason <> 'K'
      AND  conditioninactivereason <> 'Y'
      AND  conditionbaseamount IS NOT INITIAL
      AND  conditiontype IN ( 'JOIG' ,'JOCG' ,'JOSG' )
      INTO @DATA(baseamount)  .

     wa_itemlist1-totamt = bill_ITEM-Total_Value.
        wa_itemlist1-unitprice =  bill_item-Price.
      wa_itemlist1-assamt = bill_ITEM-Total_Value.
      wa_itemlist1-roundoff   =       bill_item-round_off.
      DATA(tcsamt)            =       bill_item-jtc2_amt.
      """""""""""""""""""""""""""""""""""""""""""""""TAX DATA*******************************

      wa_itemlist1-igstamt    =     bill_item-joig  .
      wa_itemlist1-cgstamt    =     bill_item-jocg   .
      wa_itemlist1-sgstamt = bill_item-josg .

      READ TABLE b_item INTO DATA(zbasicigst) WITH KEY conditiontype = 'JOIG'  billingdocumentitem = bill_item-billingdocumentitem .
      IF sy-subrc EQ 0 .
        wa_itemlist1-gstrt      =  zbasicigst-conditionrateratio .
      ELSE.
        READ TABLE b_item INTO DATA(zbasicgst) WITH KEY conditiontype = 'JOCG'  billingdocumentitem = bill_item-billingdocumentitem .
        IF SY-SUBRC = 0.
        wa_itemlist1-gstrt      =  zbasicgst-conditionrateratio * 2 .
        ENDIF.
        READ TABLE b_item INTO zbasicgst WITH KEY conditiontype = 'JOSG'  billingdocumentitem = bill_item-billingdocumentitem .
        IF SY-SUBRC = 0.
        wa_itemlist1-gstrt      =  zbasicgst-conditionrateratio * 2.
      ENDIF .
      ENDIF .
      """""""""""""""""""""""""""""""""""""""""""""""TAX DATA*******************************
      wa_itemlist1-othchrg    =  tcsamt .
      wa_itemlist1-pretaxval  =  '0.0' .
      wa_itemlist1-cesrt              =  '0'  .
      wa_itemlist1-cesamt             =  '0'  .
      wa_itemlist1-statecesrt         =  '0'  .
      wa_itemlist1-statecesamt        =  '0'  .
      wa_itemlist1-statecesnonadvlamt =  '0'  .

      wa_itemlist1-totitemval         =   wa_itemlist1-assamt  + wa_itemlist1-igstamt  + wa_itemlist1-cgstamt + wa_itemlist1-sgstamt
                                         + wa_itemlist1-roundoff + tcsamt + wa_itemlist1-discount.

      wa_itemlist1-ordlineref         =  ' '  .
      wa_itemlist1-orgcntry           =  ' '  .
      wa_itemlist1-prdslno            =  ' '  .
      assamttot    += wa_itemlist1-assamt .
      igstamttot   += wa_itemlist1-igstamt .
      cgstamttot   += wa_itemlist1-cgstamt  .
      sgstamttot   += wa_itemlist1-sgstamt     .
      tcsamttot    += tcsamt .
      rndoffamttot += wa_itemlist1-roundoff .
      totinvvaltot   +=  wa_itemlist1-totitemval .
      APPEND wa_itemlist1 TO qr_str-transaction-itemlist .
      CLEAR :  wa_itemlist1 ,tcsamt , mat  , meterial , hsnsac.
    ENDLOOP .

qr_str-transaction-valdtls = VALUE #( AssVal = assamttot
                                      cgstval = cgstamttot
                                      sgstval = sgstamttot
                                      igstval = igstamttot
                                      cesval = '0.0'
                                      stcesval = '0.0'
                                      discount = '0.0'
                                      othchrg = tcsamt
                                      rndoffamt = rndoffamttot
                                      totinvval = totinvvaltot
                                      totinvvalfc = '0.0' ) .
qr_str-transaction-paydtls = VALUE #( PayeeUPI = '' ) . " Enter the Payment UPI
qr_str-transaction-refdtls-invrm = invoice.



  ENDMETHOD.
ENDCLASS.

CLASS zcl_createqrcode DEFINITION
PUBLIC
FINAL
CREATE PUBLIC .
PUBLIC SECTION.
 DATA:it_data TYPE  yinv_stu..
class-meTHODS : getb2cjson
        IMPORTING invoice       TYPE i_billingdocument-billingdocument
        EXPORTING it_data       LIKE it_data
        RETURNING VALUE(result) TYPE string,
        dateformat
        IMPORTING date          TYPE zchar10
        RETURNING VALUE(status) TYPE string .

PROTECTED SECTION.
PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CREATEQRCODE IMPLEMENTATION.


METHOD dateformat.
    status = |{  date+6(2) }/{ date+4(2) }/{ date+0(4) }| .
  ENDMETHOD.


  METHOD getb2cjson.

 DATA: vbeln TYPE c LENGTH 10.

    DATA : itemlist     TYPE TABLE OF yei_itemlist_tt,
           wa_itemlist1 TYPE yei_itemlist_tt.

    DATA : it_data2 TYPE STANDARD TABLE OF yinv_stu,
           wa_data2 TYPE  yinv_stu.

    DATA : it_json_data TYPE TABLE OF  zqwertyb2c,
           wa_json_data TYPE zqwertyb2c,
           trandtls     TYPE zstr_b2cqr2,
           docdtls      TYPE yei_docdtls_st,
           sellerdtls   TYPE yei_sellerdtls_tt,
           buyerdtls    TYPE yei_buyerdtls_tt,
           dispdtls     TYPE yei_dispdtls_t1,
           shipdtls     TYPE yei_shipdtls_tt,
           it_itemlist  TYPE TABLE OF yeiv_itemlist_tt,
           wa_itemlist  TYPE yei_itemlist_tt,
           bchdtls      TYPE yei_bchdtls_tt,
           attribdtls   TYPE yei_attribdtls_tt,
           valdtls      TYPE yei_valdtls_tt,
           paydtls      TYPE zstr_paydtls,
           refdtls      TYPE yei_refdtls_tt,
           docpre       TYPE yei_docperddt_st,
           precdocdtls  TYPE yei_precdocdtls_tt,
           contrdtls    TYPE yei_contrdtls_tt,
           addldocdtls  TYPE yei_addldocdtls_tt,
           expdtls      TYPE yei_expdtls_tt,
           ewbdtls      TYPE yei_ewbdtls_st.

    DATA : igstamttot TYPE yinv_stu-igstamt.
    DATA : cgstamttot TYPE yinv_stu-igstamt.
    DATA : sgstamttot TYPE yinv_stu-igstamt.
    DATA : othamounttot  TYPE     yinv_stu-igstamt .
    DATA : assamttot     TYPE     yinv_stu-igstamt .
    DATA : rndoffamttot  TYPE     yinv_stu-igstamt .
    DATA : totinvvaltot  TYPE     yinv_stu-igstamt .
    DATA : tcsamttot     TYPE     yinv_stu-igstamt .


    DATA: vbeln1 TYPE c LENGTH 10.
    vbeln1  =    |{ invoice ALPHA = IN }|.

    SELECT *  FROM zsd_invoice_service WITH PRIVILEGED ACCESS
    WHERE BillingDocument = @vbeln1
     INTO TABLE @DATA(billing_item).
    IF sy-subrc = 0.
      DATA(bill_head) =  billing_item[ 1 ].
    ENDIF.

*************Pricing data
    SELECT FROM i_billingdocumentitemprcgelmnt AS a
    INNER JOIN   i_billingdocumentitem AS b ON ( a~billingdocument = b~billingdocument AND a~billingdocumentitem = b~billingdocumentitem  )
     FIELDS
     a~billingdocument ,
     a~billingdocumentitem ,
     a~conditiontype ,
     a~conditionratevalue ,
     a~conditionrateratio ,
     a~conditionamount

     WHERE a~billingdocument  = @vbeln1
    AND billingquantity NE ''
    AND a~conditioninactivereason <> 'X'
    AND a~conditioninactivereason <> 'M'
    AND a~conditioninactivereason <> 'T'
    AND a~conditioninactivereason <> 'K'
    AND a~conditioninactivereason <> 'Y'
    INTO TABLE @DATA(b_item)   .


    DATA:portdata TYPE char2.



    DATA: postal    TYPE string,
          loc       TYPE string,
          statecode TYPE string.

    """"""""""""""""""""""""""""""""""""""""""""""""""Postal & State Code for Port Of Loading""""""""""""""""""""""""""""""""""""""""
    wa_data2-taxsch     =  'GST'.  " Json data Start from
    wa_data2-version    =  '1.1'.
    wa_data2-irn        =  'GST'.
    wa_data2-suptyp     =  bill_head-suptyp.
    wa_data2-regrev     =  'N'.
    wa_data2-ecmgstin   =  ' '.
    wa_data2-igstonintra = 'N'.
    wa_data2-b_state    =  bill_head-billtoregion  .
    wa_data2-b_pos      =  bill_head-billtoregion .
    wa_data2-b_pin      =  bill_head-billto_pincode.

    IF bill_head-sddocumentcategory EQ 'M' OR bill_head-billingdocumenttype = 'F2'.
      wa_data2-i_typ = 'INV'.
    ELSEIF bill_head-sddocumentcategory = 'O'.
      wa_data2-i_typ = 'CRN'.
    ELSEIF bill_head-sddocumentcategory = 'P'.
      wa_data2-i_typ = 'DBN'.
    ELSEIF bill_head-sddocumentcategory = 'U'.
      wa_data2-i_typ = 'PINV'.
    ENDIF.

    wa_data2-i_no       =  vbeln1 .
    SHIFT wa_data2-i_no  LEFT DELETING LEADING '0'.
    wa_data2-i_dt       =  bill_head-billingdocumentdate."'20/09/2022' .

    DATA(zsystid) = sy-sysid .
    READ TABLE billing_item INTO DATA(wa_bill) INDEX 1.

    """"""""""""""""""""""""""""""""""""""""""""""""""""Plant Wise GST """""""""""""""""""""""""""""""""""

    SELECT SINGLE FROM zdb_plantadd_tmg AS a
      INNER JOIN i_billingdocumentitembasic AS b ON ( a~plant =  b~plant )
      INNER JOIN zsd_plant_address as c on (  c~Plant = a~plant )
      FIELDS
      a~plant ,
      a~address2 as plantname ,
      concat_with_space( a~address1 , a~address3 , 1 ) as addresseefullname,
      a~city ,
      c~regcode ,
      a~address4 as streete ,
      b~shippingpoint ,
      a~postalcode,
      a~gst
      WHERE billingdocument =  @vbeln1
       AND a~plant = @wa_bill-plant
       INTO @DATA(sellerplantaddress) .


if bill_head-BillingDocumentType = 'G2' or bill_head-BillingDocumentType = 'L2' .
SELECT SINGLE FROM ZDISPATCH_DETAILS_cb WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument =  @vbeln1
into @data(dispatchd) .
ELSE .
SELECT SINGLE FROM ZDISPATCH_DETAILS WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~BillingDocument =  @vbeln1
into @dispatchd .
ENDIF.

 """""""""""""""""""""" PLANT ADDRESS""""""""""""""""""""""""""""""

SELECT SINGLE FROM I_BillingDocumentItem as a
inNER join I_Plant as c on ( c~Plant = a~Plant )
inNER join zeinv_busplace WITH PRIVILEGED ACCESS as b on ( b~businessplace = c~BusinessPlace )
FIELDS b~legalname , b~tradename
WHERE a~BillingDocument = @bill_head-BillingDocument
INTO @data(supp) .
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

SELECT SINGLE FROM zirn_gst_id_pass WITH PRIVILEGED ACCESS AS A
FIELDS A~*
WHERE A~companycode =  @bill_head-CompanyCode
AND A~plant = @bill_head-Plant
AND A~logicalsystem = @sy-sysid
into @data(itpasstmg) .




SELECT sINGLE from I_BillingDocument wiTH PRIVILEGED ACCESS as a
fIELDS a~BillingDocument , a~CompanyCode
wHERE a~BillingDocument = @bill_head-BillingDocument
into @data(companycode) .


wa_data2-s_gstin    =  itpasstmg-gstno.
 wa_data2-s_lglnm    =  supp-legalname.
 wa_data2-s_trdnm    =  supp-tradename.
 wa_data2-s_addr1    =  sellerplantaddress-addresseefullname .
 wa_data2-s_addr2    =  sellerplantaddress-streete .
 wa_data2-s_loc      =  itpasstmg-location .
 wa_data2-s_state    =  itpasstmg-statecode.
 wa_data2-s_pin      =  itpasstmg-pincode .
 wa_data2-s_ph       =  ' '  .
 wa_data2-s_em       =  ' '  .

*************************Buyer details i_Customer details
    IF bill_head-billtocountry EQ 'IN' .
      wa_data2-b_gstin    =  bill_head-payertax.
      wa_data2-b_lglnm    =  bill_head-PAYERToName.
      wa_data2-b_trdnm    =  bill_head-PAYERToName.
      wa_data2-b_addr1    =  bill_head-PAYERToName.
      wa_data2-b_addr2    =  bill_head-PAYERadd .
      wa_data2-b_loc      =  bill_head-payercity.
      wa_data2-b_state    =  bill_head-PAYERRegion.
      wa_data2-b_pos      =  bill_head-PAYERRegion.
      wa_data2-b_pin      =  bill_head-payerpostal.
      wa_data2-b_ph       =  ''.
      wa_data2-b_em       =  ' ' .
    ELSE .
      wa_data2-b_gstin    =  'URP'.
      wa_data2-b_lglnm    =  bill_head-PAYERToName.
      wa_data2-b_trdnm    =  bill_head-PAYERToName.
      wa_data2-b_addr1    =  bill_head-PAYERToName.
      wa_data2-b_addr2    =  bill_head-PAYERadd .
      wa_data2-b_loc      =  bill_head-payercity.
      wa_data2-b_state    =  '96' .
      wa_data2-b_pos      =  '96' .
      wa_data2-b_pin      =  '999999'  .
      wa_data2-b_ph       =  '' .
      wa_data2-b_em       =  ' ' .
    ENDIF .

*************************note Dispatch details company address
    wa_data2-d_nm       =  dispatchd-Dispatchname.
    wa_data2-d_addr1    =  dispatchd-Dispatchaddress.
    wa_data2-d_addr2    =  dispatchd-Dispatchaddress.
    wa_data2-d_stcd     =  dispatchd-Dispatch_stcd.
    wa_data2-d_loc      =  dispatchd-Dispatch_city.
    wa_data2-d_pin      =  dispatchd-Dispatch_pincode.


""""""""""""""""""""""Shipping Details """""""""""""""""""""""
    IF bill_head IS NOT INITIAL .
      IF wa_data2-suptyp     =  'EXPWOP' OR wa_data2-suptyp   =  'EXPWP'.
        wa_data2-sh_gstin   =  'URP'.
        wa_data2-sh_stcd    = '96'.
        wa_data2-sh_pin     = '999999'.
        wa_data2-sh_lglnm   =  bill_head-shiptopartyname .
        wa_data2-sh_trdnm   =  bill_head-shiptopartyname .
        wa_data2-sh_addr1   =  bill_head-s_shiptoadd .
        wa_data2-sh_addr2   =   |{ bill_head-shiptocity },{ bill_head-shiptoregionname  }, { bill_head-SHIPTOcountry }| .
        wa_data2-sh_loc     = bill_head-shiptocity .
      ELSE.
        wa_data2-sh_gstin   =  bill_head-shiptogstin.
        wa_data2-sh_stcd    =  bill_head-shiptogstin+0(2) .
        wa_data2-sh_pin     =  bill_head-shiptopostal  .
        wa_data2-sh_lglnm   =  bill_head-shiptopartyname  .
        wa_data2-sh_trdnm   =  bill_head-shiptopartyname  .
        wa_data2-sh_addr1   =  bill_head-shiptopartyname.
        wa_data2-sh_addr2   =  bill_head-s_shiptoadd .
        wa_data2-sh_loc     =  bill_head-shiptocity.
      ENDIF .
    ENDIF.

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

      APPEND wa_itemlist1 TO itemlist .
      CLEAR :  wa_itemlist1 ,tcsamt , mat  , meterial , hsnsac.
    ENDLOOP .

**************************AttribDtls Attribute
    wa_data2-a_nm        =  ' '  .
    wa_data2-a_val       =  ' '  .
    wa_data2-b_nm        =  ''  .
    wa_data2-b_expdt     =  ' '  .
    wa_data2-b_wrdt      =  ' '  .
    wa_data2-assval    = assamttot.
    wa_data2-cgstval   = cgstamttot  .
    wa_data2-sgstval   = sgstamttot  .
    wa_data2-igstval   = igstamttot .
    wa_data2-cesval    = '0.0'  .
    wa_data2-stcesval  = '0.0'  .
    wa_data2-discount  = '0.0' .
    wa_data2-othchrg   = tcsamt .
    wa_data2-rndoffamt = rndoffamttot  .
    wa_data2-totinvval = totinvvaltot . " assamttot + discountamttot + cgstamtTOT + sgstamtTOT +  igstamtTOT  + othamounttot + rndoffamttot + tcsamttot.,
    wa_data2-totinvvalfc =   '0.0 ' .

    "Payment Details
    wa_data2-p_nm       =  supp-legalname  .
    wa_data2-p_mode     =  'Cash'  .
    wa_data2-p_fininsbr =  ' '  .
    wa_data2-p_payterm  =  ' '  .
    wa_data2-p_payinstr =  ' '  .
    wa_data2-p_crtrn    =  ' '  .
    wa_data2-p_dirdr    =  ' '  .
    wa_data2-p_crday    =  ' '  .
    wa_data2-p_paidamt  =  '0.0' .
    wa_data2-p_paymtdue =  '0.0' .
    wa_data2-p_accdet   =   ' '  .

    wa_data2-invrm      =   wa_data2-i_no .

    wa_data2-invstdt    =  '01/01/2023'  .
    wa_data2-invenddt   =  '01/01/2023'  .
    wa_data2-p_invno    =   wa_data2-i_no."bIll_head-DocumentReferenceID   .
    wa_data2-p_invdt    =  '20/09/2023'  .
    wa_data2-othrefno   =  ' '  .

    wa_data2-recadvrefr =  ' '  .
    wa_data2-recadvdt   =  ' '  .
    wa_data2-tendrefr   =  ' '  .
    wa_data2-contrrefr  =  ' '  .
    wa_data2-extrefr    =  ' '  .
    wa_data2-projrefr   =  ' '  .
    wa_data2-porefr     =  ' '  .
    wa_data2-porefdt    =  ' '  .
    wa_data2-url        =  ' '  .
    wa_data2-docs       =  ' '  .
    wa_data2-info       =  ' '  .

SELECT single FROM zpregen_exim WITH PRIVILEGED ACCESS AS A
INNER join zeinv_region as b on ( b~prtnm = a~portofloading )
FIELDS a~portofloading , a~docno , b~portcode
WHERE a~docno = @vbeln1
Into @data(port) .


    wa_data2-shipbno      =   ' '  .
    wa_data2-shipbdt      =   ' '  .
    wa_data2-port         =   port-portcode  .
    wa_data2-refclm       =   ' '  .
    wa_data2-totinvvalfc  =   ' ' .
    wa_data2-forcur       =   bill_head-transactioncurrency  .
    wa_data2-cntcode      =  bill_head-billtocountry.
    wa_data2-expduty      =   ' '  .

    DATA gv TYPE string .
    APPEND wa_data2  TO it_data2 .


    LOOP AT it_data2 INTO DATA(wa_final) .

      wa_json_data-version  =  wa_final-version .
      docdtls-typ  = wa_data2-i_typ .
      docdtls-no  =  wa_final-i_no .
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

      docdtls-dt  = dateformat( date = wa_final-i_dt ) .

      trandtls-taxsch   = wa_final-taxsch.
      trandtls-suptyp   = wa_final-suptyp.
      trandtls-regrev   = wa_final-regrev.
      trandtls-ecmgstin = wa_final-ecmgstin.
      trandtls-igstonintra   = 'N'.

      sellerdtls-gstin = wa_final-s_gstin.
      sellerdtls-lglnm = wa_final-s_lglnm.
      sellerdtls-trdnm = wa_final-s_trdnm.
      sellerdtls-addr1 = wa_final-s_addr1.
      REPLACE ALL OCCURRENCES OF ',' IN sellerdtls-addr1 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN sellerdtls-addr1 WITH ' ' .
      sellerdtls-addr2 = wa_final-s_addr2.
      REPLACE ALL OCCURRENCES OF ',' IN sellerdtls-addr2 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN sellerdtls-addr2 WITH ' ' .
      sellerdtls-loc = wa_final-s_loc.
      sellerdtls-pin = wa_final-s_pin.
      sellerdtls-stcd = wa_final-s_state.
      sellerdtls-ph = wa_final-s_ph .
      sellerdtls-em = wa_final-s_em .

      buyerdtls-gstin = wa_final-b_gstin.
      buyerdtls-lglnm = wa_final-b_lglnm.
      buyerdtls-trdnm = wa_final-b_trdnm.
      buyerdtls-pos   = wa_final-b_pos.
      buyerdtls-addr1 = wa_final-b_addr1.
      REPLACE ALL OCCURRENCES OF ',' IN  buyerdtls-addr1 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN  buyerdtls-addr1 WITH ' ' .
      buyerdtls-addr2 = wa_final-b_addr2.
      REPLACE ALL OCCURRENCES OF ',' IN  buyerdtls-addr2 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN  buyerdtls-addr2 WITH ' ' .
      buyerdtls-loc   = wa_final-b_loc .
      buyerdtls-pin   = wa_final-b_pin .
      IF buyerdtls-pin = '0'.
        buyerdtls-pin = '111111'.
      ENDIF.
      buyerdtls-stcd  = wa_final-b_state.
      buyerdtls-ph    = wa_final-b_ph.
      buyerdtls-em    = wa_final-b_em.

      dispdtls-nm       = wa_final-d_nm.
      dispdtls-addr1    = wa_final-d_addr1.
      REPLACE ALL OCCURRENCES OF ',' IN dispdtls-addr1 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN dispdtls-addr1 WITH ' ' .
      dispdtls-addr2    = wa_final-d_addr2.
      REPLACE ALL OCCURRENCES OF ',' IN dispdtls-addr2 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN dispdtls-addr2 WITH ' ' .
      dispdtls-loc      = wa_final-d_loc.
      dispdtls-pin      = wa_final-d_pin.
      dispdtls-stcd     = wa_final-d_stcd.


      shipdtls-gstin = wa_final-sh_gstin.
      shipdtls-lglnm = wa_final-sh_lglnm.
      shipdtls-trdnm = wa_final-sh_trdnm.
      shipdtls-addr1 = wa_final-sh_addr1.
      REPLACE ALL OCCURRENCES OF ',' IN shipdtls-addr1 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN shipdtls-addr1 WITH ' ' .
      shipdtls-addr2 = wa_final-sh_addr2.
      REPLACE ALL OCCURRENCES OF ',' IN shipdtls-addr2 WITH ' ' .
      REPLACE ALL OCCURRENCES OF '’' IN shipdtls-addr2 WITH ' ' .
      shipdtls-loc   = wa_final-sh_loc.
      shipdtls-pin   = wa_final-sh_pin.
      shipdtls-stcd  = wa_final-sh_stcd.



      LOOP AT itemlist INTO wa_itemlist  .
        APPEND wa_itemlist TO wa_json_data-itemlist .
        CLEAR wa_itemlist .
      ENDLOOP .

      attribdtls-nm  = wa_final-a_nm.
      attribdtls-val = wa_final-a_val.

      valdtls-assval = wa_final-assval.

      valdtls-cgstval  = wa_final-cgstval.
      valdtls-sgstval  = wa_final-sgstval.
      valdtls-igstval  = wa_final-igstval.

      valdtls-discount    = wa_final-discount.
      valdtls-cesval    = wa_final-cesval.
      valdtls-stcesval  = wa_final-stcesval.
      valdtls-rndoffamt = wa_final-rndoffamt.


      valdtls-totinvvalfc = wa_final-totinvvalfc .

      valdtls-totinvval   = wa_final-totinvval.

"""""""""""""""""""""""""""""" Payer Details """""""""""""""""""""""""""""""""""""""""""""""""
      paydtls-nm           = wa_final-p_nm.
      paydtls-accdet       = SWITCH #( bill_head-CompanyCode  when '1000' then '41524370471' when '2000' then '016151000026' else '' ).
      paydtls-mode         = wa_final-p_mode.
      paydtls-fininsbr     = SWITCH #( bill_head-CompanyCode  when '1000' then 'SBIN0008536' when '2000' then 'ICIC0000161' else '' ) .
      paydtls-payterm      = wa_final-p_payterm.
      paydtls-payinstr     = wa_final-p_payinstr.
      paydtls-crtrn        = wa_final-p_crtrn.
      paydtls-dirdr        = wa_final-p_dirdr.
      paydtls-crday        = wa_final-p_crday.
      paydtls-paidamt      = wa_final-p_paidamt.
      paydtls-paymtdue     = wa_final-p_paymtdue.
      paydtls-payeeupi = 'NA'. "" At the time of testing

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

      refdtls-invrm        = wa_data2-i_no .
      docpre-invstdt       = wa_final-invstdt.

      docpre-invenddt      = wa_final-invenddt.
      precdocdtls-invno    = wa_final-p_invno.
      precdocdtls-invdt    = wa_final-p_invdt.
      precdocdtls-othrefno = wa_final-othrefno.

      contrdtls-recadvrefr = wa_final-recadvrefr.
      contrdtls-recadvdt   = wa_final-recadvdt.
      contrdtls-tendrefr   = wa_final-tendrefr.
      contrdtls-contrrefr  = wa_final-contrrefr.
      contrdtls-extrefr    = wa_final-extrefr.
      contrdtls-projrefr   = wa_final-projrefr.
      contrdtls-porefr     = wa_final-porefr.
      contrdtls-porefdt    = wa_final-porefdt.

      addldocdtls-url      = wa_final-url.
      addldocdtls-docs     = wa_final-docs.

      expdtls-shipbno      = wa_final-shipbno.
      expdtls-shipbdt      = wa_final-shipbdt.
      expdtls-port         = wa_final-port.
      expdtls-refclm       = wa_final-refclm.
      expdtls-forcur       = wa_final-forcur.
      expdtls-cntcode      = wa_final-cntcode.

      bchdtls-nm           = wa_final-b_nm.
      bchdtls-expdt        = wa_final-b_expdt.
      bchdtls-wrdt         = wa_final-b_wrdt.


      MOVE-CORRESPONDING trandtls    TO wa_json_data-trandtls.
      MOVE-CORRESPONDING docdtls     TO wa_json_data-docdtls.
      MOVE-CORRESPONDING sellerdtls  TO wa_json_data-sellerdtls.
      MOVE-CORRESPONDING buyerdtls   TO wa_json_data-buyerdtls.
      MOVE-CORRESPONDING dispdtls    TO wa_json_data-dispdtls.
      MOVE-CORRESPONDING shipdtls    TO wa_json_data-shipdtls.
      MOVE-CORRESPONDING attribdtls  TO wa_json_data-attribdtls.
      MOVE-CORRESPONDING valdtls     TO wa_json_data-valdtls.
      MOVE-CORRESPONDING paydtls     TO wa_json_data-paydtls.
      MOVE-CORRESPONDING precdocdtls TO wa_json_data-precdocdtls.
      MOVE-CORRESPONDING contrdtls   TO wa_json_data-contrdtls.
      MOVE-CORRESPONDING refdtls     TO wa_json_data-refdtls.
      MOVE-CORRESPONDING docpre      TO  wa_json_data-docpre.
      MOVE-CORRESPONDING addldocdtls TO wa_json_data-addldocdtls.
      MOVE-CORRESPONDING expdtls     TO wa_json_data-expdtls.
      MOVE-CORRESPONDING bchdtls     TO wa_json_data-bchdtls.


      APPEND wa_json_data TO it_json_data.

      CLEAR: wa_final, trandtls, docdtls, sellerdtls, buyerdtls, dispdtls, shipdtls, wa_itemlist,
            bchdtls, valdtls, paydtls, refdtls, addldocdtls, expdtls, ewbdtls.

    ENDLOOP .

    DATA(json_writer) = cl_sxml_string_writer=>create(
                            type = if_sxml=>co_xt_json ).
    CALL TRANSFORMATION id SOURCE result = it_json_data
                           RESULT XML json_writer.
    DATA(jsonx) = json_writer->get_output( ).
    DATA: lv_json TYPE string.
    DATA :lv_xstring_var TYPE xstring,
          strc           TYPE string.

    DATA(lv_string) = xco_cp=>xstring( jsonx
      )->as_string( xco_cp_character=>code_page->utf_8
      )->value.

    REPLACE ALL OCCURRENCES OF 'VERSION' IN lv_string WITH 'Version'.
    REPLACE ALL OCCURRENCES OF 'IRN' IN lv_string WITH 'Irn'.
    REPLACE ALL OCCURRENCES OF 'TRANDTLS' IN lv_string WITH 'TranDtls'.
    REPLACE ALL OCCURRENCES OF 'DOCDTLS' IN lv_string WITH 'DocDtls'.
    REPLACE ALL OCCURRENCES OF 'SELLERDTLS' IN lv_string WITH 'SellerDtls'.
    REPLACE ALL OCCURRENCES OF 'BUYERDTLS' IN lv_string WITH 'BuyerDtls'.
    REPLACE ALL OCCURRENCES OF 'DISPDTLS' IN lv_string WITH 'DispDtls'.
    REPLACE ALL OCCURRENCES OF 'SHIPDTLS' IN lv_string WITH 'ShipDtls'.
    REPLACE ALL OCCURRENCES OF 'ITEMLIST' IN lv_string WITH 'ItemList'.
    REPLACE ALL OCCURRENCES OF 'VALDTLS' IN lv_string WITH 'ValDtls'.
    REPLACE ALL OCCURRENCES OF 'PAYDTLS' IN lv_string WITH 'PayDtls'.
    REPLACE ALL OCCURRENCES OF 'REFDTLS' IN lv_string WITH 'RefDtls'.
    REPLACE ALL OCCURRENCES OF 'ADDLDOCDTLS' IN lv_string WITH 'AddlDocDtls'.
    REPLACE ALL OCCURRENCES OF 'EXPDTLS' IN lv_string WITH 'ExpDtls'.
    REPLACE ALL OCCURRENCES OF 'EWBDTLS' IN lv_string WITH 'EwbDtls'.
    REPLACE ALL OCCURRENCES OF 'TAXSCH' IN lv_string WITH 'TaxSch'.
    REPLACE ALL OCCURRENCES OF 'SUPTYP' IN lv_string WITH 'SupTyp'.
    REPLACE ALL OCCURRENCES OF 'REGREV' IN lv_string WITH 'RegRev'.
    REPLACE ALL OCCURRENCES OF 'ECMGSTIN' IN lv_string WITH 'EcmGstin'.
    REPLACE ALL OCCURRENCES OF 'IGSTONINTRA' IN lv_string WITH 'IgstOnIntra'.
    REPLACE ALL OCCURRENCES OF 'TYP' IN lv_string WITH 'Typ'.
    REPLACE ALL OCCURRENCES OF 'NO' IN lv_string WITH 'No'.
    REPLACE ALL OCCURRENCES OF 'DT' IN lv_string WITH 'Dt'.
    REPLACE ALL OCCURRENCES OF 'GSTIN' IN lv_string WITH 'Gstin'.
    REPLACE ALL OCCURRENCES OF 'LGLNM' IN lv_string WITH 'LglNm'.
    REPLACE ALL OCCURRENCES OF 'TRDNM' IN lv_string WITH 'TrdNm'.
    REPLACE ALL OCCURRENCES OF 'ADDR1' IN lv_string WITH 'Addr1'.
    REPLACE ALL OCCURRENCES OF 'ADDR2' IN lv_string WITH 'Addr2'.
    REPLACE ALL OCCURRENCES OF 'LOC' IN lv_string WITH 'Loc'.
    REPLACE ALL OCCURRENCES OF 'PIN' IN lv_string WITH 'Pin'.
    REPLACE ALL OCCURRENCES OF 'STATE' IN lv_string WITH 'State'.
    REPLACE ALL OCCURRENCES OF 'PH' IN lv_string WITH 'Ph'.
    REPLACE ALL OCCURRENCES OF '"EM"' IN lv_string WITH '"Em"'.
    REPLACE ALL OCCURRENCES OF 'POS' IN lv_string WITH 'Pos'.
    REPLACE ALL OCCURRENCES OF 'NM' IN lv_string WITH 'Nm'.
    REPLACE ALL OCCURRENCES OF 'STCD' IN lv_string WITH 'Stcd'.
    REPLACE ALL OCCURRENCES OF 'SLNO' IN lv_string WITH 'SlNo'.
    REPLACE ALL OCCURRENCES OF 'PRDDESC' IN lv_string WITH 'PrdDesc'.
    REPLACE ALL OCCURRENCES OF 'ISSERVC' IN lv_string WITH 'IsServc'.
    REPLACE ALL OCCURRENCES OF 'HSNCD' IN lv_string WITH 'HsnCd'.
    REPLACE ALL OCCURRENCES OF 'BCHDTLS' IN lv_string WITH 'BchDtls'.
    REPLACE ALL OCCURRENCES OF 'BARCDE' IN lv_string WITH 'Barcde'.
    REPLACE ALL OCCURRENCES OF 'QTY' IN lv_string WITH 'Qty'.
    REPLACE ALL OCCURRENCES OF 'FREEQTY' IN lv_string WITH 'FreeQty'.
    REPLACE ALL OCCURRENCES OF 'UNIT' IN lv_string WITH 'Unit'.
    REPLACE ALL OCCURRENCES OF 'TOTAMT' IN lv_string WITH 'TotAmt'.
    REPLACE ALL OCCURRENCES OF 'DISCOUNT' IN lv_string WITH 'Discount'.
    REPLACE ALL OCCURRENCES OF 'PRETAXVAL' IN lv_string WITH 'PreTaxVal'.
    REPLACE ALL OCCURRENCES OF 'ASSAMT' IN lv_string WITH 'AssAmt'.
    REPLACE ALL OCCURRENCES OF 'GSTRT' IN lv_string WITH 'GstRt'.
    REPLACE ALL OCCURRENCES OF 'IGSTAMT' IN lv_string WITH 'IgstAmt'.
    REPLACE ALL OCCURRENCES OF 'CGSTAMT' IN lv_string WITH 'CgstAmt'.
    REPLACE ALL OCCURRENCES OF 'SGSTAMT' IN lv_string WITH 'SgstAmt'.
    REPLACE ALL OCCURRENCES OF 'CESRT' IN lv_string WITH 'CesRt'.
    REPLACE ALL OCCURRENCES OF 'CESAMT' IN lv_string WITH 'CesAmt'.
    REPLACE ALL OCCURRENCES OF 'CESNONADVLAMT' IN lv_string WITH 'CesNonAdvlAmt'.
    REPLACE ALL OCCURRENCES OF 'STATECESRT' IN lv_string WITH 'StateCesRt'.
    REPLACE ALL OCCURRENCES OF 'STATECESAMT' IN lv_string WITH 'StateCesAmt'.
    REPLACE ALL OCCURRENCES OF 'STATECESNONADVLAMT' IN lv_string WITH 'StateCesNonAdvlAmt'.
    REPLACE ALL OCCURRENCES OF 'OTHCHRG' IN lv_string WITH 'OthChrg'.
    REPLACE ALL OCCURRENCES OF 'TOTITEMVAL' IN lv_string WITH 'TotItemVal'.
    REPLACE ALL OCCURRENCES OF 'ORDLINEREF' IN lv_string WITH 'OrdLineRef'.
    REPLACE ALL OCCURRENCES OF 'ORGCNTRY' IN lv_string WITH 'OrgCntry'.
    REPLACE ALL OCCURRENCES OF 'PRDSLNO' IN lv_string WITH 'PrdSlNo'.
    REPLACE ALL OCCURRENCES OF 'ATTRIBDTLS' IN lv_string WITH 'AttribDtls'.
    REPLACE ALL OCCURRENCES OF 'VAL' IN lv_string WITH 'Val'.
    REPLACE ALL OCCURRENCES OF 'EXPDT' IN lv_string WITH 'ExpDt'.
    REPLACE ALL OCCURRENCES OF 'WRDT' IN lv_string WITH 'WrDt'.
    REPLACE ALL OCCURRENCES OF 'ASSVAL' IN lv_string WITH 'AssVal'.
    REPLACE ALL OCCURRENCES OF 'CGSTVAL' IN lv_string WITH 'CgstVal'.
    REPLACE ALL OCCURRENCES OF 'SGSTVAL' IN lv_string WITH 'SgstVal'.
    REPLACE ALL OCCURRENCES OF 'IGSTVAL' IN lv_string WITH 'IgstVal'.
    REPLACE ALL OCCURRENCES OF 'CESVAL' IN lv_string WITH 'CesVal'.
    REPLACE ALL OCCURRENCES OF 'STCESVAL' IN lv_string WITH 'StCesVal'.
    REPLACE ALL OCCURRENCES OF 'RNDOFFAMT' IN lv_string WITH 'RndOffAmt'.
    REPLACE ALL OCCURRENCES OF 'TOTINVVALFC' IN lv_string WITH 'TotInvValFc'.
    REPLACE ALL OCCURRENCES OF 'ACCDET' IN lv_string WITH 'AccDet'.
    REPLACE ALL OCCURRENCES OF 'MODE' IN lv_string WITH 'Mode'.
    REPLACE ALL OCCURRENCES OF 'FININSBR' IN lv_string WITH 'FinInsBr'.
    REPLACE ALL OCCURRENCES OF 'PAYTERM' IN lv_string WITH 'PayTerm'.
    REPLACE ALL OCCURRENCES OF 'PAYINSTR' IN lv_string WITH 'PayInstr'.
    REPLACE ALL OCCURRENCES OF 'CRTRN' IN lv_string WITH 'CrTrn'.
    REPLACE ALL OCCURRENCES OF 'DIRDR' IN lv_string WITH 'DirDr'.
    REPLACE ALL OCCURRENCES OF 'CRDAY' IN lv_string WITH 'CrDay'.
    REPLACE ALL OCCURRENCES OF 'PAIDAMT' IN lv_string WITH 'PaidAmt'.
    REPLACE ALL OCCURRENCES OF 'PAYMTDUE' IN lv_string WITH 'PaymtDue'.
    REPLACE ALL OCCURRENCES OF 'PAYEEUPI' IN lv_string WITH 'PayeeUPI'.
    REPLACE ALL OCCURRENCES OF 'INVRM' IN lv_string WITH 'InvRm'.
    REPLACE ALL OCCURRENCES OF 'INVSTDT' IN lv_string WITH 'InvStDt'.
    REPLACE ALL OCCURRENCES OF 'INVENDDTT' IN lv_string WITH 'InvEndDt'.
    REPLACE ALL OCCURRENCES OF 'PRECDOCDTLS' IN lv_string WITH 'PrecDocDtls'.
    REPLACE ALL OCCURRENCES OF 'CONTRDTLS' IN lv_string WITH 'ContrDtls'.
    REPLACE ALL OCCURRENCES OF 'INVNO' IN lv_string WITH 'InvNo'.
    REPLACE ALL OCCURRENCES OF 'INVDT' IN lv_string WITH 'InvDt'.
    REPLACE ALL OCCURRENCES OF 'OTHREFNO' IN lv_string WITH 'OthRefNo'.
    REPLACE ALL OCCURRENCES OF 'RECADVREFR' IN lv_string WITH 'RecAdvRefr'.
    REPLACE ALL OCCURRENCES OF 'RECADVDT' IN lv_string WITH 'RecAdvDt'.
    REPLACE ALL OCCURRENCES OF 'TENDREFR' IN lv_string WITH 'TendRefr'.
    REPLACE ALL OCCURRENCES OF 'CONTRREFR' IN lv_string WITH 'ContrRefr'.
    REPLACE ALL OCCURRENCES OF 'EXTREFR' IN lv_string WITH 'ExtRefr'.
    REPLACE ALL OCCURRENCES OF 'PROJREFR' IN lv_string WITH 'ProjRefr'.
    REPLACE ALL OCCURRENCES OF 'POREFR' IN lv_string WITH 'PORefr'.
    REPLACE ALL OCCURRENCES OF 'POREFDT' IN lv_string WITH 'PORefDt'.
    REPLACE ALL OCCURRENCES OF 'URL' IN lv_string WITH 'Url'.
    REPLACE ALL OCCURRENCES OF 'DOCS' IN lv_string WITH 'Docs'.
    REPLACE ALL OCCURRENCES OF 'INFO' IN lv_string WITH 'Info'.
    REPLACE ALL OCCURRENCES OF 'SHIPBNO' IN lv_string WITH 'ShipBNo'.
    REPLACE ALL OCCURRENCES OF 'SHIPBDT' IN lv_string WITH 'ShipBDt'.
    REPLACE ALL OCCURRENCES OF 'PORT' IN lv_string WITH 'Port'.
    REPLACE ALL OCCURRENCES OF 'REFCLM' IN lv_string WITH 'RefClm'.
    REPLACE ALL OCCURRENCES OF 'FORCUR' IN lv_string WITH 'ForCur'.
    REPLACE ALL OCCURRENCES OF 'CNTCODE' IN lv_string WITH 'CntCode'.
    REPLACE ALL OCCURRENCES OF 'TRANSID' IN lv_string WITH 'TransId'.
    REPLACE ALL OCCURRENCES OF 'TRANSNAME' IN lv_string WITH 'TransName'.
    REPLACE ALL OCCURRENCES OF 'TRANSMODE' IN lv_string WITH 'TransMode'.
    REPLACE ALL OCCURRENCES OF 'TRANSMode' IN lv_string WITH 'TransMode'.
    REPLACE ALL OCCURRENCES OF 'DISTANCE' IN lv_string WITH 'Distance'.
    REPLACE ALL OCCURRENCES OF 'TRANSDOCNO' IN lv_string WITH 'TransDocNo'.
    REPLACE ALL OCCURRENCES OF 'TRANSDOCNo' IN lv_string WITH 'TransDocNo'.
    REPLACE ALL OCCURRENCES OF 'TRANSDOCDT' IN lv_string WITH 'TransDocDt'.
    REPLACE ALL OCCURRENCES OF 'TRANSDOCDt' IN lv_string WITH 'TransDocDt'.
    REPLACE ALL OCCURRENCES OF 'VEHNO' IN lv_string WITH 'VehNo'.
    REPLACE ALL OCCURRENCES OF 'VEHNo' IN lv_string WITH 'VehNo'.
    REPLACE ALL OCCURRENCES OF 'VEHTYPE' IN lv_string WITH 'VehType'.
    REPLACE ALL OCCURRENCES OF 'VEHTypE' IN lv_string WITH 'VehType'.
    REPLACE ALL OCCURRENCES OF 'SLNo' IN lv_string WITH 'SlNo'.
    REPLACE ALL OCCURRENCES OF 'UnitPRICE' IN lv_string WITH 'UnitPrice'.
    REPLACE ALL OCCURRENCES OF 'TOTITEmVal' IN lv_string WITH 'TotItemVal'.
    REPLACE ALL OCCURRENCES OF 'TOTINVVal' IN lv_string WITH 'TotInvVal'.
    REPLACE ALL OCCURRENCES OF 'ASSVal' IN lv_string WITH 'AssVal'.
    REPLACE ALL OCCURRENCES OF 'CGSTVal' IN lv_string WITH 'CgstVal'.
    REPLACE ALL OCCURRENCES OF 'SGSTVal' IN lv_string WITH 'SgstVal'.
    REPLACE ALL OCCURRENCES OF 'IGSTVal' IN lv_string WITH 'IgstVal'.
    REPLACE ALL OCCURRENCES OF 'CESVal' IN lv_string WITH 'CESVal'.
    SHIFT lv_string LEFT DELETING LEADING '{"RESULT":'.
    REPLACE ALL OCCURRENCES OF '[{'  IN lv_string WITH '{'.
    REPLACE ALL OCCURRENCES OF '{'  IN lv_string WITH '{*'.
    REPLACE ALL OCCURRENCES OF ',"' IN lv_string WITH ',*"'.
    REPLACE ALL OCCURRENCES OF '}]' IN lv_string WITH '}'.
    REPLACE ALL OCCURRENCES OF '},' IN lv_string WITH '},*'.
    REPLACE ALL OCCURRENCES OF '}' IN lv_string WITH '*}'.
    REPLACE ALL OCCURRENCES OF '*}*}*}' IN lv_string WITH '*}*}'.
    REPLACE ALL OCCURRENCES OF 'ItemList":{' IN lv_string WITH 'ItemList":[{'.
    REPLACE ALL OCCURRENCES OF '},**"ATTRIBDtLS":{' IN lv_string WITH '},*"AttribDtls":[{'.
    REPLACE ALL OCCURRENCES OF '},**"ValDtls":' IN lv_string WITH '}]}],*"ValDtls":'.
    REPLACE ALL OCCURRENCES OF '"PRECDocDtls":' IN lv_string WITH '"PRECDocDtls":['.
    REPLACE ALL OCCURRENCES OF '},**"ADDLDocDtls":' IN lv_string WITH '}]},*"ADDLDocDtls":['.
    REPLACE ALL OCCURRENCES OF '},**"ExpDtls":' IN lv_string WITH '}],*"ExpDtls":'.
    REPLACE ALL OCCURRENCES OF '"CONTRDtLS":' IN lv_string WITH '"ContrDtls":['.
    REPLACE ALL OCCURRENCES OF '},**"BCHDtLS":' IN lv_string WITH ',*"BchDtls":'.
    REPLACE ALL OCCURRENCES OF '},**"DOCPRE":{' IN lv_string WITH ',*"DocPerdDtls":{'.
    REPLACE ALL OCCURRENCES OF '},**"ContrDtls":[{' IN lv_string WITH '}],*"ContrDtls":[{'.
    REPLACE ALL OCCURRENCES OF '**' IN lv_string WITH '*'.
    REPLACE ALL OCCURRENCES OF '"Distance": 0.0,' IN lv_string WITH '"Distance": 0,'.
    REPLACE ALL OCCURRENCES OF '""' IN lv_string WITH 'null'.
    REPLACE ALL OCCURRENCES OF '*' IN lv_string WITH ''.
    lv_string = '{"transaction":' &&   lv_string && '}'.
    "=======================================================================================

    result = lv_string.



  ENDMETHOD.
ENDCLASS.

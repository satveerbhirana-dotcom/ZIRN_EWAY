CLASS zcl_sd_eway_bill_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-DATA:BEGIN OF buyerdtls,
                 gstin(30) TYPE c,
                 lglnm     TYPE string,
                 trdnm     TYPE string,
                 addr1     TYPE string,
                 addr2     TYPE string,
                 loc       TYPE string,
                 pin       TYPE string,
                 stcd      TYPE string,
               END OF buyerdtls.

    CLASS-DATA:BEGIN OF sellerdtls,
                 gstin(30) TYPE c,
                 lglnm     TYPE string,
                 trdnm     TYPE string,
                 addr1     TYPE string,
                 addr2     TYPE string,
                 loc       TYPE string,
                 pin       TYPE string,
                 stcd      TYPE string,
               END OF sellerdtls.

    CLASS-DATA:BEGIN OF dispdtls,
                 nm    TYPE string,
                 addr1 TYPE string,
                 addr2 TYPE string,
                 loc   TYPE string,
                 pin   TYPE string,
                 stcd  TYPE string,
               END OF dispdtls.

    CLASS-DATA:BEGIN OF expshipdtls,
                 lglnm TYPE string,
                 addr1 TYPE string,
                 loc   TYPE string,
                 pin   TYPE string,
                 stcd  TYPE string,
               END OF expshipdtls.

    TYPES :BEGIN OF ty_itemlist,
             prodname     TYPE string,
             proddesc     TYPE string,
             hsncd        TYPE string,
             qty          TYPE yinv_stu-igstamt,
             unit         TYPE string,
             assamt       TYPE yinv_stu-igstamt,

             cgstrt       TYPE yinv_stu-igstamt,
             cgstamt      TYPE yinv_stu-igstamt,
             sgstrt       TYPE yinv_stu-igstamt,
             sgstamt      TYPE yinv_stu-igstamt,
             igstrt       TYPE yinv_stu-igstamt,
             igstamt      TYPE yinv_stu-igstamt,

             cesrt        TYPE yinv_stu-igstamt,
             cesamt       TYPE yinv_stu-igstamt,
             othchrg      TYPE yinv_stu-igstamt,
             cesnonadvamt TYPE yinv_stu-igstamt,
           END OF ty_itemlist.

    CLASS-DATA:itemlist    TYPE TABLE OF ty_itemlist,
               wa_itemlist LIKE LINE OF itemlist.

    TYPES:BEGIN OF ty_final,
            documentnumber(10)      TYPE c,
            documenttype(10)        TYPE c,
            documentdate(10)        TYPE c,
            supplytype(10)          TYPE c,
            subsupplytype(30)       TYPE c,
            subsupplytypedesc(30)   TYPE c,
            transactiontype(20)     TYPE c,

            buyerdtls               LIKE buyerdtls,
            sellerdtls              LIKE sellerdtls,
            expshipdtls             LIKE expshipdtls,
            dispdtls                LIKE dispdtls,
            itemlist                LIKE itemlist,

            totalinvoiceamount      TYPE yinv_stu-igstamt,
            totalcgstamount         TYPE yinv_stu-igstamt,
            totalsgstamount         TYPE yinv_stu-igstamt,
            totaligstamount         TYPE yinv_stu-igstamt,
            totalcessamount         TYPE yinv_stu-igstamt,
            totalcessnonadvolamount TYPE yinv_stu-igstamt,
            totalassessableamount   TYPE yinv_stu-igstamt,
            otheramount             TYPE yinv_stu-igstamt,
            othertcsamount          TYPE yinv_stu-igstamt,
            transid                 TYPE string,
            transname               TYPE string,
            transmode               TYPE string,
            distance                TYPE string,
            transdocno              TYPE string,
            transdocdt              TYPE string,
            vehno                   TYPE string,
            vehtype                 TYPE string,
          END OF ty_final.

    CLASS-DATA:it_final TYPE TABLE OF ty_final,
               wa_final TYPE ty_final.

    CLASS-METHODS :eway_bill_data
      IMPORTING invoice         TYPE char10
                ccode           TYPE string OPTIONAL
                distance        TYPE string OPTIONAL
                transpoter_name TYPE string OPTIONAL
                transportid     TYPE string OPTIONAL
                transportdoc    TYPE string OPTIONAL
                vehiclenumber   TYPE string OPTIONAL
      RETURNING VALUE(lv_json)  TYPE string.

    CLASS-DATA:user_name TYPE string,
               password  TYPE string,
               gstin_d   TYPE string.


    CLASS-DATA : access_token TYPE string .
  PROTECTED             SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SD_EWAY_BILL_DATA IMPLEMENTATION.


METHOD eway_bill_data .

DATA:vbeln(10) TYPE c.
vbeln = invoice.
vbeln = |{ vbeln ALPHA = IN }|.
**************************************************************************

SELECT FROM zeway_bill_documents WITH PRIVILEGED ACCESS  FIELDS *
WHERE BillingDocument = @vbeln
INTO TABLE @DATA(billing_item) . "" Get Details of Invoice

DATA(wa_bill) = billing_item[ 1 ].

IF WA_BILL IS NOT INITIAL .

wa_final = VALUE #(                 " Header Details
                   documentdate     = wa_bill-DocumentDate
                   transactiontype  = wa_bill-TransactionType
                   documentnumber   = wa_bill-BillingDocument
                   documenttype     = wa_bill-DocumentType
                   supplytype       = wa_bill-SupplyType
                   subsupplytype    = wa_bill-SubSupplyType ).

"" Seller Details ""
wa_final-sellerdtls-gstin    =  wa_bill-SellerGstin .
wa_final-sellerdtls-lglnm    =  wa_bill-SellerLeagalname.
wa_final-sellerdtls-trdnm    =  wa_bill-SellerTradeName.
wa_final-sellerdtls-addr1    =  wa_bill-SellerAdress1.
wa_final-sellerdtls-addr2    =  wa_bill-SellerAddress2 .
wa_final-sellerdtls-loc      =  wa_bill-SellerLocation .
wa_final-sellerdtls-stcd     =  wa_bill-SellerStcd.
wa_final-sellerdtls-pin      =  wa_bill-SellerPin.
REPLACE ALL OCCURRENCES OF ',' IN wa_final-sellerdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-sellerdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF ',' IN wa_final-sellerdtls-addr2 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-sellerdtls-addr2 WITH ' ' .

"" Dispatch Details

wa_final-dispdtls-nm       =  wa_bill-Dispatchname.
wa_final-dispdtls-addr1    =  wa_bill-DispatchAddr1.
wa_final-dispdtls-addr2    =  wa_bill-DispatchAddr2.
wa_final-dispdtls-loc      =  wa_bill-dispatchLoc.
wa_final-dispdtls-stcd     =  wa_bill-dispatchstcd.
wa_final-dispdtls-pin      =  wa_bill-dispatchPin.
REPLACE ALL OCCURRENCES OF ',' IN wa_final-dispdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-dispdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF ',' IN wa_final-dispdtls-addr2 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-dispdtls-addr2 WITH ' ' .

"" Bill Details
if wa_bill-Billcountry  EQ 'IN' .
wa_final-buyerdtls-gstin = wa_bill-BillGstin.
wa_final-buyerdtls-lglnm = wa_bill-BillToPartyLglName .
wa_final-buyerdtls-trdnm = wa_bill-Billtopartytrdname.
wa_final-buyerdtls-addr1 = wa_bill-billadd1.
wa_final-buyerdtls-addr2 = ''.
wa_final-buyerdtls-loc   = wa_bill-billLoc .
wa_final-buyerdtls-pin   = wa_bill-billpin  .
wa_final-buyerdtls-stcd  = wa_bill-billstcd  .
else .
wa_final-buyerdtls-gstin = 'URP'.
wa_final-buyerdtls-lglnm = wa_bill-BillToPartyLglName .
wa_final-buyerdtls-trdnm = wa_bill-Billtopartytrdname.
wa_final-buyerdtls-addr1 = wa_bill-billadd1.
wa_final-buyerdtls-addr2 = ''.
wa_final-buyerdtls-loc   = wa_bill-billLoc .
wa_final-buyerdtls-pin   = '999999'  .
wa_final-buyerdtls-stcd  = '96'  .
ENDIF.

REPLACE ALL OCCURRENCES OF ',' IN wa_final-buyerdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-buyerdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF ',' IN wa_final-buyerdtls-addr2 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-buyerdtls-addr2 WITH ' ' .


"" Export Shipping Details
if wa_bill-ExportCountry  EQ 'IN' .
wa_final-expshipdtls-lglnm    = wa_bill-ExportLegalName  .
wa_final-expshipdtls-addr1    = wa_bill-ExportAdd1  .
wa_final-expshipdtls-loc      = wa_bill-Exportlocation .
wa_final-expshipdtls-stcd     = wa_bill-Exportstcd .
wa_final-expshipdtls-pin      = wa_bill-ExportPin .
else .
wa_final-expshipdtls-lglnm    = wa_bill-ExportLegalName  .
wa_final-expshipdtls-addr1    = wa_bill-ExportAdd1  .
wa_final-expshipdtls-loc      = wa_bill-Exportlocation .
wa_final-expshipdtls-stcd     = '96' .
wa_final-expshipdtls-pin      = '999999' .
ENDIF.

REPLACE ALL OCCURRENCES OF ',' IN wa_final-expshipdtls-addr1 WITH ' ' .
REPLACE ALL OCCURRENCES OF '’' IN wa_final-expshipdtls-addr1 WITH ' ' .


LOOP AT  billing_item INTO DATA(bill_item) .  " Item List Details

wa_itemlist-prodname = bill_item-ProdName .
wa_itemlist-proddesc = bill_item-proddesc .
wa_itemlist-hsncd      =  bill_item-Hsncode .
wa_itemlist-qty        =  bill_item-qty .
wa_itemlist-unit        =  bill_item-unit.
wa_itemlist-assamt = bill_item-AssAmt .
wa_itemlist-cgstrt = bill_item-CgstRt .
wa_itemlist-cgstamt = bill_item-CgstAmt.
wa_itemlist-sgstrt = bill_item-sgstRt .
wa_itemlist-sgstamt = bill_item-sgstamt .
wa_itemlist-igstrt = bill_item-igstRt.
wa_itemlist-igstamt = bill_item-igstamt .
IF wa_itemlist-cgstrt IS INITIAL.
  wa_itemlist-cgstrt = '0'.
ENDIF.
IF wa_itemlist-cgstamt IS INITIAL.
  wa_itemlist-cgstamt = '0'.
ENDIF.
IF wa_itemlist-sgstrt IS INITIAL.
  wa_itemlist-sgstrt = '0'.
ENDIF.
IF wa_itemlist-sgstamt IS INITIAL.
  wa_itemlist-sgstamt = '0'.
ENDIF.
IF wa_itemlist-igstrt IS INITIAL.
  wa_itemlist-igstrt = '0'.
ENDIF.
IF wa_itemlist-igstamt IS INITIAL.
  wa_itemlist-igstamt = '0'.
ENDIF.
IF wa_itemlist-cesrt IS INITIAL.
  wa_itemlist-cesrt = '0'.
ENDIF.
IF wa_itemlist-cesamt IS INITIAL.
  wa_itemlist-cesamt = '0'.
ENDIF.
IF wa_itemlist-othchrg IS INITIAL.
  wa_itemlist-othchrg = '0'.
ENDIF.
IF wa_itemlist-cesnonadvamt IS INITIAL.
  wa_itemlist-cesnonadvamt = '0'.
ENDIF.

APPEND wa_itemlist TO itemlist .
FREE :  bill_item ,wa_itemlist   .
ENDLOOP .
"" TOTAL Value of Amounts

wa_final-totalassessableamount   = wa_bill-TotalAssessableAmount.
wa_final-totaligstamount         = wa_bill-TotalIgstAmount.
wa_final-totalsgstamount         = wa_bill-TotalSgstAmount .
wa_final-totalcgstamount         = wa_bill-TotalCgstAmount.
wa_final-otheramount             = wa_bill-OtherAmount .
wa_final-othertcsamount          = wa_bill-OtherTcsAmount .  .
wa_final-totalinvoiceamount      = wa_bill-TotalInvoiceValue .



IF wa_final-totalinvoiceamount IS INITIAL.
  wa_final-totalinvoiceamount = '0'.
ENDIF.
IF wa_final-totalcgstamount IS INITIAL.
  wa_final-totalcgstamount = '0'.
ENDIF.
IF wa_final-totalsgstamount IS INITIAL.
  wa_final-totalsgstamount = '0'.
ENDIF.
IF wa_final-totaligstamount IS INITIAL.
  wa_final-totaligstamount = '0'.
ENDIF.
IF wa_final-totalcessamount IS INITIAL.
  wa_final-totalcessamount = '0'.
ENDIF.
IF wa_final-totalcessnonadvolamount IS INITIAL.
  wa_final-totalcessnonadvolamount = '0'.
ENDIF.
IF wa_final-totalassessableamount IS INITIAL.
  wa_final-totalassessableamount = '0'.
ENDIF.
IF wa_final-otheramount IS INITIAL.
  wa_final-otheramount = '0'.
ENDIF.
IF wa_final-othertcsamount IS INITIAL.
  wa_final-othertcsamount = '0'.
ENDIF.

"" Transporter Details  And Vehicle Details

wa_final-itemlist   = itemlist .
wa_final-distance   = distance        .
wa_final-transid    = transportdoc .     .
wa_final-transname  = transpoter_name . .
wa_final-vehno = vehiclenumber.
wa_final-transmode = wa_bill-TransMode .
wa_final-vehtype    = 'R'   .
wa_final-transdocno = wa_bill-yy1_lr_no_dlh.
if wa_bill-yy1_lr_no_dlh is not initial.
wa_final-transdocdt = |{ wa_bill-YY1_LR_DATE_DLH+6(2) }/{ WA_BILL-YY1_LR_DATE_DLH+4(2) }/{ WA_BILL-YY1_LR_DATE_DLH+0(4) }|  .
else .
wa_final-transdocdt = '' .
endif.
APPEND wa_final TO it_final.
FREE : billing_item , bill_item .



    DATA:json TYPE REF TO if_xco_cp_json_data.
    xco_cp_json=>data->from_abap(
      EXPORTING
        ia_abap      = wa_final
      RECEIVING
        ro_json_data = json ).
    json->to_string(
      RECEIVING
        rv_string = DATA(lv_string) ).

"" Format the Syntax of JSON

REPLACE ALL OCCURRENCES OF 'DOCUMENTNUMBER'           IN lv_string WITH 'DocumentNumber' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'DOCUMENTTYPE'             IN lv_string WITH 'DocumentType'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'DOCUMENTDATE'             IN lv_string WITH 'DocumentDate'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SUPPLYTYPE'               IN lv_string WITH 'SupplyType'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SUBSUPPLYTYPE'            IN lv_string WITH 'SubSupplyType'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SUBSupplyType'            IN lv_string WITH 'SubSupplyType'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SUBSUPPLYTYPEDESC'        IN lv_string WITH 'SubSupplyTypeDesc'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SubSupplyTypeDESC'        IN lv_string WITH 'SubSupplyTypeDesc'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSACTIONTYPE'          IN lv_string WITH 'TransactionType'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'BUYERDTLS'                IN lv_string WITH 'BuyerDtls'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'GSTIN'                    IN lv_string WITH 'Gstin'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LGLNM'                    IN lv_string WITH 'LglNm'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRDNM'                    IN lv_string WITH 'TrdNm'  RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR1'                    IN lv_string WITH 'Addr1' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR2'                    IN lv_string WITH 'Addr2' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LOC'                      IN lv_string WITH 'Loc' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'PIN'                      IN lv_string WITH 'Pin' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'STCD'                     IN lv_string WITH 'Stcd' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SELLERDTLS'               IN lv_string WITH 'SellerDtls' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'GSTIN'                    IN lv_string WITH 'Gstin' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LGLNM'                    IN lv_string WITH 'LglNm' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRDNM'                    IN lv_string WITH 'TrdNm' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR1'                    IN lv_string WITH 'Addr1' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR2'                    IN lv_string WITH 'Addr2' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LOC'                      IN lv_string WITH 'Loc' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'PIN'                      IN lv_string WITH 'Pin' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'STCD'                     IN lv_string WITH 'Stcd' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'EXPSHIPDTLS'              IN lv_string WITH 'ExpShipDtls' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LGLNM'                    IN lv_string WITH 'LglNm' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR1'                    IN lv_string WITH 'Addr1' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LOC'                      IN lv_string WITH 'Loc' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'PIN'                      IN lv_string WITH 'Pin' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'STCD'                     IN lv_string WITH 'Stcd' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'DISPDTLS'                 IN lv_string WITH 'DispDtls' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF '"NM'                      IN lv_string WITH '"Nm' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR1'                    IN lv_string WITH 'Addr1' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ADDR2'                    IN lv_string WITH 'Addr2' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'LOC'                      IN lv_string WITH 'Loc' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'PIN'                      IN lv_string WITH 'Pin' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'STCD'                     IN lv_string WITH 'Stcd' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ITEMLIST'                 IN lv_string WITH 'ItemList' RESPECTING CASE.


REPLACE ALL OCCURRENCES OF 'PRODNAME'                IN lv_string WITH 'ProdName' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'PRODDESC'                IN lv_string WITH 'ProdDesc' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'HSNCD'                   IN lv_string WITH 'HsnCd' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'QTY'                     IN lv_string WITH 'Qty' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'UNIT'                    IN lv_string WITH 'Unit' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'ASSAMT'                  IN lv_string WITH 'AssAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'CGSTRT'                  IN lv_string WITH 'CgstRt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'CGSTAMT'                 IN lv_string WITH 'CgstAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SGSTRT'                  IN lv_string WITH 'SgstRt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'SGSTAMT'                 IN lv_string WITH 'SgstAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'IGSTRT'                  IN lv_string WITH 'IgstRt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'IGSTAMT'                 IN lv_string WITH 'IgstAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'CESRT'                   IN lv_string WITH 'CesRt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'CESAMT'                  IN lv_string WITH 'CesAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'OTHCHRG'                 IN lv_string WITH 'OthChrg' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'CESNONADVAMT'            IN lv_string WITH 'CesNonAdvAmt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALINVOICEAMOUNT'      IN lv_string WITH 'TotalInvoiceAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALCGSTAMOUNT'         IN lv_string WITH 'TotalCgstAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALSGSTAMOUNT'         IN lv_string WITH 'TotalSgstAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALIGSTAMOUNT'         IN lv_string WITH 'TotalIgstAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALCESSAMOUNT'         IN lv_string WITH 'TotalCessAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALCESSNONADVOLAMOUNT' IN lv_string WITH 'TotalCessNonAdvolAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TOTALASSESSABLEAMOUNT'   IN lv_string WITH 'TotalAssessableAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'OTHERAMOUNT'             IN lv_string WITH 'OtherAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'OTHERTCSAMOUNT'          IN lv_string WITH 'OtherTcsAmount' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSID'                 IN lv_string WITH 'TransId' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSNAME'               IN lv_string WITH 'TransName' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSMODE'               IN lv_string WITH 'TransMode' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'DISTANCE'                IN lv_string WITH 'Distance' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSDOCNO'              IN lv_string WITH 'TransDocNo' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'TRANSDOCDT'              IN lv_string WITH 'TransDocDt' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'VEHNO'                   IN lv_string WITH 'VehNo' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF 'VEHTYPE'                 IN lv_string WITH 'VehType' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF '**' IN lv_string WITH '*' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF '"Distance": 0.0,' IN lv_string WITH '"Distance": 0,' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF '""' IN lv_string WITH 'null' RESPECTING CASE.
REPLACE ALL OCCURRENCES OF '*' IN lv_string WITH '' RESPECTING CASE.

ENDIF.

lv_json = lv_string .
ENDMETHOD.
ENDCLASS.

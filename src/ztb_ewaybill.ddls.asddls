@EndUserText.label: 'Table Function For Eway Bill Details'
@ClientHandling:{ clientSafe: true , algorithm: #SESSION_VARIABLE , type: #CLIENT_DEPENDENT }
define table function ZTB_EWAYBILL
returns
{
  client                : abap.clnt;
  DocumentNumber        : vbeln;
  DocumentType          : abap.char(3);
  DocumentDate          : abap.char(10);
  billingdocumentdate   : abap.dats;
  salesorganization     : abap.char(4);
  SupplyType            : abap.string(256);
  SubSupplyType         : abap.string(256);
  TransactionType       : abap.string(256);
  BilltoPartyCode       : abap.char(10);
  BillToPartyLglName    : abap.string(256);
  Billtopartytrdname    : abap.string(256);
  billadd1              : abap.string(256);
  billLoc               : abap.string(256);
  billpin               : abap.numc(10);
  billstcd              : abap.char(30);
  BillRegionname        : abap.string(256);
  BillGstin             : abap.string(256);
  Billcountry           : abap.char(10);
  SellerGstin           : abap.string(256);
  SellerAdress1         : abap.string(256);
  SellerAddress2        : abap.string(256);
  SellerLocation        : abap.string(256);
  SellerPin             : abap.string(256);
  SellerStcd            : abap.string(256);
  SellerLeagalname      : abap.string(256);
  SellerTradeName       : abap.string(256);
  ExportLegalName       : abap.string(256);
  ExportAdd1            : abap.string(256);
  Exportlocation        : abap.string(256);
  ExportPin             : abap.numc(10);
  Exportstcd            : abap.char(30);
  ExportCountry         : abap.char(10);
  Dispatchname          : abap.string(256);
  DispatchAddr1         : abap.string(256);
  DispatchAddr2         : abap.string(256);
  dispatchLoc           : abap.string(256);
  dispatchPin           : abap.string(256);
  dispatchstcd          : abap.string(256);
  Items                 : abap.numc(6);
  ProdName              : abap.char(40);
  proddesc              : abap.char(80);
  Hsncode               : abap.char(16);
  qty                   : abap.dec(13,3);
  unit                  : abap.char(3);
  AssAmt                : abap.dec( 25, 2 );
  CgstRt                : abap.dec( 25, 2 );
  CgstAmt               : abap.dec( 25, 2 );
  sgstRt                : abap.dec( 25, 2 );
  sgstamt               : abap.dec( 25, 2 );
  igstRt                : abap.dec( 25, 2 );
  igstamt               : abap.dec( 25, 2 );
  OthChrg               : abap.dec( 25, 2 );
  TotalAssessableAmount : abap.dec( 25, 2 );
  TotalCgstAmount       : abap.dec( 25, 2 );
  TotalSgstAmount       : abap.dec( 25, 2 );
  TotalIgstAmount       : abap.dec( 25, 2 );
  OtherAmount           : abap.dec( 25, 2 );
  OtherTcsAmount        : abap.dec( 25, 2 );
  TotalInvoiceValue     : abap.dec( 25, 2 );
  Trasnportercode       : abap.char(18);
  Transportername       : abap.string(256);
  VehicleNumber         : abap.char(10);
  TransMode             : abap.string(256);
  billingdocumenttype   : abap.char(4);
  ebillno               : abap.numc(12);
  status                : abap.char(10);
  distance              : abap.char(10);
  yy1_lr_no_dlh         : abap.char(30);
  YY1_LR_DATE_DLH  : abap.dats;
  accountingexchangerate : abap.dec( 9,5);
}
implemented by method
  zewaybill_tb=>get_ewaybill;
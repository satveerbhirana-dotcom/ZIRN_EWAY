@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'zsd_invoice_service'
@Metadata.ignorePropagatedAnnotations: true

define root view entity zsd_invoice_service
  as select from    I_BillingDocument     as a  
    inner join      I_BillingDocumentItem as b         on(
              b.BillingDocument = a.BillingDocument
            )         
    inner join      ZSD_SR_BilltoParty    as d         on(
              d.BillingDocument = a.BillingDocument
            )
    inner join      ZYY1_SR_ShipToParty   as e         on(
              e.BillingDocument = a.BillingDocument
            )
  inner join ZSD_SRREPARTNER as rg on ( rg.BillingDocument = a.BillingDocument )          

    left outer join ZSD_Transporter       as t         on(
              t.BillingDocument = a.BillingDocument
            )
    left outer join ZSD_PLANT_ADDRESS     as p         on(
              p.Plant = b.Plant
            )
    left outer join zsd_exch_rt      as f         on(
              f.BillingDocument         = a.BillingDocument
              and f.BillingDocumentItem = b.BillingDocumentItem
            )
    left outer join ZEWAY_CDS             as ewaybill  on(
       ewaybill.Docno = a.BillingDocument )
    left outer join zirn_table            as irndetals on(
      irndetals.docno = a.BillingDocument )
    left outer join I_ProductPlantBasic   as marc      on(
           marc.Plant       = b.Plant
           and marc.Product = b.Material
         )
    left outer join ZSD_PAYERPARTY_CDS    as g         on(
              g.BillingDocument = a.BillingDocument
            )
    left outer join ZSD_SOLDTOPARTY_CDS   as h         on(
              h.BillingDocument = a.BillingDocument
            )
    left outer join I_BillingDocumentCategoryText as J on (
                    a.BillingDocumentCategory = J.BillingDocumentCategory and J.Language = 'E'   )
   left outer join I_Product as k on ( k.Product = b.Material )        
    left outer join zmat_destmg as l on (  b.Material = lpad( l.material , 18, '0' ) ) 
    left outer join zunit_measuretmg as unit on ( unit.unit = b.BillingQuantityUnit )  
{
      @UI.lineItem       : [{ position: 1 }]
      @EndUserText.label : 'Invoice No'
  key a.BillingDocument,
      @UI.lineItem       : [{ position: 2 }]
      @EndUserText.label : 'Item No'
  key b.BillingDocumentItem,
      @UI.lineItem       : [{ position: 3 }]
      @EndUserText.label : 'Invoice Date'
      a.BillingDocumentDate,
      @UI.lineItem       : [{ position: 4 }]
      @EndUserText.label : 'Sales organisation'
      a.SalesOrganization,
      @UI.lineItem       : [{ position: 5 }]
      @EndUserText.label : 'Sales category'    
      a.SDDocumentCategory,
      @UI.lineItem       : [{ position: 6 }]
      @EndUserText.label : 'Company Code'    
      a.CompanyCode,
      @UI.lineItem       : [{ position: 6 }]
      @EndUserText.label : 'Supply Type'
      case 
      when d.FreeDefinedAttribute01 = '01'
      then 'B2C'
      when a.CustomerPriceGroup = '08' and rg.Country <> 'IN'   
      then 'EXPWOP'
      when a.CustomerPriceGroup = '18' and rg.Country <> 'IN'
        then 'EXPWP'
       when a.CustomerPriceGroup = '01'  or a.CustomerPriceGroup = 'C1'
        then  'DEXP'
        when a.CustomerPriceGroup = '18' and rg.Country = 'IN'
        then 'SEZWP'
        when a.CustomerPriceGroup = '12' 
         then 'SEZWOP'
      else
      'B2B' end as suptyp,
      @UI.lineItem       : [{ position: 6 }]
      @EndUserText.label : 'Plant'    
      b.Plant,
      @UI.lineItem       : [{ position: 7 }]
      @EndUserText.label : 'Invoice Type' 
      a.BillingDocumentType,
      @UI.lineItem       : [{ position: 7 }]
      @EndUserText.label : 'Invoice unit'
      case 
      when unit.irn_unit <> ''
       then  unit.irn_unit
       else 
      b.BillingQuantityUnit end as BillingQuantityUnit,
      @UI.lineItem       : [{ position: 8 }]
      @EndUserText.label : 'Material' 
      ltrim(b.Material, '0') as Material,
      @UI.lineItem       : [{ position: 9 }]
      @EndUserText.label : 'Material Description'
      case k.ProductType
      when 'ZFRT' 
      then l.customermaterialdec
      when 'ZHLD'
       then l.customermaterialdec
       else
       b.BillingDocumentItemText
        end as BillingDocumentItemText ,
      @UI.lineItem       : [{ position: 10 }]
      @EndUserText.label : 'Invoice Quantity' 
      cast( b.BillingQuantity as abap.dec( 20, 3 ) ) as total_qty,
      @UI.lineItem       : [{ position: 11 }]
      @EndUserText.label : 'Invoice currency' 
      b.TransactionCurrency,
      @UI.lineItem       : [{ position: 12 }]
      @EndUserText.label : 'HSN Code' 
      marc.ConsumptionTaxCtrlCode                    as hsn,
     @UI.lineItem       : [{ position: 13 }]
     @EndUserText.label : 'Unit Price' 
      f.unitprice                                     as Price,
      @UI.lineItem       : [{ position: 14 }]
      @EndUserText.label : 'Total Amount'
      f.spe_amt  + f.ZASS_AMT                                      as Total_Value,
//      @UI.lineItem       : [{ position: 15 }]
//      @EndUserText.label : 'Discount' 
//      f.ZDIS_AMT                                     as discount_amount,
      @UI.lineItem       : [{ position: 16 }]
      @EndUserText.label : 'Taxable Value' 
      f.spe_amt  + f.ZASS_AMT                        as taxableamount,
      @UI.lineItem       : [{ position: 17 }]
      @EndUserText.label : 'CGST Rate'
      f.JOCG_RATE,
      @UI.lineItem       : [{ position: 18 }]
      @EndUserText.label : 'CGST Amount'
      f.JOCG_AMT as JOCG,                                     
      @UI.lineItem       : [{ position: 19 }]
      @EndUserText.label : 'SGST Rate'
      f.JOSG_RATE,
      @UI.lineItem       : [{ position: 20 }]
      @EndUserText.label : 'SGST Amount'
      f.JOSG_AMT as JOSG,                                     
      @UI.lineItem       : [{ position: 21 }]
      @EndUserText.label : 'IGST Rate'
      f.JOIG_RATE,                                     
       @UI.lineItem       : [{ position: 22 }]
      @EndUserText.label : 'IGST Amount'
      f.JOIG_AMT as joig,
      @UI.lineItem       : [{ position: 23 }]
      @EndUserText.label : 'UGST Rate'
      f.JOUG_RATE,
      @UI.lineItem       : [{ position: 24 }]
      @EndUserText.label : 'UGST Amount'
      f.JOUG_AMT, 
      @UI.lineItem       : [{ position: 25 }]
      @EndUserText.label : 'TCS Rate'
      f.JTC2_RATE,
      @UI.lineItem       : [{ position: 26 }]
      @EndUserText.label : 'TCS Amount'
      f.JTC2_AMT,         
//       @UI.lineItem       : [{ position: 27 }]
//      @EndUserText.label : 'Other Charges'
//      f.ZOTH_AMT,  
      @UI.lineItem       : [{ position: 28 }]
      @EndUserText.label : 'Roundoff Amount'
      f.ROUND_OFF,
      @UI.lineItem       : [{ position: 29 }]        
      @EndUserText.label : 'Total Invoice Value'          
      @Semantics.amount.currencyCode: 'transactioncurrency'
//      a.TotalNetAmount as totaltaxamount,
      coalesce(f.spe_amt, 0)  + coalesce(f.ZASS_AMT, 0) + coalesce(f.JOCG_AMT, 0) 
      + coalesce(f.JOSG_AMT, 0) + coalesce(f.JOIG_AMT, 0) + coalesce(f.JOUG_AMT, 0) 
      + coalesce(f.ZOTH_AMT, 0) + coalesce(f.JTC2_AMT, 0) + coalesce(f.ROUND_OFF, 0) as totaltaxamount,
      @UI.lineItem       : [{ position: 31 }]        
      @EndUserText.label : 'Exchange Rate' 
      a.AccountingExchangeRate,
      @UI.lineItem       : [{ position: 32 }]        
      @EndUserText.label : 'Sold-to-party'  
      h.SOLDTOCUST,
      @UI.lineItem       : [{ position: 32 }]        
      @EndUserText.label : 'Sold-to-party Name' 
      h.SOLDToName,
//      @UI.lineItem       : [{ position: 33 }]        
//      @EndUserText.label : 'Sold-to-party House Number' 
//@UI.lineItem: [{ hidden: true  }]
//      h.SOLDTOHOUSE,
      @UI.lineItem       : [{ position: 34 }]        
      @EndUserText.label : 'Sold-to-party Address' 
      h.SOLDToadd,
      @UI.lineItem       : [{ position: 35 }]        
      @EndUserText.label : 'Sold-to-party City' 
      h.SOLDTOCITY,
      @UI.lineItem       : [{ position: 36 }]        
      @EndUserText.label : 'Sold-to-party District'
      h.SOLDTODISTRICT,
      @UI.lineItem       : [{ position: 37 }]
      @EndUserText.label : 'Sold-to-party Postal Code' 
      h.SOLDTOPOSTAL, 
      @UI.lineItem       : [{ position: 38 }]        
      @EndUserText.label : 'sold-to-party Region' 
      h.SOLDTOREGNAME,
      @UI.lineItem       : [{ position: 39 }]        
      @EndUserText.label : 'Sold-to-party Country' 
      h.Country as soldtocoun,
      @UI.lineItem       : [{ position: 40 }]        
      @EndUserText.label : 'Sold-to-party Email' 
      h.soldtoemail,
      @UI.lineItem       : [{ position: 41 }]        
      @EndUserText.label : 'Sold-to-party GSTIN No' 
      h.SOLDTOTAXNUM,
      @UI.lineItem       : [{ position: 42 }]        
      @EndUserText.label : 'Bill-to-party'  
      d.Customer as BillTo,
      @UI.lineItem       : [{ position: 42 }]        
      @EndUserText.label : 'Bill-to-party Name'  
      d.BillToName,
//      @UI.lineItem       : [{ position: 43 }]        
//      @EndUserText.label : 'Bill-to-party House'
@UI.lineItem: [{ hidden: true }]  
      d.HouseNumber as billtohouse,
      @UI.lineItem       : [{ position: 44 }]        
      @EndUserText.label : 'Bill-to-party Adress'  
      d.billToadd,
      @UI.lineItem       : [{ position: 45 }]        
      @EndUserText.label : 'Bill-to-party City'
      d.CityName                                     as billtocity,
      @UI.lineItem       : [{ position: 46 }]        
      @EndUserText.label : 'Bill-to-party District'
      d.DistrictName as billtoDistrict,
      @UI.lineItem       : [{ position: 47 }]        
      @EndUserText.label : 'Bill-to-party Postal Code'
      d.PostalCode                                   as billto_pincode,
      @UI.lineItem       : [{ position: 48 }]        
      @EndUserText.label : 'Bill-to-party Region'
      d.Region as billtoregion,
      @UI.lineItem       : [{ position: 48 }]        
      @EndUserText.label : 'Bill-to-party Region Name'
      d.RegionName as billtoregionname,
      @UI.lineItem       : [{ position: 49 }]        
      @EndUserText.label : 'Bill-to-party District'
      d.Country as billtocountry,
      @UI.lineItem       : [{ position: 50 }]        
      @EndUserText.label : 'Bill-to-party GSTIN No.'
      d.TaxNumber3                                   as billtogstin,

      @UI.lineItem       : [{ position: 51 }]        
      @EndUserText.label : 'Payer'
      g.PAYERCUST as PAYER,

      @UI.lineItem       : [{ position: 51 }]        
      @EndUserText.label : 'Payer Name'
      g.PAYERToName,
//      @UI.lineItem       : [{ position: 52 }]        
//      @EndUserText.label : 'Payer House'
//      g.PAYERHOUSE,
      @UI.lineItem       : [{ position: 53 }]        
      @EndUserText.label : 'Payer Address'
      g.PAYERadd,
      @UI.lineItem       : [{ position: 54 }]        
      @EndUserText.label : 'Payer City'
      g.PAYERCITY,
      @UI.lineItem       : [{ position: 55 }]        
      @EndUserText.label : 'Payer District'
      g.PAYERDISTRICT,
      @UI.lineItem       : [{ position: 56 }]        
      @EndUserText.label : 'Payer Postal Code'
      g.PAYERPOSTAL,
      @UI.lineItem       : [{ position: 57 }]        
      @EndUserText.label : 'Payer Region'
      g.PAYERRegion,
      @UI.lineItem       : [{ position: 57 }]        
      @EndUserText.label : 'Payer Region Name'
      g.PAYERRegionNAME,
      @UI.lineItem       : [{ position: 58 }]        
      @EndUserText.label : 'Payer Country'      
      g.PAYERcountry,
      @UI.lineItem       : [{ position: 59 }]        
      @EndUserText.label : 'Payer GSTIN No'      
      g.PAYERTAX,
      @UI.lineItem       : [{ position: 60 }]        
      @EndUserText.label : 'Ship-to-party'   
      e.S_Customer as ShipToParty,
      @UI.lineItem       : [{ position: 60 }]        
      @EndUserText.label : 'Ship-to-party Name'   
      e.S_ShipToParty as ShipToPartyNAME,
//      @UI.lineItem       : [{ position: 61 }]        
//      @EndUserText.label : 'Ship-to-party House Number'   
//      e.HouseNumber as ShipToPartyhouse,
      @UI.lineItem       : [{ position: 62 }]        
      @EndUserText.label : 'Ship-to-party Address'   
      e.S_ShipToadd,
      @UI.lineItem       : [{ position: 63 }]        
      @EndUserText.label : 'Ship-to-party City'   
      e.S_CityName as SHIPTOCITY,
      @UI.lineItem       : [{ position: 64 }]        
      @EndUserText.label : 'Ship-to-party District'   
      e.DistrictName as SHIPTOdistrict,
      @UI.lineItem       : [{ position: 65 }]        
      @EndUserText.label : 'Ship-to-party Postal Code'   
      e.S_PostalCode as SHIPTOPOSTAL,
      @UI.lineItem       : [{ position: 66 }]        
      @EndUserText.label : 'Ship-to-party Region'   
      e.S_Region as SHIPTOREGION,
      @UI.lineItem       : [{ position: 66 }]        
      @EndUserText.label : 'Ship-to-party Region Name'   
      e.S_RegionName as SHIPTOREGIONNAME,
      @UI.lineItem       : [{ position: 67 }]        
      @EndUserText.label : 'Ship-to-party Country'   
      e.Country as SHIPTOcountry, 
      @UI.lineItem       : [{ position: 68 }]        
      @EndUserText.label : 'Ship-to-party GSTIN No'   
      e.TaxNumber3 as SHIPTOGSTIN,
      @UI.lineItem       : [{ position: 69 }]        
      @EndUserText.label : 'IRN No.'   
      irndetals.irn                                  as irn,
      @UI.lineItem       : [{ position: 70 }]        
      @EndUserText.label : 'IRN Status'
      case
      when a.BillingDocumentIsCancelled = 'X'
      then 'CANCEL'
      else
      irndetals.irn_status                  end  as irnstatus,
      @UI.lineItem       : [{ position: 71 }]        
      @EndUserText.label : 'Acknowledgement No.'   
      irndetals.ack_no                               as ackno,
      @UI.lineItem       : [{ position: 72 }]        
      @EndUserText.label : 'Acknowledgement Date'   
      irndetals.ack_date                             as ackdate,
      @UI.lineItem       : [{ position: 73 }]        
      @EndUserText.label : 'Eway Bill No.'   
      ewaybill.Ebillno,
      @UI.lineItem       : [{ position: 74 }]        
      @EndUserText.label : 'Eway Bill Date'   
      ewaybill.EgenDat,
      @UI.lineItem       : [{ position: 75 }]        
      @EndUserText.label : 'Eway Bill Status' 
      ewaybill.Status,
      @UI.lineItem       : [{ position: 76 }]        
      @EndUserText.label : 'Eway Bill  Distance'   
      ewaybill.Distance,

      @UI.lineItem       : [{ position: 77 }]        
      @EndUserText.label : 'Eway Bill Todate'   
     ewaybill.Vdtodate,

      @UI.lineItem       : [{ position: 78 }]        
      @EndUserText.label : 'Plant Postalcode'       
      p.POST                                         as plant_postalcode,
      @UI.lineItem       : [{ position: 79 }]        
      @EndUserText.label : 'Transporter'       
      t.Transportername,
      @UI.lineItem       : [{ position: 80 }]        
      @EndUserText.label : 'Transporter ID'       
      t.TaxNumber3    as transporterid,
      @UI.lineItem       : [{ position: 81 }]        
      @EndUserText.label : 'Bill Category'       
      a.BillingDocumentCategory,
      @UI.lineItem       : [{ position: 82 }]        
      @EndUserText.label : 'Bill Category Name'       
      J.BillingDocumentCategoryName,
      @UI.lineItem       : [{ position: 84 }]        
      @EndUserText.label : 'Bill Cancelled'      
      a.BillingDocumentIsCancelled,
      @UI.lineItem       : [{ position: 85 }]        
      @EndUserText.label : 'Distribution Channel'      
      b.DistributionChannel,
//      @UI.lineItem       : [{ position: 86 }]        
//      @EndUserText.label : 'Freight AMount'      
//      f.spe_amt as FREIGHT_AMOUNT   ,
      k.ProductType   ,
      f.NEWTAXAMOUNTJP,
      a.Division

}

where
      ( 
//       a.BillingDocumentIsCancelled <> 'X' or ( a.BillingDocumentIsCancelled = '' and irndetals.irn_status = 'CANCEL' )
//  and
   a.BillingDocumentType        <> 'S1'
  and a.BillingDocumentType        <> 'S2'
  and a.BillingDocumentType        <> 'S3'
  and a.SDDocumentCategory         <> 'N'
  and b.SalesDocumentItemCategory  <> 'TAP'
  and a.YY1_PGI_STATUS_BDH <> '02' )
group by
    a.BillingDocument,
    b.BillingDocumentItem,
    a.BillingDocumentDate,
    a.SalesOrganization,
    a.SDDocumentCategory,
    a.CompanyCode,
    a.CustomerPriceGroup,
    rg.Country,
    f.JOCG_RATE,
    f.JOIG_RATE,
    f.JOSG_RATE,
    b.Plant,
    a.BillingDocumentType,
    b.BillingQuantityUnit,
    b.Material,
    k.ProductType,
    b.BillingQuantity,
    b.TransactionCurrency,
    marc.ConsumptionTaxCtrlCode,
    f.ZASS_AMT,
    f.ZDIS_AMT,
//    f.spe_amt,
    f.JOCG_AMT,
    f.JOSG_AMT,
    f.JOIG_AMT,
    f.JOUG_RATE,
    f.JOUG_AMT,
    f.JTC2_RATE,
    f.JTC2_AMT,
    f.ZOTH_AMT,
    f.ROUND_OFF,
    a.TotalNetAmount,
    a.AccountingExchangeRate,
    h.SOLDTOCUST,
    h.SOLDToName,
    h.SOLDToadd,
    h.SOLDTOCITY,
    h.SOLDTODISTRICT,
    h.SOLDTOPOSTAL,
    h.SOLDTOREGNAME,
    h.Country,
    h.soldtoemail,
    h.SOLDTOTAXNUM,
    d.Customer,
    d.BillToName,
    d.HouseNumber,
    d.billToadd,
    d.CityName,
    d.DistrictName,
    d.PostalCode,
    d.Region,
    d.RegionName,
    d.Country,
    d.TaxNumber3,
    g.PAYERCUST,
    g.PAYERToName,
    g.PAYERadd,
    g.PAYERCITY,
    g.PAYERDISTRICT,
    g.PAYERPOSTAL,
    g.PAYERRegion,
    g.PAYERRegionNAME,
    g.PAYERcountry,
    g.PAYERTAX,
    e.S_Customer,
    e.S_ShipToParty,
    e.S_ShipToadd,
    e.S_CityName,
    e.DistrictName,
    e.S_PostalCode,
    e.S_Region,
    e.S_RegionName,
    e.Country,
    e.TaxNumber3,
    irndetals.irn,
    irndetals.irn_status,
    irndetals.ack_no,
    irndetals.ack_date,
    ewaybill.Ebillno,
    ewaybill.EgenDat,
    ewaybill.Status,
    ewaybill.Distance,
    ewaybill.Vdtodate,
    p.POST,
    t.Transportername,
    t.TaxNumber3,
    a.BillingDocumentCategory,
    J.BillingDocumentCategoryName,
    a.BillingDocumentIsCancelled,
    b.DistributionChannel,
    l.customermaterialdec,
    b.BillingDocumentItemText,
    f.unitprice,
    f.spe_amt,
    unit.irn_unit,
    f.NEWTAXAMOUNTJP,
    a.Division,
    d.FreeDefinedAttribute01


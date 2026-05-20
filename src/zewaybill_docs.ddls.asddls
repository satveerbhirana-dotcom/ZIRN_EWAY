@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Documents'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAYBILL_DOCS as select from I_BillingDocumentBasic as a
inner join I_BillingDocumentItem as b on ( b.BillingDocument = a.BillingDocument )
inner join I_Plant as b1 on ( b.Plant = b1.Plant )
left outer join I_Plant as b2 on ( b2.Plant = b1.BusinessPlace )
left outer join ZADDRESS_2 as B3 on ( B3.AddressID = b2.AddressID )
left outer join zeinv_distch_shp as b4 on ( b2.Plant = b4.businessplace )
left outer join I_DeliveryDocumentItem as c on ( c.DeliveryDocument = b.ReferenceSDDocument and c.DeliveryDocumentItem = b.ReferenceSDDocumentItem )
left outer join I_DeliveryDocument as d on ( d.DeliveryDocument = c.DeliveryDocument )
left outer join ZBILLING_EXCHANGE as  h on ( h.BillingDocument = a.BillingDocument )
left outer join I_Customer as I on (  I.Customer = b.BillToParty )
{
   key $session.client as Clnt,
    key a.BillingDocument,
    key b.BillingDocumentItem,
    key a.SalesOrganization,
    key a.BillingDocumentType,
    key a.Division,
    key a.CompanyCode,
    a.SoldToParty,
    b.Plant ,
    a.BillingDocumentDate,
    concat(substring(a.BillingDocumentDate, 7, 2),concat('/',concat( substring(a.BillingDocumentDate, 5, 2), concat('/',substring(a.BillingDocumentDate, 1, 4) )))) as DocumentDate,
   d.YY1_TRUCK_NO_DLH,
   d.DeliveryDocumentType,
   d.ShippingPoint ,
   a.YY1_PGI_STATUS_BDH,
   d.YY1_shipping_poin_DLH,
   b.CustomerPriceGroup,
   b1.BusinessPlace,
   b2.AddressID,
   B3.PostalCode,
   d.YY1_LR_NO_DLH,
   b4.pincode,
   d.YY1_LR_DATE_DLH,
   case 
   when a.SalesOrganization = '1001' or a.SalesOrganization = '2001' or a.SalesOrganization = '3001'
   then
   a.AccountingExchangeRate  
   else h.AccountingExchangeRate end as  AccountingExchangeRate  ,
   I.FreeDefinedAttribute01   
}
where
      ( a.BillingDocumentIsCancelled <> 'X'
  and a.BillingDocumentType        <> 'S1'
  and a.BillingDocumentType        <> 'S2'
  and a.BillingDocumentType        <> 'S3'
  and a.SDDocumentCategory         <> 'N'
  and b.SalesDocumentItemCategory  <> 'TAP' )
group by
    a.BillingDocument,
    b.BillingDocumentItem,
    a.SalesOrganization,
    a.SoldToParty,
    a.BillingDocumentDate,
    b.Plant,
    d.YY1_TRUCK_NO_DLH,
    a.BillingDocumentType,
    d.DeliveryDocumentType,
    d.ShippingPoint,
    a.YY1_PGI_STATUS_BDH,
    d.YY1_shipping_poin_DLH,
    a.Division,
    a.CompanyCode,
    b.CustomerPriceGroup,
    b1.BusinessPlace,
    b2.AddressID,
    B3.PostalCode,
    d.YY1_LR_NO_DLH,
    b4.pincode,
    d.YY1_LR_DATE_DLH,
    a.AccountingExchangeRate,
    h.AccountingExchangeRate,
    I.FreeDefinedAttribute01
    
    
    

  

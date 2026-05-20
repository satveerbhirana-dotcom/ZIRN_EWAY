@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Disptch details of Supplier'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZEWAY_DISP_SUPPLIER as select from I_BillingDocument as a 
inner join I_BillingDocumentPartner as b on ( b.BillingDocument = a.BillingDocument and b.PartnerFunction = 'Z9' and b.Supplier is not initial )
inner join I_BusinessPartner as c on ( c.BusinessPartner = b.Supplier ) 
left outer join ZBP_ADDRESS as d on (d.BusinessPartner = c.BusinessPartner ) 
{
   key a.BillingDocument,
    key b.Supplier as BusinessPlace,
        d.StreetName as YY1_shipping_poin_DLH,
        c.BusinessPartnerFullName as Dispatchname,
        d.StreetNamemn as Dispatchaddress,
        d.Region as Dispatch_stcd,
        concat_with_space( d.CityName, d.RegionName , 1 ) as Dispatch_city,
        d.PostalCode as Dispatch_pincode
}

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Disptch details of Customer'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZEWAY_DISP_CUSTOMER as select from I_BillingDocument as a 
inner join I_BillingDocumentPartner as b on ( b.BillingDocument = a.BillingDocument and b.PartnerFunction = 'Z8' and b.Customer is not initial )
inner join I_BusinessPartner as c on ( c.BusinessPartner = b.Customer ) 
left outer join ZBP_ADDRESS as d on (d.BusinessPartner = c.BusinessPartner ) 
{
    key a.BillingDocument,
    key b.Customer as BusinessPlace,
        d.StreetName as YY1_shipping_poin_DLH,
        c.BusinessPartnerFullName as Dispatchname,
        d.StreetNamemn as Dispatchaddress,
        d.Region as Dispatch_stcd,
        concat_with_space( d.CityName, d.RegionName , 1 ) as Dispatch_city,
        d.PostalCode as Dispatch_pincode
}

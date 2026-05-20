@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dispacth Details CB'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDISPATCH_DETAILS_cb as select from I_BillingDocumentItem as a
inner join I_Plant as b on ( b.Plant = a.Plant )
left outer join zeinv_distch_shp as e on ( e.businessplace  = b.BusinessPlace )
{
key a.BillingDocument ,
    key b.BusinessPlace as BusinessPlace,
        b.BusinessPlace as YY1_shipping_poin_DLH,
         e.name as Dispatchname,
        e.address as Dispatchaddress,
        e.statecode as Dispatch_stcd,
        e.city as Dispatch_city,
        e.pincode as Dispatch_pincode
        
        
}
where a.BillingDocumentType = 'G2' or a.BillingDocumentType = 'L2'

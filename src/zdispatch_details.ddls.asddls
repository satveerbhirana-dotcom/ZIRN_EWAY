@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dispatch Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDISPATCH_DETAILS as select from I_BillingDocumentItem as a
inner join I_Plant as b on ( b.Plant = a.Plant )
inner join I_DeliveryDocumentItem as c on ( c.DeliveryDocument = a.ReferenceSDDocument and c.DeliveryDocumentItem = a.ReferenceSDDocumentItem )
inner join I_DeliveryDocument as d on ( d.DeliveryDocument = c.DeliveryDocument )
left outer join zeinv_distch_shp as e on ( e.businessplace = d.YY1_shipping_poin_DLH )
{
    key a.BillingDocument ,
    key b.BusinessPlace,
        d.YY1_shipping_poin_DLH,
        e.name as Dispatchname,
        e.address as Dispatchaddress,
        e.statecode as Dispatch_stcd,
        e.city as Dispatch_city,
        e.pincode as Dispatch_pincode
}
where  a.Division <> '15'
group by
    a.BillingDocument,
    b.BusinessPlace,
    d.YY1_shipping_poin_DLH,
    e.name,
    e.address,
    e.statecode,
    e.city,
    e.pincode
union
select from I_BillingDocumentItem as a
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
where a.Division = '15'    

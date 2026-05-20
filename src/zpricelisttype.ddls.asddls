@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Price List Type'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPRICELISTTYPE as select from I_BillingDocumentBasic as a
inner join I_BillingDocumentItem as b on ( b.BillingDocument = a.BillingDocument )
inner join I_DeliveryDocument as c on ( c.DeliveryDocument = b.ReferenceSDDocument  )
inner join I_Plant as d on ( d.Plant = c.YY1_shipping_poin_DLH )
inner join zdb_plantadd_tmg as e on ( e.plant = c.YY1_shipping_poin_DLH )

{
    key a.BillingDocument ,
    key c.DeliveryDocument,
        c.YY1_shipping_poin_DLH,
        d.BusinessPlace,
        e.postalcode as pincode
         
       
}
where  ( a.PriceListType != '12' or  a.PriceListType <> '08' or a.PriceListType = '18' )

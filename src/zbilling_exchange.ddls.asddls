@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing document Exchange Rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZBILLING_EXCHANGE as select from I_BillingDocument as a
inner join I_BillingDocumentItem as b on ( b.BillingDocument = a.BillingDocument ) 
left outer join I_SalesDocumentItem as  c on ( c.SalesDocument = b.SalesDocument and c.SalesDocumentItem = b.SalesDocumentItem  )
left outer join I_BillingDocumentItem as d on ( d.SalesDocument = c.ReferenceSDDocument and d.SalesDocumentItem = c.ReferenceSDDocumentItem )
left outer join I_BillingDocument as e on ( e.BillingDocument = d.BillingDocument ) 
{
    key a.BillingDocument,
    key b.SalesDocument ,
    key b.SalesDocumentItem,
        c.ReferenceSDDocument,
        d.BillingDocument as ExportBill,
        e.AccountingExchangeRate
        
    
}
where ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
and a.YY1_PGI_STATUS_BDH = '02'
group by
a.BillingDocument,
    b.SalesDocumentItem,
    b.SalesDocument,
    c.ReferenceSDDocument,
    d.BillingDocument,
    e.AccountingExchangeRate

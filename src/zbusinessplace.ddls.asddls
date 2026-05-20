@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Business Place Cds'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZBUSINESSPLACE as select from I_BillingDocumentItem as a
inner join I_Plant as b on ( b.Plant = a.Plant ) 
association[0..1] to zeinv_busplace as c on ( $projection.BusinessPlace = c.businessplace  )
{
    key a.BillingDocument,
    key a.CompanyCode ,
     b.BusinessPlace,
    c.legalname,
    c.tradename 
}
group by
a.CompanyCode,
b.BusinessPlace,
a.BillingDocument,
c.legalname,
c.tradename

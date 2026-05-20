@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Export Conditions Amount for Eway Billl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Zexp_Conewaybil as select from I_BillingDocumentItem as a
inner join I_SalesDocumentItem as b on ( b.SalesDocument = a.SalesDocument and b.SalesDocumentItem = a.SalesDocumentItem )
inner join I_SalesDocument as b1 on ( b1.SalesDocument = b.ReferenceSDDocument )
inner join ZSALES_PRICINGMN as c on ( c.SalesDocument = b.ReferenceSDDocument and c.SalesDocumentItem = b.ReferenceSDDocumentItem )
{
    key a.BillingDocument,
    key a.BillingDocumentItem,
    key b.SalesDocument,
    key b.ReferenceSDDocument,
    case
    when c.ConditionType = 'JOIG'
    then cast(c.ConditionRateValue as abap.dec( 25, 2 )) 
     else 
    coalesce( cast(c.ConditionRateValue as abap.dec( 25, 2 )), 0 ) * coalesce( b1.PriceDetnExchangeRate, 0 )  end  as ConditionRateValue ,
    c.ConditionQuantity,
    c.ConditionType,
    b1.PriceDetnExchangeRate,
    b1.TransactionCurrency as ConditionCurrency
}
group by
a.BillingDocument,
b.SalesDocument,
    b.ReferenceSDDocument,
    c.ConditionRateValue,
    c.ConditionQuantity,
    a.BillingDocumentItem,
    c.ConditionType,
    b1.PriceDetnExchangeRate,
    b1.TransactionCurrency

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Pricing Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAY_PRCGHED
with parameters 
p_cndtype : kscha
 as select from ZEWAYSUMCONITEMS( p_cndtype: $parameters.p_cndtype ) as a
{
   key $session.client as clnt,
    key a.BillingDocument,
     sum(a.ConditionRateValue) as ConditionRateValue ,
     sum( a.ConditionAmount ) as ConditionAmount,
     sum( a.ConditionRateRatio ) as ConditionRateRatio
}
group by
    a.BillingDocument


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Condition Rates In Items'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAY_BILLCOND_ITEMS
with parameters 
p_cndtype : kscha
 as select from I_BillingDocumentItemPrcgElmnt  as a
{
  key a.BillingDocument,
  key a.BillingDocumentItem,
  key a.PricingProcedureStep,
  key a.PricingProcedureCounter,
  key a.ConditionType,
     sum(cast(a.ConditionRateRatio as abap.dec( 7,2))) as ConditionRateRatio ,
     sum(cast(a.ConditionRateValue as abap.dec( 24,2))) as  ConditionRateValue,
     sum(cast(a.ConditionAmount as abap.dec( 15, 2 ))) as ConditionAmount
}
where a.ConditionType = $parameters.p_cndtype  and a.ConditionInactiveReason != 'X'
group by
    a.BillingDocument,
    a.BillingDocumentItem,
    a.PricingProcedureStep,
    a.PricingProcedureCounter,
    a.ConditionType


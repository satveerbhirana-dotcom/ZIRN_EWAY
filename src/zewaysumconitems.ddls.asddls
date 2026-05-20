@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Condition Items Sum'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAYSUMCONITEMS
with parameters 
p_cndtype : kscha
 as select from ZEWAY_BILLCOND_ITEMS( p_cndtype:$parameters.p_cndtype ) as a
{
   key $session.client as clnt,
    key a.BillingDocument,
    key a.BillingDocumentItem,
        sum(a.ConditionRateValue) as ConditionRateValue,
        sum(a.ConditionAmount) as ConditionAmount ,
        sum(a.ConditionRateRatio) as ConditionRateRatio
        
}
group by
    a.BillingDocument,
    a.BillingDocumentItem


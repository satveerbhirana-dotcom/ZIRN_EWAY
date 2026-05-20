@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Profit Center F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPROFITCENTER_F4 as select from I_ProfitCenterText as a
{
    key a.ProfitCenter,
        a.ProfitCenterName
}
where a.Language = $session.system_language 
   group by
   a.ProfitCenter,
    a.ProfitCenterName

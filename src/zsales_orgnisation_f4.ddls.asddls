@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSALES_ORGNISATION_F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSALES_ORGNISATION_F4 as select from   I_SalesOrganization as A
left outer join I_SalesOrganizationText as B on (B.SalesOrganization = A.SalesOrganization)
{
    key A.SalesOrganization,
    key B.SalesOrganizationName
}
where B.Language = 'E'

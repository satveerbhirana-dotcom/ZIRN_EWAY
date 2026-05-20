@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Except Billing documents'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zexcept_bills as select from I_BillingDocument as a
{
    key a.BillingDocument,
    a.YY1_PGI_STATUS_BDH
}
where ( a.BillingDocumentType = 'F2' or a.YY1_PGI_STATUS_BDH = '02' )

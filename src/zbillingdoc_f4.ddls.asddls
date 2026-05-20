@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Document F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZBILLINGDOC_F4 as select from I_BillingDocument as a
{
    key a.BillingDocument
}
 where
 a.BillingDocumentIsCancelled = ''
 and a.BillingDocumentType <> 'S1'
 and a.BillingDocumentType <> 'S2'
 and a.BillingDocumentType <> 'S3'
// and a.BillingDocumentType <> 'JSN'
// and a.BillingDocumentType <> 'JSP'
 

 group by
 a.BillingDocument 

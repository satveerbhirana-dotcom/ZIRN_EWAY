@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Document Header Eway data'
@Metadata.ignorePropagatedAnnotations: true
define view entity zbil_docheadeway as select from I_BillingDocument as a
{
    key a.BillingDocument
}

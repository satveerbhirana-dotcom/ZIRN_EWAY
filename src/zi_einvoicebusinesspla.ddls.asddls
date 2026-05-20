@EndUserText.label: 'EInvoice Business Place TMG'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_EinvoiceBusinessPla
  as select from ZEINV_BUSPLACE
  association to parent ZI_EinvoiceBusinessPla_S as _EinvoiceBusinessAll on $projection.SingletonID = _EinvoiceBusinessAll.SingletonID
{
  key BUSINESSPLACE as Businessplace,
  BUSINESSPLACEDES as Businessplacedes,
  LEGALNAME as Legalname,
  TRADENAME as Tradename,
  @Consumption.hidden: true
  1 as SingletonID,
  _EinvoiceBusinessAll
}

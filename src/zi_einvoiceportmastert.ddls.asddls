@EndUserText.label: 'E-Invoice Port Master Table'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_EInvoicePortMasterT
  as select from ZEINV_REGION
  association to parent ZI_EInvoicePortMasterT_S as _EInvoicePortMastAll on $projection.SingletonID = _EInvoicePortMastAll.SingletonID
{
  key PORTCODE as Portcode,
  PRTNM as Prtnm,
  COUNTRY as Country,
  PORTPIN as Portpin,
  PORTCITY as Portcity,
  PORTSTATE as Portstate,
  @Consumption.hidden: true
  1 as SingletonID,
  _EInvoicePortMastAll
}

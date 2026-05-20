@EndUserText.label: 'Einvoice Dispatch Shipping Point TMG-SD'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_EinvoiceDispatchShi
  as select from ZEINV_DISTCH_SHP
  association to parent ZI_EinvoiceDispatchShi_S as _EinvoiceDispatchAll on $projection.SingletonID = _EinvoiceDispatchAll.SingletonID
{
  key BUSINESSPLACE as Businessplace,
  NAME as Name,
  ADDRESS as Address,
  CITY as City,
  PINCODE as Pincode,
  STATECODE as Statecode,
  GSTIN as Gstin,
  @Consumption.hidden: true
  1 as SingletonID,
  _EinvoiceDispatchAll
}

@EndUserText.label: 'IRN Condition Table'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_IrnConditionTable
  as select from zsd_condtype_tab
  association to parent ZI_IrnConditionTable_S as _IrnConditionTablAll on $projection.SingletonID = _IrnConditionTablAll.SingletonID
{
  @EndUserText.label : 'Serial No.'
  key sr as Sr,
  key proce as Proce,
  unit_price as UnitPrice,
  discount as Discount,
  net_value as NetValue,
  igst as Igst,
  cgst as Cgst,
  sgst as Sgst,
  ugst as Ugst,
  tcs as Tcs,
  other as Other,
  rounding_off as RoundingOff,
  @Consumption.hidden: true
  1 as SingletonID,
  _IrnConditionTablAll
}

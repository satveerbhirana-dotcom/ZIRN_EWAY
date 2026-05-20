@EndUserText.label: 'GST ID and Password TMG'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_GstIdAndPasswordTmg
  as select from zirn_gst_id_pass
  association to parent ZI_GstIdAndPasswordTmg_S as _GstIdAndPasswordAll on $projection.SingletonID = _GstIdAndPasswordAll.SingletonID
{
  key companycode as CompanyCode,
  key plant as Plant,
  gstno as Gstno,
  id as Id,
  password as Password,
  token as Token,
  logicalsystem as LogicalSystem,
  pincode as PinCode,
  statecode as StateCode,
  location as location,
  @Consumption.hidden: true
  1 as SingletonID,
  _GstIdAndPasswordAll
}

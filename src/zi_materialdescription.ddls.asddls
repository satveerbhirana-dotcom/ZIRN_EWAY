@EndUserText.label: 'Material Description TMG'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_MaterialDescription
  as select from zmat_destmg 
  association to parent ZI_MaterialDescription_S as _MaterialDescriptAll on $projection.SingletonID = _MaterialDescriptAll.SingletonID
{
  key material as Material,
     matdes as Matdes,
     materialtype as Materialtype,
     customermaterialdec as Customermaterialdec,
  @Consumption.hidden: true
  1 as SingletonID,
  _MaterialDescriptAll
}

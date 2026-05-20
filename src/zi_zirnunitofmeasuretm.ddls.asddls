@EndUserText.label: 'ZIRN Unit of Measure TMG'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_ZirnUnitOfMeasureTm
  as select from ZUNIT_MEASURETMG
  association to parent ZI_ZirnUnitOfMeasureTm_S as _ZirnUnitOfMeasurAll on $projection.SingletonID = _ZirnUnitOfMeasurAll.SingletonID
{
  key UNIT as Unit,
  IRN_UNIT as IrnUnit,
  @Consumption.hidden: true
  1 as SingletonID,
  _ZirnUnitOfMeasurAll
}

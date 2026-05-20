@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Validate Tmg For IRN and EInvoice'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVALIDATE_TMGIRN
with parameters
p_bil : vbeln
 as select from I_BillingDocument as a
association [0..*] to I_BillingDocumentItem  as _Item   on (  $projection.BillingDocument = _Item.BillingDocument )
association[1..1] to I_Product as _product on ( $projection.material = _product.Product )
association[0..1] to ZBUSINESSPLACE as _busplace on ( $projection.BillingDocument = _busplace.BillingDocument and $projection.CompanyCode = _busplace.CompanyCode )
association[0..1] to zunit_measuretmg as _unit on ( $projection.baseunit = _unit.unit )
association[0..1] to zmat_destmg as _matdes on ( $projection.material = _matdes.material   )
{
  key a.CompanyCode,
  key a.BillingDocument,
  key a.BillingDocumentType ,
  key a.AccountingTransferStatus ,
  key _Item.Plant,
  key _Item.Material,
  _busplace.legalname ,
  _busplace.tradename,
   _Item.BaseUnit,
   _unit,
   _product,
   _matdes,
   a.YY1_PGI_STATUS_BDH,
   a.Division
   
}
where a.BillingDocument = $parameters.p_bil
group by
a.CompanyCode,
    a.BillingDocument,
    a.BillingDocumentType,
    _Item.Plant,
    _Item.Material,
    _busplace.legalname,
    _busplace.tradename,
    _Item.BaseUnit,
    a.AccountingTransferStatus,
    a.YY1_PGI_STATUS_BDH,
    a.Division

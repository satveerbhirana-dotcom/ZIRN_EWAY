@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Validate IRN Cds'
@Metadata.ignorePropagatedAnnotations: true
define view entity zvalidate_irn
with parameters
p_bil : vbeln
 as select from ZVALIDATE_TMGIRN( p_bil: $parameters.p_bil  ) as a
{
    key CompanyCode,
    key BillingDocument,
    key BillingDocumentType ,
    key AccountingTransferStatus,
    key Plant,
    key Material,
    legalname,
    tradename,
    BaseUnit,
    _matdes.customermaterialdec,
    _product.ProductType,
    _unit.irn_unit,
    a.YY1_PGI_STATUS_BDH,
    a.Division
}
group by
    CompanyCode,
    BillingDocument,
    AccountingTransferStatus,
    Plant,
    Material,
    legalname,
    tradename,
    BaseUnit,
    _matdes.customermaterialdec,
    _product.ProductType,
    _unit.irn_unit,
    a.YY1_PGI_STATUS_BDH,
    a.Division,
    BillingDocumentType


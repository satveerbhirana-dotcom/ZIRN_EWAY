@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Accounting Document F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFIDOCUMENT_F4 as select from I_OperationalAcctgDocItem as a
{
  key  a.AccountingDocument ,
       a.CompanyCode ,
       a.FiscalYear 
       
} where
   ( a.AccountingDocumentType = 'DG' or a.AccountingDocumentType = 'DR' or a.AccountingDocumentType = 'DD' )
   and a.AccountingDocumentItemType = 'T'
  group by
      a.AccountingDocument  ,
       a.CompanyCode ,
       a.FiscalYear 

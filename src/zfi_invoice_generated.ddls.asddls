@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZFI_INVOICE_GENERATED'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZFI_INVOICE_GENERATED as select from  I_OperationalAcctgDocItem as A
    left outer join I_OperationalAcctgDocItem as igst on  igst.AccountingDocument           = A.AccountingDocument
                                                      and igst.TaxItemAcctgDocItemRef       = A.TaxItemAcctgDocItemRef
                                                      and igst.FiscalYear                   = A.FiscalYear
                                                      and igst.CompanyCode                  = A.CompanyCode
                                                      and igst.GLAccount = '0000131653'   // GSTR2


    left outer join I_OperationalAcctgDocItem as Csgsat on  Csgsat.AccountingDocument           = A.AccountingDocument
                                                        and Csgsat.TaxItemAcctgDocItemRef       = A.TaxItemAcctgDocItemRef
                                                        and Csgsat.FiscalYear                   = A.FiscalYear
                                                        and Csgsat.CompanyCode                  = A.CompanyCode
                                                        and Csgsat.GLAccount = '0000131651'    // GSTR2
    
    left outer join I_OperationalAcctgDocItem as sgsat on  sgsat.AccountingDocument           = A.AccountingDocument
                                                        and sgsat.TaxItemAcctgDocItemRef       = A.TaxItemAcctgDocItemRef
                                                        and sgsat.FiscalYear                   = A.FiscalYear
                                                        and sgsat.CompanyCode                  = A.CompanyCode
                                                        and sgsat.GLAccount = '0000131652'    // GSTR2
                                                        


    left outer join I_OperationalAcctgDocItem as PROF on  PROF.AccountingDocument           = A.AccountingDocument
                                                      and PROF.TaxItemAcctgDocItemRef       = A.TaxItemAcctgDocItemRef
                                                      and PROF.FiscalYear                   = A.FiscalYear
                                                      and PROF.CompanyCode                  = A.CompanyCode
                                                      and PROF.ProfitLossAccountType = 'X' 


    left outer join I_OperationalAcctgDocItem as E on  E.AccountingDocument = A.AccountingDocument
                                                   and E.FiscalYear         = A.FiscalYear
                                                   and E.CompanyCode        = A.CompanyCode
                                                   and E.FinancialAccountType = 'D'

    inner join      I_Customer                as F on F.Customer = E.Customer

    left outer join ZIRN_CDS                  as G on  G.Docno       = A.AccountingDocument
                                                   and G.Bukrs       = A.CompanyCode
                                                   and G.DocYear     = A.FiscalYear

    left outer join I_JournalEntry            as h on  h.AccountingDocument = A.AccountingDocument
                                                   and h.FiscalYear         = A.FiscalYear
                                                   and h.CompanyCode        = A.CompanyCode  
{
  key A.AccountingDocument,
      A.FiscalYear,
      A.CompanyCode,
//      '1111111111' as ProfitCenter ,
      PROF.ProfitCenter ,
      A.AccountingDocumentItem,
      A.AccountingDocumentItemType,
      A.AccountingDocumentItemRef,
      A.AccountingDocumentType,
      A.TaxItemAcctgDocItemRef,
      A.TransactionCurrency,
      A.IN_HSNOrSACCode             as HSNCODE,
      A.PostingDate,
      G.AckNo,
      G.AckDate,
      G.SignedQrcode,
      G.Irn,
      G.IrnStatus,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      A.AmountInCompanyCodeCurrency as BASEAMT,
//      B.TaxItemAcctgDocItemRef      as BITEM,
//      B.TransactionTypeDetermination,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      igst.AmountInCompanyCodeCurrency as IGST,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Csgsat.AmountInCompanyCodeCurrency as CGST,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Csgsat.AmountInCompanyCodeCurrency as SGST,
      F.Customer,
      F.CustomerName,
      F.TaxNumber3                  ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      E.AmountInCompanyCodeCurrency as TOTAL_AMT,
      h.DocumentReferenceID  

}
where  ( h.AccountingDocumentType = 'DG' or h.AccountingDocumentType = 'DR' or h.AccountingDocumentType = 'DD' ) 
  and A.AccountingDocumentItemType <> 'T'
  and A.ProfitCenter is not initial
  and A.IN_HSNOrSACCode is not initial
  and ( igst.AmountInCompanyCodeCurrency is not null or Csgsat.AmountInCompanyCodeCurrency is not null ) 
    and A.TaxItemAcctgDocItemRef     is not initial
    and G.Irn is not null

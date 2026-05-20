@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales IRN Condition Exchange Rates'
@Metadata.ignorePropagatedAnnotations: true
define view entity zsd_exch_rt
  as select from YSD_CONDITON_RATES_CDS as a
    inner join   I_BillingDocument      as b on(
      b.BillingDocument = a.BillingDocument
    )
{
  key a.BillingDocument,
  key a.BillingDocumentItem,
      cast(coalesce( a.ZASS_AMT, 0 ) * coalesce( b.AccountingExchangeRate, 0 )  as abap.dec( 25, 2 ))     as ZASS_AMT,
      cast(coalesce( a.ZASS_RATE, 0 ) * coalesce(b.AccountingExchangeRate, 0 )  as abap.dec( 25, 2 ))     as ZASS_RATE,
      cast(coalesce( a.ZDIS_AMT, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))       as ZDIS_AMT,
      cast(coalesce( a.NEWTAXAMOUNTJP, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 )) as NEWTAXAMOUNTJP,
      cast(coalesce( a.ZOTH_AMT, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))       as ZOTH_AMT,
      cast(coalesce(a.JOCG_RATE , 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as JOCG_RATE,
      cast(coalesce(a.JOCG_AMT , 0 )  * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as JOCG_AMT,
      cast(coalesce(a.JOSG_RATE , 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as JOSG_RATE,
      cast(coalesce(a.JOSG_AMT , 0 ) *  coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as JOSG_AMT,
      cast(coalesce(a.JOIG_RATE , 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as JOIG_RATE,
      cast(coalesce(a.JOIG_AMT, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))        as JOIG_AMT,
      cast(coalesce(a.JOUG_RATE,0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))        as JOUG_RATE,
      cast(coalesce(a.JOUG_AMT,0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))         as JOUG_AMT,
      cast(coalesce(a.JTC2_RATE,0) * coalesce(b.AccountingExchangeRate, 0 )  as abap.dec( 25, 2 ))        as JTC2_RATE,
      cast(coalesce(a.JTC2_AMT,0 ) * coalesce(b.AccountingExchangeRate, 0 )  as abap.dec( 25, 2 ))        as JTC2_AMT,
      cast(coalesce(a.ROUND_OFF,0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))        as ROUND_OFF,
      cast(coalesce( a.spe_amt, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))        as spe_amt,
      cast(coalesce( a.unitprice, 0 ) * coalesce(b.AccountingExchangeRate, 0 ) as abap.dec( 25, 2 ))      as unitprice
}
where
  b.TransactionCurrency <> 'INR'
union select from YSD_CONDITON_RATES_CDS as a
  inner join      I_BillingDocument      as b on(
    b.BillingDocument = a.BillingDocument
  )
{
  key a.BillingDocument,
  key a.BillingDocumentItem,
      a.ZASS_AMT,
      a.ZASS_RATE,
      a.ZDIS_AMT,
      a.NEWTAXAMOUNTJP,
      a.ZOTH_AMT,
      a.JOCG_RATE,
      a.JOCG_AMT,
      a.JOSG_RATE,
      a.JOSG_AMT,
      a.JOIG_RATE,
      a.JOIG_AMT,
      a.JOUG_RATE,
      a.JOUG_AMT,
      a.JTC2_RATE,
      a.JTC2_AMT,
      a.ROUND_OFF,
      a.spe_amt,
      a.unitprice
}
where
  b.TransactionCurrency = 'INR'

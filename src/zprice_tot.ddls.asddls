@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Zprice_tot'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Zprice_tot as select from ZBILL_PRICE_COND 
{
  key BillingDocument,
      sum( ZR00_RATE )       as price,
      sum( JOSG_AMT )        as JOSG,
      sum( JOCG_AMT )        as JOCG,
      sum( JOIG_AMT )        as JOIG,
      sum( JTCB_AMT )        as TCS,
      sum( ZROF_AMT )    as Roundoff
//      sum( Taxable_amt ) as Taxable_amt,
//      sum( Grand_Total ) as Grand_Total
}
group by
  BillingDocument 

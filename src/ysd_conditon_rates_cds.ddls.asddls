@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'constion values'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YSD_CONDITON_RATES_CDS as select from  I_BillingDocumentItem as a
left outer join  I_BillingDocumentItemPrcgElmnt as ZASS on ( ZASS.BillingDocument = a.BillingDocument and ZASS.BillingDocumentItem = a.BillingDocumentItem and ZASS.ConditionType =  ( 'ZASS' ) and ZASS.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZDIC on ( ZDIC.BillingDocument = a.BillingDocument and ZDIC.BillingDocumentItem = a.BillingDocumentItem and ZDIC.ConditionType =  ( 'ZDIC' ) and ZDIC.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZDIS on ( ZDIS.BillingDocument = a.BillingDocument and ZDIS.BillingDocumentItem = a.BillingDocumentItem and ZDIS.ConditionType =  ( 'ZDIS' ) and ZDIS.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZJOW on ( ZJOW.BillingDocument = a.BillingDocument and ZJOW.BillingDocumentItem = a.BillingDocumentItem and ZJOW.ConditionType =  ( 'ZJOW' ) and ZJOW.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as JOCG on ( JOCG.BillingDocument = a.BillingDocument and JOCG.BillingDocumentItem = a.BillingDocumentItem and JOCG.ConditionType =  ( 'JOCG' ) and JOCG.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as JOSG on ( JOSG.BillingDocument = a.BillingDocument and JOSG.BillingDocumentItem = a.BillingDocumentItem and JOSG.ConditionType =  ( 'JOSG' ) and JOSG.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as JOIG on ( JOIG.BillingDocument = a.BillingDocument and JOIG.BillingDocumentItem = a.BillingDocumentItem and JOIG.ConditionType =  ( 'JOIG' ) and JOIG.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as JOUG on ( JOUG.BillingDocument = a.BillingDocument and JOUG.BillingDocumentItem = a.BillingDocumentItem and JOUG.ConditionType =  ( 'JOUG' ) and JOUG.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as JTC2 on ( JTC2.BillingDocument = a.BillingDocument and JTC2.BillingDocumentItem = a.BillingDocumentItem and JTC2.ConditionType =  ( 'JTC2' ) and JTC2.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as DRD1 on ( DRD1.BillingDocument = a.BillingDocument and DRD1.BillingDocumentItem = a.BillingDocumentItem and DRD1.ConditionType =  ( 'DRD1' ) and DRD1.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZROY on ( ZROY.BillingDocument = a.BillingDocument and ZROY.BillingDocumentItem = a.BillingDocumentItem and ZROY.ConditionType =  ( 'ZROY' ) and ZROY.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZDMF on ( ZDMF.BillingDocument = a.BillingDocument and ZDMF.BillingDocumentItem = a.BillingDocumentItem and ZDMF.ConditionType =  ( 'ZDMF' ) and ZDMF.ConditionInactiveReason != 'X' )
left outer join  I_BillingDocumentItemPrcgElmnt as ZNME on ( ZNME.BillingDocument = a.BillingDocument and ZNME.BillingDocumentItem = a.BillingDocumentItem and ZNME.ConditionType =  ( 'ZNME' ) and ZNME.ConditionInactiveReason != 'X' )
left outer join I_BillingDocumentItemPrcgElmnt as ZPR1 on ( ZPR1.BillingDocument = a.BillingDocument and ZPR1.BillingDocumentItem = a.BillingDocumentItem and ZPR1.ConditionType = ('ZPR1')  and ZPR1.ConditionInactiveReason != 'X' )
left outer join I_BillingDocumentItemPrcgElmnt  as PCIP on ( PCIP.BillingDocument = a.BillingDocument and PCIP.BillingDocumentItem = a.BillingDocumentItem and PCIP.ConditionType = ('PCIP') and PCIP.ConditionInactiveReason != 'X'  )

{
    key a.BillingDocument ,     
    key a.BillingDocumentItem ,    
    cast(ZASS.ConditionAmount as abap.dec( 25, 2 ) ) as ZASS_AMT,  
    cast(ZASS.ConditionRateValue as abap.dec( 24, 2 ) ) as ZASS_RATE,      
    coalesce(cast(ZDIC.ConditionAmount as abap.dec( 25, 2 ) ), 0)  + coalesce(cast(ZDIS.ConditionAmount as abap.dec( 25, 2 ) ), 0) as ZDIS_AMT,
  coalesce(cast(ZASS.ConditionAmount as abap.dec( 25, 2 ) ), 0)  + coalesce(cast(ZNME.ConditionAmount as abap.dec( 25, 2 ) ), 0) 
  + coalesce(cast(ZDMF.ConditionAmount as abap.dec( 25, 2 ) ), 0) + coalesce(cast(ZROY.ConditionAmount as abap.dec( 25, 2 ) ), 0) as NEWTAXAMOUNTJP,     
    cast(ZJOW.ConditionAmount as abap.dec( 25, 2 ) ) as ZOTH_AMT,  
    cast(JOCG.ConditionRateValue as abap.dec( 24, 2 ) ) as JOCG_RATE,
    cast(JOCG.ConditionAmount as abap.dec( 25, 2 ) ) as JOCG_AMT,
    cast(JOSG.ConditionRateValue as abap.dec( 24, 2 ) ) as JOSG_RATE,
    cast(JOSG.ConditionAmount as abap.dec( 25, 2 ) ) as JOSG_AMT, 
    cast(JOIG.ConditionRateValue as abap.dec( 24, 2 ) ) as JOIG_RATE,
    cast(JOIG.ConditionAmount as abap.dec( 25, 2 ) ) as JOIG_AMT,   
    cast(JOUG.ConditionRateValue as abap.dec( 24, 2 ) ) as JOUG_RATE,
    cast(JOUG.ConditionAmount as abap.dec( 25, 2 ) ) as JOUG_AMT,   
    cast(JTC2.ConditionRateValue as abap.dec( 24, 2 ) ) as JTC2_RATE,
    cast(JTC2.ConditionAmount as abap.dec( 25, 2 ) ) as JTC2_AMT,   
    cast(DRD1.ConditionAmount as abap.dec( 25, 2 ) ) as ROUND_OFF,   
    coalesce(cast(ZROY.ConditionAmount as abap.dec( 25, 2 )), 0)  + coalesce(cast(ZDMF.ConditionAmount as abap.dec( 25, 2 ) ), 0) + coalesce(cast(ZDMF.ConditionAmount as abap.dec( 25, 2 ) ), 0)  as spe_amt,
     coalesce(cast(ZPR1.ConditionRateValue as abap.dec( 25, 2 )), 0)  + coalesce(cast(PCIP.ConditionRateValue as abap.dec( 25, 2 ) ), 0)  as unitprice 

    }
  where a.BillingQuantity > 0

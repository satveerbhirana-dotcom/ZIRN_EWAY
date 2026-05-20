@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Code Summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZTAXCODE_SUMMARY as select from ztext_code_tmg as A
{
  key A.taxcode,
      A.description,
      case  when A.taxcode = 'I0'
      then '0.00' else
      A.percentage end as gstrate,

      case
      when A.description like '%IGST%'
            then cast( A.percentage as abap.dec( 7,2))
            else cast( A.percentage as abap.dec( 7, 2)) * 2
            end     as gstrate_gst,
      case  when A.description like '%IGST%'
            then 'IGST'
            else 'CSGST'
            end as GST_TYPE
}
group by
  A.taxcode,
  A.description,
  A.percentage

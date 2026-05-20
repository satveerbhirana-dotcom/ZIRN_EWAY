@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZIRN_CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZIRN_CDS
  as select from zirn_table as A
{
  key A.bukrs         as Bukrs,
  key A.docno         as Docno,
  key A.doc_year      as DocYear,
      A.doc_type      as DocType,
      A.odn           as Odn,
      A.irn           as Irn,
      A.version       as Version,
      A.bupla         as Bupla,
      A.odn_date      as OdnDate,
      A.ack_no        as AckNo,
      A.ack_date      as AckDate,
      A.irn_status    as IrnStatus,
      A.cancel_date   as CancelDate,
      A.cancel_time   as CancelTime,
      A.ernam         as Ernam,
      A.erdat         as Erdat,
      A.erzet         as Erzet,
      A.signed_inv    as SignedInv,
      A.signed_qrcode as SignedQrcode,
      A.trans_id      as TransId,
      A.trans_name    as TransName,
      A.lr_date       as LrDate,
      A.vehno         as Vehno,
      A.distance      as Distance,
      A.lr_no         as LrNo,
      A.cancel        as Cancel,
      A.reject        as Reject


}
where
      A.cancel is initial
  and A.reject is initial

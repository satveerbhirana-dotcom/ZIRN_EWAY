@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'EWAY CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAY_CDS
  as select from zeway_table as A

{
  key A.bukrs       as Bukrs,
  key A.doctyp      as Doctyp,
  key A.docno       as Docno,
  key A.gjahr       as Gjahr,
  key A.ebillno     as Ebillno,
      A.status      as Status,
      A.egen_dat    as EgenDat,
      A.vdfmdate    as Vdfmdate,
      A.vdtodate    as Vdtodate,
      A.vdfmtime    as Vdfmtime,
      A.vdtotime    as Vdtotime,
      A.cancel_date as CancelDate,
      A.cancel_time as CancelTime,
      A.ernam       as Ernam,
      A.erdat       as Erdat,
      A.aenam       as Aenam,
      A.aedat       as Aedat,
      A.distance    as Distance,
      A.vehiclenum  as Vehiclenum,
      A.ewbnumber   as Ewbnumber,
      A.updateddate as Updateddate,
      A.validupto   as Validupto,
      A.km          as Km,
      A.cancel      as Cancel,
      A.reject      as Reject
}

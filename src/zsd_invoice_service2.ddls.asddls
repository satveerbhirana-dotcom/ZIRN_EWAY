@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSD_INVOICE_SERVICE2'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_INVOICE_SERVICE2 as select from zsd_invoice_service as a
{
    key a.BillingDocument,
        a.BillingDocumentDate,
        a.BillingDocumentIsCancelled,
        a.SalesOrganization,
        a.SDDocumentCategory,
//        cast( a.Total_Qty as abap.dec( len, decimals ) ),
        a.BillToName,
        a.billto_pincode,
        a.billtocity,
        a.billtogstin,
        a.DistributionChannel,
//        a.YY1_Portofloading_BDH,
//        a.SHIPTO_PINCODE,
        a.plant_postalcode,
//        a.ShipToParty,
        a.irn,
        a.irnstatus,
        a.ackno,
        a.ackdate,
        a.Ebillno,
        a.EgenDat,
        a.Status,
        a.Distance,
        a.Vdtodate,
//        a.shiptoCity,
        a.SHIPTOGSTIN,
        a.TransactionCurrency,
        a.Price,
        a.JOCG,
        a.JOSG,
        a.joig,
//        a.Discount_Amount,
//        a.FREIGHT_AMOUNT,
//        a.TotalNetAmount,
//        a.TotalTaxAmount,
//        a.YY1_VehicleNumber_BDH,
//        a.YY1_TransportMode_BDH,
//        a.YY1_LRNUMBER_BDH,
        a.Transportername,
        a.transporterid
}
